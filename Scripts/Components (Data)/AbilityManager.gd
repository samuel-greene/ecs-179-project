class_name AbilityManager
extends Node2D

var bomb_timer: Timer
var knockback_timer: Timer
var game_ended := false

# an ability is "ready" once its cooldown finishes, and waits there until you press its key
var bomb_ready := false
var knockback_ready := false

const BOMB_COOLDOWN := 5.0
const KNOCKBACK_COOLDOWN := 7.0
const BOMB_RADIUS := 150.0
const BOMB_DAMAGE := 10
const KNOCKBACK_RADIUS := 150.0
const KNOCKBACK_FORCE := 500.0

# keys that fire the abilities (change these to any other key)
const BOMB_KEY := KEY_A
const KNOCKBACK_KEY := KEY_D

# colors and icons shown in the ability panel
const BOMB_COLOR := Color(1.0, 0.5, 0.2)
const KNOCKBACK_COLOR := Color(0.65, 0.7, 1.0)
const BOMB_ICON := preload("res://Sprites/bomb.png")
const KNOCKBACK_ICON := preload("res://Sprites/knockback.png")
const SCRAP_COUNTER := preload("res://Scenes/ScrapCounter.tscn")

var _panel: AbilityPanel
var _bomb_row := -1
var _knockback_row := -1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("ability_manager")

	bomb_timer = Timer.new()
	bomb_timer.one_shot = true
	bomb_timer.wait_time = SkillTree.bomb_cooldown(BOMB_COOLDOWN)
	bomb_timer.timeout.connect(_on_bomb_charged)
	add_child(bomb_timer)
	
	knockback_timer = Timer.new()
	knockback_timer.one_shot = true
	knockback_timer.wait_time = KNOCKBACK_COOLDOWN
	knockback_timer.timeout.connect(_on_knockback_charged)
	add_child(knockback_timer)
	
	# the player's attack: a circle on the cursor that hits every half second.
	# It lives in the battle world (not the HUD) so it damages exactly what it covers.
	var mouse_zone := MouseAttackZone.new()
	mouse_zone.manager = self
	get_tree().current_scene.add_child.call_deferred(mouse_zone)

	# Esc pauses the battle and lets you quit to the shop
	get_tree().current_scene.add_child.call_deferred(PauseMenu.new())

	# scrap counter under the coin counter in the HUD
	var scrap_counter := SCRAP_COUNTER.instantiate()
	scrap_counter.add_to_group("battle_scrap_counter")  # scrap pickups fly here
	get_parent().add_child.call_deferred(scrap_counter)

	# status panel in the corner of the HUD (it hides itself when there are no rows)
	_panel = AbilityPanel.new()
	_panel.manager = self
	add_child(_panel)
	
	if GameData.bomb_unlocked:
		bomb_timer.start()
		_bomb_row = _panel.add_row(bomb_timer, BOMB_COLOR, BOMB_ICON, OS.get_keycode_string(BOMB_KEY),
			func() -> bool: return bomb_ready)
		
	if GameData.knockback_unlocked:
		knockback_timer.start()
		_knockback_row = _panel.add_row(knockback_timer, KNOCKBACK_COLOR, KNOCKBACK_ICON, OS.get_keycode_string(KNOCKBACK_KEY),
			func() -> bool: return knockback_ready)


func _on_bomb_charged() -> void:
	bomb_ready = true


func _on_knockback_charged() -> void:
	knockback_ready = true


# BOMB_KEY fires the bomb and KNOCKBACK_KEY fires the knockback, once their bars are full
func _unhandled_input(event: InputEvent) -> void:
	if game_ended:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == BOMB_KEY and GameData.bomb_unlocked:
		if bomb_ready:
			bomb_ready = false
			bomb_timer.start()
			_bomb_ability()
		else:
			_panel.deny(_bomb_row)
	elif event.keycode == KNOCKBACK_KEY and GameData.knockback_unlocked:
		if knockback_ready:
			knockback_ready = false
			knockback_timer.start()
			_knockback_ability()
		else:
			_panel.deny(_knockback_row)


const EXPLOSION = preload("res://Scenes/bomb_explosion.tscn")
func _bomb_ability() -> void:
	if game_ended:
		return
	var camera = get_viewport().get_camera_2d()
	var cursor_position = camera.get_global_mouse_position()

	var bomb_radius := SkillTree.bomb_radius(BOMB_RADIUS)
	var bomb_damage := SkillTree.bomb_damage(BOMB_DAMAGE)

	var explosion = EXPLOSION.instantiate()
	explosion.radius = bomb_radius
	get_tree().current_scene.add_child(explosion)

	explosion.global_position = cursor_position
	UISounds.play("bomb", 0.05)
	
	print("\n========== BOMB EXPLOSION ==========")
	print("Bomb position: ", cursor_position)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = enemy.global_position.distance_to(cursor_position)
		
		# an enemy counts as inside the blast if any part of its body is in the circle
		var reach = bomb_radius + _body_radius(enemy)

		print(enemy.name, " Distance: ", distance)

		if distance <= reach:
			print("HITTING: ", enemy.name)
			enemy.health.take_damage(bomb_damage)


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

	var knockback_radius := SkillTree.knockback_radius(KNOCKBACK_RADIUS)
	var knockback_force := SkillTree.knockback_force(KNOCKBACK_FORCE)
	var shock := SkillTree.has_capstone("knockback")

	# visual: hand punch, rings and streaks out to the knockback radius
	var blast := KnockbackBlast.new()
	blast.radius = knockback_radius
	get_tree().current_scene.add_child(blast)
	blast.global_position = cursor_position
	UISounds.play("knockback", 0.05)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance = enemy.global_position.distance_to(cursor_position)

		if distance <= knockback_radius and distance > 0:
			var direction = (enemy.global_position - cursor_position).normalized()

			if enemy.has_method("apply_knockback"):
				enemy.apply_knockback(direction, knockback_force)
			# Shock capstone: the push also hurts
			if shock:
				enemy.health.take_damage(SkillTree.SHOCK_DAMAGE)
				Effects.burst(enemy.global_position, KNOCKBACK_COLOR, 4, 70.0)

func end_game() -> void:
	if game_ended:
		return

	game_ended = true

	bomb_timer.stop()
	knockback_timer.stop()

	print("Game ended - abilities disabled")
