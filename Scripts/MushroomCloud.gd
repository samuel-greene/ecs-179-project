extends Node2D
class_name MushroomCloud
## Pixel-art mushroom cloud. Add it as a child of the explosion node;
## it plays, then emits `finished` and frees itself.

signal finished

const PIXEL := 5.0
const FIRE_YELLOW := Color(1.0, 0.92, 0.45)
const FIRE_ORANGE := Color(1.0, 0.55, 0.12)
const FIRE_RED := Color(0.85, 0.25, 0.1)
const SMOKE_DARK := Color(0.22, 0.2, 0.22)
const SMOKE_LIGHT := Color(0.52, 0.48, 0.48)

## Matches BOMB_RADIUS in AbilityManager.gd
@export var shockwave_radius: float = 150.0
@export var stem_height: float = 110.0
@export var stem_puffs: int = 6
## Pixels of camera shake (0 turns it off)
@export var camera_shake: float = 5.0

# Cap puffs: [offset from the top of the stem, radius, smokiness]
# smokiness 0 = glowing fire underside, 1 = pale smoke on top
const CAP: Array = [
	[Vector2(0, -30), 30.0, 1.0],
	[Vector2(-40, -18), 26.0, 0.9],
	[Vector2(40, -18), 26.0, 0.9],
	[Vector2(-64, 2), 20.0, 0.6],
	[Vector2(64, 2), 20.0, 0.6],
	[Vector2(-30, -2), 22.0, 0.2],
	[Vector2(30, -2), 22.0, 0.2],
	[Vector2(0, -4), 24.0, 0.0],
]

var _puffs: Array[Puff] = []


# A blob drawn as a grid of square "pixels" so it stays chunky as it grows.
class Puff extends Node2D:
	const CELL := 5.0
	var radius: float = 0.0:
		set(value):
			radius = value
			queue_redraw()
	var color: Color = Color.WHITE:
		set(value):
			color = value
			queue_redraw()
	## 0 = filled disc, otherwise only a ring this thick
	var thickness: float = 0.0

	func _draw() -> void:
		if radius < CELL * 0.5:
			return
		var cells := int(ceil(radius / CELL))
		for gx in range(-cells, cells + 1):
			for gy in range(-cells, cells + 1):
				var center := Vector2(gx, gy) * CELL
				var d := center.length()
				if d > radius:
					continue
				if thickness > 0.0 and d < radius - thickness:
					continue
				draw_rect(Rect2(center - Vector2.ONE * CELL * 0.5, Vector2.ONE * CELL), color)


func _ready() -> void:
	z_index = 4
	var seq := create_tween()
	seq.tween_callback(_start_blast)
	for i in stem_puffs:
		seq.tween_interval(0.04)
		seq.tween_callback(_stem_puff.bind(i))
	seq.tween_interval(0.04)
	seq.tween_callback(_cap)
	seq.tween_interval(0.7)
	seq.tween_callback(_fade_all)
	seq.tween_interval(0.55)
	seq.tween_callback(_finish)


func _add_puff(pos: Vector2, color: Color, z: int = 0) -> Puff:
	var puff := Puff.new()
	puff.position = pos
	puff.color = color
	puff.z_index = z
	add_child(puff)
	_puffs.append(puff)
	return puff


# ---------- stage 1: flash, shockwave, fireball ----------

func _start_blast() -> void:
	# white flash
	var flash := _add_puff(Vector2.ZERO, Color.WHITE, 5)
	var ft := flash.create_tween().set_parallel(true)
	ft.tween_property(flash, "radius", 55.0, 0.1)
	ft.tween_property(flash, "modulate:a", 0.0, 0.15).set_delay(0.05)

	# damage zone: the ring snaps out to the blast radius and lingers a moment,
	# with a faint tint over the whole area, then both fade
	var zone := _add_puff(Vector2.ZERO, Color(1.0, 0.4, 0.2, 0.16), -2)
	var zt := zone.create_tween().set_parallel(true)
	zt.tween_property(zone, "radius", shockwave_radius, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	zt.tween_property(zone, "modulate:a", 0.0, 0.5).set_delay(0.25)

	var ring := _add_puff(Vector2.ZERO, Color(1.0, 0.95, 0.8), 3)
	ring.thickness = PIXEL * 1.2
	var rt := ring.create_tween().set_parallel(true)
	rt.tween_property(ring, "radius", shockwave_radius, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rt.tween_property(ring, "modulate:a", 0.0, 0.5).set_delay(0.3)

	# fireball: grows fast, then cools yellow -> orange -> red -> smoke
	var ball := _add_puff(Vector2.ZERO, FIRE_YELLOW, 0)
	var bt := ball.create_tween()
	bt.tween_property(ball, "radius", 42.0, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var ct := ball.create_tween()
	ct.tween_property(ball, "color", FIRE_ORANGE, 0.25)
	ct.tween_property(ball, "color", FIRE_RED, 0.3)
	ct.tween_property(ball, "color", SMOKE_DARK, 0.5)

	# smoke skirt spreading along the ground
	for side: float in [-1.0, 1.0]:
		var skirt := _add_puff(Vector2(side * 10.0, 4.0), SMOKE_LIGHT.lerp(FIRE_ORANGE, 0.3), -1)
		var st := skirt.create_tween().set_parallel(true)
		st.tween_property(skirt, "position", Vector2(side * 52.0, 10.0), 0.4) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		st.tween_property(skirt, "radius", 22.0, 0.4) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		st.tween_property(skirt, "color", SMOKE_DARK, 1.0)

	_spawn_sparks()
	_shake_camera()


func _spawn_sparks() -> void:
	var sparks := CPUParticles2D.new()
	sparks.one_shot = true
	sparks.emitting = false
	sparks.explosiveness = 1.0
	sparks.amount = 16
	sparks.lifetime = 0.6
	sparks.direction = Vector2.UP
	sparks.spread = 120.0
	sparks.initial_velocity_min = 100.0
	sparks.initial_velocity_max = 220.0
	sparks.gravity = Vector2(0.0, 300.0)
	sparks.scale_amount_min = PIXEL * 0.6
	sparks.scale_amount_max = PIXEL
	sparks.color = FIRE_ORANGE
	var fade := Gradient.new()
	fade.set_color(0, FIRE_YELLOW)
	fade.set_color(1, Color(FIRE_RED, 0.0))
	sparks.color_ramp = fade
	sparks.z_index = 5
	add_child(sparks)
	sparks.emitting = true


func _shake_camera() -> void:
	if camera_shake <= 0.0:
		return
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var base := cam.offset
	var t := create_tween()
	for i in 5:
		var strength := camera_shake * (1.0 - i / 5.0)
		t.tween_property(cam, "offset",
			base + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength, 0.04)
	t.tween_property(cam, "offset", base, 0.04)


# ---------- stage 2: stem ----------

func _stem_puff(i: int) -> void:
	var t := float(i + 1) / float(stem_puffs)
	var start := Vector2(randf_range(-4.0, 4.0), 0.0)
	var color := FIRE_ORANGE.lerp(SMOKE_LIGHT, t)
	var puff := _add_puff(start, color, 1)

	var move := puff.create_tween().set_parallel(true)
	move.tween_property(puff, "position:y", -stem_height * t, 0.25) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	move.tween_property(puff, "radius", lerpf(17.0, 12.0, t), 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	move.tween_property(puff, "color", SMOKE_DARK, 0.9)


# ---------- stage 3: cap billows out of the top of the stem ----------

func _cap() -> void:
	var top := Vector2(0.0, -stem_height)
	for i in CAP.size():
		var entry: Array = CAP[i]
		var offset: Vector2 = entry[0]
		var r: float = entry[1]
		var smoke: float = entry[2]
		var delay := i * 0.025

		var start_color := FIRE_ORANGE.lerp(SMOKE_LIGHT, smoke)
		var puff := _add_puff(top + Vector2(0.0, 12.0), start_color, 2)
		var target := top + offset

		# billow out, then keep drifting upward slowly
		var move := puff.create_tween()
		move.tween_property(puff, "position", target, 0.35).set_delay(delay) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		move.tween_property(puff, "position:y", target.y - 10.0, 0.8)

		var look := puff.create_tween().set_parallel(true)
		look.tween_property(puff, "radius", r, 0.35).set_delay(delay) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		look.tween_property(puff, "color", start_color.lerp(SMOKE_DARK, 0.6), 1.0).set_delay(delay)


# ---------- stage 4: fade out ----------

func _fade_all() -> void:
	for puff in _puffs:
		if is_instance_valid(puff):
			puff.create_tween().tween_property(puff, "modulate:a", 0.0, 0.5)


func _finish() -> void:
	finished.emit()
	queue_free()
