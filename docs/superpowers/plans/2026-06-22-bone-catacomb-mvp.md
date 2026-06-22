# 白骨地宫 MVP 实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 构建白骨地宫 MVP——一个可玩的 B1 墓室层，骷髅主角用骨刺自动攻击食尸鬼，6 波战斗加楼层领主，三选一升级系统。

**Architecture:** Godot 4.x 项目，3 个 Autoload 单例（GameManager、WaveManager、UpgradeManager）管理全局状态。玩家和敌人各自为独立场景，通过信号通信。单屏房间制，镜头固定。

**Tech Stack:** Godot 4.x, GDScript, 临时几何体美术（圆形/矩形代替精灵）

---

## 文件结构总览

```
bone-catacomb/
├── project.godot                          # Godot 项目配置
├── scenes/
│   ├── main.tscn                          # 主场景（房间 + 墙壁）
│   ├── player.tscn                        # 玩家（CharacterBody2D）
│   ├── enemies/
│   │   └── ghoul.tscn                     # 食尸鬼
│   ├── projectile.tscn                    # 骨刺投射物（Area2D）
│   └── ui/
│       ├── hud.tscn                       # HUD（HP条、波次显示）
│       ├── upgrade_select.tscn            # 升级选择面板
│       ├── pause_menu.tscn                # 暂停菜单
│       └── game_over.tscn                 # 胜利/失败画面
├── scripts/
│   ├── systems/
│   │   ├── game_manager.gd               # Autoload - 游戏状态机
│   │   ├── wave_manager.gd               # Autoload - 波次管理
│   │   └── upgrade_manager.gd            # Autoload - 升级系统
│   ├── player.gd                          # 玩家移动
│   ├── auto_attack.gd                     # 自动攻击组件
│   ├── projectile.gd                      # 投射物行为
│   ├── enemies/
│   │   └── ghoul.gd                      # 食尸鬼 AI
│   └── ui/
│       ├── hud.gd                         # HUD 逻辑
│       ├── upgrade_select.gd              # 升级选择逻辑
│       ├── pause_menu.gd                  # 暂停逻辑
│       └── game_over.gd                   # 结算逻辑
└── docs/
    └── superpowers/
        ├── specs/2026-06-22-bone-catacomb-design.md
        └── plans/2026-06-22-bone-catacomb-mvp.md
```

---

### Task 1: 创建 Godot 项目

**Files:**
- Create: `project.godot`

> **注意：** 此任务需要在 Godot 编辑器中手动操作，无法通过代码自动创建。

- [ ] **Step 1: 用 Godot 4.x 编辑器创建新项目**

打开 Godot 4.x → 新建项目 → 选择 `e:\demo` 作为项目目录 → 项目名称填 `白骨地宫` → 渲染器选 **Compatibility**（兼容性最好）→ 创建。

- [ ] **Step 2: 创建目录结构**

在 Godot 编辑器的 FileSystem 面板中创建以下文件夹：
```
assets/
assets/sprites/
assets/ui/
assets/sfx/
scenes/
scenes/enemies/
scenes/ui/
scripts/
scripts/systems/
scripts/enemies/
scripts/ui/
docs/
```

- [ ] **Step 3: 配置输入映射**

打开 Project → Project Settings → Input Map，添加以下动作：

| 动作名 | 按键 |
|--------|------|
| `move_left` | A, Left |
| `move_right` | D, Right |
| `move_up` | W, Up |
| `move_down` | S, Down |
| `pause` | Esc, P |

- [ ] **Step 4: 配置项目窗口大小**

Project Settings → Display → Window：
- Viewport Width: `1920`
- Viewport Height: `1080`
- Window Width Override: `1280`
- Window Height Override: `720`
- Stretch Mode: `canvas_items`

- [ ] **Step 5: 设置默认背景色**

Project Settings → Rendering → Environment → Default Clear Color: `#1a1a1a`（深灰黑）

- [ ] **Step 6: 提交**

```bash
git init
git add -A
git commit -m "feat: initialize Godot 4.x project for 白骨地宫

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 2: 创建 GameManager Autoload

**Files:**
- Create: `scripts/systems/game_manager.gd`

- [ ] **Step 1: 编写 GameManager 脚本**

```gdscript
# scripts/systems/game_manager.gd
extends Node

## 游戏状态枚举
enum GameState {
    PLAYING,    # 正常游玩
    UPGRADING,  # 选择升级中
    PAUSED,     # 暂停
    GAME_OVER,  # 失败
    VICTORY     # 胜利
}

var current_state: GameState = GameState.PLAYING
var current_wave: int = 1
var total_waves: int = 6

signal state_changed(new_state: GameState)
signal wave_changed(wave: int)

func change_state(new_state: GameState) -> void:
    current_state = new_state
    state_changed.emit(new_state)
    
    match new_state:
        GameState.PLAYING:
            get_tree().paused = false
        GameState.PAUSED:
            get_tree().paused = true
        GameState.UPGRADING:
            get_tree().paused = true
        GameState.GAME_OVER:
            get_tree().paused = true
        GameState.VICTORY:
            get_tree().paused = true

func next_wave() -> void:
    current_wave += 1
    wave_changed.emit(current_wave)

func reset_game() -> void:
    current_wave = 1
    current_state = GameState.PLAYING
    get_tree().paused = false
    # 重新加载当前场景
    get_tree().reload_current_scene()
```

- [ ] **Step 2: 注册为 Autoload**

Project → Project Settings → Autoload：
- Path: `scripts/systems/game_manager.gd`
- Node Name: `GameManager`

- [ ] **Step 3: 提交**

```bash
git add scripts/systems/game_manager.gd project.godot
git commit -m "feat: add GameManager autoload with state machine

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 3: 创建玩家场景

**Files:**
- Create: `scenes/player.tscn`
- Create: `scripts/player.gd`

- [ ] **Step 1: 编写玩家脚本**

```gdscript
# scripts/player.gd
extends CharacterBody2D

## 移动速度
@export var speed: float = 300.0
## 最大生命值
@export var max_hp: float = 100.0
## 当前生命值
@export var hp: float = 100.0

func _ready() -> void:
    add_to_group("player")
    hp = max_hp

func _physics_process(_delta: float) -> void:
    # 只在 PLAYING 状态允许移动
    if GameManager.current_state != GameManager.GameState.PLAYING:
        velocity = Vector2.ZERO
        move_and_slide()
        return
    
    var input_dir: Vector2 = Input.get_vector(
        "move_left", "move_right", "move_up", "move_down"
    )
    velocity = input_dir * speed
    move_and_slide()

func take_damage(amount: float) -> void:
    hp -= amount
    if hp <= 0:
        hp = 0
        die()

func die() -> void:
    GameManager.change_state(GameManager.GameState.GAME_OVER)

func heal(amount: float) -> void:
    hp = min(hp + amount, max_hp)
```

- [ ] **Step 2: 创建玩家场景**

在 Godot 编辑器中：
1. 新建 Scene → 根节点选 `CharacterBody2D`，命名 `Player`
2. 添加子节点 `CollisionShape2D`，Shape 选 `CircleShape2D`，半径 `16`
3. 添加子节点 `ColorRect`（临时视觉）→ 实际上用 `Sprite2D` 不合适，改用 `ColorRect` 的替代品

**用代码描述场景结构（你会通过编辑器操作）：**

```
Player (CharacterBody2D)
├── CollisionShape2D (CircleShape2D, radius=16)
├── Sprite2D (临时：画一个白色圆圈作为骷髅头)
│   └── 先用 Godot 内置的图标或简单绘制
└── AutoAttack (Node2D)  ← Task 5 会加
```

4. 挂载 `scripts/player.gd` 脚本
5. 保存场景为 `scenes/player.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/player.tscn scripts/player.gd
git commit -m "feat: add player scene with movement and HP system

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 4: 创建主场景（地图房间）

**Files:**
- Create: `scenes/main.tscn`

- [ ] **Step 1: 创建主场景**

在 Godot 编辑器中：
1. 新建 Scene → 根节点选 `Node2D`，命名 `Main`
2. 添加子节点 `ColorRect`（作为房间背景）：
   - Size: `1920×1080`
   - Color: `#2a1f1a`（深棕黑，墓室色调）
   - Anchor: 居中
3. 添加子节点 `TileMapLayer`（简易墙壁）：
   - 或用 4 个 `ColorRect` 作为边框墙壁：
     - 顶部墙：`Rect2(0, 0, 1920, 32)` Color `#4a3f3a`
     - 底部墙：`Rect2(0, 1048, 1920, 32)` Color `#4a3f3a`
     - 左侧墙：`Rect2(0, 0, 32, 1080)` Color `#4a3f3a`
     - 右侧墙：`Rect2(1888, 0, 32, 1080)` Color `#4a3f3a`

**更简单的做法——添加 4 个 StaticBody2D 作为墙壁：**

```
Main (Node2D)
├── Background (ColorRect)  # 1920×1080, 深色
├── Walls (Node2D)
│   ├── WallTop (StaticBody2D)
│   │   └── CollisionShape2D (RectangleShape2D, 1920×32)
│   ├── WallBottom (StaticBody2D)
│   │   └── CollisionShape2D (RectangleShape2D, 1920×32)
│   ├── WallLeft (StaticBody2D)
│   │   └── CollisionShape2D (RectangleShape2D, 32×1080)
│   └── WallRight (StaticBody2D)
│       └── CollisionShape2D (RectangleShape2D, 32×1080)
├── PlayerSpawn (Marker2D)  # 标记玩家出生位置，居中
└── Enemies (Node2D)        # 敌人容器
```

4. 保存为 `scenes/main.tscn`
5. 设为主场景：右键 `main.tscn` → Set As Main Scene

- [ ] **Step 2: 编写主场景初始化脚本**

```gdscript
# 挂载到 Main 节点的新脚本 scripts/main.gd
extends Node2D

@export var player_scene: PackedScene

var player: CharacterBody2D

func _ready() -> void:
    _spawn_player()
    WaveManager.start_wave(1)

func _spawn_player() -> void:
    var spawn_pos = $PlayerSpawn.global_position if has_node("PlayerSpawn") else Vector2(960, 540)
    player = player_scene.instantiate()
    player.global_position = spawn_pos
    add_child(player)

func get_player() -> CharacterBody2D:
    return player
```

- [ ] **Step 3: 提交**

```bash
git add scenes/main.tscn scripts/main.gd
git commit -m "feat: add main scene with room walls and player spawning

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 5: 创建骨刺投射物

**Files:**
- Create: `scenes/projectile.tscn`
- Create: `scripts/projectile.gd`

- [ ] **Step 1: 编写投射物脚本**

```gdscript
# scripts/projectile.gd
extends Area2D

@export var speed: float = 500.0
@export var damage: float = 20.0
@export var pierce_count: int = 1  # 穿透数，每命中一个敌人 -1

var direction: Vector2 = Vector2.RIGHT
var enemies_hit: Array = []  # 已命中的敌人，防止重复命中

func _ready() -> void:
    # 超出射程后自动销毁
    var lifetime: float = 0.8
    await get_tree().create_timer(lifetime).timeout
    queue_free()

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta

func set_target(target: Node2D) -> void:
    direction = (target.global_position - global_position).normalized()

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("enemies") and not enemies_hit.has(body):
        enemies_hit.append(body)
        body.take_damage(damage)
        pierce_count -= 1
        if pierce_count <= 0:
            queue_free()
```

- [ ] **Step 2: 创建投射物场景**

1. 新建 Scene → 根节点选 `Area2D`，命名 `Projectile`
2. 添加子节点 `CollisionShape2D`，Shape 选 `RectangleShape2D`（细长形，如 `size: 20×4`，模拟骨刺）
3. 添加子节点 `ColorRect`：
   - size: `20×4`
   - color: `#e8dcc8`（骨白色）
4. 连接 `body_entered` 信号到脚本的 `_on_body_entered`
5. 挂载 `scripts/projectile.gd`
6. 保存为 `scenes/projectile.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/projectile.tscn scripts/projectile.gd
git commit -m "feat: add bone spike projectile with pierce mechanic

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 6: 创建自动攻击组件

**Files:**
- Create: `scripts/auto_attack.gd`
- Modify: `scenes/player.tscn`（添加 AutoAttack 子节点）

- [ ] **Step 1: 编写自动攻击脚本**

```gdscript
# scripts/auto_attack.gd
extends Node2D

@export var projectile_scene: PackedScene
@export var fire_rate: float = 1.2      # 发射间隔（秒）
@export var damage: float = 20.0
@export var attack_range: float = 300.0
@export var spike_count: int = 3        # 每次发射的骨刺数量
@export var pierce: int = 1

var fire_timer: float = 0.0

func _process(delta: float) -> void:
    if GameManager.current_state != GameManager.GameState.PLAYING:
        return
    
    fire_timer -= delta
    if fire_timer <= 0:
        var target = _find_nearest_enemy()
        if target:
            _fire_volley(target)
            fire_timer = fire_rate

func _find_nearest_enemy() -> Node2D:
    var enemies = get_tree().get_nodes_in_group("enemies")
    var nearest: Node2D = null
    var nearest_dist: float = attack_range
    
    for enemy in enemies:
        var dist = global_position.distance_to(enemy.global_position)
        if dist < nearest_dist:
            nearest_dist = dist
            nearest = enemy
    
    return nearest

func _fire_volley(target: Node2D) -> void:
    for i in range(spike_count):
        var projectile = projectile_scene.instantiate()
        projectile.global_position = global_position
        projectile.damage = damage
        projectile.pierce_count = pierce
        # 多根骨刺微微分散角度
        var base_dir = (target.global_position - global_position).normalized()
        var spread = (i - (spike_count - 1) / 2.0) * 0.15  # 每根偏转 0.15 弧度
        projectile.direction = base_dir.rotated(spread)
        get_tree().current_scene.add_child(projectile)
```

- [ ] **Step 2: 将 AutoAttack 添加到玩家场景**

打开 `scenes/player.tscn`：
1. 添加子节点 `Node2D`，命名 `AutoAttack`
2. 挂载 `scripts/auto_attack.gd`
3. 在 Inspector 中设置 `Projectile Scene` 指向 `scenes/projectile.tscn`

- [ ] **Step 3: 提交**

```bash
git add scripts/auto_attack.gd scenes/player.tscn
git commit -m "feat: add auto-attack component with multi-spike volley

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 7: 创建食尸鬼敌人

**Files:**
- Create: `scenes/enemies/ghoul.tscn`
- Create: `scripts/enemies/ghoul.gd`

- [ ] **Step 1: 编写食尸鬼脚本**

```gdscript
# scripts/enemies/ghoul.gd
extends CharacterBody2D

@export var hp: float = 40.0
@export var damage: float = 15.0
@export var move_speed: float = 150.0
@export var is_elite: bool = false

var player: Node2D

func _ready() -> void:
    add_to_group("enemies")
    player = get_tree().get_first_node_in_group("player")
    
    if is_elite:
        hp *= 3.0
        damage *= 1.5
        scale = Vector2(1.5, 1.5)
        # 精英颜色更深
        if has_node("Sprite2D"):
            $Sprite2D.modulate = Color(0.8, 0.2, 0.2)

func _physics_process(_delta: float) -> void:
    if GameManager.current_state != GameManager.GameState.PLAYING:
        velocity = Vector2.ZERO
        move_and_slide()
        return
    
    if player:
        var direction = (player.global_position - global_position).normalized()
        velocity = direction * move_speed
        move_and_slide()

func take_damage(amount: float) -> void:
    hp -= amount
    if hp <= 0:
        hp = 0
        die()

func die() -> void:
    _drop_bone_fragment()
    WaveManager.on_enemy_killed()
    queue_free()

func _drop_bone_fragment() -> void:
    # MVP: 掉落一个小的白色圆形表示骨头碎片（纯视觉）
    var fragment = ColorRect.new()
    fragment.size = Vector2(6, 6)
    fragment.color = Color(0.9, 0.85, 0.7)
    fragment.global_position = global_position
    get_tree().current_scene.add_child(fragment)
    # 2 秒后自动消失
    var tween = create_tween()
    tween.tween_property(fragment, "modulate:a", 0.0, 2.0)
    tween.tween_callback(fragment.queue_free)

func _on_body_entered(body: Node2D) -> void:
    # 碰到玩家时造成伤害
    if body.is_in_group("player") and body.has_method("take_damage"):
        body.take_damage(damage)
```

- [ ] **Step 2: 创建食尸鬼场景**

1. 新建 Scene → 根节点 `CharacterBody2D`，命名 `Ghoul`
2. 添加 `CollisionShape2D`，Shape 选 `CircleShape2D`，radius `20`
3. 添加 `Sprite2D`（临时：画一个红棕色圆圈）
4. 连接 `body_entered` 信号（或在脚本中检测碰撞）

> **碰撞检测说明：** Godot 中 CharacterBody2D 不发射 body_entered。改用 Area2D 子节点检测与玩家的碰撞：

添加结构：
```
Ghoul (CharacterBody2D)
├── CollisionShape2D (CircleShape2D, r=20)
├── Sprite2D (临时几何体)
└── HitBox (Area2D)
    └── CollisionShape2D (CircleShape2D, r=24)
```

HitBox 的 `body_entered` 连接到 `_on_hitbox_body_entered`。

在 ghoul.gd 中将 `_on_body_entered` 改为 `_on_hitbox_body_entered`。

5. 挂载 `scripts/enemies/ghoul.gd`
6. 保存为 `scenes/enemies/ghoul.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/enemies/ghoul.tscn scripts/enemies/ghoul.gd
git commit -m "feat: add ghoul enemy with chase AI and elite variant

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 8: 创建 WaveManager Autoload

**Files:**
- Create: `scripts/systems/wave_manager.gd`

- [ ] **Step 1: 编写 WaveManager 脚本**

```gdscript
# scripts/systems/wave_manager.gd
extends Node

@export var ghoul_scene: PackedScene

var enemies_alive: int = 0
var wave_active: bool = false
var enemies_to_spawn: int = 0
var enemies_spawned: int = 0
var spawn_timer: float = 0.0
var spawn_interval: float = 1.2

signal wave_completed(wave: int)
signal all_waves_completed()

func start_wave(wave: int) -> void:
    wave_active = true
    enemies_to_spawn = _get_enemy_count(wave)
    enemies_spawned = 0
    enemies_alive = enemies_to_spawn
    spawn_timer = 0.0
    spawn_interval = 1.2
    
    # 第 6 波是 BOSS 波
    if wave == 6:
        _spawn_boss()
        enemies_to_spawn = 1  # BOSS 波只有 BOSS
        enemies_spawned = 1
        enemies_alive = 1

func _get_enemy_count(wave: int) -> int:
    match wave:
        1: return 5
        2: return 8
        3: return 10
        4: return 12
        5: return 15
        6: return 1  # Boss
    return 5

func _spawn_boss() -> void:
    var enemy = ghoul_scene.instantiate()
    enemy.is_elite = true
    var viewport_size = get_viewport().get_visible_rect().size
    enemy.global_position = _random_edge_position(viewport_size)
    get_tree().current_scene.add_child(enemy)

func _process(delta: float) -> void:
    if not wave_active: return
    if GameManager.current_state != GameManager.GameState.PLAYING: return
    
    # 第 6 波只等 BOSS 被击杀
    if GameManager.current_wave == 6: return
    
    spawn_timer -= delta
    if spawn_timer <= 0 and enemies_spawned < enemies_to_spawn:
        _spawn_enemy()
        spawn_timer = spawn_interval
        enemies_spawned += 1

func _spawn_enemy() -> void:
    var enemy = ghoul_scene.instantiate()
    var viewport_size = get_viewport().get_visible_rect().size
    enemy.global_position = _random_edge_position(viewport_size)
    get_tree().current_scene.add_child(enemy)

func _random_edge_position(size: Vector2) -> Vector2:
    var side = randi() % 4
    var margin = 50.0
    match side:
        0: return Vector2(randf_range(-margin, size.x + margin), -margin)
        1: return Vector2(randf_range(-margin, size.x + margin), size.y + margin)
        2: return Vector2(-margin, randf_range(-margin, size.y + margin))
        _: return Vector2(size.x + margin, randf_range(-margin, size.y + margin))

func on_enemy_killed() -> void:
    enemies_alive -= 1
    if enemies_alive <= 0 and enemies_spawned >= enemies_to_spawn:
        wave_active = false
        var completed_wave = GameManager.current_wave
        wave_completed.emit(completed_wave)

func _on_wave_completed(wave: int) -> void:
    if wave >= GameManager.total_waves:
        all_waves_completed.emit()
    else:
        GameManager.next_wave()
        GameManager.change_state(GameManager.GameState.UPGRADING)
```

- [ ] **Step 2: 连接 WaveManager 信号**

在 WaveManager 的 `_ready()` 中连接 wave_completed 信号：

```gdscript
func _ready() -> void:
    wave_completed.connect(_on_wave_completed)
    all_waves_completed.connect(_on_all_waves_completed)

func _on_all_waves_completed() -> void:
    GameManager.change_state(GameManager.GameState.VICTORY)
```

- [ ] **Step 3: 注册为 Autoload**

Project → Project Settings → Autoload：
- Path: `scripts/systems/wave_manager.gd`
- Node Name: `WaveManager`

在 WaveManager 的 Inspector 中设置 `Ghoul Scene` 指向 `scenes/enemies/ghoul.tscn`。

- [ ] **Step 4: 提交**

```bash
git add scripts/systems/wave_manager.gd
git commit -m "feat: add WaveManager autoload with wave spawning and boss wave

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 9: 创建 UpgradeManager Autoload

**Files:**
- Create: `scripts/systems/upgrade_manager.gd`

- [ ] **Step 1: 编写 UpgradeManager 脚本**

```gdscript
# scripts/systems/upgrade_manager.gd
extends Node

## 升级等级记录 { "upgrade_id": current_level }
var upgrade_levels: Dictionary = {}

signal upgrade_applied(upgrade_id: String)

## 升级定义
const UPGRADES: Array[Dictionary] = [
    {
        "id": "pierce_damage",
        "name": "穿刺强化",
        "description": "骨刺伤害 +10",
        "icon": "🔪",
        "category": "bone_spike",
        "max_level": 5
    },
    {
        "id": "fire_rate",
        "name": "射速提升",
        "description": "发射间隔 -15%",
        "icon": "🔪",
        "category": "bone_spike",
        "max_level": 5
    },
    {
        "id": "multi_spike",
        "name": "多重骨刺",
        "description": "+1 根骨刺同时发射",
        "icon": "🔪",
        "category": "bone_spike",
        "max_level": 3
    },
    {
        "id": "move_speed",
        "name": "移速提升",
        "description": "移动速度 +8%",
        "icon": "👣",
        "category": "movement",
        "max_level": 5
    },
    {
        "id": "max_hp",
        "name": "骨质强化",
        "description": "最大生命值 +25，并恢复等量 HP",
        "icon": "❤️",
        "category": "survival",
        "max_level": 5
    },
]

func get_available_upgrades() -> Array:
    var available: Array = []
    for def in UPGRADES:
        var current_lv = upgrade_levels.get(def["id"], 0)
        if current_lv < def["max_level"]:
            available.append(def)
    return available

func pick_random_upgrades(count: int = 3) -> Array:
    var available = get_available_upgrades()
    available.shuffle()
    return available.slice(0, min(count, available.size()))

func get_level(upgrade_id: String) -> int:
    return upgrade_levels.get(upgrade_id, 0)

func apply_upgrade(upgrade_id: String, player: Node) -> void:
    var current = upgrade_levels.get(upgrade_id, 0)
    var def = _find_def(upgrade_id)
    if def.is_empty() or current >= def["max_level"]:
        return
    
    upgrade_levels[upgrade_id] = current + 1
    
    var auto_attack = player.get_node("AutoAttack")
    
    match upgrade_id:
        "pierce_damage":
            if auto_attack: auto_attack.damage += 10
        "fire_rate":
            if auto_attack: auto_attack.fire_rate = max(0.1, auto_attack.fire_rate * 0.85)
        "multi_spike":
            if auto_attack: auto_attack.spike_count += 1
        "move_speed":
            player.speed *= 1.08
        "max_hp":
            player.max_hp += 25
            player.hp = min(player.hp + 25, player.max_hp)
    
    upgrade_applied.emit(upgrade_id)

func _find_def(upgrade_id: String) -> Dictionary:
    for def in UPGRADES:
        if def["id"] == upgrade_id:
            return def
    return {}

func reset_upgrades() -> void:
    upgrade_levels.clear()
```

- [ ] **Step 2: 注册为 Autoload**

Project → Project Settings → Autoload：
- Path: `scripts/systems/upgrade_manager.gd`
- Node Name: `UpgradeManager`

- [ ] **Step 3: 提交**

```bash
git add scripts/systems/upgrade_manager.gd
git commit -m "feat: add UpgradeManager autoload with 5 upgrade definitions

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 10: 创建升级选择 UI

**Files:**
- Create: `scenes/ui/upgrade_select.tscn`
- Create: `scripts/ui/upgrade_select.gd`

- [ ] **Step 1: 编写升级选择脚本**

```gdscript
# scripts/ui/upgrade_select.gd
extends CanvasLayer

@export var card_scene: PackedScene  # 单张卡牌场景（可复用或直接在代码中创建）

var selected_upgrades: Array = []
var player: Node

signal upgrade_chosen(upgrade_id: String)

func _ready() -> void:
    hide()
    GameManager.state_changed.connect(_on_state_changed)

func _on_state_changed(new_state: GameManager.GameState) -> void:
    if new_state == GameManager.GameState.UPGRADING:
        show_upgrades()
    else:
        hide()

func show_upgrades() -> void:
    player = get_tree().get_first_node_in_group("player")
    selected_upgrades = UpgradeManager.pick_random_upgrades(3)
    _create_cards()
    show()

func _create_cards() -> void:
    # 清除旧卡片
    for child in $Cards.get_children():
        child.queue_free()
    
    var card_width = 200
    var card_spacing = 40
    var start_x = -((selected_upgrades.size() - 1) * (card_width + card_spacing)) / 2.0
    
    for i in range(selected_upgrades.size()):
        var def = selected_upgrades[i]
        var card = _build_card(def, i, start_x + i * (card_width + card_spacing))
        $Cards.add_child(card)

func _build_card(def: Dictionary, index: int, x_pos: float) -> Control:
    var card = Panel.new()
    card.size = Vector2(200, 280)
    card.position = Vector2(x_pos + 960 - 100, 540 - 140)
    
    var vbox = VBoxContainer.new()
    vbox.size = card.size
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    
    var icon_label = Label.new()
    icon_label.text = def["icon"]
    icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    icon_label.add_theme_font_size_override("font_size", 48)
    
    var name_label = Label.new()
    name_label.text = def["name"]
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_label.add_theme_font_size_override("font_size", 20)
    
    var desc_label = Label.new()
    desc_label.text = def["description"]
    desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    desc_label.add_theme_font_size_override("font_size", 14)
    desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
    
    var level_label = Label.new()
    var current_lv = UpgradeManager.get_level(def["id"])
    level_label.text = "Lv.%d / %d" % [current_lv, def["max_level"]]
    level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    level_label.add_theme_font_size_override("font_size", 12)
    
    vbox.add_child(icon_label)
    vbox.add_child(name_label)
    vbox.add_child(desc_label)
    vbox.add_child(level_label)
    
    card.add_child(vbox)
    
    # 点击事件
    card.gui_input.connect(_on_card_clicked.bind(def["id"]))
    card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    
    return card

func _on_card_clicked(event: InputEvent, upgrade_id: String) -> void:
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_LEFT:
            UpgradeManager.apply_upgrade(upgrade_id, player)
            upgrade_chosen.emit(upgrade_id)
            hide()
            # 开始下一波
            WaveManager.start_wave(GameManager.current_wave)
            GameManager.change_state(GameManager.GameState.PLAYING)
```

- [ ] **Step 2: 创建升级选择 UI 场景**

1. 新建 Scene → 根节点 `CanvasLayer`，命名 `UpgradeSelect`
2. 添加子节点 `Node2D`（或 `Control`），命名 `Cards`，用于放置卡片
3. 挂载 `scripts/ui/upgrade_select.gd`
4. 保存为 `scenes/ui/upgrade_select.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/ui/upgrade_select.tscn scripts/ui/upgrade_select.gd
git commit -m "feat: add upgrade selection UI with 3-card choice system

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 11: 创建 HUD

**Files:**
- Create: `scenes/ui/hud.tscn`
- Create: `scripts/ui/hud.gd`

- [ ] **Step 1: 编写 HUD 脚本**

```gdscript
# scripts/ui/hud.gd
extends CanvasLayer

@onready var hp_bar: ProgressBar = $HPBar
@onready var hp_label: Label = $HPBar/HPText
@onready var wave_label: Label = $WaveLabel

var player: Node

func _ready() -> void:
    GameManager.wave_changed.connect(_update_wave_display)

func _process(_delta: float) -> void:
    if not player:
        player = get_tree().get_first_node_in_group("player")
        return
    
    hp_bar.max_value = player.max_hp
    hp_bar.value = player.hp
    hp_label.text = "HP: %d / %d" % [player.hp, player.max_hp]

func _update_wave_display(wave: int) -> void:
    wave_label.text = "波次: %d / %d" % [wave, GameManager.total_waves]
```

- [ ] **Step 2: 创建 HUD 场景**

1. 新建 Scene → 根节点 `CanvasLayer`，命名 `HUD`
2. 添加子节点：
```
HUD (CanvasLayer)
├── HPBar (ProgressBar)  # 左上角
│   ├── 位置: (20, 20)
│   ├── Size: (300, 30)
│   ├── Min Value: 0
│   ├── 颜色设为骨白色
│   └── HPText (Label)  # 显示 HP 数字，居中叠加在 HPBar 上
├── WaveLabel (Label)  # 右上角
│   ├── 位置: 锚定右上
│   └── Text: "波次: 1 / 6"
└── PauseButton (Button)  # 右上角
    ├── Text: "⏸"
    └── 连接 pressed → pause_menu
```
3. 挂载 `scripts/ui/hud.gd`
4. 保存为 `scenes/ui/hud.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/ui/hud.tscn scripts/ui/hud.gd
git commit -m "feat: add HUD with HP bar and wave counter

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 12: 创建暂停菜单

**Files:**
- Create: `scenes/ui/pause_menu.tscn`
- Create: `scripts/ui/pause_menu.gd`

- [ ] **Step 1: 编写暂停菜单脚本**

```gdscript
# scripts/ui/pause_menu.gd
extends CanvasLayer

func _ready() -> void:
    hide()
    GameManager.state_changed.connect(_on_state_changed)

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        if GameManager.current_state == GameManager.GameState.PLAYING:
            GameManager.change_state(GameManager.GameState.PAUSED)
        elif GameManager.current_state == GameManager.GameState.PAUSED:
            GameManager.change_state(GameManager.GameState.PLAYING)

func _on_state_changed(new_state: GameManager.GameState) -> void:
    if new_state == GameManager.GameState.PAUSED:
        show()
    else:
        hide()

func _on_resume_pressed() -> void:
    GameManager.change_state(GameManager.GameState.PLAYING)

func _on_restart_pressed() -> void:
    UpgradeManager.reset_upgrades()
    GameManager.reset_game()

func _on_quit_pressed() -> void:
    get_tree().quit()
```

- [ ] **Step 2: 创建暂停菜单场景**

1. 新建 Scene → 根节点 `CanvasLayer`，命名 `PauseMenu`
2. 添加子节点：
```
PauseMenu (CanvasLayer)
└── Panel (半透明黑色背景)
    ├── Label "暂停" (居中，大号字体)
    ├── ResumeButton (Button) "继续游戏"
    ├── RestartButton (Button) "重新开始"
    └── QuitButton (Button) "退出游戏"
```
3. 连接按钮信号到对应方法
4. 挂载 `scripts/ui/pause_menu.gd`
5. 保存为 `scenes/ui/pause_menu.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/ui/pause_menu.tscn scripts/ui/pause_menu.gd
git commit -m "feat: add pause menu with resume, restart, quit

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 13: 创建胜利/失败画面

**Files:**
- Create: `scenes/ui/game_over.tscn`
- Create: `scripts/ui/game_over.gd`

- [ ] **Step 1: 编写结算画面脚本**

```gdscript
# scripts/ui/game_over.gd
extends CanvasLayer

@onready var title_label: Label = $Panel/Title
@onready var subtitle_label: Label = $Panel/Subtitle

func _ready() -> void:
    hide()
    GameManager.state_changed.connect(_on_state_changed)

func _on_state_changed(new_state: GameManager.GameState) -> void:
    match new_state:
        GameManager.GameState.GAME_OVER:
            title_label.text = "你倒在了黑暗中..."
            subtitle_label.text = "白骨散落，意识消散。\n第 %d 波" % GameManager.current_wave
            show()
        GameManager.GameState.VICTORY:
            title_label.text = "墓室已清！"
            subtitle_label.text = "前方是更深的黑暗，但你已经证明了自己的力量。\n通往下一层的楼梯出现了..."
            show()
        _:
            hide()

func _on_restart_pressed() -> void:
    UpgradeManager.reset_upgrades()
    GameManager.reset_game()
```

- [ ] **Step 2: 创建结算画面场景**

```
GameOver (CanvasLayer)
└── Panel (半透明黑色全屏)
    ├── Title (Label) 大号标题
    ├── Subtitle (Label) 说明文字
    └── RestartButton (Button) "再次挑战"
```

3. 挂载 `scripts/ui/game_over.gd`
4. 保存为 `scenes/ui/game_over.tscn`

- [ ] **Step 3: 提交**

```bash
git add scenes/ui/game_over.tscn scripts/ui/game_over.gd
git commit -m "feat: add game over and victory screens

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 14: 组装主场景

**Files:**
- Modify: `scenes/main.tscn`

- [ ] **Step 1: 将 UI 场景添加到主场景**

打开 `scenes/main.tscn`，将以下场景作为子节点添加：

```
Main (Node2D)
├── Background (ColorRect)
├── Walls (Node2D)
│   ├── WallTop (StaticBody2D)
│   ├── WallBottom (StaticBody2D)
│   ├── WallLeft (StaticBody2D)
│   └── WallRight (StaticBody2D)
├── PlayerSpawn (Marker2D)
├── Enemies (Node2D)          # 敌人容器
├── HUD (实例化 scenes/ui/hud.tscn)
├── UpgradeSelect (实例化 scenes/ui/upgrade_select.tscn)
├── PauseMenu (实例化 scenes/ui/pause_menu.tscn)
└── GameOver (实例化 scenes/ui/game_over.tscn)
```

> 在 Godot 中操作：右键 Main 节点 → Instantiate Child Scene → 选择对应的 .tscn 文件。

- [ ] **Step 2: 验证信号流程**

WaveManager 内部已处理波次完成 → 升级 / 胜利的信号逻辑，此处无需额外连接。确认以下链路通畅：

```
敌人全灭 → WaveManager.on_enemy_killed() → wave_completed 信号
→ _on_wave_completed() → next_wave() + UPGRADING 状态
→ UpgradeSelect 显示卡片 → 玩家选择 → start_wave(next) + PLAYING 状态
```

- [ ] **Step 3: 验证场景引用**

确认 Main 场景的脚本中 `player_scene` 已设置为 `scenes/player.tscn`。

- [ ] **Step 4: 测试运行**

按 F5 运行项目，验证：
- 玩家出现在屏幕中央，WASD 可移动
- 食尸鬼从屏幕边缘出现
- 骨刺自动发射
- 击杀敌人后掉落白色碎片
- 波次结束后弹出升级选择
- Esc 暂停
- 死亡/通关后显示结算画面

- [ ] **Step 5: 提交**

```bash
git add scenes/main.tscn scripts/main.gd
git commit -m "feat: assemble main scene with all UI layers

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 15: 平衡调整与打磨

此任务为手动调整，无新文件创建。

- [ ] **Step 1: 调整移动手感**

如果移动感觉太滑或太慢，调整 `scripts/player.gd` 中的 `speed` 值（默认 300）。

- [ ] **Step 2: 调整战斗节奏**

调整 `scripts/enemies/ghoul.gd` 中的数值：
- 食尸鬼移速：150 → 如果太慢可调至 180
- 食尸鬼 HP：40 → 如果太脆可调至 50

调整 `scripts/auto_attack.gd` 中的数值：
- 骨刺伤害：20 → 如果太强可调至 15
- 射速：1.2 → 如果太慢可调至 1.0

- [ ] **Step 3: 调整波次数量**

在 `scripts/systems/wave_manager.gd` 的 `_get_enemy_count()` 中调整每波敌人数量，确保难度曲线合理。

- [ ] **Step 4: 最终测试**

完整玩一遍 MVP：
- 6 波全部通过 → 胜利画面
- 被击杀 → 失败画面
- 暂停 → 恢复
- 升级 → 选择生效
- 重新开始 → 一切重置

- [ ] **Step 5: 提交（如有调整）**

```bash
git add -A
git commit -m "tune: balance adjustments for MVP gameplay feel

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

## 实现注意事项

1. **场景引用检查：** 每个 `@export var xxx_scene: PackedScene` 都需要在编辑器中手动设置对应的 .tscn 文件
2. **Autoload 顺序：** GameManager → WaveManager → UpgradeManager，确保依赖关系正确
3. **碰撞层设置：** 投射物的 Area2D 需要与敌人的碰撞层交互；敌人的 HitBox Area2D 需要与玩家层交互
4. **MVP 不使用音效和精灵图：** 所有视觉效果用 ColorRect 和简单几何体代替
5. **每次提交前确保项目可以正常运行（F5 无报错）**
