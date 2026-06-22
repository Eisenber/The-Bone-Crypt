# scripts/ui/pause_menu.gd
extends CanvasLayer

func _ready() -> void:
	hide()
	GameManager.state_changed.connect(_on_state_changed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if GameManager.current_state == GameManager.GameState.PLAYING:
			GameManager.change_state(GameManager.GameState.PAUSED)
		elif GameManager.current_state == GameManager.GameState.PAUSED:
			GameManager.change_state(GameManager.GameState.PLAYING)

func _on_state_changed(new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.PAUSED:
		show()
	else:
		hide()

func _on_resume_pressed() -> void:
	GameManager.change_state(GameManager.GameState.PLAYING)

func _on_restart_pressed() -> void:
	UpgradeManager.reset_upgrades()
	GameManager.reset_game()

func _on_quit_pressed() -> void:
	get_tree().quit()
