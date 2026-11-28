# LocalExile GM 工具箱 · 使用教程

一个不碰服务端代码的外挂式 GM 面板：网页上点「发送」，指令自动打进游戏聊天框。
配套一个脚本 mod（`we`），负责两条原版指令做不到的事——自选词缀的守望之眼 / 崇高愿景。

适用环境：LocalExile **0.6.1-beta**（客户端 3.29.3c / 3.29.3d），Windows。

---

## 一、包里有什么

```
LocalExile-gm-wbe\
├─ GUIDE.md                  ← 你正在看的这份（中文手册）
├─ README-EN.md              ← 英文快速上手
├─ README.md                 ← 仓库首页（中英双语）
├─ LocalExile-panel.html     ← 主面板，146 条指令，中英双语（右上角切换）
├─ start-bridge.cmd          ← 双击它。中文面板
├─ start-bridge-en.cmd       ← 同上，打开就是英文面板
├─ send-bridge.ps1           ← 桥的本体（两个 .cmd 都调用它，不用手动跑）
├─ tools\
│  └─ lx-settings.py         ← 改 world.db 里的世界参数（经验、掉落、怪物…）
└─ Mods\
   └─ we\
      └─ we.cs               ← 可选。提供 /we 和 /sv 两条指令
```

**只有 `Mods\we` 需要往游戏目录里放，其余全部就地运行。**

---

## 二、先决条件（三件事）

1. **LocalExile 已经装好并能进游戏**，角色已经站在城里。
   本机的安装位置是 `D:\LocalExile`，下面都以它为例。
2. **`gm-commands` mod 已加载**。面板里 144/146 条指令是它提供的，没有它面板只能干看。
   验证方法：游戏聊天里输入 `/commands`，能列出指令就说明它在。
3. **PowerShell 5.1**（Windows 自带的那个就行，不用装 7）。

---

## 三、三步跑起来

### 第 1 步：启动服务 + 进游戏

用 Waypoint 点 Play（或者直接跑 `D:\LocalExile\LocalExile.exe`）。
等游戏客户端进到角色画面、角色已进入区域。

> 面板只负责「把指令打进聊天框」，指令本身由服务器的 Gateway 执行，
> 所以**角色必须在线**，否则发了没反应。

### 第 2 步：双击 `start-bridge.cmd`

会弹一个黑色窗口，显示：

```
LocalExile send bridge is up
  panel   http://127.0.0.1:17777/
  listen  127.0.0.1:17777  (loopback only)
  page    ...\LocalExile-panel.html
    lang    zh  (the page opens in this language)
```

它同时会**自动用浏览器打开面板**。这个窗口**别关**，关了桥就断了。
（想关的时候直接关窗口或按 Ctrl+C。）

> 英文用户双击 **`start-bridge-en.cmd`**，面板会直接以英文打开。
> 两个文件只是同名脚本的不同 `-Lang` 参数，`send-bridge.ps1` 是同一个。
> 两个 `.cmd` 只差一个 `-Lang` 参数，桥本身完全一样。

### 第 3 步：在面板上点「发送」

- 页面顶部有个状态灯：绿色 `发送桥：已连接 · Path of Exile (pid xxxxx)` 就对了。
  显示「未连接」说明桥没起来，或者游戏没开。
- 绿色灯旁边还有一盏灯看**游戏在不在**：没开游戏时桥会回 `game not running`。
- 填好参数 → 点卡片底部的「发送」→ 游戏窗口自动跳到前台，把指令粘贴进聊天框并回车。
  全程约 0.5 秒，和你手动 Ctrl+V 完全等价。
- 不想直接发？点「复制」，切回游戏自己 Ctrl+V。
- 一次要发好几条？点「+队列」，排好最后一键依次发。

> 发送时游戏窗口会被抢到前台。这是正常的——它就是在模拟你手动粘贴。

---

## 四、面板怎么用

### 分组

卡片按 12 个组排列，右侧/顶部有搜索框，支持中文、英文指令名、关键词：

| 组 | 内容 |
|---|---|
| 角色 | 改等级、加经验、改金币、回血、无敌、改移速 |
| 天赋与升华 | 天赋点、重置、选升华、试炼旗标、万神殿 |
| 装备与宝石 | 发装备、发宝石、满 roll、打孔、腐蚀 |
| 珠宝与纹身 | 永恒珠宝、范围珠宝、守望之眼、崇高愿景、纹身 |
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
- 按 `/` 键直接跳到搜索框，`Esc` 清空。

### 中英文切换

右上角有一个语言按钮，点一下整页换语言，**不用刷新**：

| 当前 | 按钮显示 | 点一下变成 |
|---|---|---|
| 中文 | `EN` | 英文界面 |
| 英文 | `中文` | 中文界面 |

**第一次打开时跟浏览器语言走**：系统或浏览器是中文就进中文，其他语言一律进英文。
之后你手动点过按钮，就以你的选择为准（存在浏览器里，下次打开还是上次那个）。

- 切换范围是**全部**：标题、146 张卡的名称与说明、字段标签、下拉选项、按钮、提示、搜索框占位符。
- **指令本身不翻译**。`/set_level 90` 切到英文模式还是 `/set_level 90`——指令是服务器认的，翻了就发不出去。
- 已经填进卡片的值、待发送队列、当前搜索词，切换时都保留。
- 选择记在浏览器里（`localStorage`），下次打开还是上次的语言。
- 想强制指定语言，在地址后面加参数：`...LocalExile-panel.html?lang=en` 或 `?lang=zh`，
  这个写法适合做桌面快捷方式或者发给别人时锁定语言。
  用 `start-bridge-en.cmd` 启动时，桥会自动带上 `?lang=en`。

英文模式下唯一还显示中文的地方就是那个「中文」按钮——它得让你能切回来。

### 面板上的 146 张卡 vs 服务器实际指令

卡片是按本机 Gateway 导出的 144 条指令 + 2 条 mod 指令做的，一一对应。
不同的 LocalExile 版本指令可能增减，以游戏里 `/commands` 的输出为准。

---

## 五、`we` mod：守望之眼与崇高愿景

### 为什么要它

游戏自带的发物品指令只管底材，**不管外观和唯一名**：

- `/item_give {...rarity:"unique", visual:...}` → `visual` 被静默忽略，出来是**白底的普通三相珠宝**，没有暗金名和图标。
- `/item Watcher's Eye` → 图标和名字对，但两条光环词缀是**随机**的，不能选。
- `/item_mod` 之类的只能改**手持**物品，没法自动选中背包里的东西。

所以「选词缀 + 要有暗金图标」这两件事同时要，只能加一个脚本 mod。

### 怎么装

把包里的 `Mods\we` 整个文件夹复制到：

```
D:\LocalExile\Mods\Binaries\we\
```

也就是最终长这样：

```
D:\LocalExile\Mods\Binaries\we\we.cs
```

Gateway 会**自动热加载**（大约 0.4 秒），不需要重启服务、不需要重启游戏。
聊天里会冒出一行 `Mods: loaded we 0 (script, 2 hook(s))`。
如果没看到，去看 `D:\LocalExile\logs\live-gateway.log`，搜索 `[mods] we`。

### 怎么用

**守望之眼**（2–3 条自选光环词缀，满 roll，物品等级 86）：

```
/we GraceIncreasedMovementSpeed HatredColdPenetration ZealotryCastSpeed
/we list          列出全部 87 条光环词缀的 id
```

出来的是带暗金图标和名字的守望之眼，固定附三条基础属性
（能量护盾上限 +(4-6)%、生命上限 +(4-6)%、魔力上限 +(4-6)%）+ 你指定的光环词缀，每条都是区间顶值。

只填两条 = 普通版本；填三条 = ilvl 86 版本。

**崇高愿景**（17 个光环任选，满 roll，物品等级 84）：

```
/sv Zealotry
/sv Hatred
/sv list          列出 17 个光环
```

出来的是「技能光环在你身上效果提高 (20-40)%」+ 该光环专属效果，同时禁用其余光环技能。

### 不用面板也能发
这两条就是普通聊天指令，游戏里直接手打也行。

### 想停用
把 `we` 文件夹改名或移走，下次热加载就卸载了。面板里那两张卡随之失效，其它 144 张不受影响。

### 它改动什么
只注册两条聊天指令，不订阅游戏事件、不改存档结构、不改游戏规则。
生成物品用的 API 和游戏自己的暗金生成走同一条路（`ItemCatalog.Create` + 暗金视觉 + `NameWords`）。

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
| 面板顶部灯是灰的「未连接」 | 桥没起。双击 `start-bridge.cmd`，别关那个黑窗口 |
| 灯绿了但点了发送没反应 | 游戏窗口开着别的面板（如选项、ESC 菜单）。先按两下 `Esc` 关掉再发 |
| 桥回 `game not running` | 游戏没开，或 `Game.patched.exe` 的窗口标题不含 "Path of Exile" |
| 桥回 `port 17777 被占用` | 已经有一个桥在跑了。关掉旧窗口，或改用 `-Port 17778` |
| 指令发出去了，聊天里回 `Unknown command` | 那个 mod 没加载。先 `/commands` 看看有没有这条 |
| `/we` 说不认识这个 id | 用 `/we list` 列出准确的 87 条 id，注意大小写和末尾下划线（有的 id 带 `__` 或 `_`） |
| `/we` 生成的是白底三相珠宝 | 说明用错了指令。面板里的 `/we` 卡是走 mod 的；`/item_give` 那条永远是白底 |
| `lx-settings.py` 报 `cannot write` | 服务还在跑。退出游戏、等服务停掉再改 |
| `we.cs` 改了不生效 | 看 `D:\LocalExile\logs\live-gateway.log` 里的 `[mods] we not loaded: ...`，那是编译错误（含行号列号） |
| 切了英文又变回中文 | 语言记在浏览器里，换个浏览器/清了缓存就回到默认中文；点一次按钮重新选即可，或用 `?lang=en` 锁住 |

日志位置：
- 服务端：`D:\LocalExile\logs\live-gateway.log`
- 客户端：`D:\LocalExile\Client\logs\Client.txt`
- 桥：就是那个黑窗口里的文字

---

## 八、安全边界

- 桥**只监听 127.0.0.1**，外网连不进来。
- 桥只做三件事：找游戏窗口、写剪贴板、发 `Enter` / `Ctrl+V` / `Enter`。
  **不读游戏内存，不碰协议，不算一丁点数据。**
- 面板是纯 HTML 单文件，没有外链、没有统计、不联网（除了访问本机 17777）。
  你可以直接右键看源码。
- `we.cs` 是纯文本，几十行，能读懂；它只调用 Gateway 公开的 mod API。
- `lx-settings.py` 改的是本机 `world.db`，改前自动备份。

---

## 九、一分钟速查

```
1. Waypoint → Play → 进游戏站城里
2. 双击 start-bridge.cmd（黑窗口留着）
3. 浏览器里点「发送」
```

最常打的几条：

```
/set_level 90
/god
/gold 100000
/item Mageblood max
/we GraceIncreasedMovementSpeed ZealotryCastSpeed
/sv Zealotry
```

装 `we` mod（只用一次）：

```
把 Mods\we 整个复制到 D:\LocalExile\Mods\Binaries\
```
