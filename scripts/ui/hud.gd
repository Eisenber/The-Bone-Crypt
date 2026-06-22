# scripts/ui/hud.gd
extends CanvasLayer

const HP_FILL := preload("res://assets/ui/hp_bar_fill.png")

var hp_bar: ProgressBar
var hp_label: Label
var wave_label: Label
var player: Node

func _ready() -> void:
	# 手动查找节点，避免 @onready 在 Godot 4.6 中的潜在问题
	hp_bar = get_node_or_null("HPBar") as ProgressBar
	hp_label = get_node_or_null("HPBar/HPText") as Label
	wave_label = get_node_or_null("WaveLabel") as Label

	if not wave_label:
		push_error("HUD: WaveLabel node not found at path 'WaveLabel'")

	# 设置 HP 条填充纹理
	if hp_bar:
		var fill_style := StyleBoxTexture.new()
		fill_style.texture = HP_FILL
		fill_style.texture_margin_left = 2
		fill_style.texture_margin_right = 2
		fill_style.texture_margin_top = 2
		fill_style.texture_margin_bottom = 2
		hp_bar.add_theme_stylebox_override("fill", fill_style)

	GameManager.wave_changed.connect(_update_wave_display)
	_update_wave_display(GameManager.current_wave)

func _process(_delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player")
		if not player:
			return

	if hp_bar and hp_label:
		hp_bar.max_value = player.max_hp
		hp_bar.value = player.hp
		hp_label.text = "HP: %d / %d" % [player.hp, player.max_hp]

func _update_wave_display(wave: int) -> void:
	if wave_label:
		wave_label.text = "波次: %d / %d" % [wave, GameManager.total_waves]
