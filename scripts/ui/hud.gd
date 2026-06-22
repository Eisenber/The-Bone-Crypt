# scripts/ui/hud.gd
extends CanvasLayer

@onready var hp_bar: ProgressBar = $HPBar
@onready var hp_label: Label = $HPBar/HPText
@onready var wave_label: Label = $WaveLabel

var player: Node

func _ready() -> void:
	GameManager.wave_changed.connect(_update_wave_display)
	# 初始显示
	_update_wave_display(GameManager.current_wave)

func _process(_delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player")
		return

	hp_bar.max_value = player.max_hp
	hp_bar.value = player.hp
	hp_label.text = "HP: %d / %d" % [player.hp, player.max_hp]

func _update_wave_display(wave: int) -> void:
	wave_label.text = "波次: %d / %d" % [wave, GameManager.total_waves]
