# LocalExile GM Toolbox — English Quick Start

A GM panel that never touches server code: click **Send** in the browser and the command
is typed into the in-game chat for you. Ships with one optional script mod (`we`) that adds
two commands the vanilla server doesn't have: custom-mod Watcher's Eye and Sublime Vision.

Built for LocalExile **0.6.1-beta** (client 3.29.3c / 3.29.3d) on Windows.

---

## 1. What's in the box

```
LocalExile-gm-wbe\
├─ README-EN.md              ← this file
├─ README.md                 ← repo front page (Chinese + English)
├─ GUIDE.md                  ← full Chinese manual (more detail)
├─ LocalExile-panel.html     ← the panel, 146 commands, Chinese/English
├─ start-bridge-en.cmd       ← double-click this. Opens the panel in English
├─ send-bridge.ps1           ← the bridge itself (called by the .cmd files)
├─ tools\lx-settings.py      ← edit world settings (XP, drops, monster density…)
└─ Mods\we\we.cs             ← optional. Provides /we and /sv
```

Only `Mods\we` needs to be copied into the game folder. Everything else runs in place.

---

## 2. Before you start

1. LocalExile is installed and you can get in game. This guide assumes `D:\LocalExile`.
2. The **`gm-commands`** mod is loaded — it provides 144 of the 146 panel commands.
   Check: type `/commands` in chat; if a list appears, it's there.
3. Windows PowerShell 5.1 (the built-in one is fine).

---

## 3. Three steps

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
    lang    en  (the page opens in this language)
```

It also opens the panel in your browser — in English, because the launcher passes
`-Lang en`. Keep that window open; closing it kills the bridge.

**Step 3 — click Send on a card.** The status light at the top should be green:
`Bridge: connected · Path of Exile (pid xxxxx)`.

Fill in the fields → click **Send** → the game window comes to the front, the command is
pasted into chat and entered. About half a second, identical to pasting by hand.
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

- Everything switches: titles, all 146 card names and descriptions, field labels,
  dropdown options, buttons, toasts, search placeholder.
- **Commands are never translated.** `/set_level 90` stays `/set_level 90` — the server
  only understands the original spelling.
- Values already typed into cards, the send queue and the current search term all survive.
- The choice is remembered in `localStorage`. Force it with a URL parameter:
  `...LocalExile-panel.html?lang=en` or `?lang=zh` (handy for shortcuts).

### Groups

Cards are grouped into 12 sections; the search box matches Chinese, English command names
and keywords.

| Group | Contents |
|---|---|
| Character | level, XP, gold, heal, god mode, movement speed |
| Passives & Ascendancy | passive points, reset, ascendancy, trial flags, Pantheon |
| Gear & Gems | give item, give gem, perfect rolls, sockets, corrupt |
| Jewels & Tattoos | timeless, radius jewels, Watcher's Eye, Sublime Vision, tattoos |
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

## 5. The `we` mod: Watcher's Eye and Sublime Vision

The vanilla give-item command only controls the base type — **not the unique art or name**:

- `/item_give {...rarity:"unique", visual:...}` silently drops `visual` → you get a
  **plain white Prismatic Jewel**, no unique name, no icon.
- `/item Watcher's Eye` gives the right icon and name, but its two aura mods are **random**.
- `/item_mod` and friends only work on the item held on the **cursor**, so they can't
  target something in your bag.

So "choose the mods" *and* "keep the unique icon" at the same time requires a script mod.

**Install:** copy the `Mods\we` folder to `D:\LocalExile\Mods\Binaries\we\` so you end up with
`D:\LocalExile\Mods\Binaries\we\we.cs`. The Gateway hot-reloads it (≈0.4 s); chat prints
`Mods: loaded we 0 (script, 2 hook(s))`.

**Use:**

```
/we GraceIncreasedMovementSpeed HatredColdPenetration ZealotryCastSpeed
/we list          all 87 aura mod ids

/sv Zealotry
/sv list          all 17 auras
```

- `/we` with two mods = normal ilvl 85 version; with three = ilvl 86.
  Always includes the three implicits: max energy shield +(4-6)%, max life +(4-6)%,
  max mana +(4-6)%, everything rolled at the top of its range.
- `/sv` gives "aura effects on you increased (20-40)%" plus that aura's signature effect,
  and disables your other aura skills — exactly like the real item.
- Both are ordinary chat commands; you can type them without the panel.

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
| Light is grey, "not connected" | Bridge isn't running. Double-click a bridge launcher, keep the window open |
| Green light but Send does nothing | Another window is focused in game (options, Esc menu). Press `Esc` twice, retry |
| Bridge says `game not running` | Game closed, or `Game.patched.exe` has no window titled "Path of Exile" |
| Bridge says port 17777 in use | Another bridge is running. Close it, or start with `-Port 17778` |
| Panel opens in the wrong language | Your browser language set it, or an earlier click is remembered. Use the top-right language button, or `?lang=` |
| Chat replies `Unknown command` | That mod isn't loaded. Type `/commands` and check |
| `/we` doesn't know an id | Run `/we list`; watch for trailing underscores (`__`, `_`) and case |
| `/we` gives a plain white jewel | You used `/item_give` — that path can't set the unique art |
| `lx-settings.py` says `cannot write` | Server still running. Quit the game, wait for it to stop |
| `we.cs` edits have no effect | Check `D:\LocalExile\logs\live-gateway.log` for `[mods] we not loaded:` (compile error with line/column) |

Logs: server `D:\LocalExile\logs\live-gateway.log`, client `D:\LocalExile\Client\logs\Client.txt`,
bridge — the black window's text.

---

## 8. Safety

- The bridge **listens on 127.0.0.1 only**; nothing outside this machine can reach it.
- It does exactly three things: find the game window, write the clipboard, send
  `Enter` / `Ctrl+V` / `Enter`. It does **not** read game memory, speak the protocol,
  or compute anything.
- The panel is one self-contained HTML file: no external links, no analytics, no network
  access except `127.0.0.1:17777`. View source if you like.
- `we.cs` is a few dozen lines of plain C# calling the Gateway's public mod API. It registers
  two chat commands and touches nothing else.
- `lx-settings.py` edits your local `world.db` and backs it up first.
