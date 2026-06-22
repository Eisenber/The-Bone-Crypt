# scripts/systems/upgrade_manager.gd
extends Node

## 升级等级记录 { "upgrade_id": current_level }
var upgrade_levels: Dictionary = {}

signal upgrade_applied(upgrade_id: String)

## 升级定义
const UPGRADES: Array[Dictionary] = [
	{
		"id": "pierce_damage",
		"name": "穿刺强化",
		"description": "骨刺伤害 +10",
		"icon": "🔪",
		"category": "bone_spike",
		"max_level": 5
	},
	{
		"id": "fire_rate",
		"name": "射速提升",
		"description": "发射间隔 -15%",
		"icon": "🔪",
		"category": "bone_spike",
		"max_level": 5
	},
	{
		"id": "multi_spike",
		"name": "多重骨刺",
		"description": "+1 根骨刺同时发射",
		"icon": "🔪",
		"category": "bone_spike",
		"max_level": 3
	},
	{
		"id": "move_speed",
		"name": "移速提升",
		"description": "移动速度 +8%",
		"icon": "👣",
		"category": "movement",
		"max_level": 5
	},
	{
		"id": "max_hp",
		"name": "骨质强化",
		"description": "最大生命值 +25，并恢复等量 HP",
		"icon": "❤️",
		"category": "survival",
		"max_level": 5
	},
]

func get_available_upgrades() -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for def in UPGRADES:
		var current_lv: int = upgrade_levels.get(def["id"], 0)
		if current_lv < def["max_level"]:
			available.append(def)
	return available

func pick_random_upgrades(count: int = 3) -> Array[Dictionary]:
	var available := get_available_upgrades()
	available.shuffle()
	return available.slice(0, min(count, available.size()))

func get_level(upgrade_id: String) -> int:
	return upgrade_levels.get(upgrade_id, 0)

func apply_upgrade(upgrade_id: String, player: Node) -> void:
	var current: int = upgrade_levels.get(upgrade_id, 0)
	var def := _find_def(upgrade_id)
	if def.is_empty() or current >= def["max_level"]:
		return

	upgrade_levels[upgrade_id] = current + 1

	var auto_attack := player.get_node_or_null("AutoAttack") as Node

	match upgrade_id:
		"pierce_damage":
			if auto_attack: auto_attack.damage += 10
		"fire_rate":
			if auto_attack: auto_attack.fire_rate = max(0.1, auto_attack.fire_rate * 0.85)
		"multi_spike":
			if auto_attack: auto_attack.spike_count += 1
		"move_speed":
			player.speed *= 1.08
		"max_hp":
			player.max_hp += 25
			player.hp = min(player.hp + 25, player.max_hp)

	upgrade_applied.emit(upgrade_id)

func _find_def(upgrade_id: String) -> Dictionary:
	for def in UPGRADES:
		if def["id"] == upgrade_id:
			return def
	return {}

func reset_upgrades() -> void:
	upgrade_levels.clear()
