# scripts/ui/upgrade_select.gd
extends CanvasLayer

var selected_upgrades: Array[Dictionary] = []
var player: Node

const CARD_BG := preload("res://assets/ui/card_bg.png")

signal upgrade_chosen(upgrade_id: String)

func _ready() -> void:
	hide()
	GameManager.state_changed.connect(_on_state_changed)

func _on_state_changed(new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.UPGRADING:
		show_upgrades()
	else:
		hide()

func show_upgrades() -> void:
	player = get_tree().get_first_node_in_group("player")
	selected_upgrades = UpgradeManager.pick_random_upgrades(3)

	if selected_upgrades.is_empty():
		# 所有升级已满级，直接继续
		WaveManager.start_wave(GameManager.current_wave)
		GameManager.change_state(GameManager.GameState.PLAYING)
		return

	_create_cards()
	show()

func _create_cards() -> void:
	# 清除旧卡片
	for child in $Cards.get_children():
		child.queue_free()

	var card_width: int = 200
	var card_spacing: int = 40
	var count := selected_upgrades.size()
	var start_x := -((count - 1) * (card_width + card_spacing)) / 2.0

	for i in range(count):
		var def := selected_upgrades[i]
		var card := _build_card(def, i, start_x + i * (card_width + card_spacing))
		$Cards.add_child(card)

func _build_card(def: Dictionary, _index: int, x_pos: float) -> Control:
	var card := Panel.new()
	card.custom_minimum_size = Vector2(200, 280)
	card.position = Vector2(x_pos + 960 - 100, 540 - 140)

	# 设置卡片背景纹理
	var stylebox := StyleBoxTexture.new()
	stylebox.texture = CARD_BG
	stylebox.texture_margin_left = 16
	stylebox.texture_margin_right = 16
	stylebox.texture_margin_top = 16
	stylebox.texture_margin_bottom = 16
	card.add_theme_stylebox_override("panel", stylebox)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER

	var icon_label := Label.new()
	icon_label.text = def["icon"]
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_label.add_theme_font_size_override("font_size", 48)

	var name_label := Label.new()
	name_label.text = def["name"]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 20)

	var desc_label := Label.new()
	desc_label.text = def["description"]
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 14)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD

	var level_label := Label.new()
	var current_lv: int = UpgradeManager.get_level(def["id"])
	level_label.text = "Lv.%d / %d" % [current_lv, def["max_level"]]
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 12)

	vbox.add_child(icon_label)
	vbox.add_child(name_label)
	vbox.add_child(desc_label)
	vbox.add_child(level_label)

	card.add_child(vbox)

	# 点击事件
	card.gui_input.connect(_on_card_clicked.bind(def["id"]))
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	return card

func _on_card_clicked(event: InputEvent, upgrade_id: String) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			UpgradeManager.apply_upgrade(upgrade_id, player)
			upgrade_chosen.emit(upgrade_id)
			hide()
			# 开始下一波
			WaveManager.start_wave(GameManager.current_wave)
			GameManager.change_state(GameManager.GameState.PLAYING)
