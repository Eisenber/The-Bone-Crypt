# 白骨地宫 — 开发进度

**最后更新：** 2026-06-22（第二轮会话）
**当前分支：** master
**Godot 版本：** 4.6
**开发模式：** 子代理驱动（superpowers:subagent-driven-development）

---

## 已完成

| 任务 | 状态 | 提交 |
|------|------|------|
| Task 1: 创建 Godot 项目 | ✅ 完成 | `6a650bf` |
| Task 2: GameManager Autoload | ✅ 完成（含审查修复） | `faa12ec` |
| Task 3: 玩家场景 | ✅ 完成（含审查修复） | `764b278` |
| Task 4: 主场景 | ✅ 完成（含审查修复） | `2bd7884` |
| Task 5: 骨刺投射物 | ✅ 完成 | `5943f40` |
| Task 6: 自动攻击组件 | ✅ 完成（含审查修复） | `baff019` |
| Task 7: 食尸鬼敌人 | ✅ 完成（含审查修复） | `2f0d2a5` |
| Task 8: WaveManager Autoload | ✅ 完成 | `915565a` |
| Task 9: UpgradeManager Autoload | ✅ 完成 | `f8f14dd` |
| Task 10: 升级选择 UI | ✅ 完成 | `8d6de3c` |
| Task 11: HUD | ✅ 完成（含 Godot 4.6 兼容修复） | `12d8c2d` |
| Task 12: 暂停菜单 | ✅ 完成 | `19acbbd` |
| Task 13: 胜利/失败画面 | ✅ 完成（含 Godot 4.6 兼容修复） | `12d8c2d` |
| Task 14: 主场景集成 | ✅ 完成 | `670f89d` |
| Task 15: 平衡调整 | ✅ 初始值设定 | — |

---

## Godot 4.6 兼容性修复（2026-06-22 第二轮会话，续）

### 错误 3：`player_scene must be assigned in the editor`

**原因：** 三个 `@export var ...: PackedScene` 变量未设置默认值，且 `.tscn` 文件中未存储引用：
- `Main.player_scene` → 需指向 `res://scenes/player.tscn`
- `AutoAttack.projectile_scene` → 需指向 `res://scenes/projectile.tscn`
- `WaveManager.ghoul_scene` → 需指向 `res://scenes/enemies/ghoul.tscn`（Autoload 是 `.gd` 文件，无法在 `.tscn` 中设置）

**修复：** 为所有三个 `@export` 变量添加 `preload()` 默认值，保留编辑器覆盖能力：
| 文件 | 修改 |
|------|------|
| `scripts/main.gd:4` | `@export var player_scene` → `= preload("res://scenes/player.tscn")` |
| `scripts/auto_attack.gd:4` | `@export var projectile_scene` → `= preload("res://scenes/projectile.tscn")` |
| `scripts/systems/wave_manager.gd:4` | `@export var ghoul_scene` → `= preload("res://scenes/enemies/ghoul.tscn")` |

### 错误 4：画面只有一个 100% — 所有游戏实体不可见

**原因：** MVP 设计规格明确"可用简单几何体代替精灵"，但所有角色/敌人/墙壁只有碰撞体（`CollisionShape2D`），未添加任何可见的几何图形。项目中无任何图片资源（PNG/SVG/JPG）。

**修复：** 使用 `_draw()` 为所有游戏实体添加程序化几何图形：
| 文件 | 修改 | 视觉效果 |
|------|------|----------|
| `scripts/player.gd` | 添加 `_draw()` + `queue_redraw()` | 骨白色骷髅头（圆形+眼眶+鼻腔+下颌线） |
| `scripts/enemies/ghoul.gd` | 添加 `_draw()` + `queue_redraw()` | 暗红褐色佝偻人形（身体+四肢+发光红眼） |
| `scripts/projectile.gd` | 添加 `_draw()` + `queue_redraw()` + `rotation` | 白色菱形骨刺，随飞行方向旋转 |
| `scripts/wall.gd` | **新文件** — 石质墙壁 `_draw()` | 深灰矩形+浅灰边框 |
| `scenes/main.tscn` | 4 面墙附加 `wall.gd` 脚本+尺寸参数 | 四面可见的石砖墙壁 |

---
## Godot 4.6 兼容性修复（2026-06-22 第二轮会话）

在新会话中打开项目时，Godot 4.6 报告了两个错误，均已修复：

### 错误 1：`variable type inferred from Variant` 

**原因：** Godot 4.6 将类型警告视为错误。以下写法触发：
- `var x: Array = []` — 无类型参数的 Array
- `var x := dict.get("key", 0)` — `Dictionary.get()` 返回 Variant，`:=` 推断为 Variant

**修复（`3a1df04`）：**
| 文件 | 修改 |
|------|------|
| `scripts/projectile.gd:9` | `Array` → `Array[Node2D]` |
| `scripts/systems/upgrade_manager.gd:5,53,54,61` | `Array` → `Array[Dictionary]`，`:=` 推断改为显式 `: int` |
| `scripts/ui/upgrade_select.gd:4` | `Array` → `Array[Dictionary]`，`:=` 推断改为显式类型 |

### 错误 2：`Invalid assignment of property 'text' on null instance`

**原因：** HUD 和 GameOver 脚本中使用 `@onready var` 查找子节点，在 Godot 4.6 中变量为 null。

**修复（`12d8c2d`）：**
- `scripts/ui/hud.gd`：`@onready` → `get_node_or_null()` + `push_error()` 诊断
- `scripts/ui/game_over.gd`：同上
- `scenes/main.tscn`：修正 `load_steps` 从错误的 `10` 改为 `8`

---

## 审查记录

- Task 2 审查（Spec ✅ + Quality ✅）：同状态守卫、next_wave 边界检查、reset_game 信号触发、简化 paused 逻辑
- Task 3 审查（Spec ✅ + Quality ✅）：hp_changed 信号、死亡守卫、伤害验证、_set_hp 辅助方法
- Task 4 审查（Spec ✅）：移除 main.tscn 未使用的 sub_resource
- Task 5 审查（Spec ✅）：移除 projectile.gd has_method 守卫以匹配规格
- Task 6 审查（Spec ✅ + Quality ✅）：null 守卫、fire_timer 空目标重置、范围边界修复
- Task 7 审查（Quality ✅）：ghoul fragment tween 挂载到 fragment 自身而非 ghoul

---

## 文件清单

```
e:\demo\
├── project.godot                          # Godot 4.6 项目配置 + 3 个 Autoload
├── scenes/
│   ├── main.tscn                          # 主场景（房间 + 墙壁 + 4 个 UI 层）
│   ├── player.tscn                        # 玩家（CharacterBody2D + AutoAttack 子节点）
│   ├── projectile.tscn                    # 骨刺投射物（Area2D）
│   ├── enemies/
│   │   └── ghoul.tscn                     # 食尸鬼（含 HitBox Area2D）
│   └── ui/
│       ├── hud.tscn                       # HUD（HP 条 + 波次显示）
│       ├── upgrade_select.tscn            # 升级选择面板
│       ├── pause_menu.tscn                # 暂停菜单
│       └── game_over.tscn                 # 胜利/失败画面
├── scripts/
│   ├── player.gd                          # 玩家移动 + HP（_set_hp 信号模式）
│   ├── main.gd                            # 主场景初始化
│   ├── auto_attack.gd                     # 自动攻击（null 守卫 + 定时器修正）
│   ├── projectile.gd                      # 投射物（穿透 + 生命周期）
│   ├── enemies/
│   │   └── ghoul.gd                      # 食尸鬼 AI（Polygon2D 碎片掉落）
│   ├── systems/
│   │   ├── game_manager.gd               # Autoload - 状态机（防御性编程）
│   │   ├── wave_manager.gd               # Autoload - 波次生成
│   │   └── upgrade_manager.gd            # Autoload - 5 种升级定义
│   └── ui/
│       ├── hud.gd                         # HUD（get_node_or_null 模式）
│       ├── upgrade_select.gd              # 升级选择（空升级池兜底）
│       ├── pause_menu.gd                  # 暂停（_input 监听 Esc/P）
│       └── game_over.gd                   # 结算（get_node_or_null 模式）
└── docs/
    └── superpowers/
        ├── specs/2026-06-22-bone-catacomb-design.md
        ├── plans/2026-06-22-bone-catacomb-mvp.md
        └── PROGRESS.md
```

---

## 关键设计决策

| 决策 | 说明 |
|------|------|
| **hp_changed 信号** | Player 使用 `_set_hp()` 辅助方法统一管理 HP 变更，触发信号，避免 HUD 轮询 |
| **clampf 而非 clampi** | HP 是 float 类型，使用 `clampf(value, 0, max_hp)` |
| **Polygon2D 替代 ColorRect** | 碎片掉落用 Polygon2D（世界空间渲染），不用 ColorRect（屏幕空间，会错位） |
| **Tween 挂载点** | fragment 的淡化 tween 必须挂在 fragment 自身，因为 ghoul 立即 queue_free |
| **fire_timer 空目标重置** | 无敌人时仍重置计时器，防止每帧扫描 `get_nodes_in_group("enemies")` |
| **change_state 同状态守卫** | `if current_state == new_state: return` 防止重复 emit 信号 |
| **get_node_or_null + push_error** | UI 脚本用此模式替代 `@onready`，Godot 4.6 兼容性更好 |

---

## 如果再次遇到 Godot 4.6 错误

### 常见错误速查

| 错误关键词 | 原因 | 修复方式 |
|-----------|------|---------|
| `variable type inferred from Variant` | `:=` 从 Variant 推断类型 | 改为显式类型声明 `: Type` |
| `untyped Array/Dictionary` | `Array` 无类型参数 | 改为 `Array[Node2D]` / `Array[Dictionary]` |
| `null instance` 访问属性 | `@onready` 变量为 null | 改用 `get_node_or_null()` + null 检查 |
| `load_steps` 不匹配 | 手动编写的 tscn 计数错误 | 计数 = 1 + ext_resource 数 + sub_resource 数 |

### 排查步骤

1. 查看 Godot 编辑器底部的 **Output** 面板，`push_error()` 会打印具体节点路径
2. 检查 `.tscn` 文件的 `[ext_resource]` 路径是否正确
3. 检查 `load_steps` 是否等于 `1 + ext_resource 数量 + sub_resource 数量`
4. 检查 `project.godot` → `config/features` 是否包含 `"4.6"`

---

## 如何继续开发

### 在新窗口中继续

```
继续执行白骨地宫项目，从 Godot 4.6 兼容性修复点继续
```

### 当前待办

- [x] ~~在 Godot 编辑器中配置 @export PackedScene 引用~~（已通过 preload() 默认值修复）
- [x] `Main.player_scene` → `res://scenes/player.tscn`
- [x] `AutoAttack.projectile_scene` → `res://scenes/projectile.tscn`
- [x] `WaveManager.ghoul_scene` → `res://scenes/enemies/ghoul.tscn`
- [ ] 在 Godot 编辑器中按 F5 运行完整游戏循环测试
- [ ] 根据手感调整平衡数值

### 前置条件

- Godot 4.6 编辑器已安装
- 项目目录：`e:\demo`
- 当前在 `master` 分支，共 21 个提交

---

## Git 历史（完整）

```
12d8c2d fix: replace @onready with get_node_or_null for Godot 4.6 compat
3a1df04 fix: add explicit type annotations for Godot 4.6 compatibility
b799005 docs: finalize progress tracking for MVP implementation
670f89d feat: assemble main scene with all UI layers
19acbbd feat: add pause menu and game over screens
75f9f3e feat: add HUD with HP bar and wave counter
8d6de3c feat: add upgrade selection UI with 3-card choice system
f8f14dd feat: add UpgradeManager autoload with 5 upgrade definitions
915565a feat: add WaveManager autoload with wave spawning and boss wave
2f0d2a5 fix: create tween on fragment node instead of ghoul
1d2d423 feat: add ghoul enemy with chase AI and elite variant
baff019 fix: null guard, timer reset, and range boundary for auto-attack
b733ab2 feat: add auto-attack component with multi-spike volley
5943f40 fix: remove has_method guard per spec compliance review
2eeb8e2 feat: add bone spike projectile with pierce mechanic
2bd7884 fix: correct fallback spawn position and add null guard
23fd804 fix: remove unused sub_resource from main.tscn
22507be feat: add main scene with room walls and player spawning
764b278 fix: address code quality review issues for player
d4c795b feat: add player character with movement and health system
faa12ec fix: address code quality review issues for GameManager
40f2a76 feat: add GameManager autoload with state machine
5ae7591 docs: add progress tracking document
6a650bf feat: initialize Godot 4.x project for 白骨地宫
```
