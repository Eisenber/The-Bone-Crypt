# 白骨地宫 — 开发进度

**最后更新：** 2026-06-22
**当前分支：** master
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
| Task 11: HUD | ✅ 完成 | `75f9f3e` |
| Task 12: 暂停菜单 | ✅ 完成 | `19acbbd` |
| Task 13: 胜利/失败画面 | ✅ 完成 | `19acbbd` |
| Task 14: 主场景集成 | ✅ 完成 | `670f89d` |
| Task 15: 平衡调整 | ✅ 初始值设定 | — |

### 审查记录

- Task 2 审查（Spec ✅ + Quality ✅）：GameManager 增加了同状态守卫、next_wave 边界检查、reset_game 信号正确触发、简化 paused 逻辑
- Task 3 审查（Spec ✅ + Quality ✅）：Player 添加了 hp_changed 信号、死亡状态守卫、伤害验证、_set_hp 辅助方法
- Task 4 审查（Spec ✅）：移除 main.tscn 中未使用的 sub_resource
- Task 5 审查（Spec ✅）：移除 projectile.gd 中的 has_method 守卫以匹配规格
- Task 6 审查（Spec ✅ + Quality ✅）：auto_attack 添加了 null 守卫、fire_timer 空目标重置、范围边界修复
- Task 7 审查（Quality ✅）：ghoul fragment tween 挂载点修复（fragment 自身而非 ghoul）

---

## 文件清单

```
e:\demo\
├── project.godot                          # Godot 项目配置 + 3 个 Autoload 注册
├── scenes/
│   ├── main.tscn                          # 主场景（房间 + 墙壁 + 4 个 UI 层）
│   ├── player.tscn                        # 玩家（CharacterBody2D + AutoAttack 子节点）
│   ├── projectile.tscn                    # 骨刺投射物（Area2D）
│   ├── enemies/
│   │   └── ghoul.tscn                     # 食尸鬼（含 HitBox Area2D）
│   └── ui/
│       ├── hud.tscn                       # HUD（HP 条 + 波次显示）
│       ├── upgrade_select.tscn            # 升级选择面板（CanvasLayer）
│       ├── pause_menu.tscn                # 暂停菜单
│       └── game_over.tscn                 # 胜利/失败画面
├── scripts/
│   ├── player.gd                          # 玩家移动 + HP 系统
│   ├── main.gd                            # 主场景初始化（生成玩家 + 启动波次）
│   ├── auto_attack.gd                     # 自动攻击组件（多骨刺齐射）
│   ├── projectile.gd                      # 投射物行为（穿透 + 生命周期）
│   ├── enemies/
│   │   └── ghoul.gd                      # 食尸鬼 AI（追逐 + 精英变体）
│   ├── systems/
│   │   ├── game_manager.gd               # Autoload - 游戏状态机
│   │   ├── wave_manager.gd               # Autoload - 波次管理
│   │   └── upgrade_manager.gd            # Autoload - 升级系统
│   └── ui/
│       ├── hud.gd                         # HUD 逻辑
│       ├── upgrade_select.gd              # 升级选择逻辑
│       ├── pause_menu.gd                  # 暂停逻辑
│       └── game_over.gd                   # 结算逻辑
└── docs/
    └── superpowers/
        ├── specs/2026-06-22-bone-catacomb-design.md
        ├── plans/2026-06-22-bone-catacomb-mvp.md
        └── PROGRESS.md
```

---

## 未完成（后续迭代）

- [ ] B2-B5 楼层
- [ ] 骨蜘蛛、缝合怪、亡灵法师敌人
- [ ] 颅骨炮 / 骨牢武器
- [ ] 更多升级项（颅骨炮系、骨牢系、吸骨范围）
- [ ] 音效 / 音乐
- [ ] 美术资源替换（精灵图替代临时几何体）
- [ ] 场景引用设置（PackedScene @export 需在编辑器中配置）
- [ ] Playtest 平衡调整

---

## 如何测试

1. 在 Godot 4.x 编辑器中打开 `e:\demo\project.godot`
2. 确保所有 @export PackedScene 引用已设置：
   - `Main.player_scene` → `scenes/player.tscn`
   - `AutoAttack.projectile_scene` → `scenes/projectile.tscn`
   - `WaveManager.ghoul_scene` → `scenes/enemies/ghoul.tscn`
3. 按 F5 运行
4. 验证：WASD 移动、自动攻击、波次生成、升级选择、暂停、死亡/胜利

---

## Git 历史

```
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
