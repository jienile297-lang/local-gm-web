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
| `LocalExile-panel.html` | **主面板**。146 张卡片，覆盖本机 Gateway 的全部指令 + 2 条 mod 指令。填参数 → 点「发送」→ 指令自动打进游戏。中英双语，右上角切换；首次打开跟浏览器语言走。 |
| `start-bridge.cmd` | **发送桥启动器（中文面板）**。双击，面板以中文打开。 |
| `start-bridge-en.cmd` | **发送桥启动器（英文面板）**。双击，面板以英文打开。 |
| `send-bridge.ps1` | 桥的本体，由上面两个 `.cmd` 调用。在 `127.0.0.1:17777` 上提供一个小服务，负责「把指令粘进游戏」：找到游戏窗口、写剪贴板、发 `Enter`/`Ctrl+V`/`Enter`。不读内存、不碰协议。 |
| `Mods/we/we.cs` | 可选脚本 mod。提供 `/we`（自选光环词缀的守望之眼）和 `/sv`（崇高愿景），带正确的暗金图标与名字。 |
| `tools/lx-settings.py` | 改 `world.db` 里的世界参数（经验、掉落、怪物密度…共 142 个键），改前自动备份。 |
| `GUIDE.md` | 完整中文手册，含故障对照表。 |
| `README-EN.md` | 英文快速上手。 |

## 三步跑起来

```
1. Waypoint → Play，角色站进城里
2. 双击 start-bridge.cmd（黑色窗口别关）
3. 浏览器里点「发送」
```

前提：LocalExile **0.6.1-beta**、`gm-commands` mod 已加载（游戏里输入 `/commands` 能列出指令）、Windows PowerShell 5.1。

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
| 语言 | 有 `I18N` 骨架，实际只翻了少数几处 | 146 卡全覆盖，中英可切，跟随浏览器 |
| 卡片内容 | 按服务器能力发现生成 | 按本机 `commands` 导出逐条手写，带参数说明与默认值 |
| 守望之眼/崇高愿景 | 不支持 | `/we`、`/sv` 自选词缀 + 暗金图标 |

两者可以共存，互不冲突（端口 6111 与 17777 不重叠）。

## 安全边界

- 桥**只监听 `127.0.0.1`**，外网连不进来。
- 桥只做三件事：找窗口、写剪贴板、发按键。**不读游戏内存，不算任何数据，不碰协议。**
- 面板是单文件 HTML，无外链、无统计、不联网（除了访问本机 17777）。可以直接右键看源码。
- `we.cs` 是几十行纯 C#，只调用 Gateway 公开的 mod API，只注册两条聊天指令。
- `lx-settings.py` 改本机 `world.db`，改前自动备份，只写数字。

## 兼容性

- LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），Windows。
- 146 张卡对应本机导出的 144 条 Gateway 指令 + `/we` + `/sv`。换版本时指令可能增减，以游戏内 `/commands` 为准。

## 许可

MIT。LocalExile 本身是 GPL-2.0；本仓库不包含任何 LocalExile 源码，只通过它公开的 mod API 与聊天指令交互。

LocalExile 与 Grinding Gear Games 无关，本项目仅供本地游玩与学习。

---

<a id="english"></a>

## English

A GM web toolkit for [LocalExile](https://github.com/LocalExile/LocalExile), the local Path of Exile 3.29.3 server.

| File | What it does |
|---|---|
| `LocalExile-panel.html` | **The panel.** 146 cards covering every Gateway command plus two mod commands. Fill in the fields, hit **Send**, and the command is typed into the in-game chat. Bilingual, toggle top-right; the first visit follows your browser language. |
| `start-bridge.cmd` | Bridge launcher, opens the panel in **Chinese**. |
| `start-bridge-en.cmd` | Same bridge, opens the panel in **English**. |
| `send-bridge.ps1` | The bridge itself, called by both `.cmd` files. A tiny `127.0.0.1:17777` service that focuses the game window, writes the clipboard and sends `Enter`/`Ctrl+V`/`Enter`. No memory reads, no protocol, no data. |
| `Mods/we/we.cs` | Optional script mod adding `/we` (Watcher's Eye with aura mods of your choosing, correct unique icon and name) and `/sv` (Sublime Vision). |
| `tools/lx-settings.py` | Edit the 142 world settings in `world.db` (XP, drops, monster density…), with an automatic backup. |
| `GUIDE.md` / `README-EN.md` | The full manual in Chinese / this quick start in English. |

```
1. Waypoint → Play, wait until you're standing in an area
2. Double-click start-bridge.cmd (Chinese) or start-bridge-en.cmd (English); keep the black window open
3. Click Send in the browser
```

Requires LocalExile **0.6.1-beta** on Windows, with the `gm-commands` mod loaded.

**Language:** the panel follows your browser on the first visit (Chinese browser → Chinese, anything else → English), the `EN` / `中文` button switches it, and `?lang=en` pins it. Commands themselves are never translated — the server only understands the original spelling.

MIT licensed. Not affiliated with Grinding Gear Games; local play and education only.
