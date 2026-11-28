param(
  [int]$Port = 17777,
  [string]$Root = $PSScriptRoot,
  [int]$Delay = 120,
  [string]$Page = "",
  [ValidateSet("", "zh", "en")][string]$Lang = "",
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
  return ("Path of Exile (pid " + $game.Id + ")")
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

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
try { $listener.Start() }
catch {
  Write-Host ""
  Write-Host ("  port " + $Port + " is not available: " + $_.Exception.Message) -ForegroundColor Red
  Write-Host "  another bridge may already be running." -ForegroundColor Yellow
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
        Send-Json $stream ([ordered]@{ ok = $true; port = $Port; game = $gname; version = 1 })
      }
      elseif ($path -eq "/send") {
        $cmd = ""
        foreach ($kv in ($query -split '&')) {
          if ($kv -match '^cmd=(.*)$') {
            $cmd = [System.Uri]::UnescapeDataString($Matches[1].Replace('+', ' '))
          }
        }
        try {
          $where = Send-Chat $cmd
          Send-Json $stream ([ordered]@{ ok = $true; cmd = $cmd; game = $where })
        } catch {
          Send-Json $stream ([ordered]@{ ok = $false; cmd = $cmd; error = $_.Exception.Message })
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
