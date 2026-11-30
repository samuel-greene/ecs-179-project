extends Node2D
class_name KnockbackBlast
## Knockback effect: a hand punches out at the cursor, rings sweep to the knockback
## radius and pixel streaks fly outward. Add it to the scene, set its position, and it
## frees itself when done. Uses MushroomCloud.Puff for the pixel circles.

const PIXEL := 4.0
const COLOR := Color(0.55, 0.95, 1.0)
const HAND := preload("res://Sprites/knockback.png")

## Matches KNOCKBACK_RADIUS in AbilityManager.gd
@export var radius: float = 150.0
## Pixels of camera shake (0 turns it off)
@export var camera_shake: float = 3.0


func _ready() -> void:
	z_index = 4
	_hand()
	_rings()
	_streaks()
	_shake_camera()

	var life := create_tween()
	life.tween_interval(0.9)
	life.tween_callback(queue_free)


# the hand pops in, punches outward, holds for a beat, then pushes forward and fades
func _hand() -> void:
	var hand := Sprite2D.new()
	hand.texture = HAND
	hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hand.rotation = deg_to_rad(randf_range(-8.0, 8.0))
	hand.scale = Vector2.ONE * PIXEL * 0.3
	hand.z_index = 1
	add_child(hand)

	var t := hand.create_tween()
	t.tween_property(hand, "scale", Vector2.ONE * PIXEL * 1.2, 0.12) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(hand, "scale", Vector2.ONE * PIXEL, 0.08)
	t.tween_interval(0.1)
	t.tween_property(hand, "scale", Vector2.ONE * PIXEL * 1.5, 0.25) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(hand, "modulate:a", 0.0, 0.25)


# a faint tint over the whole zone plus two rings sweeping out to the knockback radius
func _rings() -> void:
	var zone := MushroomCloud.Puff.new()
	zone.color = Color(COLOR, 0.14)
	zone.z_index = -2
	add_child(zone)
	var zt := zone.create_tween().set_parallel(true)
	zt.tween_property(zone, "radius", radius, 0.25) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	zt.tween_property(zone, "modulate:a", 0.0, 0.4).set_delay(0.2)

	for i in 2:
		var ring := MushroomCloud.Puff.new()
		ring.color = Color.WHITE if i == 0 else COLOR
		ring.thickness = PIXEL * 1.5
		ring.z_index = 3
		add_child(ring)
		var rt := ring.create_tween().set_parallel(true)
		rt.tween_property(ring, "radius", radius * (1.0 - 0.25 * i), 0.25) \
			.set_delay(i * 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		rt.tween_property(ring, "modulate:a", 0.0, 0.35).set_delay(0.25 + i * 0.07)


# pixel streaks flying out in every direction, slowing as they go
func _streaks() -> void:
	var streaks := CPUParticles2D.new()
	streaks.one_shot = true
	streaks.emitting = false
	streaks.explosiveness = 1.0
	streaks.amount = 24
	streaks.lifetime = 0.4
	streaks.direction = Vector2.RIGHT
	streaks.spread = 180.0
	streaks.initial_velocity_min = 300.0
	streaks.initial_velocity_max = 500.0
	streaks.damping_min = 250.0
	streaks.damping_max = 250.0
	streaks.gravity = Vector2.ZERO
	streaks.scale_amount_min = PIXEL * 0.8
	streaks.scale_amount_max = PIXEL * 1.4
	streaks.color = Color.WHITE
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(COLOR, 0.0))
	streaks.color_ramp = fade
	streaks.z_index = 2
	add_child(streaks)
	streaks.emitting = true


func _shake_camera() -> void:
	if camera_shake <= 0.0:
		return
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var base := cam.offset
	var t := create_tween()
	for i in 4:
		var strength := camera_shake * (1.0 - i / 4.0)
		t.tween_property(cam, "offset",
			base + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength, 0.04)
	t.tween_property(cam, "offset", base, 0.04)
