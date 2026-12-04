extends Node2D
## Title screen: a space intro, then the neighborhood with the logo and menu.

const SHOP_SCENE := "res://Scenes/Shop.tscn"
const LINES: Array[String] = ["It was just a normal day...", "...until the aliens invaded."]
const ALIEN_TEXTURES: Array[Texture2D] = [
	preload("res://Sprites/Aliens/alien_basic.png"),
	preload("res://Sprites/Aliens/alien_fast.png"),
	preload("res://Sprites/Aliens/alien_heavy.png"),
	preload("res://Sprites/Aliens/alien_gun.png"),
]
const ALIEN_SPOTS: Array[Vector2] = [
	Vector2(-720, -300), Vector2(730, -280), Vector2(-790, 60), Vector2(800, 20),
	Vector2(-620, 210), Vector2(640, 230), Vector2(-540, -80),
]
const PIXEL := 5.0
const SPACE_SIZE := Vector2(1280, 720)  # space.png at PIXEL scale
const SHIP_START := Vector2(-160, 170)
const SHIP_END := Vector2(1130, 610)
const SHIP_TIME := 5.0
const IMPACT_COLOR := Color(0.75, 1.0, 0.65)
const BEAM_COLOR := Color(0.55, 1.0, 0.45, 0.55)
const DROP_HEIGHT := 60.0

@onready var _camera: BattleCamera = $Camera
@onready var _aliens: Node2D = $Aliens
@onready var _space: Node2D = $UI/Space
@onready var _twinkle: Sprite2D = $UI/Space/Twinkle
@onready var _ship: Sprite2D = $UI/Space/Ship
@onready var _fade: ColorRect = $UI/Fade
@onready var _flash: ColorRect = $UI/Flash
@onready var _tagline: Label = $UI/Tagline
@onready var _title: TextureRect = $UI/Title
@onready var _menu: HBoxContainer = $UI/Menu
@onready var _skip_button: Button = $UI/SkipButton

var _intro: Tween
var _spawned := 0
var _title_shown := false
var _done := false


func _ready() -> void:
	$UI/Menu/PlayButton.pressed.connect(_on_play_pressed)
	$UI/Menu/PlayButton.set_meta("ui_sound", "")
	$UI/Menu/QuitButton.pressed.connect(get_tree().quit)
	_skip_button.pressed.connect(_skip)
	get_viewport().size_changed.connect(_fit_space)
	_fit_space()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN  # no cursor until the menu shows
	_play_intro()


# Enter, Space, Esc or any click skips the intro
func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	var key := event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")
	var click: bool = event is InputEventMouseButton and event.pressed
	if key or click:
		get_viewport().set_input_as_handled()
		_skip()


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# scales the space scene to cover the window at any aspect ratio
func _fit_space() -> void:
	var view := get_viewport().get_visible_rect().size
	var cover := maxf(view.x / SPACE_SIZE.x, view.y / SPACE_SIZE.y)
	_space.scale = Vector2(cover, cover)
	_space.position = (view - SPACE_SIZE * cover) / 2.0


func _play_intro() -> void:
	_fade.modulate.a = 1.0
	_tagline.text = ""
	_title.modulate.a = 0.0
	_menu.modulate.a = 0.0
	_menu.hide()
	_space.show()
	_ship.hide()

	var shimmer := _twinkle.create_tween().set_loops()
	shimmer.tween_property(_twinkle, "modulate:a", 0.2, 0.7).set_trans(Tween.TRANS_SINE)
	shimmer.tween_property(_twinkle, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)

	_intro = create_tween()
	_intro.tween_property(_fade, "modulate:a", 0.0, 0.8)
	_intro.parallel().tween_callback(_fly_ship).set_delay(0.3)
	for line in LINES:
		_intro.tween_callback(_start_line.bind(line))
		_intro.tween_method(_type_to, 0, line.length(), 1.4)
		_intro.tween_interval(0.8)


# the UFO hits Earth, then the screen fades through white to the neighborhood
func _ship_impact() -> void:
	if _done or not _space.visible:
		return
	_ship.hide()
	UISounds.play("ufo_impact")
	_shake_space(12.0, 0.4)

	var burst := MushroomCloud.Puff.new()
	burst.color = IMPACT_COLOR
	burst.position = _ship.position
	_space.add_child(burst)
	var grow := burst.create_tween().set_parallel()
	grow.tween_property(burst, "radius", 90.0, 0.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	grow.tween_property(burst, "modulate:a", 0.0, 0.5).set_delay(0.2)

	_intro = create_tween()
	_intro.tween_property(_flash, "modulate:a", 1.0, 0.45).set_delay(0.15)
	_intro.parallel().tween_property(_tagline, "modulate:a", 0.0, 0.3).set_delay(0.15)
	_intro.tween_callback(_cut_to_title)
	_intro.tween_interval(0.25)
	_intro.tween_property(_flash, "modulate:a", 0.0, 0.8)
	for i in ALIEN_SPOTS.size():
		_intro.tween_callback(_beam_in).set_delay(0.1 if i == 0 else 0.14)
	_intro.tween_callback(_slam_title).set_delay(0.3)
	_intro.tween_callback(_show_menu).set_delay(0.5)


# jitters the space scene, easing off over time
func _shake_space(strength: float, time: float) -> void:
	var rest := _space.position
	var shake := _space.create_tween()
	for i in int(time / 0.04):
		var falloff := 1.0 - float(i) * 0.04 / time
		var offset := Vector2.from_angle(randf() * TAU) * strength * falloff
		shake.tween_property(_space, "position", rest + offset, 0.04)
	shake.tween_property(_space, "position", rest, 0.04)


# jumps straight to the finished title screen
func _skip() -> void:
	if _done:
		return
	_intro.kill()
	_fade.modulate.a = 0.0
	if _space.visible:
		_cut_to_title()
		_flash.modulate.a = 0.8
		create_tween().tween_property(_flash, "modulate:a", 0.0, 0.5)
	while _spawned < ALIEN_SPOTS.size():
		_beam_in(_spawned == 0)
	if not _title_shown:
		_slam_title()
	_show_menu()


func _start_line(line: String) -> void:
	_tagline.text = line
	_tagline.visible_characters = 0


# typewriter effect with a soft tick every other letter
func _type_to(count: int) -> void:
	if count > _tagline.visible_characters and count % 2 == 0:
		UISounds.play("type", 0.1)
	_tagline.visible_characters = count


# the UFO arcs across space and dives toward Earth
func _fly_ship() -> void:
	_ship.position = SHIP_START
	_ship.scale = Vector2(PIXEL, PIXEL)
	_ship.rotation = 0.0
	_ship.show()
	var hum_delay := maxf(0.0, SHIP_TIME - UISounds.SOUNDS["ufo"].get_length())
	get_tree().create_timer(hum_delay).timeout.connect(_play_hum)

	var blink := _ship.create_tween().set_loops()
	blink.tween_interval(0.2)
	blink.tween_callback(func() -> void: _ship.frame = 1 - _ship.frame)

	var fly := _ship.create_tween().set_parallel()
	fly.tween_property(_ship, "position:x", SHIP_END.x, SHIP_TIME)
	fly.tween_property(_ship, "position:y", SHIP_END.y, SHIP_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(_ship, "scale", Vector2(0.5, 0.5), SHIP_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.tween_property(_ship, "rotation", deg_to_rad(20.0), SHIP_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fly.chain().tween_callback(_ship_impact)


# ends as the ship lands; skipped if the intro was skipped
func _play_hum() -> void:
	if _space.visible:
		UISounds.play("ufo")


func _cut_to_title() -> void:
	_space.hide()
	_tagline.hide()


# an alien drops in under a beam of light
func _beam_in(play_sound: bool = true) -> void:
	var spot := ALIEN_SPOTS[_spawned]
	var texture := ALIEN_TEXTURES[_spawned % ALIEN_TEXTURES.size()]
	_spawned += 1

	var beam := Polygon2D.new()
	beam.color = BEAM_COLOR
	beam.polygon = PackedVector2Array([
		Vector2(-25, -1400), Vector2(25, -1400), Vector2(40, 50), Vector2(-40, 50)])
	beam.position = spot
	_aliens.add_child(beam)
	var fade_beam := beam.create_tween()
	fade_beam.tween_property(beam, "modulate:a", 0.0, 0.35).set_delay(0.15)
	fade_beam.tween_callback(beam.queue_free)

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = spot + Vector2(0, -DROP_HEIGHT)
	sprite.scale = Vector2(0.5, 1.7) * PIXEL  # thin and tall, like SpriteAnimator spawns
	_aliens.add_child(sprite)
	var drop := sprite.create_tween().set_parallel()
	drop.tween_property(sprite, "position", spot, 0.18) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_property(sprite, "scale", Vector2(PIXEL, PIXEL), 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	drop.chain().tween_callback(_bob.bind(sprite, spot.y))

	if play_sound:
		UISounds.play("alien_beam", 0.15)
		_camera.shake(3.0, 0.15)


func _bob(sprite: Sprite2D, rest_y: float) -> void:
	var time := randf_range(0.45, 0.7)
	var tween := sprite.create_tween().set_loops()
	tween.tween_property(sprite, "position:y", rest_y - PIXEL, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "position:y", rest_y, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# the logo drops from big to normal size, then shakes the screen
func _slam_title() -> void:
	_title_shown = true
	_title.pivot_offset = _title.size / 2.0
	_title.scale = Vector2(3, 3)
	var slam := create_tween().set_parallel()
	slam.tween_property(_title, "modulate:a", 1.0, 0.12)
	slam.tween_property(_title, "scale", Vector2.ONE, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	slam.chain().tween_callback(_on_title_landed)


func _on_title_landed() -> void:
	_camera.shake(14.0, 0.4)
	UISounds.play("title_slam")
	UISounds.play_music()

	_flash.modulate.a = 0.6
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.4)

	var sway := _title.create_tween().set_loops()
	sway.tween_property(_title, "rotation", deg_to_rad(1.5), 1.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sway.tween_property(_title, "rotation", deg_to_rad(-1.5), 1.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _show_menu() -> void:
	_done = true
	_skip_button.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_menu.show()
	create_tween().tween_property(_menu, "modulate:a", 1.0, 0.3)
	_pulse_play_button()


# same gentle pulse as the shop's Begin Game button
func _pulse_play_button() -> void:
	var button: Button = $UI/Menu/PlayButton
	await get_tree().process_frame
	button.pivot_offset = button.size / 2.0
	var tween := button.create_tween().set_loops()
	tween.tween_property(button, "scale", Vector2(1.06, 1.06), 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_play_pressed() -> void:
	$UI/Menu/PlayButton.disabled = true
	# a save on file: ask Continue or New Game first
	if GameData.has_save():
		UISounds.play("tab")
		var prompt := SavePrompt.new()
		prompt.chosen.connect(_on_save_chosen)
		prompt.cancelled.connect(func() -> void: $UI/Menu/PlayButton.disabled = false)
		add_child(prompt)
		return
	_start_game()


func _on_save_chosen(new_game: bool) -> void:
	if new_game:
		GameData.start_new_game()
	_start_game()


func _start_game() -> void:
	UISounds.play("transition")
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 1.0, 0.3)
	tween.tween_callback(get_tree().change_scene_to_file.bind(SHOP_SCENE))
