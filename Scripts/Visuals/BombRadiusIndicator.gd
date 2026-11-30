extends Node2D
class_name BombRadiusIndicator
## Pixel-art countdown ring around the cursor: square dots light up clockwise as an
## ability charges. Used for both the bomb and the knockback
## (set timer, ring_radius and color).

const DOT := 4.0
## Approximate distance between dots (px); the dot count follows from the ring size
const SPACING := 9.7

var timer: Timer
var manager: AbilityManager
var ring_radius: float = 40.0
var color: Color = Color(1.0, 0.5, 0.2)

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

	# lit dots flicker toward white in the last moment before the ability fires
	var pulse := 0.0
	if charge > 0.85:
		pulse = 0.5 + 0.5 * sin(_time * 20.0)
	var lit_color := color.lerp(Color.WHITE, pulse * 0.6)
	var dim_color := Color(1.0, 1.0, 1.0, 0.14)

	var count := maxi(8, int(round(TAU * ring_radius / SPACING)))
	for i in count:
		var angle := -PI * 0.5 + TAU * float(i) / float(count)  # starts at the top, clockwise
		var center := Vector2(round(cos(angle) * ring_radius), round(sin(angle) * ring_radius))
		var lit := float(i) / float(count) < charge
		draw_rect(Rect2(center - Vector2.ONE * DOT * 0.5, Vector2.ONE * DOT),
			lit_color if lit else dim_color)
