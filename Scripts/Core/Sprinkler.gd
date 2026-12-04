extends Building
class_name Sprinkler
## An impact sprinkler. Its water jet sweeps around in quick little ticks like the
## real thing, arcs through the air and splashes down. Every alien inside the spray
## radius takes a little damage and is slowed. Radius, damage and slow come from
## the "Sprinkler" skill tree track.

const BASE_RADIUS := 140.0
const BASE_DAMAGE := 3.0
const TICK_TIME := 0.5
const SLOW_DURATION := 0.6  # a bit longer than a tick, so it stays on while they're inside

# --- water look ---
const PIXEL := 5.0  # same pixel size as the sprites
const SWEEP_STEP := 0.24  # radians per tick of the sprinkler head (about 14 degrees)
const SWEEP_STEP_TIME := 0.09
const JET_ARC := 50.0  # how far the jet rises above the nozzle before falling
## The art is a strip of 8 frames, one per direction the head can face:
## right, front-right, front, front-left, left, back-left, back, back-right.
const FRAME_COUNT := 8
const FRAME_WIDTH := 32.0
## Nozzle tip in each frame, in art pixels from the frame's top-left corner.
const FRAME_NOZZLES: Array[Vector2] = [
	Vector2(27.5, 5.5), Vector2(25.5, 13.0), Vector2(17.0, 11.0), Vector2(7.5, 13.0),
	Vector2(5.5, 5.5), Vector2(8.5, 5.0), Vector2(16.5, 3.5), Vector2(24.5, 5.0),
]
const WATER_LIGHT := Color(0.88, 0.97, 1.0)
const WATER := Color(0.56, 0.83, 1.0)
const WATER_DEEP := Color(0.3, 0.58, 0.95)
const DROP_GRAVITY := 420.0

var spray_radius := BASE_RADIUS
var damage := BASE_DAMAGE
var slow_multiplier := 0.6  # aliens move at 60% speed
var _tick_left := 0.0

var _angle := 0.0
var _step_left := 0.0
var _trail: Array[float] = []  # the last few jet angles, newest first
var _drops: Array[Dictionary] = []  # {pos, vel, life, max_life}
var _splashes: Array[Dictionary] = []  # {pos, life, max_life}
var _spray_layer: Node2D
var _mist_seed := 0.0  # changes every tick so the mist shimmers


func _init() -> void:
	display_name = "Sprinkler"
	max_health = 160.0
	body_radius = 32.0
	sprite_path = "res://Sprites/sprinkler_spin.png"


func _ready() -> void:
	super()
	if _sprite != null:
		_sprite.hframes = FRAME_COUNT
		_sprite.frame = _frame_for(_angle)
	# the jet is drawn on its own layer so it arcs over aliens and units
	_spray_layer = Node2D.new()
	_spray_layer.z_index = 4
	_spray_layer.draw.connect(_draw_spray)
	add_child(_spray_layer)


func apply_upgrades() -> void:
	spray_radius = SkillTree.building_range("sprinkler", BASE_RADIUS)
	damage = SkillTree.building_damage("sprinkler", BASE_DAMAGE)
	slow_multiplier = SkillTree.sprinkler_slow()


func get_range() -> float:
	return spray_radius


func _physics_process(delta: float) -> void:
	_animate_water(delta)

	_tick_left -= delta
	if _tick_left > 0.0:
		return
	_tick_left = TICK_TIME
	for alien in enemies_in_range(global_position, spray_radius):
		alien.apply_slow(slow_multiplier, SLOW_DURATION)
		alien.health.take_damage(damage, false)


# ---------- water ----------

func _animate_water(delta: float) -> void:
	# the head jumps forward a notch at a time, like a real impact sprinkler
	_step_left -= delta
	if _step_left <= 0.0:
		_step_left = SWEEP_STEP_TIME
		_trail.push_front(_angle)
		if _trail.size() > 3:
			_trail.pop_back()
		_angle = fposmod(_angle + SWEEP_STEP, TAU)
		_mist_seed = randf() * 100.0
		_spawn_drops()
	if _sprite != null:
		_sprite.frame = _frame_for(_angle)  # the head turns to face the jet

	for drop in _drops:
		var vel: Vector2 = drop.vel
		vel.y += DROP_GRAVITY * delta
		drop.vel = vel
		drop.pos += vel * delta
		drop.life -= delta
		if drop.life <= 0.0:
			_splashes.append({"pos": drop.pos, "life": 0.35, "max_life": 0.35})
	_drops = _drops.filter(func(d: Dictionary) -> bool: return d.life > 0.0)

	for splash in _splashes:
		splash.life -= delta
	_splashes = _splashes.filter(func(s: Dictionary) -> bool: return s.life > 0.0)

	_spray_layer.queue_redraw()


# droplets break off the end of the stream and fall onto the lawn
func _spawn_drops() -> void:
	for i in 3:
		var start := _jet_point(_angle, randf_range(0.78, 0.95))
		var landing := Vector2.from_angle(_angle + randf_range(-0.15, 0.15)) \
			* spray_radius * randf_range(0.7, 1.0)
		var life := randf_range(0.22, 0.38)
		# aim so gravity carries the drop onto the landing spot
		var vel := (landing - start) / life - Vector2(0.0, 0.5 * DROP_GRAVITY * life)
		_drops.append({"pos": start, "vel": vel, "life": life, "max_life": life})


# which of the 8 frames faces this angle (0 = right, going clockwise)
func _frame_for(angle: float) -> int:
	return int(round(fposmod(angle, TAU) / (TAU / FRAME_COUNT))) % FRAME_COUNT


func _nozzle(angle: float) -> Vector2:
	if _sprite == null:
		return Vector2(0.0, -26.0)
	var tip := FRAME_NOZZLES[_frame_for(angle)]
	return Vector2((tip.x - FRAME_WIDTH * 0.5) * PIXEL, get_top_y() + tip.y * PIXEL)


# a point on the jet: t = 0 at the nozzle, t = 1 where it lands
func _jet_point(angle: float, t: float) -> Vector2:
	var start := _nozzle(angle)
	var end := Vector2.from_angle(angle) * spray_radius * 0.92
	var control := Vector2((start.x + end.x) * 0.5, minf(start.y, end.y) - JET_ARC)
	return start.lerp(control, t).lerp(control.lerp(end, t), t)


func _draw_spray() -> void:
	# fading copies of the last few positions make the sweep read as motion
	for i in range(_trail.size() - 1, -1, -1):
		_draw_jet(_trail[i], 0.35 - 0.1 * i)
	_draw_jet(_angle, 1.0)

	for drop in _drops:
		_block(drop.pos, Color(WATER_LIGHT, 0.9), 1)
	for splash in _splashes:
		var progress: float = 1.0 - splash.life / splash.max_life
		var radius := 5.0 + progress * 18.0
		var color := Color(WATER_LIGHT, 1.0 - progress)
		if progress < 0.4:
			_block(splash.pos, Color(WATER_LIGHT, 0.9), 1)  # the drop hitting the grass
		for k in 8:
			# flattened ring, so it reads as lying on the ground
			var offset := Vector2.from_angle(k * TAU / 8.0) * Vector2(radius, radius * 0.5)
			_block(splash.pos + offset, color, 1)


func _draw_jet(angle: float, alpha: float) -> void:
	var steps := 40
	for i in steps + 1:
		var t := float(i) / steps
		var p := _jet_point(angle, t)
		if t < 0.7:
			# solid stream: a darker underside gives it depth against the grass
			var size := 2 if t < 0.45 else 1  # thicker right out of the nozzle
			_block(p + Vector2(0.0, PIXEL), Color(WATER_DEEP, alpha * 0.85), size)
			_block(p, Color(WATER_LIGHT.lerp(WATER, t * 0.6), alpha), size)
		elif i % 2 == 0:
			# the stream breaks up into drops and mist toward the end
			_block(p, Color(WATER, alpha), 1)
		if t > 0.45 and alpha >= 1.0:
			var spread := (t - 0.45) * 30.0
			var jitter := Vector2(sin(i * 12.9898 + _mist_seed), cos(i * 78.233 + _mist_seed)) * spread
			_block(p + jitter, Color(WATER_LIGHT, 0.45), 1)


# one square art pixel (or a size x size block), snapped to the sprite pixel grid
func _block(at: Vector2, color: Color, size: int) -> void:
	var cell := (at / PIXEL).floor() * PIXEL
	_spray_layer.draw_rect(Rect2(cell, Vector2.ONE * PIXEL * size), color)


# stand-in art: a stone base with a blue sprinkler head
func _draw_placeholder() -> void:
	draw_rect(Rect2(-26.0, 6.0, 52.0, 30.0), Color(0.6, 0.6, 0.6))
	draw_rect(Rect2(-26.0, 6.0, 52.0, 6.0), Color(0.72, 0.72, 0.72))
	draw_rect(Rect2(-5.0, -20.0, 10.0, 26.0), Color(0.36, 0.42, 0.48))
	draw_rect(Rect2(-20.0, -30.0, 40.0, 12.0), Color(0.23, 0.48, 0.84))
