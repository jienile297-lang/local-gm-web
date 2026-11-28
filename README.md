<div align="center">

# LocalExile GM 工具箱

**浏览器里点一下，指令就进游戏。**

两种装法任选一种 · 不碰服务端代码 · 只在本机回环 · 中英双语

[English](#english) · [中文手册](GUIDE.md) · [English guide](README-EN.md)

</div>

---

## 这是什么

给 [LocalExile](https://github.com/LocalExile/LocalExile)（流放之路 3.29.3c/3.29.3d 本地服务端）做的一套 GM 网页工具：144 条 Gateway 指令做成 145 张卡 + `/we` `/sv` 两张，共 147 张，填参数、点「发送」，指令就在游戏里执行。

同一份面板，**两种后端**：

| | **A. mod 形式**（推荐） | **B. 发送桥形式** |
|---|---|---|
| 怎么起 | 装 `gm-web-plus` mod，开 LocalExile 就有了 | 双击 `start-bridge.cmd`，黑窗口别关 |
| 页面地址 | `http://127.0.0.1:6111/` | `http://127.0.0.1:17777/`，或直接双击 html |
| 指令怎么执行 | 服务端 `Program.Commands` 直接跑，和手打聊天一样 | 模拟键盘：切窗口 → 写剪贴板 → `Enter` `Ctrl+V` `Enter` |
| 需要什么 | LocalExile 在跑 | 桥窗口开着 + 游戏在前台 |
| 抢窗口焦点 | 不抢 | 会抢（约 0.5 秒） |
| 存档快照 | 有 | 有 |
| 面板在哪 | mod 的 `panel.html` | 桥直接吐出面板 |

**面板自己会找后端**：双击 html 打开时，先探 `:6111`（mod），没响应再探 `:17777`（桥），都没有就退回复制模式（点「复制」自己回游戏 `Ctrl+V`）。所以两种都装也不会冲突，装哪个都能用。

**搜索能搜到下拉里的名字**：输入「奥尔的起义」或 `Aul's Uprising`，只剩「发暗金」一张卡，卡上一条金色提示条写明命中在哪个字段，点一下自动填进去；搜「优雅」会列出「发暗金」 `/gem` `/timeless` `/we` `/sv` 五张卡各标注自己的那一条。

## 两种装法

### A. mod 形式（推荐，少一个窗口）

**从上游装**：这个 mod 已提交到 [LocalExile-Mods PR #79](https://github.com/LocalExile/LocalExile-Mods/pull/79)，合并后可以在 Waypoint 的 Browse 面板里直接装。

**手动装**：把 `mod/gm-web-plus/` 整个文件夹拷到 `<LocalExile>\Mods\Binaries\gm-web-plus\`：

```
D:\LocalExile\Mods\Binaries\gm-web-plus\
  mod.json
  GmWebPlusMod.cs      ← Gateway 自己编译，不用 .NET SDK
  panel.html           ← 就是本仓库的 LocalExile-panel.html
  lx-backup.py         ← 保险丝
  settings.json
```

然后浏览器打开 `http://127.0.0.1:6111/`。日志里能看到：

```
[mods] gm-web-plus: 96 methods compiled in 5 ms
[mods] loaded gm-web-plus 1.0.0 (feature, 0 hook(s))
[mods] gm-web-plus: the GM page is at http://127.0.0.1:6111/  (fuse: snapshot before the first command, reused 10 min)
```

**和官方 `gm-web` 冲突**：两个都占 `6111`。装这个就把 `gm-web` 关掉（`Mods\Binaries\mod-state.txt` 里写 `gm-web off`，或把它的 `mod.json` 改名），或者把本 mod 的 `port` 设置改成别的：

```json
// <LocalExile>\data\mods\gm-web-plus.json
{ "port": 6112 }
```

改完 `/mod_reload gm-web-plus`，然后打开 `http://127.0.0.1:6112/`。

### B. 发送桥形式（不用装 mod）

```
1. Waypoint → Play，角色站进城里
2. 双击 start-bridge.cmd（黑色窗口别关）
3. 浏览器里点「发送」
```

桥在 `127.0.0.1:17777` 起一个小服务，把面板发出来，并负责「把指令粘进游戏」：找到游戏窗口、写剪贴板、发 `Enter`/`Ctrl+V`/`Enter`。**不读内存、不碰协议。**

英文面板双击 `start-bridge-en.cmd`，区别只是 `-Lang en`。

## 文件

| 文件 | 作用 |
|---|---|
| `LocalExile-panel.html` | **主面板**。147 张卡（144 条 Gateway 指令 + 「发暗金」专用卡 + `/we` `/sv`），中英双语，右上角切换，首次打开跟浏览器语言走。自动识别两种后端。 |
| `mod/gm-web-plus/` | **A 方案的全部内容**，原样拷进 `Mods\Binaries\` 即可。 |
| `mod/we/` | `/we` 和 `/sv` 两张卡用的 mod：按词缀生成守望之眼 / 崇高愿景。默认满 roll，去掉勾可以逐条填数值。 |
| `start-bridge.cmd` / `start-bridge-en.cmd` | **B 方案的启动器**，中/英文面板。 |
| `send-bridge.ps1` | B 方案的本体，由上面两个 `.cmd` 调用。 |
| `tools/lx-backup.py` | 存档快照：给 `characters.db` + `auth.db` 拍一致性副本，也能还原。两种方案的保险丝都调它。 |
| `tools/lx-settings.py` | 改 `world.db` 里的世界参数（经验、掉落、怪物密度…共 142 个键），改前自动备份。 |
| `GUIDE.md` | 完整中文手册，含故障对照表。 |
| `README-EN.md` | 英文快速上手。 |

## 语言

- 面板首次打开时**跟浏览器语言走**：中文环境进中文，其余进英文。
- 右上角 `EN` / `中文` 按钮随时切换，选择记在浏览器里。
- `?lang=en` / `?lang=zh` 可以强制锁定；`start-bridge-en.cmd` 就是靠这个把面板锁成英文的。
- **指令本身不翻译**：`/set_level 90` 永远是 `/set_level 90`，服务器只认这个。

## 保险丝：发指令前先备份存档

GM 指令会直接改存档 —— 一条 `/set_level 100` 或者打错的 `/reset_passives` 没有撤销键。所以**两种方案都带一个保险丝**：

- **第一次点「发送」时**，先给 `characters.db` 和 `auth.db` 拍一张快照，再执行指令。
- 之后 **10 分钟内**再发指令都复用这张快照，连发 20 条也只写一份文件。
- 快照落在 `<LocalExile>\data\gm-backups\<时间戳>\`，每份约 1.7 MB，**默认保留最近 12 份**。
- 面板顶部会显示当前快照的时间；手写栏右边有个 **「备份存档」** 按钮，不发送任何指令，只拍快照。

为什么用 `backup()` API 而不是复制文件：`characters.db` 跑在 WAL 模式，服务器开着时数据先写进 `characters.db-wal`（本机实测有 4.7 MB 没落盘），直接 `Copy-Item` 会复制到一个**缺数据的旧版本**。快照比源文件大约 32 KB，就是 WAL 合并进来的部分。

还原（服务器必须先停，否则 Gateway 退出时会把旧数据写回去覆盖）：

```
python tools\lx-backup.py --db D:\LocalExile\data --list
python tools\lx-backup.py --db D:\LocalExile\data --restore 20261128-141559
```

还原时会把现有文件挪到 `gm-backups\pre-restore-<时间戳>\`，并删掉 `-wal` / `-shm`，否则残留的 WAL 会在下次打开时盖掉还原的数据。服务器还在跑时 `--restore` 会直接拒绝（退出码 3）。

开关（B 方案走命令行，A 方案走 `settings.json`）：

| 想做的事 | B 方案（桥） | A 方案（mod） |
|---|---|---|
| 关掉保险丝 | `send-bridge.ps1 -NoFuse` | `{"fuse": false}` |
| 每次都重新拍 | `-FuseStrict` | `{"fuseMinutes": 0}` |
| 改保留份数 | `-FuseKeep 30` | `{"keep": 30}` |

拍不出来时仍然照常发送（面板会标红），A 方案的 `fuse` 与本条无关 —— 那里 `false` 是彻底关掉。

## 安全边界

- 两种后端都**只监听 `127.0.0.1`**，外网连不进来。
- **A 方案**：`Host` 必须是 `127.0.0.1:<port>` 或 `localhost:<port>`（挡 DNS rebinding），跨站 `Origin` 的 `POST` 直接 403；非斜杠开头的请求 400；无人在线 503。
- **B 方案**：只做三件事：找窗口、写剪贴板、发按键。不读游戏内存，不算任何数据。
- 面板是单文件 HTML，无外链、无统计、不联网（除了访问本机那两个端口）。可以直接右键看源码。
- `lx-settings.py` 改本机 `world.db`，改前自动备份，只写数字。

## 兼容性

- LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），Windows。
- 144 张卡对应本机导出的 144 条 Gateway 指令，一条不差；「发暗金」是把 `/item` 拆出的专用卡，发的仍是 `/item <名> max`；再加 `/we`、`/sv` 两张（需 `mod/we/`）。换版本时指令可能增减，以游戏内 `/commands` 为准。
- A 方案是脚本 mod，Gateway 自己编译，不需要 .NET SDK，也不需要 LocalExile 源码。

## 许可

MIT。LocalExile 本身是 GPL-2.0；本仓库不包含任何 LocalExile 源码。

LocalExile 与 Grinding Gear Games 无关，本项目仅供本地游玩与学习。

---

<a id="english"></a>

## English

A GM web toolkit for [LocalExile](https://github.com/LocalExile/LocalExile), the local Path of Exile 3.29.3 server:
144 Gateway commands as 145 cards, plus `/we` and `/sv` -- 147 in all. Fill in the fields, hit **Send**, and it runs in game.

The same panel, **two backends** — install whichever you prefer, or both:

| | **A. As a mod** (recommended) | **B. As a bridge** |
|---|---|---|
| How to start | install the `gm-web-plus` mod; it comes up with LocalExile | double-click `start-bridge.cmd`, keep the window open |
| Page | `http://127.0.0.1:6111/` | `http://127.0.0.1:17777/`, or open the html directly |
| How a command runs | `Program.Commands` on the server, exactly like typing it in chat | simulated keystrokes: focus, clipboard, `Enter` `Ctrl+V` `Enter` |
| Needs | LocalExile running | the bridge window open, game in front |
| Steals focus | no | yes, for about half a second |
| Save snapshot | yes | yes |

**The panel finds the backend itself**: opened from disk it asks `:6111` (the mod) first, then `:17777` (the bridge),
and falls back to copy mode when neither answers. Both can be installed without fighting each other.

**A — the mod.** `mod/gm-web-plus/` goes into `<LocalExile>\Mods\Binaries\gm-web-plus\`, and
`http://127.0.0.1:6111/` is the panel. It is a script mod: the Gateway compiles the `.cs` itself, so there is no .NET
SDK and no LocalExile source needed. Submitted upstream as
[LocalExile-Mods PR #79](https://github.com/LocalExile/LocalExile-Mods/pull/79); once merged, Waypoint's Browse panel
installs it. **It takes port 6111, which official `gm-web` also serves** — turn `gm-web` off, or set this mod's `port`
to something else in `data\mods\gm-web-plus.json`.

**B — the bridge.**

```
1. Waypoint → Play, wait until you're standing in an area
2. Double-click start-bridge-en.cmd; keep the black window open
3. Click Send in the browser
```

A tiny `127.0.0.1:17777` service serves the page and types the command into the game window. No memory reads, no
protocol, no data.

| File | What it does |
|---|---|
| `LocalExile-panel.html` | **The panel.** 147 cards (144 Gateway commands, with `/item` split into gear and uniques, plus `/we` and `/sv`), bilingual, auto-detects both backends. |
| `mod/gm-web-plus/` | **Option A**, copied whole into `Mods\Binaries\`. |
| `mod/we/` | the mod behind the `/we` and `/sv` cards: a Watcher's Eye or Sublime Vision from the mods you name |
| `start-bridge-en.cmd` / `send-bridge.ps1` | **Option B**, the launcher and the bridge itself. |
| `tools/lx-backup.py` | Save snapshots of `characters.db` + `auth.db`, and restore. Both backends' fuse calls it. |
| `tools/lx-settings.py` | Edit the 142 world settings in `world.db`, with an automatic backup. |
| `GUIDE.md` / `README-EN.md` | The full manual in Chinese / this quick start in English. |

Requires LocalExile **0.6.1-beta** on Windows, with the `gm-commands` mod loaded.

**Language:** the panel follows your browser on the first visit (Chinese browser → Chinese, anything else → English),
the button in the top-right switches it, and `?lang=en` pins it. Commands themselves are never translated — the server
only understands the original spelling.

**The fuse:** before the first command runs, both backends take a snapshot of the saves through SQLite's backup API —
`characters.db` is in WAL mode, so copying the file alone silently loses the last few minutes. One snapshot is reused
for 10 minutes, the last 12 are kept under `<LocalExile>\data\gm-backups\`. Restoring is refused while the servers run.

MIT licensed. Not affiliated with Grinding Gear Games; local play and education only.
