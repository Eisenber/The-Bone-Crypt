# 白骨地宫 — 图片资源清单

**项目：** 白骨地宫 (Bone Catacomb)
**视角：** 2D 俯视角（top-down）
**风格：** 暗黑奇幻、骨骼主题、暗色调
**画布尺寸：** 1920×1080 px
**格式：** 全部 PNG，透明背景（floor.png 和 wall.png 除外，不需要透明）

---

## 目录结构

生成图片后按以下路径放置：

```
e:\demo\assets\
├── sprites\
│   ├── player.png
│   ├── ghoul.png
│   ├── bone_spike.png
│   └── bone_fragment.png
├── environment\
│   ├── floor.png
│   └── wall.png
└── ui\
    ├── card_bg.png
    └── hp_bar_fill.png
```

---

## 一、角色精灵（sprites/）

---

### 1. player.png — 骷髅主角 ⭐⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/sprites/player.png` |
| **尺寸** | 128×128 px |
| **有效区域** | 中心约 40×40 px（剩余空间留给发光/阴影效果） |
| **外观描述** | 俯视角骷髅头，骨白色，深色眼眶，额头略微宽于下颌，周围可带微弱蓝白色幽光 |
| **对应节点** | `scenes/player.tscn` → `Player/Sprite2D`（已存在，仅需设置 texture） |
| **碰撞参考** | CircleShape2D 半径 16 px（32×32 圆形判定区） |

**AI 生成提示词：**

> top-down 2D game sprite of a skeleton skull, bone-white color, dark eye sockets and nasal cavity, viewed from above, dark fantasy style, transparent background, clean silhouette, subtle blue-white ethereal glow around the skull

---

### 2. ghoul.png — 食尸鬼 ⭐⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/sprites/ghoul.png` |
| **尺寸** | 128×128 px |
| **有效区域** | 中心约 50×50 px |
| **外观描述** | 俯视角佝偻爬行生物，红褐色腐烂肉体，四肢细长，背脊弓起，眼睛发出微弱橙光 |
| **对应节点** | `scenes/enemies/ghoul.tscn` → `Ghoul/Sprite2D`（已存在，仅需设置 texture） |
| **碰撞参考** | 身体 CircleShape2D 半径 20 px；HitBox CircleShape2D 半径 24 px |
| **备注** | Elite 版通过 `scale = Vector2(1.5, 1.5)` + `modulate = Color(0.8, 0.2, 0.2)` 放大并变红，**无需单独绘制** |

**AI 生成提示词：**

> top-down 2D game sprite of a hunched crawling ghoul creature, reddish-brown decayed flesh, glowing orange eyes, long thin limbs, arched spine, dark fantasy horror style, transparent background, viewed from above, clean silhouette

---

## 二、投射物与掉落物（sprites/）

---

### 3. bone_spike.png — 骨刺投射物 ⭐⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/sprites/bone_spike.png` |
| **尺寸** | 64×16 px |
| **外观描述** | 横向细长菱形 / 纺锤形骨刺，两端尖锐，骨白色偏黄，中部略粗，表面有细微骨纹 |
| **对应节点** | `scenes/projectile.tscn` → 需新增 `Sprite2D` 子节点 |
| **碰撞参考** | RectangleShape2D 20×4 px |
| **备注** | 图片默认朝右（0°），游戏中通过 `rotation = direction.angle()` 自动旋转到飞行方向 |

**AI 生成提示词：**

> top-down 2D game sprite of a sharp bone spike projectile, elongated diamond shape tapering to points at both ends, bone-white cream color, subtle bone texture lines, dark fantasy, transparent background, horizontal orientation facing right

---

### 4. bone_fragment.png — 骨头碎片 ⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/sprites/bone_fragment.png` |
| **尺寸** | 16×16 px（或 24×24 px 更清晰） |
| **外观描述** | 小块不规则碎骨片，骨白色，边缘粗糙，形状类似指骨碎片 |
| **对应代码** | `scripts/enemies/ghoul.gd` → `_drop_bone_fragment()` 方法 |
| **碰撞参考** | 无碰撞（纯视觉效果） |
| **备注** | 当前用 `Polygon2D` 绘制 6×6 小方块，替换为 `Sprite2D` 显示此图 |

**AI 生成提示词：**

> tiny bone fragment shard, irregular jagged shape like a broken finger bone, bone-white color, rough edges, transparent background, dark fantasy

---

## 三、环境（environment/）

---

### 5. floor.png — 地宫地面 ⭐⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/environment/floor.png` |
| **尺寸** | 512×512 px |
| **外观描述** | 四方连续（seamless tile）深色石砖地面，深灰色调，砖缝间散落细小碎骨和灰尘，整体氛围阴暗压抑，略带蓝色冷调 |
| **对应节点** | `scenes/main.tscn` → `Main/Background`（需从 ColorRect 改为 TextureRect） |
| **覆盖区域** | 1920×1080 px（512px tile 约平铺 4×3 次） |
| **格式** | PNG（不需要透明） |

**AI 生成提示词：**

> seamless tileable dark dungeon stone floor texture, scattered tiny bone fragments in cracks between stones, dark grey stone bricks with worn surfaces, cold blue-grey undertone, gothic horror atmosphere, top-down view, perfectly seamless tiling edges, high detail

---

### 6. wall.png — 石墙纹理 ⭐⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/environment/wall.png` |
| **尺寸** | 256×256 px |
| **外观描述** | 四方连续（seamless tile）粗糙石壁表面，深灰偏棕，有苔痕湿渍和嵌入的骨片，边缘有火把碳痕 |
| **对应节点** | `scenes/main.tscn` → 四面墙壁需加 `Sprite2D` 子节点 |
| **墙壁尺寸** | 水平墙 1920×32 px（横向拉伸）；垂直墙 32×1080 px（纵向拉伸） |
| **格式** | PNG（不需要透明） |

**AI 生成提示词：**

> seamless tileable dark stone wall texture, rough uneven surface, moss stains and damp patches, embedded small bone fragments, gothic dungeon wall, dark grey-brown color, torch soot marks near edges, perfectly seamless tiling, high detail

---

## 四、UI 元素（ui/）

---

### 7. card_bg.png — 升级卡片背景 ⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/ui/card_bg.png` |
| **尺寸** | 220×300 px |
| **外观描述** | 暗色羊皮纸 / 骨板风格面板，边缘有骨框装饰纹理，四角镶嵌暗色金属铆钉，背景半透明深褐色 |
| **对应代码** | `scripts/ui/upgrade_select.gd` → `_build_card()` 中的 Panel 样式 |
| **格式** | PNG（需透明背景用于边缘装饰） |

**AI 生成提示词：**

> dark fantasy UI card panel, bone-framed ornate border, aged parchment center area, dark metal rivets at four corners, gothic ornament details, dark brown and bone-white color scheme, transparent background, rectangular 220x300

---

### 8. hp_bar_fill.png — HP 条填充纹理 ⭐

| 属性 | 值 |
|------|-----|
| **文件路径** | `assets/ui/hp_bar_fill.png` |
| **尺寸** | 32×16 px |
| **外观描述** | 横向渐变条，左端骨白色（满血），右端暗红（空血），中间自然过渡，表面有细微骨纹理 |
| **对应节点** | `scenes/ui/hud.tscn` → `HUD/HPBar` ProgressBar 的 stylebox |

**AI 生成提示词：**

> horizontal health bar fill texture, bone-white on the left fading to dark crimson red on the right, subtle bone texture overlay, 32x16 pixels, gothic dark fantasy style

---

## 五、无需图片的项

以下元素保持程序化绘制即可，不需要图片资源：

| 元素 | 原因 |
|------|------|
| 四面墙壁（备选） | `wall.gd` 的 `_draw()` 灰色矩形 + 边框对于石砖墙已经够用；wall.png 是可选增强 |
| HP 条背景 | Godot `ProgressBar` 的 `theme_override` 配合 `StyleBoxFlat` 即可 |
| 波次文字 | Godot `Label` 原生渲染 |
| 暂停菜单面板 | Godot `Panel` + `StyleBoxFlat` 即可 |
| 胜利/失败文字 | Godot `Label` 原生渲染 |

---

## 六、推荐生成优先级

按画面视觉影响从大到小排列：

| 优先级 | 图片 | 理由 |
|--------|------|------|
| 1 | `player.png` | 主角，玩家始终盯着看 |
| 2 | `floor.png` | 整屏背景，决定氛围基调 |
| 3 | `ghoul.png` | 唯一敌人类型，大量出现 |
| 4 | `bone_spike.png` | 频繁发射，攻击反馈核心 |
| 5 | `wall.png` | 可选 — 当前 `_draw()` 灰墙尚可 |
| 6 | `card_bg.png` | 升级界面偶尔出现 |
| 7 | `bone_fragment.png` | 小物件，锦上添花 |
| 8 | `hp_bar_fill.png` | 纯装饰 |

---

## 七、集成说明

图片放入 `assets/` 后，还需少量代码/场景调整才能生效。主要包括：

1. **Player / Ghoul** — 在 `.tscn` 中给已存在的 `Sprite2D` 节点设置 `texture` 属性
2. **Bone Spike** — 在 `projectile.tscn` 中新增 `Sprite2D` 子节点
3. **Bone Fragment** — 修改 `ghoul.gd` 的 `_drop_bone_fragment()`，用 `Sprite2D` 替代 `Polygon2D`
4. **Floor** — 将 `main.tscn` 的 `Background` 从 `ColorRect` 改为 `TextureRect`
5. **Walls** — 给四面墙壁各加 `Sprite2D` 子节点（或用 `wall.gd` 的 `_draw()` 替代）
6. **UI** — 设置 `theme_override` 引用图片

生成好图片后告诉我，我会一次性完成所有集成。
