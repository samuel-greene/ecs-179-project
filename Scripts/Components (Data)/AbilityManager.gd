class_name AbilityManager
extends Node2D

var bomb_timer: Timer
var knockback_timer: Timer
var game_ended := false

const BOMB_COOLDOWN := 5.0
const KNOCKBACK_COOLDOWN := 7.0
const BOMB_RADIUS := 150.0
const BOMB_DAMAGE := 10
const KNOCKBACK_RADIUS := 150.0
const KNOCKBACK_FORCE := 500.0

# countdown ring sizes around the cursor (the attack circle inside is 22)
const BOMB_RING_RADIUS := 40.0
const KNOCKBACK_RING_RADIUS := 31.0
const BOMB_RING_COLOR := Color(1.0, 0.5, 0.2)
const KNOCKBACK_RING_COLOR := Color(0.65, 0.7, 1.0)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("ability_manager")

	bomb_timer = Timer.new()
	bomb_timer.wait_time = BOMB_COOLDOWN
	bomb_timer.timeout.connect(_bomb_ability)
	add_child(bomb_timer)
	
	knockback_timer = Timer.new()
	knockback_timer.wait_time = KNOCKBACK_COOLDOWN
	knockback_timer.timeout.connect(_knockback_ability)
	add_child(knockback_timer)
	
	# the player's attack: a circle on the cursor that hits every half second.
	# It lives in the battle world (not the HUD) so it damages exactly what it covers.
	var mouse_zone := MouseAttackZone.new()
	mouse_zone.manager = self
	get_tree().current_scene.add_child.call_deferred(mouse_zone)
	
	if GameData.bomb_unlocked:
		bomb_timer.start()
		_add_countdown_ring(bomb_timer, BOMB_RING_RADIUS, BOMB_RING_COLOR)
		
	if GameData.knockback_unlocked:
		knockback_timer.start()
		_add_countdown_ring(knockback_timer, KNOCKBACK_RING_RADIUS, KNOCKBACK_RING_COLOR)


# small countdown ring around the cursor that fills as the ability charges
func _add_countdown_ring(timer: Timer, ring_radius: float, ring_color: Color) -> void:
	var ring := BombRadiusIndicator.new()
	ring.timer = timer
	ring.manager = self
	ring.ring_radius = ring_radius
	ring.color = ring_color
	add_child(ring)


const EXPLOSION = preload("res://Scenes/bomb_explosion.tscn")
func _bomb_ability() -> void:
	if game_ended:
		return
	var camera = get_viewport().get_camera_2d()
	var cursor_position = camera.get_global_mouse_position()

	var explosion = EXPLOSION.instantiate()
	get_tree().current_scene.add_child(explosion)

	explosion.global_position = cursor_position
	UISounds.play("bomb", 0.05)
	
	print("\n========== BOMB EXPLOSION ==========")
	print("Bomb position: ", cursor_position)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = enemy.global_position.distance_to(cursor_position)
		
		# an enemy counts as inside the blast if any part of its body is in the circle
		var reach = BOMB_RADIUS + _body_radius(enemy)

		print(enemy.name, " Distance: ", distance)

		if distance <= reach:
			print("HITTING: ", enemy.name)
			enemy.health.take_damage(BOMB_DAMAGE)


# rough radius of a unit's collision shape, so big units count when their edge is inside
func _body_radius(body: Node2D) -> float:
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


func _knockback_ability() -> void:
	if game_ended:
		return
	var camera = get_viewport().get_camera_2d()
	var cursor_position = camera.get_global_mouse_position()

	print("Knockback activated at: ", cursor_position)

	# visual: hand punch, rings and streaks out to the knockback radius
	var blast := KnockbackBlast.new()
	blast.radius = KNOCKBACK_RADIUS
	get_tree().current_scene.add_child(blast)
	blast.global_position = cursor_position
	UISounds.play("knockback", 0.05)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = enemy.global_position.distance_to(cursor_position)

		if distance <= KNOCKBACK_RADIUS and distance > 0:
			var direction = (enemy.global_position - cursor_position).normalized()

			if enemy.has_method("apply_knockback"):
				enemy.apply_knockback(direction, KNOCKBACK_FORCE)

func end_game() -> void:
	if game_ended:
		return

	game_ended = true

	bomb_timer.stop()
	knockback_timer.stop()

	print("Game ended - abilities disabled")
