# scripts/projectile.gd
extends Area2D

@export var speed: float = 500.0
@export var damage: float = 20.0
@export var pierce_count: int = 1  # 穿透数，每命中一个敌人 -1

var direction: Vector2 = Vector2.RIGHT
var enemies_hit: Array[Node2D] = []  # 已命中的敌人，防止重复命中

func _ready() -> void:
	# 超出射程后自动销毁
	var lifetime: float = 0.8
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation = direction.angle()

## 设置追踪目标，计算发射方向
func set_target(target: Node2D) -> void:
	direction = (target.global_position - global_position).normalized()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("enemies"):
		return
	if enemies_hit.has(body):
		return

	enemies_hit.append(body)
	body.take_damage(damage)

	pierce_count -= 1
	if pierce_count <= 0:
		queue_free()
