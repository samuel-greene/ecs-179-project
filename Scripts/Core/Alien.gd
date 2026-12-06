extends CharacterBody2D
class_name Alien

@export var move_speed: float = 150.0
@export var coin_scene: PackedScene
@export var coin_value: int = 10
#@export var attack: Attack

@export var is_gun_alien: bool = false

@onready var health: Health = $Health
@onready var icon := get_node_or_null("Icon") as Sprite2D
@onready var ranged_attack: Attack = get_node_or_null("RangeAttack") as Attack
@onready var melee_attack: Attack = get_node_or_null("MeleeAttack") as Attack

# damage of the player's cursor attack (see MouseAttackZone.gd); the shop upgrades it
static var attack_damage := 3
var is_knocked_back: bool = false
var knockback_timer: float = 0.0
# NEW: slow from the Sprinkler (1.0 = normal speed)
var slow_multiplier: float = 1.0
var _slow_time_left: float = 0.0
var is_frozen: bool = false
var target: Node2D

func _ready() -> void:
	add_to_group("enemies")
	health.died.connect(_on_health_died)

func freeze() -> void:
	is_frozen = true
	velocity = Vector2.ZERO

	if icon != null:
		icon.self_modulate = Color(0.5, 0.85, 1.0)


func unfreeze() -> void:
	is_frozen = false

	if icon != null:
		if _slow_time_left > 0.0:
			icon.self_modulate = Color(0.6, 0.8, 1.0)
		else:
			icon.self_modulate = Color.WHITE

func _on_health_died() -> void:
	BattleCamera.shake_viewport(get_viewport(), 2.0, 0.12)
	UISounds.play("enemy_death", 0.1)
	var coin = coin_scene.instantiate()
	coin.value = coin_value
	get_tree().current_scene.add_child.call_deferred(coin)
	coin.global_position = global_position

	remove_from_group("enemies")
	queue_free()

func _physics_process(delta: float) -> void:
	_update_slow(delta)  # NEW

	if is_frozen:
		velocity = Vector2.ZERO
		return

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

		velocity = direction * move_speed * slow_multiplier  # NEW: * slow_multiplier
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		attack.execute_attack(target)

static func upgrade_mouse_attack():
	attack_damage += 1


# NEW: called by the Sprinkler every tick while this alien is in its spray
func apply_slow(multiplier: float, duration: float) -> void:
	slow_multiplier = minf(slow_multiplier, multiplier)
	_slow_time_left = maxf(_slow_time_left, duration)
	if icon != null:
		icon.self_modulate = Color(0.6, 0.8, 1.0)  # wet blue tint


# NEW: wears the slow off once the alien leaves the spray
func _update_slow(delta: float) -> void:
	if _slow_time_left <= 0.0:
		return
	_slow_time_left -= delta
	if _slow_time_left <= 0.0:
		slow_multiplier = 1.0
		if icon != null:
			if is_frozen:
				icon.self_modulate = Color(0.5, 0.85, 1.0)
			else:
				icon.self_modulate = Color.WHITE


func apply_knockback(direction: Vector2, force: float) -> void:
	is_knocked_back = true
	knockback_timer = 0.3
	velocity = direction * force
