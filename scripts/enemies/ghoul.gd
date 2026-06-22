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
		if has_node("Sprite2D"):
			$Sprite2D.modulate = Color(0.8, 0.2, 0.2)

func _physics_process(_delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if player:
		var direction := (player.global_position - global_position).normalized()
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
	# 掉落一个小的白色方形表示骨头碎片
	var fragment := Polygon2D.new()
	fragment.polygon = PackedVector2Array([
		Vector2(-3, -3), Vector2(3, -3), Vector2(3, 3), Vector2(-3, 3)
	])
	fragment.color = Color(0.9, 0.85, 0.7)
	fragment.global_position = global_position
	get_tree().current_scene.add_child(fragment)

	# tween 必须挂在 fragment 上，因为 ghoul 即将被 queue_free
	var tween := fragment.create_tween()
	tween.tween_property(fragment, "modulate:a", 0.0, 2.0)
	tween.finished.connect(fragment.queue_free)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
