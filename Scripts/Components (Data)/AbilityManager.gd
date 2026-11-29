class_name AbilityManager
extends Node2D

var bomb_timer: Timer
var knockback_timer: Timer
var game_ended := false

const BOMB_COOLDOWN := 1.0
const KNOCKBACK_COOLDOWN := 7.0
const BOMB_RADIUS := 150.0
const BOMB_DAMAGE := 10
const KNOCKBACK_RADIUS := 150.0
const KNOCKBACK_FORCE := 500.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bomb_timer = Timer.new()
	bomb_timer.wait_time = BOMB_COOLDOWN
	bomb_timer.timeout.connect(_bomb_ability)
	add_child(bomb_timer)
	
	knockback_timer = Timer.new()
	knockback_timer.wait_time = KNOCKBACK_COOLDOWN
	knockback_timer.timeout.connect(_knockback_ability)
	add_child(knockback_timer)
	
	if GameData.bomb_unlocked:
		bomb_timer.start()
		
	if GameData.knockback_unlocked:
		knockback_timer.start()

const EXPLOSION = preload("res://Scenes/bomb_explosion.tscn")
func _bomb_ability() -> void:
	if game_ended:
		return
	var camera = get_viewport().get_camera_2d()
	var cursor_position = camera.get_global_mouse_position()

	var explosion = EXPLOSION.instantiate()
	get_tree().current_scene.add_child(explosion)

	explosion.global_position = cursor_position
	
	print("\n========== BOMB EXPLOSION ==========")
	print("Bomb position: ", cursor_position)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = enemy.global_position.distance_to(cursor_position)

		print(enemy.name, " Distance: ", distance)

		if distance <= BOMB_RADIUS:
			print("HITTING: ", enemy.name)
			enemy.health.take_damage(BOMB_DAMAGE)


func _knockback_ability() -> void:
	if game_ended:
		return
	var camera = get_viewport().get_camera_2d()
	var cursor_position = camera.get_global_mouse_position()

	print("Knockback activated at: ", cursor_position)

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
