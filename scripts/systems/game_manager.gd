# scripts/systems/game_manager.gd
extends Node

## 游戏状态枚举
enum GameState {
	PLAYING,    # 正常游玩
	UPGRADING,  # 选择升级中
	PAUSED,     # 暂停
	GAME_OVER,  # 失败
	VICTORY     # 胜利
}

var current_state: GameState = GameState.PLAYING
var current_wave: int = 1
var total_waves: int = 6

signal state_changed(new_state: GameState)
signal wave_changed(wave: int)

func change_state(new_state: GameState) -> void:
	current_state = new_state
	state_changed.emit(new_state)

	match new_state:
		GameState.PLAYING:
			get_tree().paused = false
		GameState.PAUSED:
			get_tree().paused = true
		GameState.UPGRADING:
			get_tree().paused = true
		GameState.GAME_OVER:
			get_tree().paused = true
		GameState.VICTORY:
			get_tree().paused = true

func next_wave() -> void:
	current_wave += 1
	wave_changed.emit(current_wave)

func reset_game() -> void:
	current_wave = 1
	current_state = GameState.PLAYING
	get_tree().paused = false
	get_tree().reload_current_scene()
