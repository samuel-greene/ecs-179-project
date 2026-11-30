extends CharacterBody2D
class_name Alien

@export var move_speed: float = 150.0
@export var coin_scene: PackedScene
#@export var attack: Attack
@export var attack_wait_time: float = 0.25

@export var is_gun_alien: bool = false

@onready var health: Health = $Health
@onready var icon := get_node_or_null("Icon") as Sprite2D
@onready var ranged_attack: Attack = get_node_or_null("RangeAttack") as Attack
@onready var melee_attack: Attack = get_node_or_null("MeleeAttack") as Attack

static var attack_damage := 3
var is_knocked_back: bool = false
var knockback_timer: float = 0.0

# tracks the cooldown in between mouse clicks
var mouse_cooldown: float = 0.0

var target: Node2D

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var first_alien = get_tree().get_first_node_in_group("enemies")
			
			if first_alien != self:
				return
				
			mouse_attack()

func _ready() -> void:
	add_to_group("enemies")
	health.died.connect(_on_health_died)

func _on_health_died() -> void:
	UISounds.play("enemy_death", 0.1)
	var coin = coin_scene.instantiate()
	get_tree().current_scene.add_child.call_deferred(coin)
	coin.global_position = global_position
	
	remove_from_group("enemies")
	queue_free()

func _physics_process(delta: float) -> void:
	mouse_cooldown = maxf(0.0, mouse_cooldown - delta)
	
	if is_knocked_back:
		knockback_timer -= delta
		move_and_slide()
		
		if knockback_timer <= 0.0:
			is_knocked_back = false
		return
	
	set_target()
	
	if is_instance_valid(target):
		handle_movement_behavior(delta)

func set_target():
	target = NodeUtils.get_closest_node_in_group(self, "friendlies") 

func is_on_screen() -> bool:
	var view := get_viewport_rect()
	if icon == null or icon.texture == null:
		return is_visible_in_tree() and view.has_point(get_global_transform_with_canvas().origin)

	var sprite_bounds := icon.get_global_transform_with_canvas() * icon.get_rect()
	return icon.is_visible_in_tree() and view.intersects(sprite_bounds)


func handle_movement_behavior(_delta: float) -> void:
	var attack: Attack
	
	if is_gun_alien:
		attack = ranged_attack
	else:
		attack = melee_attack
		
	if attack == null:
		return
		
	var center_in_view := get_viewport_rect().has_point(get_global_transform_with_canvas().origin)
	if not center_in_view or not attack.is_target_in_range(target):
		var direction: Vector2 = (target.global_position - global_position).normalized()
		
		velocity = direction * move_speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		attack.execute_attack(target)

# this function implements the attack on the aliens from the players mouse
func mouse_attack():
	if mouse_cooldown > 0.0:
			return
		
	mouse_cooldown = attack_wait_time
	UISounds.play("mouse_attack", 0.05)

	var space_state = get_world_2d().direct_space_state
	
	var mouse = PhysicsPointQueryParameters2D.new()
	mouse.position = get_global_mouse_position()
	mouse.collide_with_areas = true
	mouse.collide_with_bodies = true
	
	var aliens_collided = space_state.intersect_point(mouse)
	
	for a in aliens_collided:
		var alien = a["collider"]
		
		if alien.is_in_group("enemies"):
			alien.health.take_damage(Alien.attack_damage)
			
static func upgrade_mouse_attack():
	attack_damage += 1
	

func apply_knockback(direction: Vector2, force: float) -> void:
	is_knocked_back = true
	knockback_timer = 0.3
	velocity = direction * force
