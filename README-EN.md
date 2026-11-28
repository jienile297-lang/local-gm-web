# LocalExile GM Toolbox — English Quick Start

One GM panel, **two ways to install it**: as a mod (recommended, no extra window), or as a
send bridge you double-click.

Built for LocalExile **0.6.1-beta** (client 3.29.3c / 3.29.3d) on Windows.

| | **A. As a mod** | **B. As a bridge** |
|---|---|---|
| How to start | install the `gm-web-plus` mod; it comes up with LocalExile | double-click `start-bridge.cmd`, keep the window open |
| Page | `http://127.0.0.1:6111/` | `http://127.0.0.1:17777/`, or open the html directly |
| How a command runs | `Program.Commands` on the server, like typing it in chat | simulated keystrokes, steals focus for ~0.5 s |
| Needs | LocalExile running | the bridge window open, game in front |

**The panel finds the backend itself**: it asks `:6111` first, then `:17777`, and falls back to
copy mode when neither answers. Both can be installed without fighting each other.

---

## 1. What's in the box

```
local-gm-web\
├─ README-EN.md              ← this file
├─ README.md                 ← repo front page (Chinese + English)
├─ GUIDE.md                  ← full Chinese manual (more detail)
├─ LocalExile-panel.html     ← the panel: 147 cards, Chinese/English
│
├─ mod\gm-web-plus\          ← OPTION A: copy this whole folder into Mods\Binaries\
├─ mod\we\                  ← the /we and /sv cards: Watcher's Eye / Sublime Vision
│  ├─ mod.json
│  ├─ GmWebPlusMod.cs        ← the Gateway compiles it; no .NET SDK needed
│  ├─ panel.html             ← the same panel
│  ├─ lx-backup.py           ← the fuse
│  └─ settings.json          ← port / fuse switches
│
├─ start-bridge-en.cmd       ← OPTION B: double-click this. Opens the panel in English
├─ send-bridge.ps1           ← the bridge itself (called by the .cmd files)
├─ tools\lx-backup.py        ← snapshot / restore the save databases
├─ tools\lx-settings.py      ← edit world settings (XP, drops, monster density…)
```

---

## 2. Before you start

1. LocalExile is installed and you can get in game. This guide assumes `D:\LocalExile`.
2. The **`gm-commands`** mod is loaded — it provides 144 of the panel's cards (145 cards: `/item` is split into gear and uniques). The `/we` and `/sv` cards need `mod\we\` as well (optional); those two roll max by default and take a value per affix once you untick max roll.
   Check: type `/commands` in chat; if a list appears, it's there.
3. Windows PowerShell 5.1 (the built-in one is fine).
4. Python 3 — **you do not need to install it.** LocalExile ships one at
   `<game>\Tools\python\python.exe` and the bridge falls back to it. Only the fuse
   needs it; without any Python the bridge still sends commands, just without snapshots.

---

## 3. Two ways to install

### Option A — as a mod (recommended)

**A-1. Copy the folder.** `mod\gm-web-plus\` goes into `<LocalExile>\Mods\Binaries\`, so you have:

```
D:\LocalExile\Mods\Binaries\gm-web-plus\
  mod.json
  GmWebPlusMod.cs
  panel.html
  lx-backup.py
  settings.json
```

**A-2. Start the server and read the log.** Nothing to build — this is a **script mod**, the
Gateway compiles it when it loads. `logs\live-gateway.log` should say:

```
[mods] gm-web-plus: 96 methods compiled in 5 ms
[mods] loaded gm-web-plus 1.0.0 (feature, 0 hook(s))
[mods] gm-web-plus: the GM page is at http://127.0.0.1:6111/  (fuse: snapshot before the first command, reused 10 min)
```

If the servers are already up, saving the file hot-reloads it in about 0.4 s.

**A-3. Open `http://127.0.0.1:6111/`.** No black window, nothing to keep running.

> **It takes port 6111, which the official `gm-web` also serves.** Turn `gm-web` off
> (`gm-web off` in `Mods\Binaries\mod-state.txt`, or rename its `mod.json`), or give this mod
> another port — edit `<LocalExile>\data\mods\gm-web-plus.json`:
>
> ```json
> { "port": 6112 }
> ```
>
> then `/mod_reload gm-web-plus` in game and open `http://127.0.0.1:6112/`.

The fuse is on by default and writes to `<LocalExile>\data\gm-backups\`, keeping the last 12.
Turn it off with `{"fuse": false}` in the same file. See section 5.

---

### Option B — as a bridge (no mod)

**Step 1 — start the server and the game.** Waypoint → Play, wait until your character
is standing in an area.

> The panel only types into the chat box. The Gateway executes the command,
> so **your character must be online** or nothing happens.

**Step 2 — double-click `start-bridge-en.cmd`.** A black window appears:

```
LocalExile send bridge is up
  panel   http://127.0.0.1:17777/
  listen  127.0.0.1:17777  (loopback only)
  page    ...\LocalExile-panel.html
  fuse    D:\LocalExile\data
          keep 12 snapshots, reuse one for 10 min
    lang    en  (the page opens in this language)
```

It also opens the panel in your browser — in English, because the launcher passes
`-Lang en`. Keep that window open; closing it kills the bridge.

**Step 3 — click Send on a card.** The status light at the top should be green:
`Bridge: connected · Path of Exile (pid xxxxx)`.

Fill in the fields → click **Send**.

- **Option A (mod):** the server runs the command; the game window does not move. Read the
  result in the in-game chat.
- **Option B (bridge):** the game window comes to the front, the command is pasted into chat
  and entered — about half a second, identical to pasting by hand.

Prefer not to send? Click **Copy** and press Ctrl+V yourself. Sending several? Click
**+ queue**, then fire them one after another.

---

## 4. Using the panel

### Language

The panel **follows your browser on the first visit**: a Chinese browser opens it in
Chinese, every other language opens it in English. After that, whatever you picked wins.

The **language button in the top-right** swaps the whole page instantly, no reload. It is
labelled in the language it switches *to* — in English mode it carries a two-character
Chinese label, the only non-English text on the page, so a Chinese reader can always find
the way back. Type `?lang=zh` if you would rather skip the click.

- Everything switches: titles, all 147 card names and descriptions, field labels,
  dropdown options, buttons, toasts, search placeholder.
- **Commands are never translated.** `/set_level 90` stays `/set_level 90` — the server
  only understands the original spelling.
- Values already typed into cards, the send queue and the current search term all survive.
- The choice is remembered in `localStorage`. Force it with a URL parameter:
  `...LocalExile-panel.html?lang=en` or `?lang=zh` (handy for shortcuts).

### Groups

Cards are grouped into 12 sections; the search box matches Chinese, English command names,
keywords, **and the names inside every dropdown**. Type `Aul's Uprising` or 奥尔的起义 and
only the unique card is left, with a gold strip on the card saying which field it belongs to — click it
and the card is filled in. A broad word like 优雅 lists every card that has it, each showing its own
hit.

| Group | Contents |
|---|---|
| Character | level, XP, gold, heal, god mode, movement speed |
| Passives & Ascendancy | passive points, reset, ascendancy, trial flags, Pantheon |
| Gear & Gems | give item, give gem, perfect rolls, sockets, corrupt |
| Jewels & Tattoos | timeless, radius jewels, tattoos |
| Travel & Monsters | teleport, spawn mobs, mob tweaks, NPCs |
| Maps & Endgame | maps, Atlas, Delve, Deepwater |
| Stash & Scenes | stash tabs, waypoints, hideout, portal cosmetics |
| Stat Testing | stats, hit tests, resistances, crit |
| Read-only | `/whois` `/ladder` `/age` `/played` `/kills` `/deaths` |
| Lab Tuning | labyrinth trap damage |
| Chat & Social | `/afk` `/dnd` `/invite` `/global` |
| Server & Mods | `/reload` `/mod_reload` `/module_reload` `/raw` |

### The three you'll actually use

```
/set_level 90          jump to level 90, stats and skills refreshed and saved
/item Mageblood max    give a perfectly rolled Mageblood (exact English name)
/god                   invulnerable (send again to turn off)
```

---

## 5. The fuse: a save snapshot before anything is sent

GM commands write straight to your saves. One mistyped `/reset_passives` or a
`/set_level 100` you did not mean has no undo. So **both installs keep a snapshot**, with
identical behaviour:

- **The first Send** snapshots `characters.db` and `auth.db` *before* the command runs.
- Every send for the **next 10 minutes** reuses that snapshot, so a queue of twenty
  commands still writes one folder.
- Snapshots land in `D:\LocalExile\data\gm-backups\<timestamp>\`, about 1.7 MB each,
  and the newest **12** are kept.
- The panel shows the current snapshot time next to the bridge light, and the
  **Snapshot saves** button in the command bar takes one without sending anything.
- Option A finds `data\` by itself (the mod lives in the game folder); Option B works it out
  from the running `GameServer.Gateway.exe` path.

Why a `backup()` API instead of a file copy: `characters.db` runs in WAL mode, so while
the server is up the recent writes sit in `characters.db-wal` (4.7 MB on this machine,
measured). A plain copy would give you a slightly **stale** database that looks fine.

Restoring — **the servers must be stopped first**, or the Gateway writes its old copy
back over yours on exit:

```powershell
python tools\lx-backup.py --db D:\LocalExile\data --list
python tools\lx-backup.py --db D:\LocalExile\data --restore 20261128-121403
```

The restore moves the current files to `gm-backups\pre-restore-<stamp>\` and removes
`-wal` / `-shm`, otherwise the leftover WAL would replay over the restored data. While
the servers are up, `--restore` refuses (exit code 3).

Switches. **Option A** edits `<LocalExile>\data\mods\gm-web-plus.json`, then `/mod_reload gm-web-plus`.
**Option B** passes parameters to `send-bridge.ps1` (or edits `start-bridge.cmd`).

| Want | A (mod setting) | B (bridge flag) |
|---|---|---|
| Turn the fuse off | `{"fuse": false}` | `-NoFuse` |
| Snapshot on every send | `{"fuseMinutes": 0}` | `-FuseMinutes 0` |
| Reuse window (default 10 min) | `{"fuseMinutes": 1}` | `-FuseMinutes 1` |
| Keep more (default 12) | `{"keep": 30}` | `-FuseKeep 30` |
| Refuse to send when the snapshot fails | — | `-FuseStrict` |
| Game installed elsewhere | — | `-GameFolder E:\LocalExile` |

---

## 6. `tools\lx-settings.py`: world settings

The panel edits your **character**; this edits the **world** — XP rate, drop rates,
monster density, socket caps, gold rate, 142 keys in total.

```powershell
python lx-settings.py --list                  # all 142 keys
python lx-settings.py --list drop             # only keys containing "drop"
python lx-settings.py --get experience_multiplier
python lx-settings.py --set experience_multiplier=3
python lx-settings.py --set drop_multiplier_currency=5 monster_pack_size_multiplier=2
python lx-settings.py --set experience_multiplier=3 --dry-run    # preview, don't write
```

The script looks for `..\data\world.db` relative to itself. Override with
`--db "D:\LocalExile\data\world.db"` or the `LOCALEXILE_WORLD` environment variable.

- **Stop the server first.** `world.db` is locked while the Gateway runs; the script will
  say `cannot write (are the servers still running?)`.
- A timestamped backup goes to `data\evryBuild-backups\world.db.before-settings-<stamp>`.
- Numbers only.

---

## 7. Troubleshooting

| Symptom | Fix |
|---|---|
| Light is grey, "not connected" | No backend. A: check `logs\live-gateway.log` for `[mods] loaded gm-web-plus`. B: double-click a bridge launcher, keep the window open |
| Mod won't load, log shows `CS...` | You edited `GmWebPlusMod.cs`. Restore it, or read the line number |
| Green light but Send does nothing | Another window is focused in game (options, Esc menu). Press `Esc` twice, retry |
| Bridge says `game not running` | Game closed, or `Game.patched.exe` has no window titled "Path of Exile" |
| Double-clicked the launcher twice | It notices a bridge is already on that port, opens its panel and exits. No error |
| Bridge says `Port 17777 is taken by something that is not a bridge` | Something else owns the port. Use `start-bridge.cmd -Port 17778` |
| `127.0.0.1:6111` shows the official `gm-web` page | Both mods want 6111. Turn `gm-web` off, or change this mod's `port` (see section 3) |
| The mod's `/send` returns 403 | `Host` or `Origin` is not the local port. Use `http://127.0.0.1:6111/`, not an alias or a proxy |
| Panel opens in the wrong language | Your browser language set it, or an earlier click is remembered. Use the top-right language button, or `?lang=` |
| Chat replies `Unknown command` | The `gm-commands` mod isn't loaded. Type `/commands` and check |
| `lx-settings.py` says `cannot write` | Server still running. Quit the game, wait for it to stop |
| Fuse says ready but no snapshot appears | B: the bridge cannot find the game folder (the `fuse:` line says so) — add `-GameFolder D:\LocalExile`. A: check the log for the `lx-backup.py` error, usually a missing Python |
| Restore refused: `the servers are still running` | By design. Quit Waypoint / `LocalExile.exe` and wait for port 6112 to vanish |
| Restored but the game shows old data | The `-wal` was not removed. Delete `characters.db-wal` and `characters.db-shm`, then start |

Logs: server `D:\LocalExile\logs\live-gateway.log`, client `D:\LocalExile\Client\logs\Client.txt`,
bridge — the black window's text.

---

## 8. Safety

- **Both backends listen on `127.0.0.1` only**; nothing outside this machine can reach them.
- **Option A (mod)** requires `Host` to be `127.0.0.1:<port>` or `localhost:<port>` (blocks DNS
  rebinding); a `POST` with a foreign `Origin` gets 403; bodies not starting with `/` get 400;
  nobody in game gets 503.
- **Option B (bridge)** does exactly three things: find the game window, write the clipboard,
  send `Enter` / `Ctrl+V` / `Enter`. It does **not** read game memory, speak the protocol, or
  compute anything.
- The panel is one self-contained HTML file: no external links, no analytics, no network
  access except `127.0.0.1:6111` / `127.0.0.1:17777`. View source if you like.
- `lx-settings.py` edits your local `world.db` and backs it up first.
