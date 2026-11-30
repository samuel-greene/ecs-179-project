extends RefCounted
class_name PlacementFX
## "Beam down" effect for a newly placed friendly.
## Everything uses PROCESS_MODE_ALWAYS because friendlies are placed while the game is paused.

const PIXEL := 5.0
const BEAM_COLOR := Color(0.55, 1.0, 0.9)
## Roughly how far below the friendly's centre its feet are
const FEET_OFFSET := 30.0


static func play(friendly: Node2D) -> void:
	var scene := friendly.get_tree().current_scene
	if scene == null:
		return
	var feet := friendly.global_position + Vector2(0.0, FEET_OFFSET)

	_beam(scene, feet)
	_ring(scene, feet)
	_sparks(scene, feet)

	# the friendly itself drops in, squashes and flashes white
	var animator := friendly.get_node_or_null("Icon") as SpriteAnimator
	if animator != null:
		animator.play_spawn()


# a column of light that thins out
static func _beam(scene: Node, feet: Vector2) -> void:
	var beam := ColorRect.new()
	beam.color = BEAM_COLOR
	beam.size = Vector2(PIXEL * 6.0, 170.0)
	beam.pivot_offset = Vector2(beam.size.x / 2.0, beam.size.y)
	beam.process_mode = Node.PROCESS_MODE_ALWAYS
	beam.z_index = 4
	scene.add_child(beam)
	beam.global_position = feet - Vector2(beam.size.x / 2.0, beam.size.y)

	var t := beam.create_tween().set_parallel(true)
	t.tween_property(beam, "scale:x", 0.0, 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(beam, "modulate:a", 0.0, 0.3).set_delay(0.08)
	t.chain().tween_callback(beam.queue_free)


# a square ripple on the ground (flattened to look like it lies on the floor)
static func _ring(scene: Node, feet: Vector2) -> void:
	var ring := Line2D.new()
	ring.closed = true
	ring.width = PIXEL
	ring.default_color = BEAM_COLOR
	ring.process_mode = Node.PROCESS_MODE_ALWAYS
	ring.z_index = 3
	scene.add_child(ring)
	ring.global_position = feet

	var t := ring.create_tween().set_parallel(true)
	t.tween_method(func(r: float) -> void:
		ring.points = PackedVector2Array([
			Vector2(-r, -r * 0.5), Vector2(r, -r * 0.5),
			Vector2(r, r * 0.5), Vector2(-r, r * 0.5)]),
		8.0, 60.0, 0.35)
	t.tween_property(ring, "modulate:a", 0.0, 0.3).set_delay(0.1)
	t.chain().tween_callback(ring.queue_free)


static func _sparks(scene: Node, feet: Vector2) -> void:
	var sparks := CPUParticles2D.new()
	sparks.process_mode = Node.PROCESS_MODE_ALWAYS
	sparks.one_shot = true
	sparks.emitting = false
	sparks.explosiveness = 1.0
	sparks.amount = 10
	sparks.lifetime = 0.45
	sparks.direction = Vector2.UP
	sparks.spread = 70.0
	sparks.initial_velocity_min = 60.0
	sparks.initial_velocity_max = 140.0
	sparks.gravity = Vector2(0.0, 260.0)
	sparks.scale_amount_min = PIXEL * 0.6
	sparks.scale_amount_max = PIXEL
	sparks.color = BEAM_COLOR
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(BEAM_COLOR, 0.0))
	sparks.color_ramp = fade
	sparks.z_index = 5
	scene.add_child(sparks)
	sparks.global_position = feet
	sparks.emitting = true
	scene.get_tree().create_timer(sparks.lifetime + 0.3).timeout.connect(sparks.queue_free)
