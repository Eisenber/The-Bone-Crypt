# 白骨地宫 — 开发进度

**最后更新：** 2026-06-22
**当前分支：** master
**开发模式：** 子代理驱动（superpowers:subagent-driven-development）

---

## 已完成

| 任务 | 状态 | 提交 |
|------|------|------|
| Task 1: 创建 Godot 项目 | ✅ 完成（含 Spec + Quality 审查） | `6a650bf` |
| Task 2: GameManager Autoload | ⚠️ 已实现，待审查 | `40f2a76` |

### Task 1 详情
- `project.godot` — 项目配置（名称、窗口、渲染、输入映射）
- 目录结构已创建（assets/, scenes/, scripts/ 等）
- Git 仓库已初始化

### Task 2 详情
- `scripts/systems/game_manager.gd` — 游戏状态机（5 种状态、信号、波次管理）
- `project.godot` — 已注册 GameManager Autoload
- **待完成：** Spec 合规审查 + Code Quality 审查

---

## 待完成

| 任务 | 内容 |
|------|------|
| Task 2 审查 | Spec 审查 + Quality 审查 |
| Task 3 | 玩家场景（player.tscn + player.gd） |
| Task 4 | 主场景（main.tscn + main.gd） |
| Task 5 | 骨刺投射物（projectile.tscn + projectile.gd） |
| Task 6 | 自动攻击组件（auto_attack.gd） |
| Task 7 | 食尸鬼敌人（ghoul.tscn + ghoul.gd） |
| Task 8 | WaveManager Autoload |
| Task 9 | UpgradeManager Autoload |
| Task 10 | 升级选择 UI |
| Task 11 | HUD（HP 条 + 波次） |
| Task 12 | 暂停菜单 |
| Task 13 | 胜利/失败画面 |
| Task 14 | 主场景集成 |
| Task 15 | 平衡调整 |

---

## 如何在新窗口继续

### 1. 加载技能

在新会话中首先说：
```
继续执行白骨地宫项目，从 Task 2 审查开始
```

### 2. 关键文件位置

| 文件 | 路径 |
|------|------|
| 设计文档 | `docs/superpowers/specs/2026-06-22-bone-catacomb-design.md` |
| 实现计划 | `docs/superpowers/plans/2026-06-22-bone-catacomb-mvp.md` |
| 进度文档 | `docs/superpowers/PROGRESS.md` |
| 项目配置 | `project.godot` |

### 3. 继续执行的流程

根据 `superpowers:subagent-driven-development` 技能：
1. 先完成 **Task 2 的两阶段审查**（Spec → Quality）
2. 然后按顺序执行 **Task 3 → Task 15**，每步：实现 → Spec 审查 → Quality 审查
3. 全部完成后调用 `superpowers:finishing-a-development-branch`

### 4. 前置条件

- 需要 Godot 4.x 编辑器安装（用于打开项目和运行测试）
- 项目目录：`e:\demo`
- 已有 2 个提交，当前在 `master` 分支

### 5. 技术要点

- Godot 4.3 Compatibility 渲染器
- GDScript，Autoload 单例模式
- 信号驱动架构（GameManager.state_changed / wave_changed）
- 所有 .tscn 场景文件和 .gd 脚本文件都可手写为文本
