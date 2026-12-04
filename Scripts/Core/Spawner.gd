@tool
extends Node2D
class_name WaveSpawner

signal wave_started(wave_index: int)
signal wave_completed(wave_index: int)
signal all_waves_completed

const SPAWN_PADDING := 40.0
const SCRAP_DROP := preload("res://Scenes/Templates/Scrap.tscn")
## A cleared wave's scraps are split across at most this many pickups
const MAX_SCRAP_PIECES := 5
const DAMAGE_GROWTH_PER_WAVE := 1.25
const HEALTH_GROWTH_PER_WAVE := 1.15

## Minimum radius of the oval along its longest axis, in world pixels.
@export var radius: float = 250.0:
	set(value):
		radius = value
		queue_redraw()

@export var waves: Array[WaveData] = []
@export var auto_start: bool = true

var current_wave_index: int = -1
var alive_enemies: int = 0
var is_spawning: bool = false
var _wave_active: bool = false
# where the most recent alien died, so the wave's scraps burst out there
var _last_death_position := Vector2.ZERO


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if auto_start and waves.size() > 0:
		start_next_wave.call_deferred()


func start_next_wave() -> void:
	if not is_inside_tree() or _wave_active or current_wave_index >= waves.size():
		return

	current_wave_index += 1
	if current_wave_index >= waves.size():
		all_waves_completed.emit()
		return

	var wave: WaveData = waves[current_wave_index]
	_wave_active = true
	is_spawning = true
	wave_started.emit(current_wave_index)

	if wave.delay_before_wave > 0.0:
		await get_tree().create_timer(wave.delay_before_wave).timeout

	# Build a flat list of all enemies in this wave and shuffle them
	var spawn_queue: Array[PackedScene] = _build_shuffled_queue(wave)

	for index in spawn_queue.size():
		if index > 0 and wave.spawn_interval > 0.0:
			await get_tree().create_timer(wave.spawn_interval).timeout
		_spawn_enemy(spawn_queue[index])

	is_spawning = false
	if alive_enemies == 0:
		_on_wave_cleared()


func _build_shuffled_queue(wave: WaveData) -> Array[PackedScene]:
	var queue: Array[PackedScene] = []
	for entry in wave.entries:
		if not entry or not entry.scene:
			continue
		for i in entry.count:
			queue.append(entry.scene)
	queue.shuffle()
	return queue


func _spawn_enemy(scene: PackedScene) -> void:
	var instance := scene.instantiate()
	alive_enemies += 1

	instance.tree_exiting.connect(func() -> void:
		_last_death_position = instance.global_position, CONNECT_ONE_SHOT)
	instance.tree_exited.connect(_on_enemy_died, CONNECT_ONE_SHOT)

	get_parent().add_child(instance)
	instance.global_position = _get_random_spawn_position()

	if instance is Alien:
		var enemy_attack: Attack = instance.ranged_attack if instance.is_gun_alien else instance.melee_attack
		if enemy_attack != null:
			enemy_attack.damage = roundf(enemy_attack.damage * damage_multiplier(current_wave_index))

		var health: Health = instance.health
		var multiplier := health_multiplier(current_wave_index)
		health.max_health = roundf(health.max_health * multiplier)
		health.starting_health = roundf(health.starting_health * multiplier)
		health.current_health = health.starting_health
		health.update_health_bar()


static func damage_multiplier(wave_index: int) -> float:
	return pow(DAMAGE_GROWTH_PER_WAVE, wave_index)


static func health_multiplier(wave_index: int) -> float:
	return pow(HEALTH_GROWTH_PER_WAVE, wave_index)


func _get_random_spawn_position() -> Vector2:
	var world_to_viewport := get_canvas_transform()
	var center := world_to_viewport * global_position
	var zoom := world_to_viewport.get_scale().abs()
	var radii := _get_oval_radii(get_viewport_rect(), center, radius * maxf(zoom.x, zoom.y))
	var screen_position := center + Vector2.from_angle(randf() * TAU) * radii
	return world_to_viewport.affine_inverse() * screen_position


func _get_oval_radii(view: Rect2, center: Vector2, minimum_radius: float) -> Vector2:
	var half_size := (view.size * 0.5).max(Vector2.ONE)
	var farthest_corner := half_size + (center - view.get_center()).abs() + Vector2.ONE * SPAWN_PADDING
	# Scale both axes together until the oval encloses the padded viewport.
	var fit_scale := (farthest_corner / half_size).length()
	return half_size * maxf(fit_scale, minimum_radius / maxf(half_size.x, half_size.y))


func _on_enemy_died() -> void:
	if not is_inside_tree():
		return

	alive_enemies -= 1
	if alive_enemies == 0 and not is_spawning and not get_parent().is_queued_for_deletion():
		_on_wave_cleared()


func _on_wave_cleared() -> void:
	_drop_scraps(SkillTree.scraps_for_wave(current_wave_index))
	wave_completed.emit(current_wave_index)
	_wave_active = false
	start_next_wave.call_deferred()


# bursts the wave's scraps out as pickups, collected by hovering like coins
@warning_ignore("integer_division")
func _drop_scraps(amount: int) -> void:
	var pieces := mini(amount, MAX_SCRAP_PIECES)
	for i in pieces:
		var scrap := SCRAP_DROP.instantiate()
		# split evenly, with any remainder going to the first pieces
		scrap.value = amount / pieces + (1 if i < amount % pieces else 0)
		get_parent().add_child.call_deferred(scrap)
		scrap.position = _last_death_position


func _draw() -> void:
	if not Engine.is_editor_hint():
		return

	var viewport_size := Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	var view := Rect2(-viewport_size * 0.5, viewport_size)
	var radii := _get_oval_radii(view, Vector2.ZERO, radius)
	var outline := PackedVector2Array()
	const SEGMENTS := 48
	for index in SEGMENTS + 1:
		outline.append(Vector2.from_angle(TAU * float(index) / SEGMENTS) * radii)
	draw_polyline(outline, Color.ORANGE_RED, 2.0)
