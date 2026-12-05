extends CharacterBody2D
class_name Healer

const REGROUP_DISTANCE := 250.0
const WANDER_RADIUS := 240.0
const WANDER_SPEED_MULTIPLIER := 0.5
const WANDER_TIMEOUT := 2.0
const HEAL_SEARCH_RADIUS := 400.0
const HEAL_RANGE := 145.0
const HEAL_STANDOFF := 130.0

@export var move_speed: float = 60.0
@export var tower_clearance: float = 150.0
@export var heal_amount: float = 5.0
@export var heal_cooldown: float = 1.5

@onready var health: Health = $Health
@onready var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
@onready var heal_sparks: GPUParticles2D = $HealSparks

var target: CharacterBody2D
var tower: Node2D
var heal_timer := 0.0

var _wander_destination := Vector2.ZERO
var _wander_time_left := 0.0
var _idle_collision := KinematicCollision2D.new()

func _ready() -> void:
	add_to_group("friendlies")
	health.died.connect(_on_health_died)

func _on_health_died() -> void:
	UISounds.play("friendly_death", 0.1)
	queue_free()


func _physics_process(delta: float) -> void:
	var world_to_viewport := get_canvas_transform()
	var viewport_to_world := world_to_viewport.affine_inverse()
	var movement_bounds := _get_movement_bounds()
	_keep_on_screen(movement_bounds, world_to_viewport)

	heal_timer -= delta
	set_target()
	if heal_sparks != null:
		heal_sparks.emitting = false

	var destination: Vector2
	var speed := move_speed

	if target == null:
		var arena_center := viewport_to_world * movement_bounds.get_center()
		var offset := global_position - arena_center
		
		if offset.length_squared() > REGROUP_DISTANCE * REGROUP_DISTANCE:
			_wander_time_left = 0.0
			destination = arena_center + offset.limit_length(WANDER_RADIUS)
		else:
			destination = _get_wander_destination(delta, arena_center)
			speed *= WANDER_SPEED_MULTIPLIER
			
	else:
		_wander_time_left = 0.0
		
		var distance := global_position.distance_to(target.global_position)
		
		if distance > HEAL_RANGE:
			destination = _get_destination()
		else:
			velocity = Vector2.ZERO
			heal_sparks.emitting = true

			if heal_timer <= 0.0:
				var target_health: Health = target.get_node_or_null("Health")

				if target_health != null:
					if target_health.current_health < target_health.max_health:
						target_health.gain_health(heal_amount)
						heal_sparks.restart()
						heal_sparks.emitting = true
						heal_timer = heal_cooldown
					else:
						target = null
			return

	var screen_destination := world_to_viewport * destination
	var bounded_destination := viewport_to_world * screen_destination.clamp(
		movement_bounds.position, movement_bounds.end
	)

	var motion := (bounded_destination - global_position).limit_length(speed * delta)

	if target == null:
		motion = _steer_idle_motion(motion, world_to_viewport, movement_bounds)

	velocity = motion / delta
	move_and_slide()
	_keep_on_screen(movement_bounds, world_to_viewport)

	if target == null and global_position.distance_squared_to(bounded_destination) <= 1.0:
		_wander_time_left = 0.0


func _get_wander_destination(delta: float, arena_center: Vector2) -> Vector2:
	_wander_time_left -= delta
	if _wander_time_left <= 0.0:
		var direction := Vector2.from_angle(randf() * TAU)
		_wander_destination = global_position + direction * randf_range(50.0, 140.0)
		# Choose a new destination if an obstacle blocks this one.
		_wander_time_left = WANDER_TIMEOUT
	return arena_center + (_wander_destination - arena_center).limit_length(WANDER_RADIUS)


func _steer_idle_motion(
	motion: Vector2,
	world_to_viewport: Transform2D,
	bounds: Rect2
) -> Vector2:
	if not test_move(global_transform, motion, _idle_collision, safe_margin):
		return motion

	# Follow one side of the obstacle consistently until the direct route opens.
	var tangent := _idle_collision.get_normal().orthogonal() * motion.length()
	for step: Vector2 in [tangent, -tangent]:
		if bounds.has_point(world_to_viewport * (global_position + step)):
			if not test_move(global_transform, step, null, safe_margin):
				return step
	return motion


func set_target() -> void:
	var best_target := find_injured_friendly()

	if not is_instance_valid(target):
		target = best_target
		return

	var current_health: Health = target.get_node_or_null("Health")

	if (
		current_health == null
		or current_health.current_health <= 0
		or current_health.current_health >= current_health.max_health
	):
		target = best_target
		return

	if best_target == null or best_target == target:
		return

	var current_score := _get_heal_score(target)
	var best_score := _get_heal_score(best_target)

	if best_score + 0.08 < current_score:
		target = best_target

func find_injured_friendly() -> CharacterBody2D:
	var best_score := INF
	var best_target: CharacterBody2D = null

	for friendly in get_tree().get_nodes_in_group("friendlies"):
		if friendly == self or not friendly is CharacterBody2D:
			continue

		var friendly_health: Health = friendly.get_node_or_null("Health")

		if friendly_health == null:
			continue

		if (
			friendly_health.current_health <= 0
			or friendly_health.current_health >= friendly_health.max_health
		):
			continue

		var distance := global_position.distance_to(friendly.global_position)
		var score := _get_heal_score(friendly)

		if score < best_score:
			best_score = score
			best_target = friendly

	return best_target
	
func _get_heal_score(friendly: CharacterBody2D) -> float:
	var friendly_health: Health = friendly.get_node("Health")
	
	var health_ratio := (
		friendly_health.current_health / friendly_health.max_health
	)
	
	var distance := global_position.distance_to(friendly.global_position)
	
	return health_ratio * 0.85 + distance * 0.00015

func _get_destination() -> Vector2:
	if not is_instance_valid(tower):
		tower = get_tree().get_first_node_in_group("tower")

	var direction := (global_position - target.global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT

	var destination := target.global_position + direction * HEAL_STANDOFF

	if is_instance_valid(tower):
		var to_tower = tower.global_position - global_position
		var to_target = target.global_position - global_position

		# Check if the tower is between the Healer and its target
		var projection = to_tower.normalized().dot(to_target.normalized())

		if projection > 0.5:
			var side = sign(to_tower.cross(to_target))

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
