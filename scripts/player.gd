# scripts/player.gd
extends CharacterBody2D

## 移动速度
@export var speed: float = 300.0
## 最大生命值
@export var max_hp: float = 100.0
## 当前生命值
@export var hp: float = 100.0

signal hp_changed(new_hp: float)

func _ready() -> void:
	assert(max_hp > 0, "max_hp must be positive")
	add_to_group("player")
	_set_hp(max_hp)

func _physics_process(_delta: float) -> void:
	# 只在 PLAYING 状态允许移动
	# 注：非 PLAYING 状态 get_tree().paused 已设 true，_physics_process 通常不会执行，
	# 但保留此检查作为安全兜底，防止未来状态机变更导致意外移动。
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
	assert(amount >= 0, "damage amount must be non-negative")
	if hp <= 0:
		return
	_set_hp(hp - amount)
	if hp <= 0:
		die()

func die() -> void:
	GameManager.change_state(GameManager.GameState.GAME_OVER)

func heal(amount: float) -> void:
	if hp <= 0:
		return  # 已死亡，不接受治疗
	_set_hp(min(hp + amount, max_hp))

## 更新 HP 值并发射 hp_changed 信号
func _set_hp(value: float) -> void:
	var clamped := clampf(value, 0, max_hp)
	if clamped == hp:
		return
	hp = clamped
	hp_changed.emit(hp)
