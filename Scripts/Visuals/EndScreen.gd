extends CanvasLayer
class_name EndScreen
## Result screen shown on victory or defeat: a slow-motion beat, then a panel
## slides in with the wave reached and the best score.

const THEME := preload("res://Themes/PixelTheme.tres")
const SLOW_SCALE := 0.25    # game speed during the beat
const SLOW_SECONDS := 0.7   # real seconds (not game seconds) the slow-mo lasts

var _victory := false
var _wave := 0
var _total := 0
var _is_new_best := false
var _button: Button


static func show_result(victory: bool, wave_reached: int, total_waves: int) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.current_scene == null or tree.current_scene.has_node("EndScreen"):
		return
	var screen := EndScreen.new()
	screen.name = "EndScreen"
	screen._victory = victory
	screen._wave = wave_reached
	screen._total = total_waves
	screen._is_new_best = GameData.record_wave(wave_reached)
	tree.current_scene.add_child(screen)


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	Engine.time_scale = SLOW_SCALE
	# (time, process_always, process_in_physics, ignore_time_scale)
	get_tree().create_timer(SLOW_SECONDS, true, false, true).timeout.connect(_show_panel)


# never leave the game stuck in slow motion
func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _show_panel() -> void:
	Engine.time_scale = 1.0
	var view := get_viewport().get_visible_rect().size
	var accent := Color(1.0, 0.85, 0.3) if _victory else Color(1.0, 0.35, 0.35)

	# dim the battle behind the panel (also blocks clicks on it)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	create_tween().tween_property(dim, "color:a", 0.6, 0.4)

	# holder is what slides in from the bottom
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.16)
	style.set_border_width_all(4)
	style.border_color = accent
	style.set_content_margin_all(32)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	box.add_child(_make_label("VICTORY" if _victory else "GAME OVER", 64, accent))

	var reached := "All %d waves cleared" % _total
	if not _victory:
		reached = "You reached wave %d of %d" % [_wave, _total]
	box.add_child(_make_label(reached, 24, Color.WHITE))

	var best_text := "Best: wave %d" % GameData.best_wave
	var best_color := Color(0.75, 0.78, 0.9)
	if _is_new_best:
		best_text = "NEW BEST: wave %d" % GameData.best_wave
		best_color = Color(1.0, 0.85, 0.3)
	var best := _make_label(best_text, 24, best_color)
	box.add_child(best)
	if _is_new_best:
		var pulse := best.create_tween().set_loops()
		pulse.tween_property(best, "modulate:a", 0.55, 0.5)
		pulse.tween_property(best, "modulate:a", 1.0, 0.5)

	_button = Button.new()
	_button.theme = THEME  # green pixel button, so it stands out from the dark panel
	_button.text = "Back to Shop"
	_button.custom_minimum_size = Vector2(240.0, 56.0)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.add_theme_font_size_override("font_size", 28)
	_button.set_meta("ui_sound", "start")
	_button.pressed.connect(_continue)
	box.add_child(_button)

	# slide in from below
	holder.position.y = view.y
	var slide := holder.create_tween()
	slide.tween_property(holder, "position:y", 0.0, 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	return label


func _continue() -> void:
	_button.disabled = true
	Engine.time_scale = 1.0
	UISounds.stop_music()
	get_tree().change_scene_to_file("res://Scenes/Shop.tscn")
