# scripts/main.gd
extends Node2D

@export var player_scene: PackedScene

var player: CharacterBody2D

func _ready() -> void:
	_spawn_player()
	# WaveManager will be added in Task 8; call will be:
	# WaveManager.start_wave(1)

func _spawn_player() -> void:
	var spawn_pos := Vector2(960, 540)
	if has_node("PlayerSpawn"):
		spawn_pos = $PlayerSpawn.global_position

	player = player_scene.instantiate()
	player.global_position = spawn_pos
	add_child(player)

func get_player() -> CharacterBody2D:
	return player
