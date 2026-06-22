# scripts/auto_attack.gd
extends Node2D

@export var projectile_scene: PackedScene = preload("res://scenes/projectile.tscn")
@export var fire_rate: float = 1.2      # 发射间隔（秒）
@export var damage: float = 20.0
@export var attack_range: float = 300.0
@export var spike_count: int = 3        # 每次发射的骨刺数量
@export var pierce: int = 1

var fire_timer: float = 0.0

func _process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return

	fire_timer -= delta
	if fire_timer <= 0:
		fire_timer = fire_rate
		var target := _find_nearest_enemy()
		if target:
			_fire_volley(target)

func _find_nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist: float = attack_range + 0.1  # <= 包含边界

	for enemy in enemies:
		var dist := global_position.distance_to(enemy.global_position)
		if dist <= nearest_dist:
			nearest_dist = dist
			nearest = enemy

	return nearest

func _fire_volley(target: Node2D) -> void:
	if not projectile_scene:
		return  # 防止未配置时的空引用崩溃

	var base_dir := (target.global_position - global_position).normalized()

	for i in range(spike_count):
		var projectile := projectile_scene.instantiate()
		projectile.global_position = global_position
		projectile.damage = damage
		projectile.pierce_count = pierce
		# 多根骨刺微微分散角度
		var spread := (i - (spike_count - 1) / 2.0) * 0.15
		projectile.direction = base_dir.rotated(spread)
		get_tree().current_scene.add_child(projectile)
