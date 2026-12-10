extends Friendly
class_name Mower
## Tom, the crazy lawnmower neighbor. Makes runs through the biggest group of aliens nearby and
## mows every alien under his blades, then overheats and sits still for a moment.
## Reuses Friendly's group, screen bounds and death handling; has no Attack node.

enum State { CRUISE, MOW, OVERHEAT }

## Damage to each alien under the blades, at most once per HIT_COOLDOWN
const BLADE_DAMAGE := 6.0
const HIT_COOLDOWN := 0.5
const BLADE_RADIUS := 34.0
const MOW_SPEED := 240.0
const CRUISE_SPEED := 70.0
## Seconds of mowing before he overheats, and how long the overheat lasts
const RUN_TIME := 6.0
const OVERHEAT_TIME := 2.5
## He drives this far past the group before turning, which makes the sweep
const OVERSHOOT := 120.0
## Aliens further than this from his patrol spot are left alone
const HUNT_RADIUS := 300.0
## Groups are counted within this distance of each alien
const GROUP_RADIUS := 90.0
const CLIP_PUSH := 120.0
const GRASS_COLOR := Color(0.36, 0.78, 0.3)
const SMOKE_COLOR := Color(0.55, 0.56, 0.62)
## Mulcher capstone: cut grass left behind slows aliens
const MULCH_EVERY := 0.15
const MULCH_LIFETIME := 2.5
const MULCH_RADIUS := 26.0
const MULCH_SLOW := 0.6

## Set by the skill tree
var damage_mult := 1.0
var rate_mult := 1.0
var speed_mult := 1.0
var mulcher := false

var _state := State.CRUISE
var _state_time := 0.0
var _run_time := 0.0
var _goal := Vector2.ZERO
var _last_hit := {}  # alien instance id -> time of last hit
var _mulch: Array[Dictionary] = []  # {pos, time}
var _mulch_timer := 0.0
var _smoke_timer := 0.0


func _physics_process(delta: float) -> void:
	var world_to_viewport := get_canvas_transform()
	var bounds := _get_movement_bounds()
	_state_time += delta

	match _state:
		State.CRUISE:
			var group := _find_group()
			if group != Vector2.INF:
				_start_run(group)
			else:
				_drive_to(_get_wander_destination(delta), CRUISE_SPEED * speed_mult, delta)
		State.MOW:
			_run_time += delta
			_drive_to(_goal, MOW_SPEED * speed_mult, delta)
			_mow()
			_drop_mulch(delta)
			if _run_time >= RUN_TIME:
				_set_state(State.OVERHEAT)
				UISounds.play("mower_overheat", 0.05)
			elif global_position.distance_to(_goal) < 8.0:
				# turn around for the next pass, or cruise if the lawn is clear
				var group := _find_group()
				if group == Vector2.INF:
					_set_state(State.CRUISE)
				else:
					_start_run(group)
		State.OVERHEAT:
			velocity = Vector2.ZERO
			_smoke_timer -= delta
			if _smoke_timer <= 0.0:
				_smoke_timer = 0.3
				Effects.burst(global_position + Vector2(-20.0, -10.0), SMOKE_COLOR, 3, 40.0)
			if _state_time >= OVERHEAT_TIME:
				_run_time = 0.0
				_set_state(State.CRUISE)

	_keep_on_screen(bounds, world_to_viewport)
	_update_mulch(delta)


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


# drives past the group so the mower sweeps through it
func _start_run(group: Vector2) -> void:
	var direction := (group - global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.from_angle(randf() * TAU)
	_goal = group + direction * OVERSHOOT
	if _state != State.MOW:
		_set_state(State.MOW)


# moves straight at the point; aliens don't block him, he runs them over
func _drive_to(point: Vector2, speed: float, delta: float) -> void:
	var step := (point - global_position).limit_length(speed * delta)
	velocity = step / delta
	global_position += step


# the alien near his patrol spot with the most other aliens around it, or INF if none
func _find_group() -> Vector2:
	var aliens: Array[Node2D] = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Alien and is_instance_valid(enemy) and enemy.is_on_screen() \
				and enemy.global_position.distance_to(_patrol_center) <= HUNT_RADIUS:
			aliens.append(enemy)
	var best := Vector2.INF
	var best_count := 0
	for alien in aliens:
		var count := 0
		for other in aliens:
			if alien.global_position.distance_to(other.global_position) <= GROUP_RADIUS:
				count += 1
		if count > best_count:
			best_count = count
			best = alien.global_position
	return best


# hits every alien under the blades, each at most once per HIT_COOLDOWN
func _mow() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var hit_any := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not (enemy is Alien) or not is_instance_valid(enemy):
			continue
		var reach := BLADE_RADIUS + MouseAttackZone.body_radius(enemy)
		if enemy.global_position.distance_to(global_position) > reach:
			continue
		var id: int = enemy.get_instance_id()
		if now - float(_last_hit.get(id, -INF)) < HIT_COOLDOWN / rate_mult:
			continue
		_last_hit[id] = now
		# fling it out sideways from his path
		var side := velocity.orthogonal().normalized()
		if side.dot(enemy.global_position - global_position) < 0.0:
			side = -side
		enemy.apply_knockback(side, CLIP_PUSH)
		enemy.health.take_damage(BLADE_DAMAGE * damage_mult)
		Effects.burst(enemy.global_position, GRASS_COLOR, 5, 110.0)
		hit_any = true
	if hit_any:
		UISounds.play("mower_chop", 0.08)


# Mulcher capstone: cut grass trail that slows aliens walking over it
func _drop_mulch(delta: float) -> void:
	if not mulcher:
		return
	_mulch_timer -= delta
	if _mulch_timer <= 0.0:
		_mulch_timer = MULCH_EVERY
		_mulch.append({"pos": global_position + Vector2(0.0, 30.0), "time": MULCH_LIFETIME})


func _update_mulch(delta: float) -> void:
	if _mulch.is_empty():
		return
	for patch in _mulch:
		patch.time -= delta
	_mulch = _mulch.filter(func(patch: Dictionary) -> bool: return patch.time > 0.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not (enemy is Alien) or not is_instance_valid(enemy):
			continue
		for patch in _mulch:
			if enemy.global_position.distance_to(patch.pos) <= MULCH_RADIUS:
				enemy.apply_slow(MULCH_SLOW, 0.5)
				break
	queue_redraw()


# cut grass patches drawn as pixel squares that fade out
func _draw() -> void:
	for patch in _mulch:
		var local := to_local(patch.pos)
		var alpha: float = clampf(patch.time / MULCH_LIFETIME, 0.0, 1.0) * 0.8
		var px := Effects.PIXEL
		for offset in [Vector2(-2, 0), Vector2(1, -1), Vector2(-1, 1), Vector2(2, 1), Vector2(0, -2)]:
			var at: Vector2 = (local + offset * px).snapped(Vector2(px, px))
			draw_rect(Rect2(at, Vector2(px, px)), Color(GRASS_COLOR, alpha))
