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
