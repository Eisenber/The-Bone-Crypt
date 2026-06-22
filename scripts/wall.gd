# scripts/wall.gd
extends StaticBody2D

@export var wall_width: float = 1920.0
@export var wall_height: float = 32.0

func _ready() -> void:
	# 创建 Sprite2D 子节点显示墙壁纹理
	var sprite := Sprite2D.new()
	sprite.name = "WallSprite"
	sprite.texture = preload("res://assets/environment/wall.png")
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, wall_width, wall_height)
	sprite.centered = true
	add_child(sprite)

	queue_redraw()

func _draw() -> void:
	# 保留绘制作为纹理加载失败时的后备方案
	var half_w := wall_width / 2.0
	var half_h := wall_height / 2.0
	var rect := Rect2(-half_w, -half_h, wall_width, wall_height)
	# 石质墙壁填充
	draw_rect(rect, Color(0.18, 0.16, 0.14))
	# 边缘高光（模拟石砖边缘）
	draw_rect(rect, Color(0.25, 0.22, 0.18), false, 2.0)
