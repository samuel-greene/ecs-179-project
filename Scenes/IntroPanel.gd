extends PanelContainer
## Emergency alert shown before the first battle of a save. Styled like the end screen:
## dimmed battle, navy panel with a red alarm border and a big green button.

signal started

const THEME := preload("res://Themes/PixelTheme.tres")
const PANEL_COLOR := Color(0.07, 0.08, 0.16)
const ALERT_COLOR := Color(1.0, 0.35, 0.35)
const TEXT_COLOR := Color(1.0, 0.95, 0.8)
const HINT_COLOR := Color(0.75, 0.78, 0.9)

@onready var _box: VBoxContainer = $Content/VBoxContainer
@onready var _title: Label = $Content/VBoxContainer/Title
@onready var _story: Label = $Content/VBoxContainer/StoryText
@onready var _button: Button = $Content/VBoxContainer/StartButton

var _panel: PanelContainer
var _done := false


func _ready() -> void:
	# only the first battle of a save gets the alert; after that the battle starts right away
	if GameData.intro_seen:
		hide()
		_begin.call_deferred()
		return

	theme = THEME
	_build()
	_play_intro()


# space or enter also clicks through
func _unhandled_input(event: InputEvent) -> void:
	if visible and not _done and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_on_start_button_pressed()


func _on_start_button_pressed() -> void:
	if _done:
		return
	_done = true
	GameData.intro_seen = true
	GameData.save_progress()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	hide()
	_begin()


func _begin() -> void:
	started.emit()


func _build() -> void:
	# dims the battle behind the alert and blocks clicks on it
	var dim := StyleBoxFlat.new()
	dim.bg_color = Color(0.0, 0.0, 0.0, 0.65)
	add_theme_stylebox_override("panel", dim)

	# the scene's VBox moves into a centered navy panel
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Content.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_border_width_all(4)
	style.border_color = ALERT_COLOR
	style.set_content_margin_all(36)
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	_box.reparent(_panel, false)
	_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_box.custom_minimum_size = Vector2(720.0, 0.0)
	_box.add_theme_constant_override("separation", 22)
	if _box.has_node("HSeparator"):
		_box.get_node("HSeparator").hide()

	_title.text = "! EMERGENCY ALERT !"
	_style_label(_title, 48, ALERT_COLOR)

	_story.text = "Aliens have landed in the neighborhood!\n\nPlace your defenders around the house,\nthen hold off every wave to save your home."
	_style_label(_story, 22, TEXT_COLOR)
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_button.text = "DEFEND YOUR HOME"
	_button.custom_minimum_size = Vector2(380.0, 64.0)
	_button.add_theme_font_size_override("font_size", 28)
	_button.set_meta("ui_sound", "start")
	_button.focus_mode = Control.FOCUS_NONE

	var hint := Label.new()
	hint.text = "or press Space"
	_style_label(hint, 14, HINT_COLOR)
	_box.add_child(hint)


func _style_label(label: Label, font_size: int, color: Color) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)


func _play_intro() -> void:
	# fades in, the title blinks like an alarm and the button pulses like Begin Game
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)

	var blink := _title.create_tween().set_loops()
	blink.tween_property(_title, "modulate:a", 0.45, 0.45).set_delay(0.35)
	blink.tween_property(_title, "modulate:a", 1.0, 0.1)

	await get_tree().process_frame  # wait for layout so the pivot is centered
	_button.pivot_offset = _button.size / 2.0
	var pulse := _button.create_tween().set_loops()
	pulse.tween_property(_button, "scale", Vector2(1.06, 1.06), 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(_button, "scale", Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
