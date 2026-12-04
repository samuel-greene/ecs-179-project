extends Building
class_name BugZapper
## Zaps the nearest alien in range, then the bolt jumps to more aliens nearby,
## doing less damage with each jump. Range, damage and jump count come from the
## "Bug Zapper" skill tree track.

const BASE_RANGE := 200.0
const BASE_DAMAGE := 10.0
const COOLDOWN := 1.4
const JUMP_RANGE := 130.0
const DAMAGE_FALLOFF := 0.7  # 10 -> 7 -> 5
const BOLT_COLOR := Color(0.89, 0.8, 1.0)
const BOLT_ORIGIN := Vector2(0.0, -30.0)  # middle of the cage

var attack_range := BASE_RANGE
var damage := BASE_DAMAGE
var max_targets := 3
var _cooldown_left := 0.0


func _init() -> void:
	display_name = "Bug Zapper"
	max_health = 120.0
	body_radius = 34.0
	sprite_path = "res://Sprites/bug_zapper.png"


func apply_upgrades() -> void:
	attack_range = SkillTree.building_range("zapper", BASE_RANGE)
	damage = SkillTree.building_damage("zapper", BASE_DAMAGE)
	max_targets = SkillTree.zapper_targets()


func get_range() -> float:
	return attack_range


func _physics_process(delta: float) -> void:
	_cooldown_left -= delta
	if _cooldown_left > 0.0:
		return
	var first := closest_enemy(global_position, attack_range)
	if first == null:
		return
	_cooldown_left = COOLDOWN
	_zap(first)


func _zap(first: Alien) -> void:
	var points: Array[Vector2] = [global_position + BOLT_ORIGIN]
	var hit: Array = []
	var current: Alien = first
	var bolt_damage := damage
	while current != null and hit.size() < max_targets:
		hit.append(current)
		points.append(current.global_position)
		current.health.take_damage(roundf(bolt_damage), false)
		bolt_damage *= DAMAGE_FALLOFF
		current = closest_enemy(points[-1], JUMP_RANGE, hit)

	_show_bolt(points)
	Effects.flash(points[1], BOLT_COLOR)
	UISounds.play("shot", 0.2)


# a jagged line through every alien that got hit, fading out fast
func _show_bolt(points: Array[Vector2]) -> void:
	var bolt := Line2D.new()
	bolt.width = 6.0
	bolt.default_color = BOLT_COLOR
	bolt.z_index = 5
	get_tree().current_scene.add_child(bolt)
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var side := (b - a).orthogonal().normalized()
		bolt.add_point(bolt.to_local(a))
		for step in range(1, 5):
			var p := a.lerp(b, step / 5.0) + side * randf_range(-14.0, 14.0)
			bolt.add_point(bolt.to_local(p))
	bolt.add_point(bolt.to_local(points[-1]))

	var tween := bolt.create_tween()
	tween.tween_property(bolt, "modulate:a", 0.0, 0.2)
	tween.tween_callback(bolt.queue_free)


# stand-in art: a purple glowing cage on a pole
func _draw_placeholder() -> void:
	var metal := Color(0.27, 0.29, 0.32)
	draw_rect(Rect2(-4.0, -8.0, 8.0, 44.0), metal)  # pole
	draw_rect(Rect2(-22.0, 34.0, 44.0, 8.0), metal)  # foot
	draw_rect(Rect2(-18.0, -64.0, 36.0, 8.0), metal)  # cap
	draw_rect(Rect2(-24.0, -56.0, 48.0, 48.0), Color(0.16, 0.1, 0.29))  # cage
	draw_rect(Rect2(-24.0, -56.0, 48.0, 48.0), Color(0.69, 0.49, 1.0), false, 3.0)
	for x in [-12.0, 0.0, 12.0]:
		draw_rect(Rect2(x - 2.0, -50.0, 4.0, 36.0), BOLT_COLOR)
