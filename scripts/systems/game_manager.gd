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

## 切换游戏状态。若新状态与当前相同则不触发信号。
func change_state(new_state: GameState) -> void:
	if current_state == new_state:
		return

	current_state = new_state
	get_tree().paused = (new_state != GameState.PLAYING)
	state_changed.emit(new_state)

## 推进到下一波。达到最大波次后不再递增。
func next_wave() -> void:
	if current_wave >= total_waves:
		return
	current_wave += 1
	wave_changed.emit(current_wave)

## 重置整局游戏：回退波次、解除暂停、重载场景。
func reset_game() -> void:
	current_wave = 1
	if get_tree().current_scene:
		get_tree().reload_current_scene()
	change_state(GameState.PLAYING)
