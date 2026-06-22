# 图片集成状态报告

**日期：** 2026-06-22
**项目：** 白骨地宫 (Bone Catacomb)

---

## 📁 目录结构（已完成 ✅）

```
assets/
├── sprites/
│   ├── player.png          ✅ 128×128 RGBA  14 KB
│   ├── ghoul.png           ✅ 128×128 RGBA  17 KB
│   ├── bone_spike.png      ⚠️ 64×16  RGBA   1 KB  (颜色抠图，alpha 最大 206/255)
│   └── bone_fragment.png   ⚠️ 24×24  RGBA   0.4 KB (颜色抠图，alpha 最大 250/255)
├── environment/
│   ├── floor.png           ✅ 512×512 RGB  479 KB
│   └── wall.png            ✅ 256×256 RGB  119 KB
└── ui/
    ├── card_bg.png         ✅ 220×300 RGBA 129 KB
    └── hp_bar_fill.png     ✅ 32×16  RGBA   1 KB
```

## 🔧 代码/场景集成（已完成 ✅）

| # | 文件 | 变更 |
|---|------|------|
| 1 | `scenes/player.tscn` | 添加 `player.png` 纹理到 Sprite2D，load_steps=5 |
| 2 | `scripts/player.gd` | 移除 `_draw()` 程序化绘制 |
| 3 | `scenes/enemies/ghoul.tscn` | 添加 `ghoul.png` 纹理到 Sprite2D，load_steps=5 |
| 4 | `scripts/enemies/ghoul.gd` | 移除 `_draw()`；`_drop_bone_fragment()` 改用 Sprite2D |
| 5 | `scenes/projectile.tscn` | 新增 Sprite2D 子节点 + `bone_spike.png`，load_steps=5 |
| 6 | `scripts/projectile.gd` | 移除 `_draw()` 和 `queue_redraw()` |
| 7 | `scenes/main.tscn` | Background 从 ColorRect 改为 TextureRect + `floor.png`，stretch_mode=Tile |
| 8 | `scripts/wall.gd` | 动态创建 Sprite2D + `wall.png` 纹理平铺，保留 `_draw()` 后备 |
| 9 | `scripts/ui/upgrade_select.gd` | 卡片 Panel 应用 `card_bg.png` StyleBoxTexture |
| 10 | `scripts/ui/hud.gd` | ProgressBar fill 应用 `hp_bar_fill.png` StyleBoxTexture |

## ⚠️ 待完成：bone_spike.png / bone_fragment.png AI 抠图

**问题：** 这两张的原图是白底（~RGB 245），骨白色 sprite 与背景颜色接近，颜色距离抠图导致部分半透明（alpha 未达 255）。

**需要做的事：**

```bash
# 1. 确认原图已就位
# 用户已将原始 1024×1024 的 bone_spike.png 和 bone_fragment.png 
# 重新放入 assets/sprites/

# 2. 运行 rembg AI 抠图（模型已安装，但 u2net.onnx 模型文件需下载）
python -c "
from PIL import Image
from rembg import remove
import numpy as np

for name, tw, th, pad in [('bone_spike.png',64,16,2), ('bone_fragment.png',24,24,1)]:
    img = Image.open(f'e:/demo/assets/sprites/{name}')
    # AI 抠图
    result = remove(img, alpha_matting=True,
                    alpha_matting_foreground_threshold=240,
                    alpha_matting_background_threshold=10,
                    alpha_matting_erode_size=4)
    # 裁切到内容
    a = np.array(result.getchannel('A'))
    rows = np.any(a > 30, axis=1)
    cols = np.any(a > 30, axis=0)
    if np.any(rows) and np.any(cols):
        y1 = max(0, np.argmax(rows) - pad)
        y2 = min(a.shape[0], len(rows) - np.argmax(rows[::-1]) + pad)
        x1 = max(0, np.argmax(cols) - pad)
        x2 = min(a.shape[1], len(cols) - np.argmax(cols[::-1]) + pad)
        result = result.crop((x1, y1, x2, y2))
    # 缩放
    result = result.resize((tw, th), Image.LANCZOS)
    result.save(f'e:/demo/assets/sprites/{name}', 'PNG')
    print(f'{name}: {result.size} {result.mode} done')
"
```

## 📋 Godot 打开后需要手动操作

1. **自动重新导入** — `.import` 文件已清除，Godot 会自动重新生成
2. **启用纹理平铺** — 在 Import 面板：
   - `assets/environment/floor.png` → 勾选 **Repeat** → Reimport
   - `assets/environment/wall.png` → 勾选 **Repeat** → Reimport

---

## 🟢 新会话快速启动指令

```
我已经放好了原图，帮我继续用rembg处理bone_spike.png和bone_fragment.png，然后完成最后的验证
```
