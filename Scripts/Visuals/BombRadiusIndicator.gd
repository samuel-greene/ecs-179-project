extends Node2D
class_name BombRadiusIndicator
## Small, subtle countdown ring around the cursor: an arc fills as the bomb charges.

const RING_RADIUS := 34.0
const COLOR := Color(1.0, 0.5, 0.2)

var timer: Timer
var manager: AbilityManager

var _time: float = 0.0


func _ready() -> void:
	z_index = 1
	visible = false  # shown on the first frame the game is actually running


func _process(delta: float) -> void:
	_time += delta
	global_position = get_global_mouse_position()
	visible = manager == null or not manager.game_ended
	queue_redraw()


func _draw() -> void:
	# 0 = just fired, 1 = about to fire
	var charge := 0.0
	if timer != null and timer.wait_time > 0.0:
		charge = 1.0 - timer.time_left / timer.wait_time

	# faint full circle behind the progress arc
	draw_arc(Vector2.ZERO, RING_RADIUS, 0.0, TAU, 32, Color(COLOR, 0.15), 2.0)

	# progress arc, clockwise from the top; a little brighter near the end
	var alpha := 0.35 + 0.2 * charge
	if charge > 0.85:
		alpha += 0.25 * (0.5 + 0.5 * sin(_time * 20.0))
	if charge > 0.01:
		draw_arc(Vector2.ZERO, RING_RADIUS, -PI * 0.5, -PI * 0.5 + TAU * charge,
			32, Color(COLOR, alpha), 3.0)
