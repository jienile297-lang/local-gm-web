# local-gm-web

A GM toolbox for **LocalExile** — the open-source Path of Exile server. Pick a command in the
browser, click **Send**, and it lands in the in-game chat about half a second later.

**https://github.com/jienile297-lang/local-gm-web**

---

## English

### What it is

LocalExile ships with a GM mod that lets you type commands like `/set_level 90` or
`/item Mageblood max` into chat. That works, but you have to remember 144 command names and
their arguments. This project puts a face on it: a single HTML file with **144 command cards
across 12 groups**, in **Chinese and English**, each one a small form with dropdowns and a
live preview of the exact command it will send.

### How it works

No server code, no patching, no memory reading, no protocol work. A small PowerShell bridge
listens on `127.0.0.1:17777`; clicking **Send** makes it copy the command to the clipboard,
bring the game window forward, and paste it into chat — exactly what you would do by hand.
That is the whole trick, and it is why it keeps working when LocalExile updates.

### The part I actually care about: the fuse

GM commands are instant and irreversible. `/set_level` rewrites your character; one wrong
dropdown and an evening is gone. So the bridge **takes a save snapshot before anything is
sent**.

A plain file copy would be worthless here: `characters.db` runs in WAL mode, and with the
server up there can be several megabytes of unwritten changes sitting in the `-wal` file.
Copying the `.db` alone gives you a snapshot that looks healthy and is quietly missing your
last few minutes. So the bridge calls SQLite's own `backup()` API instead — safe against a
live writer. One snapshot is reused for 10 minutes, the last 12 are kept, and restoring
refuses to run while the servers are up (otherwise the Gateway overwrites your restore on
shutdown).

### What's in the box

| file | what it does |
|---|---|
| `LocalExile-panel.html` | the panel — 144 commands, 12 groups, zh/en |
| `send-bridge.ps1` | the bridge: HTTP on loopback, keyboard paste, the fuse |
| `start-bridge-en.cmd` / `start-bridge.cmd` | one double-click, opens the panel |
| `tools/lx-backup.py` | snapshot, list and restore the save databases |
| `tools/lx-settings.py` | edit `world.db` settings — XP rate, drops, monster density, 142 keys |
| `GUIDE.md` / `README-EN.md` | manuals |

### Running it

Just Windows. Double-click `start-bridge-en.cmd`, keep the black window open, log a character
in, click something. That is it. (The fuse uses Python 3 — LocalExile already ships one, so
there is nothing to install.)

Built against LocalExile **0.6.1-beta** (client 3.29.3c / 3.29.3d). MIT licensed.

---

## 中文

### 这是什么

LocalExile 自带一个 GM mod，可以在聊天框里敲 `/set_level 90`、`/item Mageblood max` 这类
指令。能用，但 144 条指令的名字和参数得自己记。这个项目给它套了层界面：一个 HTML 文件，
**144 张指令卡、12 个分组、中英双语**，每张卡就是一个小表单，下拉选好参数，下面就实时显示
它将要发送的那条完整指令。

### 怎么工作的

不碰服务端代码，不改客户端，不读内存，不碰协议。一个 PowerShell 小桥监听
`127.0.0.1:17777`，点「发送」它就帮你把指令复制到剪贴板、把游戏窗口切到前台、粘进聊天框
——和你手动操作完全一样。整个原理就这么点，所以 LocalExile 更新时它也不会坏。

### 我真正在意的那部分：保险丝

GM 指令是即时且不可撤销的。`/set_level` 直接改写角色，下拉选错一次，一晚上的进度就没了。
所以桥在**发任何指令之前，先给存档拍一张快照**。

这里直接复制文件是没用的：`characters.db` 跑在 WAL 模式，服务器开着时可能有几 MB 的改动
还躺在 `-wal` 里没落盘。只拷 `.db` 得到的是一个看着正常、其实缺了你最后几分钟的存档。所以
桥调的是 SQLite 自己的 `backup()` API，对活跃写入者安全。一张快照复用 10 分钟，保留最近
12 张；还原时如果服务器还在跑会直接拒绝——不然 Gateway 退出时会把内存里的数据写回去，
把你的还原覆盖掉。

### 包里有什么

| 文件 | 作用 |
|---|---|
| `LocalExile-panel.html` | 面板本体，144 条指令、12 组、中英切换 |
| `send-bridge.ps1` | 桥：本地 HTTP、模拟键盘粘贴、保险丝 |
| `start-bridge-en.cmd` / `start-bridge.cmd` | 双击一个就行，自动开面板 |
| `tools/lx-backup.py` | 快照、列出、还原存档库 |
| `tools/lx-settings.py` | 改 `world.db` 里的设置，经验倍率、掉落、怪物密度等 142 个键 |
| `GUIDE.md` / `README-EN.md` | 说明书 |

### 怎么跑

只要有 Windows。双击 `start-bridge.cmd`，那个黑窗口别关，游戏里把角色登进去，然后想点哪个
点哪个。（保险丝用到 Python 3，LocalExile 自带一份，不用另装。）

对应 LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），MIT 许可。
