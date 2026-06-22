# scripts/ui/game_over.gd
extends CanvasLayer

@onready var title_label: Label = $Panel/VBoxContainer/Title
@onready var subtitle_label: Label = $Panel/VBoxContainer/Subtitle

func _ready() -> void:
	hide()
	GameManager.state_changed.connect(_on_state_changed)

func _on_state_changed(new_state: GameManager.GameState) -> void:
	match new_state:
		GameManager.GameState.GAME_OVER:
			title_label.text = "你倒在了黑暗中..."
			subtitle_label.text = "白骨散落，意识消散。\n第 %d 波" % GameManager.current_wave
			show()
		GameManager.GameState.VICTORY:
			title_label.text = "墓室已清！"
			subtitle_label.text = "前方是更深的黑暗，但你已经证明了自己的力量。\n通往下一层的楼梯出现了..."
			show()
		_:
			hide()

func _on_restart_pressed() -> void:
	UpgradeManager.reset_upgrades()
	GameManager.reset_game()
