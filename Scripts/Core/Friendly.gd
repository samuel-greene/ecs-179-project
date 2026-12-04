extends CharacterBody2D
class_name Friendly

const MAX_FRIENDLIES_PER_ENEMY := 2
const REGROUP_DISTANCE := 175.0
const WANDER_RADIUS := 125.0
const WANDER_SPEED_MULTIPLIER := 0.5
const WANDER_TIMEOUT := 2.0
# NEW: allies push apart when closer than this (sprite is ~55 px wide)
const SEPARATION_RADIUS := 70.0
# NEW: how hard they push apart; must beat wander speed so stacked units split
const SEPARATION_STRENGTH := 300.0

@export var move_speed: float = 170.0
@export var tower_clearance: float = 150.0
@export var attack: Attack

@onready var health: Health = $Health
@onready var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
@onready var _patrol_center := global_position

var target: Alien
var tower: Node2D
@export var target_group: StringName = &"enemies"

var _engaged_target: Alien
var _wander_destination := Vector2.ZERO
var _wander_time_left := 0.0
var _idle_collision := KinematicCollision2D.new()

func _ready() -> void:
	add_to_group("friendlies")
	_ignore_ally_collisions()  # NEW
	health.died.connect(_on_health_died)
	if attack != null:
		attack.attacked.connect(_on_attacked)


# NEW: henchmen and wizards stop physically blocking each other. They still
# collide with aliens and the tower. The separation force below spaces them out.
func _ignore_ally_collisions() -> void:
	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally != self and (ally is Friendly or ally is Wizard):
			add_collision_exception_with(ally)
			ally.add_collision_exception_with(self)


# NEW: soft push away from nearby allies, stronger the more they overlap.
func _get_separation() -> Vector2:
	var push := Vector2.ZERO
	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally == self or not (ally is Friendly or ally is Wizard):
			continue
		var away: Vector2 = global_position - (ally as Node2D).global_position
		var distance := away.length()
		if distance >= SEPARATION_RADIUS:
			continue
		if distance < 0.01:
			# Exactly stacked: pick a random direction so they can split up.
			away = Vector2.from_angle(randf() * TAU)
			distance = 0.0
		push += away.normalized() * (1.0 - distance / SEPARATION_RADIUS)
	return push * SEPARATION_STRENGTH

func _on_health_died() -> void:
	UISounds.play("friendly_death", 0.1)
	queue_free()

func _physics_process(delta: float) -> void:
	var world_to_viewport := get_canvas_transform()
	var viewport_to_world := world_to_viewport.affine_inverse()
	var movement_bounds := _get_movement_bounds()
	_keep_on_screen(movement_bounds, world_to_viewport)

	set_target()

	var destination: Vector2
	var speed := move_speed
	if target == null:
		var offset := global_position - _patrol_center
		if offset.length_squared() > REGROUP_DISTANCE * REGROUP_DISTANCE:
			_wander_time_left = 0.0
			destination = _patrol_center + offset.limit_length(WANDER_RADIUS)
		else:
			destination = _get_wander_destination(delta)
			speed *= WANDER_SPEED_MULTIPLIER
	else:
		_wander_time_left = 0.0
		if attack.is_target_in_range(target):
			# NEW: slide sideways around the target instead of standing still,
			# so allies on the same alien spread out without leaving range.
			var to_target := (target.global_position - global_position).normalized()
			var separation := _get_separation()
			velocity = separation - to_target * separation.dot(to_target)
			move_and_slide()
			_keep_on_screen(movement_bounds, world_to_viewport)
			attack.execute_attack(target)
			return
		destination = _get_destination()

	var screen_destination := world_to_viewport * destination
	var bounded_destination := viewport_to_world * screen_destination.clamp(
		movement_bounds.position, movement_bounds.end
	)
	var motion := (bounded_destination - global_position).limit_length(speed * delta)
	# NEW: push away from nearby allies
	var push := _get_separation()
	motion += push * delta
	if target == null:
		# NEW: shift each unit's home spot along with it, so stacked units settle
		# spread out instead of being pulled back into the same point.
		_patrol_center += push * delta
		motion = _steer_idle_motion(motion, world_to_viewport, movement_bounds)
	velocity = motion / delta
	move_and_slide()
	_keep_on_screen(movement_bounds, world_to_viewport)

	if target == null and global_position.distance_squared_to(bounded_destination) <= 1.0:
		_wander_time_left = 0.0


func _get_wander_destination(delta: float) -> Vector2:
	_wander_time_left -= delta
	if _wander_time_left <= 0.0:
		var direction := Vector2.from_angle(randf() * TAU)
		_wander_destination = global_position + direction * randf_range(80.0, 160.0)  # NEW: was 60.0
		# Choose a new destination if an obstacle blocks this one.
		_wander_time_left = WANDER_TIMEOUT
	return _patrol_center + (_wander_destination - _patrol_center).limit_length(WANDER_RADIUS)


func _steer_idle_motion(
	motion: Vector2,
	world_to_viewport: Transform2D,
	bounds: Rect2
) -> Vector2:
	if not test_move(global_transform, motion, _idle_collision, safe_margin):
		return motion

	# Follow one side of the obstacle consistently until the direct route opens.
	var tangent := _idle_collision.get_normal().orthogonal() * motion.length()
	var patrol_limit := maxf(WANDER_RADIUS, global_position.distance_to(_patrol_center))
	for step: Vector2 in [tangent, -tangent]:
		var next_position := global_position + step
		if next_position.distance_squared_to(_patrol_center) > patrol_limit * patrol_limit:
			continue
		if bounds.has_point(world_to_viewport * next_position):
			if not test_move(global_transform, step, null, safe_margin):
				return step
	return motion


func _on_attacked(attacked_target: Node2D) -> void:
	_engaged_target = attacked_target as Alien


func set_target() -> void:
	var target_load := _get_target_load()
	if (
		is_instance_valid(_engaged_target)
		and _engaged_target.is_in_group(target_group)
		and _can_target(_engaged_target)
		and attack.is_target_in_range(_engaged_target)
		and (
			target_load.get(_engaged_target, 0) < MAX_FRIENDLIES_PER_ENEMY
			or _has_engagement_priority()
		)
	):
		target = _engaged_target
		return

	_engaged_target = null
	target = NodeUtils.get_closest_node_in_group(
		self, target_group, _can_take_target.bind(target_load)
	)


func _get_target_load() -> Dictionary[Alien, int]:
	var living_enemies := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if _is_living_enemy(enemy):
			living_enemies += 1
			if living_enemies > 1:
				break

	var target_load: Dictionary[Alien, int] = {}
	if living_enemies <= 1:
		return target_load

	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally != self and _is_targeting_friendly(ally):
			var enemy: Alien = ally.target
			target_load[enemy] = target_load.get(enemy, 0) + 1
	return target_load


func _has_engagement_priority() -> bool:
	# When a new enemy arrives, keep the first two active fighters in scene order.
	var remaining_slots := MAX_FRIENDLIES_PER_ENEMY
	for ally in get_tree().get_nodes_in_group("friendlies"):
		if ally == self:
			break
		if (
			_is_targeting_friendly(ally)
			and ally.target == _engaged_target
			and ally._engaged_target == _engaged_target
			and ally.attack.is_target_in_range(_engaged_target)
		):
			remaining_slots -= 1
			if remaining_slots == 0:
				return false
	return true


func _is_targeting_friendly(unit: Node) -> bool:
	return (
		unit is Friendly
		and unit.get_viewport() == get_viewport()
		and unit.can_process()
		and unit.is_physics_processing()
		and not unit.is_queued_for_deletion()
		and is_instance_valid(unit.target)
	)


func _can_take_target(candidate: Node2D, target_load: Dictionary[Alien, int]) -> bool:
	return _can_target(candidate) and target_load.get(candidate, 0) < MAX_FRIENDLIES_PER_ENEMY


func _can_target(candidate: Node2D) -> bool:
	return _is_living_enemy(candidate) and candidate.is_on_screen()


func _is_living_enemy(candidate: Node) -> bool:
	return (
		candidate is Alien
		and not candidate.is_queued_for_deletion()
		and candidate.get_viewport() == get_viewport()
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
