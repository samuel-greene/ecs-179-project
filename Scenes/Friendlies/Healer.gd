extends CharacterBody2D
class_name Healer

const REGROUP_DISTANCE := 250.0
const WANDER_RADIUS := 240.0
const WANDER_SPEED_MULTIPLIER := 0.5
const WANDER_TIMEOUT := 2.0
const SEPARATION_RADIUS := 145.0
const SEPARATION_SPEED_MULTIPLIER := 0.8
const HEAL_RANGE := 145.0
const HEAL_STANDOFF := 130.0
const ASSIGNED_HEALER_PENALTY := 0.65
const TARGET_SWITCH_THRESHOLD := 0.08

@export var move_speed: float = 60.0
@export var tower_clearance: float = 150.0
@export var heal_amount: float = 5.0
@export var heal_cooldown: float = 1.5

# Group Heal (skill tree capstone): every heal also heals allies near the patient
const GROUP_HEAL_RADIUS := 110.0
var group_heal := false

@onready var health: Health = $Health
@onready var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
@onready var heal_sparks: GPUParticles2D = $HealSparks
@onready var _patrol_center := global_position

var target: CharacterBody2D
var tower: Node2D
var heal_timer := 0.0

var _wander_destination := Vector2.ZERO
var _wander_time_left := 0.0
var _idle_collision := KinematicCollision2D.new()

func _ready() -> void:
	add_to_group("friendlies")
	# Let overlapping Nurses move apart without blocking each other.
	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally != self and ally is Healer:
			add_collision_exception_with(ally)
			ally.add_collision_exception_with(self)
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
	var friendlies := get_tree().get_nodes_in_group("friendlies")
	_update_target(friendlies)

	var separation := _get_separation(friendlies)
	var destination: Vector2
	var speed := move_speed
	if target == null:
		var patrol_center := viewport_to_world * (world_to_viewport * _patrol_center).clamp(
			movement_bounds.position, movement_bounds.end
		)
		var offset := global_position - patrol_center
		if offset.length_squared() > REGROUP_DISTANCE * REGROUP_DISTANCE:
			_wander_time_left = 0.0
			destination = patrol_center + offset.limit_length(WANDER_RADIUS)
		else:
			destination = _get_wander_destination(delta, patrol_center)
			speed *= WANDER_SPEED_MULTIPLIER
	else:
		_wander_time_left = 0.0
		var offset := global_position - target.global_position
		if offset.length_squared() > HEAL_RANGE * HEAL_RANGE:
			destination = _get_destination()
		else:
			# Keep space from other Nurses while staying within healing range.
			var spaced_offset := offset + separation * delta
			destination = target.global_position + spaced_offset.limit_length(HEAL_RANGE)
			separation = Vector2.ZERO

	var screen_destination := world_to_viewport * destination
	var bounded_destination := viewport_to_world * screen_destination.clamp(
		movement_bounds.position, movement_bounds.end
	)
	var motion := (bounded_destination - global_position).limit_length(speed * delta)
	motion += separation * delta

	if target == null:
		motion = _steer_idle_motion(motion, world_to_viewport, movement_bounds)

	velocity = motion.limit_length(move_speed * delta) / delta
	move_and_slide()
	_keep_on_screen(movement_bounds, world_to_viewport)

	if target == null and global_position.distance_squared_to(bounded_destination) <= 1.0:
		_wander_time_left = 0.0

	var can_heal := (
		target != null
		and global_position.distance_squared_to(target.global_position) <= HEAL_RANGE * HEAL_RANGE
	)
	heal_sparks.emitting = can_heal
	if can_heal and heal_timer <= 0.0:
		var target_health := target.get_node("Health") as Health
		target_health.gain_health(heal_amount)
		if group_heal:
			_heal_near(target)
		heal_sparks.restart()
		heal_timer = heal_cooldown


func _get_separation(friendlies: Array[Node]) -> Vector2:
	var push := Vector2.ZERO
	for ally in friendlies:
		if ally == self or not ally is Healer or ally.is_queued_for_deletion():
			continue
		var away := global_position - (ally as Healer).global_position
		var distance := away.length()
		if distance >= SEPARATION_RADIUS:
			continue
		if distance < 0.01:
			away = Vector2.from_angle(randf() * TAU)
		push += away.normalized() * (1.0 - distance / SEPARATION_RADIUS)
	return push.limit_length() * move_speed * SEPARATION_SPEED_MULTIPLIER


func _get_wander_destination(delta: float, patrol_center: Vector2) -> Vector2:
	_wander_time_left -= delta
	if _wander_time_left <= 0.0:
		var direction := Vector2.from_angle(randf() * TAU)
		_wander_destination = global_position + direction * randf_range(50.0, 140.0)
		# Choose a new destination if an obstacle blocks this one.
		_wander_time_left = WANDER_TIMEOUT
	return patrol_center + (_wander_destination - patrol_center).limit_length(WANDER_RADIUS)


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


func _update_target(friendlies: Array[Node]) -> void:
	var assigned_healers: Dictionary[CharacterBody2D, int] = {}
	for friendly in friendlies:
		if friendly == self or not friendly is Healer or friendly.is_queued_for_deletion():
			continue
		var other_target := (friendly as Healer).target
		if is_instance_valid(other_target):
			assigned_healers[other_target] = assigned_healers.get(other_target, 0) + 1

	var best_score := INF
	var best_target: CharacterBody2D
	for friendly in friendlies:
		if friendly == self or not friendly is CharacterBody2D or friendly.is_queued_for_deletion():
			continue

		var friendly_health := friendly.get_node_or_null("Health") as Health
		if (
			friendly_health == null
			or friendly_health.current_health <= 0
			or friendly_health.current_health >= friendly_health.max_health
		):
			continue

		var health_ratio := friendly_health.current_health / friendly_health.max_health
		var distance := global_position.distance_to((friendly as CharacterBody2D).global_position)
		var score := health_ratio * 0.85 + distance * 0.00015
		score += assigned_healers.get(friendly, 0) * ASSIGNED_HEALER_PENALTY
		if friendly == target:
			score -= TARGET_SWITCH_THRESHOLD
		if score < best_score:
			best_score = score
			best_target = friendly

	target = best_target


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


# Group Heal: every other ally around the patient gets the same heal
func _heal_near(patient: Node2D) -> void:
	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally == patient or ally == self or not is_instance_valid(ally):
			continue
		if (ally as Node2D).global_position.distance_to(patient.global_position) > GROUP_HEAL_RADIUS:
			continue
		var ally_health := ally.get_node_or_null("Health") as Health
		if ally_health != null and ally_health.current_health < ally_health.max_health:
			ally_health.gain_health(heal_amount)
