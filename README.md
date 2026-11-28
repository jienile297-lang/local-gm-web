<div align="center">

# LocalExile GM 工具箱

**浏览器里点一下，指令就进游戏聊天框。**

不碰服务端代码 · 只在本机回环 · 中英双语

[English](#english) · [中文手册](GUIDE.md) · [English guide](README-EN.md)

</div>

---

## 这是什么

给 [LocalExile](https://github.com/LocalExile/LocalExile)（流放之路 3.29.3c/3.29.3d 本地服务端）做的一套 GM 网页工具：

| 文件 | 作用 |
|---|---|
| `LocalExile-panel.html` | **主面板**。144 张卡片，覆盖本机 Gateway 导出的全部指令。填参数 → 点「发送」→ 指令自动打进游戏。中英双语，右上角切换；首次打开跟浏览器语言走。 |
| `start-bridge.cmd` | **发送桥启动器（中文面板）**。双击，面板以中文打开。 |
| `start-bridge-en.cmd` | **发送桥启动器（英文面板）**。双击，面板以英文打开。 |
| `send-bridge.ps1` | 桥的本体，由上面两个 `.cmd` 调用。在 `127.0.0.1:17777` 上提供一个小服务，负责「把指令粘进游戏」：找到游戏窗口、写剪贴板、发 `Enter`/`Ctrl+V`/`Enter`。不读内存、不碰协议。 |
| `tools/lx-backup.py` | 存档快照：给 `characters.db` + `auth.db` 拍一致性副本，也能还原。桥的保险丝就是调它。 |
| `tools/lx-settings.py` | 改 `world.db` 里的世界参数（经验、掉落、怪物密度…共 142 个键），改前自动备份。 |
| `GUIDE.md` | 完整中文手册，含故障对照表。 |
| `README-EN.md` | 英文快速上手。 |

## 三步跑起来

```
1. Waypoint → Play，角色站进城里
2. 双击 start-bridge.cmd（黑色窗口别关）
3. 浏览器里点「发送」
```

前提：LocalExile **0.6.1-beta**、`gm-commands` mod 已加载（游戏里输入 `/commands` 能列出指令）、Windows PowerShell 5.1。Python 3 **不用自己装** —— LocalExile 自带 `Tools\python\python.exe`，桥会自动用它；实在没有也只是不拍快照，发指令不受影响。

详细说明见 **[GUIDE.md](GUIDE.md)**，英文见 **[README-EN.md](README-EN.md)**。

## 语言

- 面板首次打开时**跟浏览器语言走**：中文环境进中文，其余进英文。
- 右上角 `EN` / `中文` 按钮随时切换，选择记在浏览器里。
- `?lang=en` / `?lang=zh` 可以强制锁定；`start-bridge-en.cmd` 就是靠这个把面板锁成英文的。
- **指令本身不翻译**：`/set_level 90` 永远是 `/set_level 90`，服务器只认这个。

## 和官方 `gm-web` mod 的区别

[LocalExile-Mods 的 `gm-web`](https://github.com/LocalExile/LocalExile-Mods/tree/main/mods/gm-web) 同样提供网页发指令，走的是服务端 `Program.Commands`。本工具有意走了另一条路：

| | gm-web（官方 mod） | 本工具箱 |
|---|---|---|
| 需要开服 | 是，页面由 mod 在 `:6111` 提供 | **否**，`file://` 双击就能开，桥可选 |
| 执行方式 | 服务端直接跑命令 | 模拟键盘粘贴，和自己手打完全等价 |
| 语言 | 有 `I18N` 骨架，实际只翻了少数几处 | 144 卡全覆盖，中英可切，跟随浏览器 |
| 卡片内容 | 按服务器能力发现生成 | 按本机 `commands` 导出逐条手写，带参数说明与默认值 |

两者可以共存，互不冲突（端口 6111 与 17777 不重叠）。

## 保险丝：发指令前先备份存档

GM 指令会直接改存档 —— 一条 `/set_level 100` 或者打错的 `/reset_passives` 没有撤销键。所以桥默认带一个保险丝：

- **第一次点「发送」时**，先给 `characters.db` 和 `auth.db` 拍一张快照，再执行指令。
- 之后 **10 分钟内**再发指令都复用这张快照，连发 20 条也只写一份文件。
- 快照落在 `D:\LocalExile\data\gm-backups\<时间戳>\`，每份约 1.7 MB，**默认保留最近 12 份**。
- 面板顶部会显示当前快照的时间；手写栏右边多了一个 **「备份存档」** 按钮，不发送任何指令，只拍快照。

为什么要用 `backup()` API 而不是复制文件：`characters.db` 跑在 WAL 模式，服务器开着时数据先写进 `characters.db-wal`（本机实测有 4.7 MB 没落盘），直接 `Copy-Item` 会复制到一个**缺数据的旧版本**。

还原（服务器必须先停，否则 Gateway 退出时会把旧数据写回去覆盖）：

```
python tools\lx-backup.py --db D:\LocalExile\data --list
python tools\lx-backup.py --db D:\LocalExile\data --restore 20261128-121403
```

还原时会把现有文件挪到 `gm-backups\pre-restore-<时间戳>\`，并删掉 `-wal` / `-shm`，否则残留的 WAL 会在下次打开时盖掉还原的数据。服务器还在跑时 `--restore` 会直接拒绝（退出码 3）。

关掉保险丝：`send-bridge.ps1 -NoFuse`。每次发送都重新拍一张：`-FuseStrict`。改保留份数：`-FuseKeep 30`。快照拍不出来时仍然照常发送（只是面板会标红），加 `-FuseStrict` 则改为拒发。

## 安全边界

- 桥**只监听 `127.0.0.1`**，外网连不进来。
- 桥只做三件事：找窗口、写剪贴板、发按键。**不读游戏内存，不算任何数据，不碰协议。**
- 面板是单文件 HTML，无外链、无统计、不联网（除了访问本机 17777）。可以直接右键看源码。
- `lx-settings.py` 改本机 `world.db`，改前自动备份，只写数字。

## 兼容性

- LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），Windows。
- 144 张卡对应本机导出的 144 条 Gateway 指令，一条不差。换版本时指令可能增减，以游戏内 `/commands` 为准。

## 许可

MIT。LocalExile 本身是 GPL-2.0；本仓库不包含任何 LocalExile 源码，只用游戏内的聊天指令。

LocalExile 与 Grinding Gear Games 无关，本项目仅供本地游玩与学习。

---

<a id="english"></a>

## English

A GM web toolkit for [LocalExile](https://github.com/LocalExile/LocalExile), the local Path of Exile 3.29.3 server.

| File | What it does |
|---|---|
| `LocalExile-panel.html` | **The panel.** 144 cards covering every Gateway command. Fill in the fields, hit **Send**, and the command is typed into the in-game chat. Bilingual, toggle top-right; the first visit follows your browser language. |
| `start-bridge-en.cmd` | Bridge launcher. Opens the panel in **English**. |
| `send-bridge.ps1` | The bridge itself, called by both `.cmd` files. A tiny `127.0.0.1:17777` service that focuses the game window, writes the clipboard and sends `Enter`/`Ctrl+V`/`Enter`. No memory reads, no protocol, no data. |
| `tools/lx-settings.py` | Edit the 142 world settings in `world.db` (XP, drops, monster density…), with an automatic backup. |
| `GUIDE.md` / `README-EN.md` | The full manual in Chinese / this quick start in English. |

```
1. Waypoint → Play, wait until you're standing in an area
2. Double-click start-bridge-en.cmd; keep the black window open
3. Click Send in the browser
```

Requires LocalExile **0.6.1-beta** on Windows, with the `gm-commands` mod loaded.

**Language:** the panel follows your browser on the first visit (Chinese browser → Chinese, anything else → English), the button in the top-right switches it, and `?lang=en` pins it. Commands themselves are never translated — the server only understands the original spelling.

MIT licensed. Not affiliated with Grinding Gear Games; local play and education only.
