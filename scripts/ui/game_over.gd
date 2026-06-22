# scripts/ui/game_over.gd
extends CanvasLayer

var title_label: Label
var subtitle_label: Label

func _ready() -> void:
	title_label = get_node_or_null("Panel/VBoxContainer/Title") as Label
	subtitle_label = get_node_or_null("Panel/VBoxContainer/Subtitle") as Label

	if not title_label:
		push_error("GameOver: Title label not found at 'Panel/VBoxContainer/Title'")
	if not subtitle_label:
		push_error("GameOver: Subtitle label not found at 'Panel/VBoxContainer/Subtitle'")

	hide()
	GameManager.state_changed.connect(_on_state_changed)

func _on_state_changed(new_state: GameManager.GameState) -> void:
	match new_state:
		GameManager.GameState.GAME_OVER:
			if title_label:
				title_label.text = "你倒在了黑暗中..."
			if subtitle_label:
				subtitle_label.text = "白骨散落，意识消散。\n第 %d 波" % GameManager.current_wave
			show()
		GameManager.GameState.VICTORY:
			if title_label:
				title_label.text = "墓室已清！"
			if subtitle_label:
				subtitle_label.text = "前方是更深的黑暗，但你已经证明了自己的力量。\n通往下一层的楼梯出现了..."
			show()
		_:
			hide()

func _on_restart_pressed() -> void:
	UpgradeManager.reset_upgrades()
	GameManager.reset_game()
