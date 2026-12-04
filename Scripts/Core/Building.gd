extends StaticBody2D
class_name Building
## Base for buildings from the shop's Buildings tab. A building sits on a lot,
## attacks on its own, and aliens can attack it. Damage carries over between waves.
## Unlike the core house, losing one doesn't end the run: it's just gone until the
## next battle.
## It builds its own collision, health and health bar, so no .tscn is needed.

const DAMAGE_NUMBERS := preload("res://Scenes/DamageNumbers.tscn")
const RANGE_COLOR := Color(1.0, 1.0, 1.0, 0.4)

# Subclasses set these in _init()
var display_name := "Building"
var max_health := 120.0
var body_radius := 36.0
## Art for this building. Until this file exists, a placeholder is drawn instead.
var sprite_path := ""
var sprite_scale := 5.0

## True for the see-through ghost that follows the mouse while picking a lot
var is_preview := false

var health: Health
var _sprite: Sprite2D


func _ready() -> void:
	apply_upgrades()
	_add_collision()
	_add_sprite()  # before the health bar, so the bar can sit above the art
	_add_health()
	if not is_preview:
		add_to_group("friendlies")  # aliens target it, like the house and units
		add_to_group("buildings")
	queue_redraw()


## Override to read this building's skill tree levels.
func apply_upgrades() -> void:
	pass


## Y position of the top of the building's art (the health bar goes just above it).
func get_top_y() -> float:
	if _sprite != null:
		return body_radius - _sprite.texture.get_height() * sprite_scale
	return -body_radius - 30.0


## Override: attack or spray range. Shown as a ring while placing.
func get_range() -> float:
	return 0.0


## Living aliens within `radius` of `from`, skipping any in `exclude`.
func enemies_in_range(from: Vector2, radius: float, exclude: Array = []) -> Array[Alien]:
	var found: Array[Alien] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var alien := node as Alien
		if alien == null or alien in exclude or alien.is_queued_for_deletion():
			continue
		if alien.health == null or alien.health.current_health <= 0.0:
			continue
		if from.distance_to(alien.global_position) <= radius:
			found.append(alien)
	return found


func closest_enemy(from: Vector2, radius: float, exclude: Array = []) -> Alien:
	var best: Alien = null
	var best_distance := INF
	for alien in enemies_in_range(from, radius, exclude):
		var distance := from.distance_squared_to(alien.global_position)
		if distance < best_distance:
			best_distance = distance
			best = alien
	return best


func _draw() -> void:
	if is_preview and get_range() > 0.0:
		draw_arc(Vector2.ZERO, get_range(), 0.0, TAU, 96, RANGE_COLOR, 3.0)
	if _sprite == null:
		_draw_placeholder()


## Override to draw stand-in art until the sprite exists.
func _draw_placeholder() -> void:
	draw_circle(Vector2.ZERO, body_radius, Color(0.5, 0.5, 0.5))


func _on_died() -> void:
	UISounds.play("tower_destroyed")
	Effects.burst(global_position, Color(0.75, 0.75, 0.75), 10, 140.0)
	queue_free()


func _add_collision() -> void:
	var circle := CircleShape2D.new()
	circle.radius = body_radius
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"  # Attack.is_target_in_range looks for this name
	collision.shape = circle
	collision.disabled = is_preview
	add_child(collision)


func _add_health() -> void:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.modulate = Color(0.0, 0.64, 0.22)
	bar.custom_minimum_size = Vector2(body_radius * 1.6, 6.0)
	bar.size = bar.custom_minimum_size
	bar.position = Vector2(-bar.size.x * 0.5, get_top_y() - 14.0)
	bar.visible = not is_preview
	add_child(bar)

	health = Health.new()
	health.name = "Health"  # alien attacks and projectiles look for this name
	health.max_health = max_health
	health.starting_health = max_health
	health.health_bar = bar
	health.damage_number_scene = DAMAGE_NUMBERS
	add_child(health)
	health.died.connect(_on_died)


func _add_sprite() -> void:
	if sprite_path == "" or not ResourceLoader.exists(sprite_path):
		return
	_sprite = Sprite2D.new()
	_sprite.texture = load(sprite_path)
	_sprite.scale = Vector2.ONE * sprite_scale
	# the art stands on the lot: its bottom edge sits body_radius below the center
	_sprite.position.y = body_radius - _sprite.texture.get_height() * sprite_scale * 0.5
	add_child(_sprite)
