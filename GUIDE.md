# LocalExile GM 工具箱 · 使用教程

同一个 GM 面板，**两种装法任选一种**：装 mod（推荐，少一个窗口），或者双击一个发送桥。

适用环境：LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），Windows。

| | **A. mod 形式** | **B. 发送桥形式** |
|---|---|---|
| 怎么起 | 装 `gm-web-plus` mod，开 LocalExile 就有 | 双击 `start-bridge.cmd`，黑窗口别关 |
| 页面 | `http://127.0.0.1:6111/` | `http://127.0.0.1:17777/`，或直接双击 html |
| 指令怎么执行 | 服务端直接跑，和手打聊天一样 | 模拟键盘粘贴，会抢窗口焦点约 0.5 秒 |
| 需要什么 | LocalExile 在跑 | 桥窗口开着 + 游戏在前台 |

**面板自己会找后端**：先探 `:6111`，没响应再探 `:17777`，都没有就退回复制模式。所以两种都装也不冲突。

---

## 一、包里有什么

```
local-gm-web\
├─ GUIDE.md                  ← 你正在看的这份（中文手册）
├─ README-EN.md              ← 英文快速上手
├─ README.md                 ← 仓库首页（中英双语）
├─ LocalExile-panel.html     ← 主面板，144 条 Gateway 指令 + /we /sv 两张卡，中英双语
│
├─ mod\gm-web-plus\          ← 【A 方案】整个文件夹拷进 Mods\Binaries\ 就行
│  ├─ mod.json
│  ├─ GmWebPlusMod.cs        ← Gateway 自己编译，不用 .NET SDK
│  ├─ panel.html             ← 就是上面那份面板
│  ├─ lx-backup.py           ← 保险丝
│  ├─ settings.json          ← 端口 / 保险丝开关
│  └─ README.md              ← mod 自己的说明（英文，提 PR 用）
│
├─ mod\we\                  ← 【可选】/we 与 /sv 两张卡用的 mod（守望之眼 / 崇高愿景）
│  ├─ we.cs                  ← Gateway 自己编译
│  ├─ mod.json
│  └─ README.md
│
├─ start-bridge.cmd          ← 【B 方案】双击它。中文面板
├─ start-bridge-en.cmd       ← 同上，打开就是英文面板
├─ send-bridge.ps1           ← 桥的本体（两个 .cmd 都调用它，不用手动跑）
└─ tools\
   ├─ lx-backup.py           ← 存档快照 / 还原（两种方案的保险丝都调它）
   └─ lx-settings.py         ← 改 world.db 里的世界参数（经验、掉落、怪物…）
```

---

## 二、先决条件

1. **LocalExile 已经装好并能进游戏**，角色已经站在城里。
   本机的安装位置是 `D:\LocalExile`，下面都以它为例。
2. **`gm-commands` mod 已加载**。面板里 144 条指令全部由它提供，没有它面板只能干看。
   `/we` 和 `/sv` 那两张卡另外需要 `mod\we\`（可选，不装就只是那两个下拉不生效）。
   验证方法：游戏聊天里输入 `/commands`，能列出指令就说明它在。
3. **PowerShell 5.1**（Windows 自带的那个就行，不用装 7）。
4. **Python 3 —— 不需要自己装。** LocalExile 自带一份 `Tools\python\python.exe`，桥的
   `Find-Python` 在 PATH 和常见安装位置都找不到时会回退到它。只有保险丝用得上 Python；
   真找不到时桥照常发指令，只是不拍快照。

---

## 三、两种装法

### 装法 A：mod 形式（推荐）

**A-1. 拷文件夹**

把仓库里的 `mod\gm-web-plus\` 整个文件夹拷到 LocalExile 的 `Mods\Binaries\` 下，变成：

```
D:\LocalExile\Mods\Binaries\gm-web-plus\
  mod.json
  GmWebPlusMod.cs
  panel.html
  lx-backup.py
  settings.json
  README.md
```

**A-2. 起服务，看日志**

不用编译 —— 这是**脚本 mod**，Gateway 加载时自己编译。日志（`logs\live-gateway.log`）里应该有：

```
[mods] gm-web-plus: 96 methods compiled in 5 ms
[mods] loaded gm-web-plus 1.0.0 (feature, 0 hook(s))
[mods] gm-web-plus: the GM page is at http://127.0.0.1:6111/  (fuse: snapshot before the first command, reused 10 min)
```

服务已经在跑的话不用重启，保存文件后约 0.4 秒热重载。

**A-3. 浏览器打开 `http://127.0.0.1:6111/`**

没有黑色窗口，没有需要一直开着的进程。

> **会和官方 `gm-web` 撞端口**：两个都占 `6111`，同时只能装一个。
> 想两个都留，把本 mod 的端口改掉 —— 编辑 `<LocalExile>\data\mods\gm-web-plus.json`：
>
> ```json
> { "port": 6112 }
> ```
>
> 然后游戏里 `/mod_reload gm-web-plus`，打开 `http://127.0.0.1:6112/`。
> 关掉 `gm-web` 的办法：`Mods\Binaries\mod-state.txt` 里加一行 `gm-web off`，或把它的 `mod.json` 改名。

英文用户注意：mod 服务的是同一个 `panel.html`，语言照旧跟浏览器走，加 `?lang=en` 可强制英文。

> **存档快照默认就开着**。`<LocalExile>\data\gm-backups\` 下会攒快照，默认留最近 12 份。
> 想关：`data\mods\gm-web-plus.json` 里写 `{"fuse": false}`。详见第五节。

---

### 装法 B：发送桥形式（不用装 mod）

#### 第 1 步：启动服务 + 进游戏

用 Waypoint 点 Play（或者直接跑 `D:\LocalExile\LocalExile.exe`）。
等游戏客户端进到角色画面、角色已进入区域。

> 面板只负责「把指令打进聊天框」，指令本身由服务器的 Gateway 执行，
> 所以**角色必须在线**，否则发了没反应。

#### 第 2 步：双击 `start-bridge.cmd`

会弹一个黑色窗口，显示：

```
LocalExile send bridge is up
  panel   http://127.0.0.1:17777/
  listen  127.0.0.1:17777  (loopback only)
  page    ...\LocalExile-panel.html
  fuse    D:\LocalExile\data
          keep 12 snapshots, reuse one for 10 min
    lang    zh  (the page opens in this language)
```

它同时会**自动用浏览器打开面板**。这个窗口**别关**，关了桥就断了。
（想关的时候直接关窗口或按 Ctrl+C。）

> 英文用户双击 **`start-bridge-en.cmd`**，面板会直接以英文打开。
> 两个文件只是同名脚本的不同 `-Lang` 参数，`send-bridge.ps1` 是同一个。
> 两个 `.cmd` 只差一个 `-Lang` 参数，桥本身完全一样。

#### 第 3 步：在面板上点「发送」

- 页面顶部有个状态灯：绿色 `发送桥：已连接 · Path of Exile (pid xxxxx)` 就对了。
  显示「未连接」说明后端没起来，或者游戏没开。装法 A 下这里显示的是 mod 报的在线角色名。
- 绿色灯旁边还有一盏灯看**游戏在不在**：没开游戏时桥会回 `game not running`。
- 填好参数 → 点卡片底部的「发送」。
  - **装法 A（mod）**：指令由服务器直接执行，游戏窗口不动，结果看游戏内聊天。
  - **装法 B（桥）**：游戏窗口跳到前台，粘贴进聊天框并回车，全程约 0.5 秒，和你手动 Ctrl+V 等价。
- 不想直接发？点「复制」，切回游戏自己 Ctrl+V。
- 一次要发好几条？点「+队列」，排好最后一键依次发。

> 装法 B 发送时游戏窗口会被抢到前台，这是正常的 —— 它就是在模拟你手动粘贴。
> 装法 A 不会，因为它走的是服务器内部命令表。

---

## 四、面板怎么用

### 分组

卡片按 12 个组排列，右侧/顶部有搜索框，支持中文、英文指令名、关键词：

| 组 | 内容 |
|---|---|
| 角色 | 改等级、加经验、改金币、回血、无敌、改移速 |
| 天赋与升华 | 天赋点、重置、选升华、试炼旗标、万神殿 |
| 装备与宝石 | 发装备、发暗金、发宝石、满 roll、打孔、腐蚀 |
| 珠宝与纹身 | 永恒珠宝、范围珠宝、纹身 |
| 传送与怪物 | 传送、刷怪、改怪物、NPC |
| 地图与终局 | 地图、Atlas、幽邃、矿坑 |
| 仓库与场景 | 仓库页、传送点、藏身处、传送门外观 |
| 数值测试 | 改属性、命中测试、抗性、暴击 |
| 查看（不改任何东西） | `/whois` `/ladder` `/age` `/played` `/kills` `/deaths` |
| 试炼调参 | 迷宫陷阱伤害 |
| 聊天与社交 | `/afk` `/dnd` `/invite` `/global` |
| 服务端与 mod | `/reload` `/mod_reload` `/module_reload` `/raw` |

### 三条最常用的

```
/set_level 90          直接 90 级，属性技能一起刷新并存档
/item Mageblood max     发一件满 roll 的魔血（英文原名，空格照写）
/god                    无敌（再发一次关闭）
```

### 搜索小技巧
- 搜 `/` 开头的指令名会精确命中。
- 搜「暗金」「宝石」「仓库」这类中文关键词会命中一组卡片。
- **卡片下拉里的名字也能搜**：输入「奥尔的起义」或 `Aul's Uprising`，只剩「发暗金」一张卡，
  卡上会出现一条金色提示条 `在「暗金名（可打中文或英文）」里：奥尔的起义`，点一下就填好了。
  搜「优雅」会同时列出「发暗金」 `/gem` `/timeless` `/we` `/sv` 五张卡，各自标出自己命中的是哪一项。
- 同一个下拉被多个字段共用时（`/we` 的词缀 1/2/3），点同一条只会填进第一个空位；
  已经填过的再点会提示「卡片里已经有了」，不会重复。
- 按 `/` 键直接跳到搜索框，`Esc` 清空。

### 中英文切换

右上角有一个语言按钮，点一下整页换语言，**不用刷新**：

| 当前 | 按钮显示 | 点一下变成 |
|---|---|---|
| 中文 | `EN` | 英文界面 |
| 英文 | `中文` | 中文界面 |

**第一次打开时跟浏览器语言走**：系统或浏览器是中文就进中文，其他语言一律进英文。
之后你手动点过按钮，就以你的选择为准（存在浏览器里，下次打开还是上次那个）。

- 切换范围是**全部**：标题、147 张卡的名称与说明、字段标签、下拉选项、按钮、提示、搜索框占位符。
- **指令本身不翻译**。`/set_level 90` 切到英文模式还是 `/set_level 90`——指令是服务器认的，翻了就发不出去。
- 已经填进卡片的值、待发送队列、当前搜索词，切换时都保留。
- 选择记在浏览器里（`localStorage`），下次打开还是上次的语言。
- 想强制指定语言，在地址后面加参数：`...LocalExile-panel.html?lang=en` 或 `?lang=zh`，
  这个写法适合做桌面快捷方式或者发给别人时锁定语言。
  用 `start-bridge-en.cmd` 启动时，桥会自动带上 `?lang=en`。

英文模式下唯一还显示中文的地方就是那个「中文」按钮——它得让你能切回来。

### 面板上的 147 张卡 vs 服务器实际指令

其中 144 张是按本机 Gateway 导出的 144 条指令做的，一条不差；「发暗金」是从 `/item` 拆出来的专用卡（发的仍然是 `/item <名> max`，不占新指令）；再加 `/we`、`/sv` 两张由 `mod\we\` 提供的卡。

这两张卡默认**满 roll**（每条词缀都取区间顶）。把卡片里「满 roll」的勾去掉，每条词缀右边就会出现一个数值框，填了就按你给的数值生成，超出区间会被夹回区间顶/底，留空仍然是满 roll。数值框的灰字提示会显示这条词缀的区间（例如 `12~15`）。
不同的 LocalExile 版本指令可能增减，以游戏里 `/commands` 的输出为准。

---

## 五、保险丝：发指令前先备份存档

GM 指令直接改存档，而且**没有撤销键**。一条打错的 `/reset_passives`、或者手滑的 `/set_level 100`，就是永久生效。所以**两种装法都带保险丝**，行为完全一样：

- **第一次点「发送」时**，先把 `characters.db` 和 `auth.db` 各拍一张快照，再执行指令。
- 之后 **10 分钟内**再发指令都复用这张快照，连发 20 条也只写一份文件。
- 快照存放位置：`D:\LocalExile\data\gm-backups\<时间戳>\`，每份约 1.7 MB，**只保留最近 12 份**，更早的自动删。
- 面板顶部状态灯旁边会显示当前快照的时间；手写栏右边多了一个 **「备份存档」** 按钮，点了只拍快照、不发送任何指令。

### 为什么不是直接复制文件

`characters.db` 是 WAL 模式。服务器开着的时候，最近的写入先写进 `characters.db-wal`，本机实测有 **4.7 MB 还没落盘**。直接 `Copy-Item` 出来的是一个**看起来正常、实际少数据**的旧版本——你正好丢的可能是刚才那几条指令的结果。

所以 `tools/lx-backup.py` 走 SQLite 的 `backup()` API，它会同等地把 WAL 里的内容也算进去。实测避开 WAL 后读到的 items 行数与线上完全一致（2534 行）。

### 还原

**必须先停服务器**（关 Waypoint / `LocalExile.exe`）。服务器还开着时还原，Gateway 退出时会把它的内存数据写回去，你的还原就白做了。

```powershell
cd D:\路径\local-gm-web\tools
python lx-backup.py --db D:\LocalExile\data --list                 # 看有哪些快照
python lx-backup.py --db D:\LocalExile\data --restore 20261128-121403   # 还原到这一张
```

还原时脚本会：

1. 检查服务器是否还在跑，在跑就拒绝（退出码 3）。
2. 把现有文件挪到 `gm-backups\pre-restore-<时间戳>\`，不会直接毁掉。
3. 删掉 `characters.db-wal` 和 `characters.db-shm`（这一步很关键，残留的 WAL 会在下次打开时盖掉刚还原的数据）。
4. 再把快照写回去。

### 开关

**装法 A（mod）**：改 `<LocalExile>\data\mods\gm-web-plus.json`，改完 `/mod_reload gm-web-plus`。

**装法 B（桥）**：改 `start-bridge.cmd` 里的参数，或者直接在 PowerShell 里跑 `send-bridge.ps1`。

| 想要 | A（mod 设置） | B（桥参数） |
|---|---|---|
| 关掉保险丝 | `{"fuse": false}` | `-NoFuse` |
| 每次都重新备份 | `{"fuseMinutes": 0}` | `-FuseMinutes 0` |
| 改复用窗口（默认 10 分钟） | `{"fuseMinutes": 1}` | `-FuseMinutes 1` |
| 保留更多份（默认 12） | `{"keep": 30}` | `-FuseKeep 30` |
| 备份失败就拒发（默认照发） | — | `-FuseStrict` |
| 装在别的盘 | — | `-GameFolder E:\LocalExile` |

> 装法 A 不需要指定路径：mod 就在 LocalExile 里，`data\` 是它自己的当前目录。
> 装法 B 会根据正在运行的 `GameServer.Gateway.exe` 路径**自动找安装目录**，一般不用管 `-GameFolder`。

---

## 六、`tools\lx-settings.py`：改世界参数

面板改的是**角色**，这个脚本改的是**世界**——经验倍率、掉落倍率、怪物密度、插槽上限、金币倍率等，一共 142 个键。

### 用法

在 `tools` 文件夹里打开 PowerShell：

```powershell
python lx-settings.py --list                  # 全部 142 个键
python lx-settings.py --list drop             # 只看名字含 drop 的
python lx-settings.py --get experience_multiplier
python lx-settings.py --set experience_multiplier=3
python lx-settings.py --set drop_multiplier_currency=5 monster_pack_size_multiplier=2
python lx-settings.py --set experience_multiplier=3 --dry-run    # 只看不写
```

脚本按自己所在位置去找 `..\data\world.db`。如果你的 LocalExile 不在包的上一级，
用 `--db "D:\LocalExile\data\world.db"` 显式指定，或设环境变量 `LOCALEXILE_WORLD`。

### 注意

- **必须先停服再改**。Gateway 运行时 `world.db` 是锁着的，写会失败（脚本会提示 `are the servers still running?`）。
  顺序：退出游戏 → Waypoint 里服务自动停（或 `Control → Stop`）→ 改 → 启动。
- 改前会自动备份到 `data\evryBuild-backups\world.db.before-settings-<时间戳>`。
- 只接受数字。值必须是浮点数，整数也行。

### 常用键

| 键 | 默认 | 作用 |
|---|---|---|
| `experience_multiplier` | 1.0 | 经验倍率 |
| `max_level` | 100 | 等级上限 |
| `passive_points_per_level` | 1 | 每级天赋点 |
| `drop_multiplier_currency` | 1.0 | 通货掉落倍率 |
| `drop_multiplier_equipment` | 1.0 | 装备掉落倍率 |
| `drop_multiplier_maps` | 1.0 | 地图掉落倍率 |
| `drop_unique_chance_multiplier` | 1.0 | 暗金概率倍率 |
| `drop_multiplier_unique_rarity` | 1.0 | 暗金稀有度倍率 |
| `monster_pack_size_multiplier` | 1.0 | 怪群数量 |
| `monster_pack_density_multiplier` | 1.0 | 怪群密度 |
| `monster_base_crit_chance_permyriad` | 500 | 怪物基础暴击（万分比，500 = 5%） |
| `gold_drop_multiplier` | 1.0 | 金币掉落 |
| `grace_period_seconds` | 60 | 进图无敌时间 |
| `projectile_maximum_range_cells` | 150 | 投射物最大射程（格） |
| `socket_max_body_armour` | 6 | 胸甲最大孔数 |
| `rare_max_prefixes` / `suffixes` | 3 / 3 | 稀有物品词缀上限 |
| `timeless_jewel_limit` | 1 | 永恒珠宝携带上限 |
| `tattoo_total_limit` | 50 | 纹身总数上限 |

全部 142 个键以及当前值，跑 `python lx-settings.py --list` 自己看。

---

## 七、出问题怎么办

| 现象 | 原因 / 解决 |
|---|---|
| 面板顶部灯是灰的「未连接」 | 后端没起。装法 A：看 `logs\live-gateway.log` 有没有 `[mods] loaded gm-web-plus`；装法 B：双击 `start-bridge.cmd` 别关黑窗口 |
| mod 没加载，日志报 `CS...` 编译错误 | 你改过 `GmWebPlusMod.cs`。改回原样，或看错误行号 |
| 灯绿了但点了发送没反应 | 游戏窗口开着别的面板（如选项、ESC 菜单）。先按两下 `Esc` 关掉再发 |
| 桥回 `game not running` | 游戏没开，或 `Game.patched.exe` 的窗口标题不含 "Path of Exile" |
| 打开 `127.0.0.1:6111` 显示的是官方 `gm-web` 的页面 | 两个 mod 都在占 6111。关掉 `gm-web`，或把本 mod 的 `port` 改掉（见第三节） |
| mod 的 `/send` 回 403 | 请求的 `Host` 或 `Origin` 不是本机端口。用 `http://127.0.0.1:6111/` 访问，别用 IP 别名或反向代理 |
| 又双击了一次 `start-bridge.cmd` | 不会报错：桥发现自己那个端口上已经有一座，直接打开它的面板然后退出。旧窗口关掉即可 |
| 桥说 `Port 17777 is taken by something that is not a bridge` | 端口被别的程序占了。按提示换端口：`start-bridge.cmd -Port 17778` |
| 指令发出去了，聊天里回 `Unknown command` | 那个 mod 没加载。先 `/commands` 看看有没有这条 |
| `lx-settings.py` 报 `cannot write` | 服务还在跑。退出游戏、等服务停掉再改 |
| 切了英文又变回中文 | 语言记在浏览器里，换个浏览器/清了缓存就回到默认中文；点一次按钮重新选即可，或用 `?lang=en` 锁住 |
| 面板提示「保险丝」但没生成快照 | 装法 B：桥找不到游戏目录（`fuse:` 那行会写），加 `-GameFolder D:\LocalExile`。装法 A：看日志里 `lx-backup.py` 的报错，多半是 Python 缺失 |
| 还原时脚本说 `the servers are still running` | 这是故意的。先关 Waypoint / `LocalExile.exe`，等 6112 端口消失再还原 |
| 还原后进游戏还是旧数据 | 大概率是没删 `-wal`。手动把 `characters.db-wal`、`characters.db-shm` 删掉再启动 |
| 快照占空间太多 | `-FuseKeep 5` 少留几份；一份约 1.7 MB，默认 12 份约 20 MB |

日志位置：
- 服务端：`D:\LocalExile\logs\live-gateway.log`
- 客户端：`D:\LocalExile\Client\logs\Client.txt`
- 桥：就是那个黑窗口里的文字

---

## 八、安全边界

- **两种后端都只监听 `127.0.0.1`**，外网连不进来。
- **装法 A（mod）**：`Host` 必须是 `127.0.0.1:<port>` 或 `localhost:<port>`，挡住 DNS rebinding；
  跨站 `Origin` 的 `POST` 直接 403；非 `/` 开头的请求 400；无人在线 503。
- **装法 B（桥）**：只做三件事：找游戏窗口、写剪贴板、发 `Enter` / `Ctrl+V` / `Enter`。
  **不读游戏内存，不碰协议，不算一丁点数据。**
- 面板是纯 HTML 单文件，没有外链、没有统计、不联网（除了访问本机 6111 / 17777）。
  你可以直接右键看源码。
- `lx-settings.py` 改的是本机 `world.db`，改前自动备份。
- `lx-backup.py` 只读 `characters.db` / `auth.db`（SQLite 只读连接）来拍快照；
  只有你显式跑 `--restore` 时才会写，而且写之前先把现有文件挪到 `pre-restore-*`。

---

## 九、一分钟速查

```
1. Waypoint → Play → 进游戏站城里
2A. 浏览器打开 http://127.0.0.1:6111/            ← mod 形式
2B. 双击 start-bridge.cmd，浏览器开 17777        ← 桥形式
3. 点「发送」
```

最常打的几条：

```
/set_level 90
/god
/gold 100000
/item Mageblood max
/set_speed 60
```

想改世界参数（经验、掉落、怪物密度）：开一个命令行，跑

```
python tools\lx-settings.py --list drop
```
