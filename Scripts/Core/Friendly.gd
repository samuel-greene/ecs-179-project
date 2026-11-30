extends CharacterBody2D
class_name Friendly

const WANDER_SPEED_MULTIPLIER := 0.5
const WANDER_TIMEOUT := 2.0

@export var move_speed: float = 170.0
@export var tower_clearance: float = 150.0
@export var attack: Attack

@onready var health: Health = $Health
@onready var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D

var target: Alien
var tower: Node2D
@export var target_group: StringName = &"enemies"

var _engaged_target: Alien
var _wander_destination := Vector2.ZERO
var _wander_time_left := 0.0

func _ready() -> void:
	add_to_group("friendlies")
	health.died.connect(_on_health_died)
	if attack != null:
		attack.attacked.connect(_on_attacked)

func _on_health_died() -> void:
	UISounds.play("friendly_death", 0.1)
	queue_free()

func _physics_process(delta: float) -> void:
	var world_to_viewport := get_canvas_transform()
	var movement_bounds := _get_movement_bounds()
	_keep_on_screen(movement_bounds, world_to_viewport)

	set_target()

	var destination: Vector2
	var speed := move_speed
	if target == null:
		destination = _get_wander_destination(delta)
		speed *= WANDER_SPEED_MULTIPLIER
	else:
		_wander_time_left = 0.0
		if attack.is_target_in_range(target):
			velocity = Vector2.ZERO
			attack.execute_attack(target)
			return
		destination = _get_destination()

	var screen_destination := world_to_viewport * destination
	var bounded_destination := world_to_viewport.affine_inverse() * screen_destination.clamp(
		movement_bounds.position, movement_bounds.end
	)
	velocity = (bounded_destination - global_position).limit_length(speed * delta) / delta
	move_and_slide()
	_keep_on_screen(movement_bounds, world_to_viewport)

	if target == null and global_position.distance_squared_to(bounded_destination) <= 1.0:
		_wander_time_left = 0.0


func _get_wander_destination(delta: float) -> Vector2:
	_wander_time_left -= delta
	if _wander_time_left <= 0.0:
		var direction := Vector2.from_angle(randf() * TAU)
		_wander_destination = global_position + direction * randf_range(50.0, 140.0)
		# Choose a new destination if an obstacle blocks this one.
		_wander_time_left = WANDER_TIMEOUT
	return _wander_destination


func _on_attacked(attacked_target: Node2D) -> void:
	_engaged_target = attacked_target as Alien


func set_target() -> void:
	if (
		is_instance_valid(_engaged_target)
		and _engaged_target.is_in_group(target_group)
		and _can_target(_engaged_target)
		and attack.is_target_in_range(_engaged_target)
	):
		target = _engaged_target
		return

	_engaged_target = null
	target = NodeUtils.get_closest_node_in_group(self, target_group, _can_target)


func _can_target(candidate: Node2D) -> bool:
	return (
		candidate is Alien
		and not candidate.is_queued_for_deletion()
		and candidate.get_viewport() == get_viewport()
		and candidate.is_on_screen()
	)


func _get_destination() -> Vector2:
	if not is_instance_valid(tower):
		tower = get_tree().get_first_node_in_group("tower")

	var destination = target.global_position

	if is_instance_valid(tower):
		var to_tower = tower.global_position - global_position
		var to_enemy = target.global_position - global_position

		# Check if the tower is between the friendly and enemy
		var projection = to_tower.normalized().dot(to_enemy.normalized())

		if projection > 0.5:
			# Calculate which side of the tower to move around
			var side = sign(to_tower.cross(to_enemy))

			if side == 0:
				side = 1

			var offset = to_tower.normalized().rotated(side * PI / 2)

			destination = tower.global_position + offset * tower_clearance

	return destination


func _get_movement_bounds() -> Rect2:
	var viewport_bounds := get_viewport_rect()
	if collision_shape == null or collision_shape.shape == null:
		return viewport_bounds

	var body_center := get_global_transform_with_canvas().origin
	var shape_bounds := (
		collision_shape.get_global_transform_with_canvas() * collision_shape.shape.get_rect()
	)
	var margin := (body_center - shape_bounds.position).max(shape_bounds.end - body_center)
	margin = margin.min(viewport_bounds.size * 0.5)
	return Rect2(viewport_bounds.position + margin, viewport_bounds.size - margin * 2.0)


func _keep_on_screen(bounds: Rect2, world_to_viewport: Transform2D) -> void:
	var screen_position := world_to_viewport * global_position
	var bounded_position := screen_position.clamp(bounds.position, bounds.end)
	if bounded_position != screen_position:
		global_position = world_to_viewport.affine_inverse() * bounded_position
