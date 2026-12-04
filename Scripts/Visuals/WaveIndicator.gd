extends Label

## Seconds between the "wave cleared" and "wave start" sounds, so they don't overlap
const START_SOUND_DELAY := 0.8

@export var spawner: WaveSpawner

@onready var _enemy_stats: Label = $EnemyStats

var _banner: Label
var _banner_tween: Tween


func _ready() -> void:
	spawner.wave_started.connect(_on_wave_started)
	spawner.wave_completed.connect(_on_wave_completed)
	spawner.all_waves_completed.connect(_show_completed)
	GameData.total_waves = spawner.waves.size()
	_make_banner()
	_show_wave(maxi(0, spawner.current_wave_index))


func _on_wave_started(index: int) -> void:
	_show_wave(index)
	if _run_over():
		return
	var delay := 0.1 if index == 0 else START_SOUND_DELAY
	get_tree().create_timer(delay, false).timeout.connect(UISounds.play.bind("wave_start"))
	# the banner lands with the sound, after "CLEARED" has slid away
	get_tree().create_timer(delay, false).timeout.connect(
		_play_banner.bind("WAVE %d" % (index + 1), Color(1.0, 0.9, 0.4), 0.6))


# the last wave gets the bigger "all cleared" sound instead
func _on_wave_completed(index: int) -> void:
	if _run_over():
		return
	if index < spawner.waves.size() - 1:
		UISounds.play("wave_cleared")
		var scraps := SkillTree.scraps_for_wave(index)
		_play_banner("CLEARED  +%d SCRAP%s" % [scraps, "" if scraps == 1 else "S"], Color(0.5, 1.0, 0.6), 0.35)


func _show_wave(index: int) -> void:
	text = "Wave %d / %d" % [index + 1, spawner.waves.size()]
	GameData.current_wave = index + 1
	GameData.record_last_wave(index + 1)  # shown on the title screen's Continue prompt
	_enemy_stats.text = "Enemy damage ×%.2f  |  Health ×%.2f" % [
		spawner.damage_multiplier(index), spawner.health_multiplier(index)
	]


func _show_completed() -> void:
	text = "All %d waves cleared" % spawner.waves.size()
	_enemy_stats.hide()
	UISounds.play("all_waves_cleared")
	EndScreen.show_result(true, spawner.waves.size(), spawner.waves.size())


# true once the end screen is up, so late waves don't pop banners over it
func _run_over() -> bool:
	return get_tree().current_scene.has_node("EndScreen")


func _make_banner() -> void:
	_banner = Label.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner.add_theme_font_size_override("font_size", 72)
	_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	_banner.add_theme_constant_override("outline_size", 12)
	_banner.visible = false
	# the HUD is still setting up its children right now, so add it a moment later
	get_parent().add_child.call_deferred(_banner)


# slides in from the left, holds, slides out to the right
func _play_banner(text_to_show: String, color: Color, hold: float) -> void:
	if _banner == null or not _banner.is_inside_tree() or _run_over():
		return
	var view := get_viewport_rect().size
	_banner.text = text_to_show
	_banner.add_theme_color_override("font_color", color)
	_banner.size = Vector2(view.x, 120.0)
	_banner.position = Vector2(-view.x, view.y * 0.3)
	_banner.visible = true

	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "position:x", 0.0, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(hold)
	_banner_tween.tween_property(_banner, "position:x", view.x, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_banner_tween.tween_callback(func() -> void: _banner.visible = false)
