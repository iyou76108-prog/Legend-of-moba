extends CanvasLayer

signal move_changed(value: Vector2)
signal ability_pressed(slot: int)
signal attack_pressed

const JoystickScript = preload("res://scripts/ui/virtual_joystick.gd")

var health_label: Label
var gold_label: Label
var status_label: Label

func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	health_label = Label.new()
	health_label.position = Vector2(26.0, 22.0)
	health_label.add_theme_font_size_override("font_size", 25)
	health_label.add_theme_color_override("font_color", Color(0.94, 0.97, 0.90))
	root.add_child(health_label)

	gold_label = Label.new()
	gold_label.position = Vector2(28.0, 58.0)
	gold_label.add_theme_font_size_override("font_size", 21)
	gold_label.add_theme_color_override("font_color", Color(1.0, 0.83, 0.35))
	gold_label.text = "◆ 600"
	root.add_child(gold_label)

	status_label = Label.new()
	status_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	status_label.position = Vector2(0.0, 19.0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color(0.85, 0.92, 0.88, 0.86))
	status_label.text = "LEGEND OF MOBA  •  EARLY PLAYABLE BUILD"
	root.add_child(status_label)

	var minimap := Panel.new()
	minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimap.position = Vector2(-196.0, 20.0)
	minimap.size = Vector2(174.0, 124.0)
	var mini_label := Label.new()
	mini_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mini_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mini_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mini_label.text = "MINIMAP\nTOP  •  MID  •  BOT"
	mini_label.add_theme_font_size_override("font_size", 16)
	minimap.add_child(mini_label)
	root.add_child(minimap)

	var joystick := JoystickScript.new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(24.0, -224.0)
	joystick.size = Vector2(200.0, 200.0)
	joystick.vector_changed.connect(func(value: Vector2) -> void: move_changed.emit(value))
	root.add_child(joystick)

	var attack_button := _make_button(root, "ATTACK", Vector2(-432.0, -110.0), Vector2(104.0, 86.0))
	attack_button.pressed.connect(func() -> void: attack_pressed.emit())

	var labels := ["Q", "W", "E", "R"]
	for i in range(4):
		var slot := i
		var button := _make_button(root, labels[i], Vector2(-316.0 + float(i) * 78.0, -100.0), Vector2(70.0, 70.0))
		button.pressed.connect(func() -> void: ability_pressed.emit(slot))

	var hint := Label.new()
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.position = Vector2(0.0, -22.0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.92, 0.94, 0.88, 0.68))
	hint.text = "Desktop: WASD / arrows • Q W E R • SPACE"
	root.add_child(hint)

func _make_button(parent: Control, text_value: String, offset: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text_value
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.position = offset
	button.size = button_size
	button.add_theme_font_size_override("font_size", 21)
	button.add_theme_color_override("font_color", Color(0.97, 0.98, 0.92))
	parent.add_child(button)
	return button

func update_stats(current_health: float, maximum_health: float, gold: int, cooldown_text: String = "") -> void:
	if is_instance_valid(health_label):
		health_label.text = "❤  %d / %d" % [roundi(current_health), roundi(maximum_health)]
	if is_instance_valid(gold_label):
		gold_label.text = "◆  %d" % gold
	if is_instance_valid(status_label) and not cooldown_text.is_empty():
		status_label.text = "LEGEND OF MOBA  •  " + cooldown_text
