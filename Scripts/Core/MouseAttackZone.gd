extends Node2D
class_name MouseAttackZone
## Replaces click-to-attack. A circle on the cursor that damages every enemy it
## touches once every PULSE_TIME seconds. Has its own timer, so it never affects the bomb.

const RADIUS := 22.0
const PULSE_TIME := 0.5
const COLOR := Color(0.55, 0.95, 1.0)

var manager: AbilityManager

var _damage_label: Label
var _timer: Timer
var _flash: float = 0.0
var _flash_tween: Tween
var _flash_hit: bool = false


func _ready() -> void:
	z_index = 2
	visible = false  # shown once the game is actually running

	_damage_label = Label.new()
	_damage_label.text = str(Alien.attack_damage)
	_damage_label.position = Vector2(RADIUS + 7.0, -27.0)
	_damage_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_damage_label.add_theme_font_size_override("font_size", 26)
	_damage_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_damage_label.add_theme_constant_override("outline_size", 6)
	add_child(_damage_label)

	_timer = Timer.new()
	_timer.wait_time = PULSE_TIME
	_timer.timeout.connect(_pulse)
	add_child(_timer)
	_timer.start()


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()
	visible = manager == null or not manager.game_ended
	_damage_label.text = str(Alien.attack_damage)
	_update_mouse()
	queue_redraw()


# the circle is the cursor during battle; the arrow comes back for the end screen
func _update_mouse() -> void:
	var show_arrow := not visible or get_tree().current_scene.has_node("EndScreen")
	var mode := Input.MOUSE_MODE_VISIBLE if show_arrow else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pulse() -> void:
	if manager != null and manager.game_ended:
		return

	var hit := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		# an enemy counts if any part of its body touches the circle
		var reach := RADIUS + body_radius(enemy)
		if enemy.global_position.distance_to(global_position) <= reach:
			enemy.health.take_damage(Alien.attack_damage)
			hit = true

	if hit:
		UISounds.play("mouse_attack", 0.05)

	_flash_hit = hit
	_flash = 1.0
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_property(self, "_flash", 0.0, 0.18)


# rough radius of a unit's collision shape, so big units count when their edge is inside
static func body_radius(body: Node2D) -> float:
	var shape_node := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return 0.0
	var s := maxf(absf(body.global_scale.x), absf(body.global_scale.y))
	if shape_node.shape is CircleShape2D:
		return (shape_node.shape as CircleShape2D).radius * s
	if shape_node.shape is RectangleShape2D:
		var size := (shape_node.shape as RectangleShape2D).size
		return maxf(size.x, size.y) * 0.5 * s
	return 0.0


func _draw() -> void:
	# 0 = just pulsed, 1 = about to pulse: the ring gets a little brighter as it charges
	var charge := 0.0
	if _timer != null and _timer.wait_time > 0.0:
		charge = 1.0 - _timer.time_left / _timer.wait_time

	# soft fill that lights up on each pulse
	draw_circle(Vector2.ZERO, RADIUS, Color(COLOR, 0.05 + 0.2 * _flash))
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 32, Color(COLOR, 0.3 + 0.2 * charge), 2.0)

	# on each pulse a bright ring pops outward (white when it hit something)
	if _flash > 0.0:
		var pop := RADIUS * (1.0 + 0.25 * (1.0 - _flash))
		var pulse_color := Color.WHITE if _flash_hit else COLOR
		draw_arc(Vector2.ZERO, pop, 0.0, TAU, 32, Color(pulse_color, _flash * 0.8), 3.0)

	# center dot stands in for the hidden mouse, in the same pixel style as the arrow
	draw_rect(Rect2(-4.0, -4.0, 8.0, 8.0), Color.BLACK)
	draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), Color.WHITE)
