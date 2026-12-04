extends CanvasLayer
class_name PauseMenu
## Esc pauses the battle and shows the cursor, with buttons to resume or leave for the shop.

const THEME := preload("res://Themes/PixelTheme.tres")
const ACCENT := Color(0.55, 0.95, 1.0)

var _root: Control
var _leaving := false


func _ready() -> void:
	layer = 40  # under the end screen
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_root.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or _leaving:
		return
	# the end screen has its own button, so Esc does nothing once it's up
	if get_tree().current_scene.has_node("EndScreen"):
		return
	get_viewport().set_input_as_handled()
	if _root.visible:
		_resume()
	else:
		_pause()


func _pause() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	UISounds.play("tab")
	_root.show()
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.12)


# MouseAttackZone hides the mouse again on its next frame
func _resume() -> void:
	_root.hide()
	get_tree().paused = false


func _leave() -> void:
	_leaving = true
	get_tree().paused = false
	Engine.time_scale = 1.0
	UISounds.stop_music()
	get_tree().change_scene_to_file("res://Scenes/Shop.tscn")


# never leave the next scene paused
func _exit_tree() -> void:
	get_tree().paused = false


func _build() -> void:
	_root = Control.new()
	_root.theme = THEME
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	# dim the battle behind the panel (also blocks clicks on it)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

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

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", ACCENT)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 6)
	box.add_child(title)

	var resume := _make_button("Resume")
	resume.pressed.connect(_resume)
	box.add_child(resume)

	var leave := _make_button("Quit to Shop")
	leave.theme_type_variation = &"SilverButton"
	leave.set_meta("ui_sound", "start")
	leave.pressed.connect(_leave)
	box.add_child(leave)


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(280.0, 56.0)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 28)
	return button
