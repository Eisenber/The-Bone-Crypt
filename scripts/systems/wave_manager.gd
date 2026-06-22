# scripts/systems/wave_manager.gd
extends Node

@export var ghoul_scene: PackedScene = preload("res://scenes/enemies/ghoul.tscn")

var enemies_alive: int = 0
var wave_active: bool = false
var enemies_to_spawn: int = 0
var enemies_spawned: int = 0
var spawn_timer: float = 0.0
var spawn_interval: float = 1.2

signal wave_completed(wave: int)
signal all_waves_completed()

func _ready() -> void:
	wave_completed.connect(_on_wave_completed)
	all_waves_completed.connect(_on_all_waves_completed)

func start_wave(wave: int) -> void:
	wave_active = true
	enemies_to_spawn = _get_enemy_count(wave)
	enemies_spawned = 0
	enemies_alive = enemies_to_spawn
	spawn_timer = 0.0

	# 第 6 波是 BOSS 波
	if wave == GameManager.total_waves:
		_spawn_boss()
		enemies_to_spawn = 1
		enemies_spawned = 1
		enemies_alive = 1

func _get_enemy_count(wave: int) -> int:
	match wave:
		1: return 5
		2: return 8
		3: return 10
		4: return 12
		5: return 15
		_: return 1  # Boss 波

func _spawn_boss() -> void:
	var enemy := ghoul_scene.instantiate()
	enemy.is_elite = true
	var viewport_size := get_viewport().get_visible_rect().size
	enemy.global_position = _random_edge_position(viewport_size)
	get_tree().current_scene.add_child(enemy)

func _process(delta: float) -> void:
	if not wave_active:
		return
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return

	# 第 6 波只等 BOSS 被击杀
	if GameManager.current_wave == GameManager.total_waves:
		return

	spawn_timer -= delta
	if spawn_timer <= 0 and enemies_spawned < enemies_to_spawn:
		_spawn_enemy()
		spawn_timer = spawn_interval
		enemies_spawned += 1

func _spawn_enemy() -> void:
	var enemy := ghoul_scene.instantiate()
	var viewport_size := get_viewport().get_visible_rect().size
	enemy.global_position = _random_edge_position(viewport_size)
	get_tree().current_scene.add_child(enemy)

func _random_edge_position(size: Vector2) -> Vector2:
	var margin: float = 50.0
	var side := randi() % 4
	match side:
		0: return Vector2(randf_range(-margin, size.x + margin), -margin)
		1: return Vector2(randf_range(-margin, size.x + margin), size.y + margin)
		2: return Vector2(-margin, randf_range(-margin, size.y + margin))
		_: return Vector2(size.x + margin, randf_range(-margin, size.y + margin))

func on_enemy_killed() -> void:
	enemies_alive -= 1
	if enemies_alive <= 0 and enemies_spawned >= enemies_to_spawn:
		wave_active = false
		wave_completed.emit(GameManager.current_wave)

func _on_wave_completed(wave: int) -> void:
	if wave >= GameManager.total_waves:
		all_waves_completed.emit()
	else:
		GameManager.next_wave()
		GameManager.change_state(GameManager.GameState.UPGRADING)

func _on_all_waves_completed() -> void:
	GameManager.change_state(GameManager.GameState.VICTORY)
