param(
  [int]$Port = 17777,
  [string]$Root = $PSScriptRoot,
  [int]$Delay = 120,
  [string]$Page = "",
  [ValidateSet("", "zh", "en")][string]$Lang = "",
  [string]$GameFolder = "",
  [string]$BackupFolder = "",
  [int]$FuseMinutes = 10,
  [int]$FuseKeep = 12,
  [switch]$NoFuse,
  [switch]$FuseStrict,
  [switch]$NoOpen
)

# LocalExile send bridge
#   Serves a tiny HTTP endpoint on 127.0.0.1 so the panel's Send button can type a
#   chat command into the running game. It does exactly what a manual paste does:
#   focus the game window, Enter, Ctrl+V, Enter. No memory reads, no protocol.

$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -Namespace LX -Name Win32 -MemberDefinition @"
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool c);
"@

function Write-Log([string]$s) {
  Write-Host ("[" + (Get-Date).ToString("HH:mm:ss") + "] " + $s)
}

function Get-Game {
  foreach ($p in [System.Diagnostics.Process]::GetProcesses()) {
    try {
      if ($p.MainWindowHandle -eq [IntPtr]::Zero) { continue }
      $title = $p.MainWindowTitle
      $name  = $p.ProcessName
      if ($title -match 'Waypoint') { continue }
      if ($name -match '^(PathOfExile|Game\.patched|Game|Client)' -or $title -match 'Path of Exile') {
        return [pscustomobject]@{ Id = $p.Id; Name = $name; Title = $title; Handle = $p.MainWindowHandle }
      }
    } catch { }
  }
  return $null
}

# ---------------------------------------------------------------- fuse ----
# Before the first command goes in, take one snapshot of the save databases.
# Everything after that reuses it for $FuseMinutes so a queue of twenty
# commands does not write twenty copies. -FuseStrict makes every send take a
# fresh one. The snapshot is done by tools\lx-backup.py through SQLite's online
# backup API, because characters.db runs in WAL mode and a file copy would miss
# whatever is still in characters.db-wal.

function Find-GameRoot {
  if ($GameFolder) { return $GameFolder }
  # the Gateway runs from <game>\app, so its own path names the install
  foreach ($p in [System.Diagnostics.Process]::GetProcesses()) {
    try {
      if ($p.ProcessName -notmatch '^GameServer\.Gateway$') { continue }
      if (-not $p.Path) { continue }
      return (Split-Path (Split-Path $p.Path -Parent) -Parent)
    } catch { }
  }
  return $null
}

function Find-Python {
  foreach ($n in @("python.exe", "python3.exe")) {
    $c = Get-Command $n -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
  }
  foreach ($p in @(
      (Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"),
      (Join-Path $env:LOCALAPPDATA "Programs\Python\Python311\python.exe"),
      "C:\Python312\python.exe",
      "C:\Python311\python.exe")) {
    if (Test-Path $p) { return $p }
  }
  # LocalExile ships its own Python under Tools\python, so a plain install of the
  # game has one even when nothing was installed system-wide.
  $root = Find-GameRoot
  if ($root) {
    foreach ($p in @(
        (Join-Path $root "Tools\python\python.exe"),
        (Join-Path $root "tools\python\python.exe"))) {
      if (Test-Path $p) { return $p }
    }
  }
  return $null
}

function Find-DataFolder {
  if ($GameFolder) {
    if (Test-Path (Join-Path $GameFolder "data\characters.db")) { return (Join-Path $GameFolder "data") }
    if (Test-Path (Join-Path $GameFolder "characters.db"))       { return $GameFolder }
    return $null
  }
  $root = Find-GameRoot
  if ($root -and (Test-Path (Join-Path $root "data\characters.db"))) { return (Join-Path $root "data") }
  return $null
}

function Get-FuseInfo {
  # the snapshot the panel should display, or null when the fuse is off
  if (-not $script:FuseAt) { return $null }
  $where = $script:FusePath
  if (-not $where -and $script:FuseData) { $where = Join-Path $script:FuseData "gm-backups" }
  return [pscustomobject]@{
    stamp  = $script:FuseStamp
    age    = [math]::Round(((Get-Date) - $script:FuseAt).TotalMinutes, 1)
    bytes  = $script:FuseBytes
    window = $FuseMinutes
    on     = (-not $NoFuse)
    strict = [bool]$FuseStrict
    where  = $where
  }
}

# Reuse the snapshot taken less than $FuseMinutes ago, or take a new one.
# Returns the snapshot info, or $null when the fuse is disabled or unusable.
function Use-Fuse([string]$label) {
  if ($NoFuse) { return $null }

  if (-not $FuseStrict -and $script:FuseAt) {
    if (((Get-Date) - $script:FuseAt).TotalMinutes -lt $FuseMinutes) {
      return [pscustomobject]@{ stamp = $script:FuseStamp; bytes = $script:FuseBytes
                                reused = $true; fresh = $false; seconds = 0 }
    }
  }

  return (New-Fuse $label)
}

function New-Fuse([string]$label) {
  if ($NoFuse) { return $null }

  if (-not $script:FuseData) { $script:FuseData = Find-DataFolder }
  if (-not $script:FuseData) {
    Write-Log "fuse: cannot find the game's data folder (pass -GameFolder <dir>)"
    return $null
  }
  if (-not $script:FusePy) { $script:FusePy = Find-Python }
  if (-not $script:FusePy) {
    Write-Log "fuse: python not found, so no snapshot was taken (install Python 3, or run with -NoFuse)"
    return $null
  }

  $helper = Join-Path $Root "tools\lx-backup.py"
  if (-not (Test-Path $helper)) {
    $alt = Join-Path (Split-Path $Root -Parent) "tools\lx-backup.py"
    if (Test-Path $alt) { $helper = $alt }
    else { Write-Log "fuse: tools\lx-backup.py is missing"; return $null }
  }

  $started = (Get-Date)
  $argv = @($helper, "--db", $script:FuseData, "--keep", $FuseKeep, "--label", $label)
  if ($script:FuseOut) { $argv += @("--out", $script:FuseOut) }
  $raw = & $script:FusePy @argv 2>&1
  $seconds = [math]::Round(((Get-Date) - $started).TotalSeconds, 2)
  $line = ($raw | Where-Object { $_ -match '^\s*\{' } | Select-Object -Last 1)
  if (-not $line) {
    Write-Log ("fuse: snapshot failed: " + (($raw -join ' ') -replace '\s+', ' '))
    return $null
  }
  try { $info = $line | ConvertFrom-Json } catch { Write-Log "fuse: could not read the snapshot output"; return $null }
  if (-not $info.ok) { Write-Log "fuse: the snapshot copied no files"; return $null }

  $script:FuseAt    = Get-Date
  $script:FuseStamp = $info.stamp
  $script:FuseBytes = $info.bytes
  $script:FusePath  = $info.dir
  Write-Log ("fuse: snapshot " + $info.stamp + "  " + [math]::Round($info.bytes / 1MB, 2) + " MB in " + $seconds + "s, " + $info.kept + " kept")
  return [pscustomobject]@{ stamp = $info.stamp; bytes = $info.bytes; dir = $info.dir
                            reused = $false; fresh = $true; seconds = $seconds }
}

function Set-Foreground([IntPtr]$h) {
  if ([LX.Win32]::IsIconic($h)) { [LX.Win32]::ShowWindow($h, 9) | Out-Null }
  if ([LX.Win32]::GetForegroundWindow() -eq $h) { return $true }

  $me       = [LX.Win32]::GetCurrentThreadId()
  $fg       = [LX.Win32]::GetForegroundWindow()
  $target   = [LX.Win32]::GetWindowThreadProcessId($h, [IntPtr]::Zero)
  $fgThread = [LX.Win32]::GetWindowThreadProcessId($fg, [IntPtr]::Zero)

  [LX.Win32]::AttachThreadInput($me, $target, $true) | Out-Null
  [LX.Win32]::AttachThreadInput($me, $fgThread, $true) | Out-Null
  [LX.Win32]::BringWindowToTop($h) | Out-Null
  [LX.Win32]::ShowWindow($h, 9) | Out-Null
  [LX.Win32]::SetForegroundWindow($h) | Out-Null
  [LX.Win32]::AttachThreadInput($me, $target, $false) | Out-Null
  [LX.Win32]::AttachThreadInput($me, $fgThread, $false) | Out-Null

  Start-Sleep -Milliseconds 40
  return ([LX.Win32]::GetForegroundWindow() -eq $h)
}

function Send-Chat([string]$cmd) {
  $cmd = $cmd.Trim()
  if (-not $cmd) { throw "empty command" }
  if (-not $cmd.StartsWith("/")) { $cmd = "/" + $cmd }
  if ($cmd.Length -gt 400) { throw "command too long" }

  $game = Get-Game
  if (-not $game) { throw "game not running (no Path of Exile window)" }

  # the fuse: snapshot the saves before the first command touches them
  $fuse = Use-Fuse $cmd
  if ($NoFuse) {
    $fuseState = "off"
  } elseif ($fuse) {
    $fuseState = $(if ($fuse.fresh) { "fresh" } else { "reused" })
  } elseif ($FuseStrict) {
    throw "the save snapshot could not be taken, and -FuseStrict is on, so nothing was sent"
  } else {
    $fuseState = "failed"
  }

  try { Set-Clipboard -Value $cmd -ErrorAction Stop }
  catch { [System.Windows.Forms.Clipboard]::SetText($cmd) }

  if (-not (Set-Foreground $game.Handle)) {
    Write-Log "warn: could not raise the game window, sending anyway"
  }
  Start-Sleep -Milliseconds $Delay
  [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
  Start-Sleep -Milliseconds $Delay
  [System.Windows.Forms.SendKeys]::SendWait("^v")
  Start-Sleep -Milliseconds ($Delay + 40)
  [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")

  Write-Log ("sent: " + $cmd)
  return [pscustomobject]@{
    game    = "Path of Exile (pid " + $game.Id + ")"
    fuse    = $fuseState
    stamp   = $(if ($fuse) { $fuse.stamp } else { $null })
    seconds = $(if ($fuse) { $fuse.seconds } else { 0 })
  }
}

function Send-Response($stream, [int]$code, [string]$ctype, [byte[]]$body) {
  $reason = "OK"
  if ($code -eq 400) { $reason = "Bad Request" }
  if ($code -eq 404) { $reason = "Not Found" }
  $head = "HTTP/1.1 $code $reason`r`n" +
          "Content-Type: $ctype`r`n" +
          "Content-Length: $($body.Length)`r`n" +
          "Access-Control-Allow-Origin: *`r`n" +
          "Access-Control-Allow-Methods: GET, OPTIONS`r`n" +
          "Access-Control-Allow-Headers: *`r`n" +
          "Cache-Control: no-store`r`n" +
          "Connection: close`r`n`r`n"
  $hb = [Text.Encoding]::ASCII.GetBytes($head)
  $stream.Write($hb, 0, $hb.Length)
  if ($body.Length) { $stream.Write($body, 0, $body.Length) }
  $stream.Flush()
}

function Send-Json($stream, $obj) {
  $json = $obj | ConvertTo-Json -Compress -Depth 5
  Send-Response $stream 200 "application/json; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes($json))
}

function Send-Redirect($stream, [string]$location) {
  $head = "HTTP/1.1 302 Found`r`n" +
          "Location: $location`r`n" +
          "Content-Length: 0`r`n" +
          "Access-Control-Allow-Origin: *`r`n" +
          "Cache-Control: no-store`r`n" +
          "Connection: close`r`n`r`n"
  $hb = [Text.Encoding]::ASCII.GetBytes($head)
  $stream.Write($hb, 0, $hb.Length)
  $stream.Flush()
}

# where snapshots are written; empty means <game>\data\gm-backups, which
# lx-backup.py fills in itself
$script:FuseOut    = $BackupFolder
$script:FuseAt     = $null
$script:FuseStamp  = $null
$script:FuseBytes  = 0
$script:FusePath   = $null
$script:FuseData   = $null
$script:FusePy     = $null
if ($FuseKeep -lt 1) { $FuseKeep = 1 }
if ($FuseMinutes -lt 0) { $FuseMinutes = 0 }

# Is a bridge already answering on this port? If so, just show that one and leave
# it running: a second double-click should open the panel, not print an error.
function Test-BridgeOn([int]$port) {
  try {
    $client = [System.Net.Sockets.TcpClient]::new()
    $ok = $client.ConnectAsync("127.0.0.1", $port).Wait(600)
    if (-not $ok -or -not $client.Connected) { $client.Close(); return $null }
    $stream = $client.GetStream()
    $stream.ReadTimeout = 1500
    $req = [Text.Encoding]::ASCII.GetBytes("GET /ping HTTP/1.1`r`nHost: 127.0.0.1`r`nConnection: close`r`n`r`n")
    $stream.Write($req, 0, $req.Length)
    # the reply arrives in pieces: headers first, then the body. Read until close.
    $ms = New-Object System.IO.MemoryStream
    $buf = New-Object byte[] 4096
    while ($true) {
      $n = $stream.Read($buf, 0, $buf.Length)
      if ($n -le 0) { break }
      $ms.Write($buf, 0, $n)
    }
    $client.Close()
    $text = [Text.Encoding]::UTF8.GetString($ms.ToArray())
    $ms.Dispose()
    if (-not $text) { return $null }
    if ($text -notmatch '"ok"\s*:\s*true') { return $null }
    return $text
  } catch { return $null }
}

$existing = Test-BridgeOn $Port
if ($existing) {
  Write-Host ""
  Write-Host ("  A bridge is already running on port " + $Port + ".") -ForegroundColor Green
  Write-Host "  Reusing it; this window can be closed." -ForegroundColor Green
  $url = "http://127.0.0.1:" + $Port + "/"
  if ($Lang) { $url = $url + "?lang=" + $Lang }
  if (-not $NoOpen) { try { Start-Process $url } catch { } }
  Write-Host ("    panel   " + $url)
  Write-Host ""
  Start-Sleep -Seconds 2
  exit 0
}

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
try { $listener.Start() }
catch {
  Write-Host ""
  Write-Host ("  Port " + $Port + " is taken by something that is not a bridge.") -ForegroundColor Red
  Write-Host "  Pick another port, for example:" -ForegroundColor Yellow
  Write-Host ("    start-bridge.cmd -Port 17778") -ForegroundColor Yellow
  Write-Host "  Or find the process holding it:" -ForegroundColor Yellow
  Write-Host ("    netstat -ano | findstr :" + $Port) -ForegroundColor Yellow
  Write-Host ""
  Read-Host "press Enter to close"
  exit 1
}

$pagePath = Join-Path $Root $Page
if (-not $Page -or -not (Test-Path $pagePath)) {
  # the panel is LocalExile-panel.html; the LocalExile-* prefix also matches older copies
  $hit = Get-ChildItem $Root -Filter "LocalExile-*.html" -File -ErrorAction SilentlyContinue |
         Sort-Object Length -Descending |
         Select-Object -First 1
  if (-not $hit) {
    $hit = Get-ChildItem $Root -Filter "*.html" -File -ErrorAction SilentlyContinue |
           Where-Object { $_.Name -notlike '_*' } |
           Sort-Object Length -Descending |
           Select-Object -First 1
  }
  if ($hit) { $pagePath = $hit.FullName; $Page = $hit.Name }
}
Write-Host ""
Write-Host "  LocalExile send bridge is up" -ForegroundColor Green
Write-Host ("    panel   http://127.0.0.1:" + $Port + "/")
Write-Host ("    listen  127.0.0.1:" + $Port + "  (loopback only)")
if ($Page -and (Test-Path $pagePath)) { Write-Host ("    page    " + $pagePath) }
else { Write-Host "    page    none found; only /ping and /send" -ForegroundColor Yellow }

if ($NoFuse) {
  Write-Host "    fuse    off  (no save snapshot before sending)" -ForegroundColor Yellow
} else {
  $dataDir = Find-DataFolder
  if ($dataDir) {
    Write-Host ("    fuse    " + $dataDir)
    Write-Host ("            keep " + $FuseKeep + " snapshots, reuse one for " + $FuseMinutes + " min" + $(if ($FuseStrict) { " (strict: a new one every send)" } else { "" }))
  } else {
    Write-Host "    fuse    game folder not found yet; it is looked up again on the first send" -ForegroundColor Yellow
  }
}

Write-Host ""
Write-Host "  The character must already be in game: the Gateway runs these commands."
Write-Host "  Close this window or press Ctrl+C to stop."
Write-Host ""

if ($Lang) { Write-Host ("    lang    " + $Lang + "  (the page opens in this language)") }
if (-not $NoOpen -and $pagePath -and (Test-Path $pagePath)) {
  $url = "http://127.0.0.1:" + $Port + "/"
  if ($Lang) { $url = $url + "?lang=" + $Lang }
  try { Start-Process $url } catch { }
}

try {
  while ($true) {
    $client = $listener.AcceptTcpClient()
    try {
      $client.ReceiveTimeout = 5000
      $stream = $client.GetStream()
      $buf = New-Object byte[] 8192
      $read = $stream.Read($buf, 0, $buf.Length)
      if ($read -le 0) { continue }
      $req  = [Text.Encoding]::ASCII.GetString($buf, 0, $read)
      $line = ($req -split "`r`n")[0]
      $parts = $line -split ' '
      if ($parts.Count -lt 2) { continue }
      $method = $parts[0]
      $target = $parts[1]

      if ($method -eq "OPTIONS") { Send-Response $stream 200 "text/plain" ([byte[]]@()); continue }

      $path = $target
      $query = ""
      $qi = $target.IndexOf("?")
      if ($qi -ge 0) { $path = $target.Substring(0, $qi); $query = $target.Substring($qi + 1) }
      $path = [System.Uri]::UnescapeDataString($path)

      if ($path -eq "/ping") {
        $g = Get-Game
        $gname = $null
        if ($g) { $gname = "Path of Exile (pid " + $g.Id + ")" }
        $f = Get-FuseInfo
        Send-Json $stream ([ordered]@{
          ok      = $true
          port    = $Port
          game    = $gname
          version = 2
          fuse    = $(if ($NoFuse) { $null } else { [ordered]@{
                       on     = $true
                       strict = $f.strict
                       stamp  = $f.stamp
                       age    = $f.age
                       window = $f.window
                       bytes  = $f.bytes
                       where  = $f.where
                     } })
        })
      }
      elseif ($path -eq "/send") {
        $cmd = ""
        foreach ($kv in ($query -split '&')) {
          if ($kv -match '^cmd=(.*)$') {
            $cmd = [System.Uri]::UnescapeDataString($Matches[1].Replace('+', ' '))
          }
        }
        try {
          $r = Send-Chat $cmd
          Send-Json $stream ([ordered]@{ ok = $true; cmd = $cmd; game = $r.game
                                         fuse = $r.fuse; stamp = $r.stamp; seconds = $r.seconds })
        } catch {
          Send-Json $stream ([ordered]@{ ok = $false; cmd = $cmd; error = $_.Exception.Message })
        }
      }
      elseif ($path -eq "/fuse") {
        # manual snapshot from the panel, or a status read
        try {
          $r = New-Fuse "manual"
          if (-not $r) { throw "the snapshot could not be taken (see the bridge console)" }
          Send-Json $stream ([ordered]@{ ok = $true; stamp = $r.stamp; bytes = $r.bytes
                                         seconds = $r.seconds; dir = $r.dir })
        } catch {
          Send-Json $stream ([ordered]@{ ok = $false; error = $_.Exception.Message })
        }
      }
      elseif ($path -eq "/" -or $path -eq "/index.html") {
        # -Lang pins the panel's language: send the browser to /?lang=xx once, then serve.
        if ($Lang -and $query -notmatch '(^|&)lang=') {
          Send-Redirect $stream ("/?lang=" + $Lang)
        }
        elseif (Test-Path $pagePath) {
          Send-Response $stream 200 "text/html; charset=utf-8" ([IO.File]::ReadAllBytes($pagePath))
        } else {
          Send-Response $stream 404 "text/plain; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes("panel not found"))
        }
      }
      else {
        Send-Response $stream 404 "text/plain; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes("not found"))
      }
    } catch {
      Write-Log ("error: " + $_.Exception.Message)
    } finally {
      try { $client.Close() } catch { }
    }
  }
} finally {
  try { $listener.Stop() } catch { }
  Write-Log "bridge stopped"
}
