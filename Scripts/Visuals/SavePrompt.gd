extends CanvasLayer
class_name SavePrompt
## Shown when Play is pressed and a save exists: Continue keeps the progress, New Game wipes it.
## Esc closes the prompt.

signal chosen(new_game: bool)
signal cancelled

const THEME := preload("res://Themes/PixelTheme.tres")
const ACCENT := Color(0.616, 1.0, 0.541)
const TEXT_COLOR := Color(1.0, 0.95, 0.8)
const BEST_COLOR := Color(1.0, 0.85, 0.3)  # the end screen's best-wave gold

var _done := false


func _ready() -> void:
	layer = 60  # over the title screen's fade and flash
	_build()


func _unhandled_input(event: InputEvent) -> void:
	if _done or not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	_done = true
	cancelled.emit()
	queue_free()


func _on_continue() -> void:
	if _done:
		return
	_done = true
	chosen.emit(false)
	queue_free()


func _on_new_game() -> void:
	if _done:
		return
	_done = true
	chosen.emit(true)
	queue_free()


func _build() -> void:
	var root := Control.new()
	root.theme = THEME
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	# dim the title screen behind the panel (also blocks clicks on it)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.16)
	style.set_border_width_all(4)
	style.border_color = ACCENT
	style.set_content_margin_all(32)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	box.add_child(_make_label("SAVED GAME", 48, ACCENT))
	box.add_child(_make_summary())

	var resume := _make_button("Continue")
	resume.set_meta("ui_sound", "start")
	resume.pressed.connect(_on_continue)
	box.add_child(resume)

	var new_game := _make_button("New Game")
	new_game.theme_type_variation = &"SilverButton"
	new_game.set_meta("ui_sound", "start")
	new_game.pressed.connect(_on_new_game)
	box.add_child(new_game)

	# pop in, like the end screen panel
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.9, 0.9)
	var tween := panel.create_tween().set_parallel(true)
	tween.tween_property(panel, "modulate:a", 1.0, 0.15)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	panel.resized.connect(func() -> void: panel.pivot_offset = panel.size / 2.0)


# what the save holds: last run's wave, the all-time best, skill levels and unlocks
func _make_summary() -> Control:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)

	var last := "Last run: wave %d" % GameData.last_wave if GameData.last_wave > 0 else "Last run: not started"
	rows.add_child(_make_label(last, 20, BEST_COLOR))
	if GameData.best_wave > 0:
		rows.add_child(_make_label("All-time best: wave %d" % GameData.best_wave, 16, TEXT_COLOR))

	var levels := 0
	for level in GameData.skill_levels.values():
		levels += int(level)
	rows.add_child(_make_label("Skill levels: %d" % levels, 16, TEXT_COLOR))

	var unlocks: Array[String] = []
	if GameData.bomb_unlocked:
		unlocks.append("Bomb")
	if GameData.knockback_unlocked:
		unlocks.append("Knockback")
	if not unlocks.is_empty():
		rows.add_child(_make_label("Unlocked: " + ", ".join(unlocks), 16, TEXT_COLOR))
	return rows


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	return label


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(280.0, 56.0)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 28)
	return button
