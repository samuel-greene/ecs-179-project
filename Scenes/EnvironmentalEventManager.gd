extends Node
class_name EnvironmentalEventManager

@onready var wave_spawner: WaveSpawner = get_parent().get_node("WaveSpawner")
@onready var event_announcement: Label = get_parent().get_node("HUD/EventAnnouncement")

var _active_wave: WaveData
var _event_active: bool = false

var _meteor_timer: Timer
var _event_timer: Timer
var _announcement_timer: Timer

var _freeze_start_timer: Timer
var _freeze_timer: Timer
var _freeze_wave: WaveData

func _ready() -> void:
	_meteor_timer = Timer.new()
	_meteor_timer.one_shot = false
	_meteor_timer.timeout.connect(_drop_meteor)
	add_child(_meteor_timer)

	_event_timer = Timer.new()
	_event_timer.one_shot = true
	_event_timer.timeout.connect(_end_meteor_shower)
	add_child(_event_timer)
	
	_announcement_timer = Timer.new()
	_announcement_timer.one_shot = true
	_announcement_timer.wait_time = 4.0
	_announcement_timer.timeout.connect(_hide_announcement)
	add_child(_announcement_timer)
	
	_freeze_start_timer = Timer.new()
	_freeze_start_timer.one_shot = true
	_freeze_start_timer.timeout.connect(_start_freeze)
	add_child(_freeze_start_timer)

	_freeze_timer = Timer.new()
	_freeze_timer.one_shot = true
	_freeze_timer.timeout.connect(_end_freeze)
	add_child(_freeze_timer)

	wave_spawner.wave_started.connect(_on_wave_started)
	
func _on_wave_started(wave_index: int) -> void:
	_end_meteor_shower()

	if wave_index < 0 or wave_index >= wave_spawner.waves.size():
		return

	var wave: WaveData = wave_spawner.waves[wave_index]

	if wave == null:
		return

	# Meteor Shower
	if wave.meteor_shower_enabled:
		_active_wave = wave
		_event_active = true
		
		_show_announcement("EMERGENCY WARNING!\nMeteor activity detected! Incoming impacts may damage invading aliens. Stay alert!")

		_meteor_timer.start(maxf(wave.meteor_interval, 0.1))
		_event_timer.start(maxf(wave.meteor_duration, 0.1))

		# Drop the first meteor immediately.
		_drop_meteor()

	# Freeze
	if wave.freeze_enabled:
		_freeze_wave = wave

		_show_announcement("TEMPERATURE ALERT!\nAn extreme cold front has swept through the neighborhood! Alien movement and attacks are temporarily frozen!")
		
		var total_enemy_count := 0
		for entry in wave.entries:
			if entry != null:
				total_enemy_count += entry.count

		var spawn_time := wave.delay_before_wave
		spawn_time += maxf(float(total_enemy_count - 1), 0.0) * wave.spawn_interval

		var freeze_start_delay := spawn_time + wave.freeze_interval
		_freeze_start_timer.start(maxf(freeze_start_delay, 0.1))


func _drop_meteor() -> void:
	if not _event_active or _active_wave == null:
		return

	var enemies := get_tree().get_nodes_in_group("enemies")

	if enemies.is_empty():
		print("METEOR: No enemies available to target.")
		return

	var target_enemy = enemies.pick_random()

	if not is_instance_valid(target_enemy):
		return

	var target_position: Vector2 = target_enemy.global_position

	# Lead moving enemies so the meteor has a better chance of hitting.
	if target_enemy is CharacterBody2D:
		target_position += target_enemy.velocity * 0.5

	var start_position := target_position + Vector2(-120, -220)

	_create_meteor(start_position, target_position)


func _create_meteor(start_position: Vector2, target_position: Vector2) -> void:
	var meteor := Node2D.new()
	var impact_radius: float = _active_wave.meteor_impact_radius
	meteor.z_index = 10

	var trail := Line2D.new()
	trail.points = PackedVector2Array([
		Vector2(-12, -35),
		Vector2(0, 0)
	])
	trail.width = 9.0
	trail.default_color = Color(1.0, 0.45, 0.1)
	meteor.add_child(trail)

	var body := Polygon2D.new()
	var points := PackedVector2Array()
	for i in 12:
		var angle := TAU * float(i) / 12.0
		points.append(Vector2(cos(angle), sin(angle)) * 9.0)
	body.polygon = points
	body.color = Color(1.0, 0.8, 0.25)
	meteor.add_child(body)

	wave_spawner.get_parent().add_child(meteor)
	meteor.global_position = start_position

	var tween := meteor.create_tween()
	tween.tween_property(
		meteor,
		"global_position",
		target_position,
		0.65
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tween.finished.connect(func():
		if _event_active:
			_apply_meteor_damage(target_position)
			_show_impact(target_position, impact_radius)
		meteor.queue_free()
	)
	

func _apply_meteor_damage(position: Vector2) -> void:
	if _active_wave == null:
		return

	var enemies = get_tree().get_nodes_in_group("enemies")

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		var reach: float = _active_wave.meteor_impact_radius
		reach += MouseAttackZone.body_radius(enemy)

		var distance: float = enemy.global_position.distance_to(position)

		if distance <= reach:
			enemy.health.take_damage(_active_wave.meteor_damage)

func _show_impact(position: Vector2, impact_radius: float) -> void:
	var impact := Polygon2D.new()
	var points := PackedVector2Array()

	for i in 24:
		var angle := TAU * float(i) / 24.0
		points.append(Vector2(cos(angle), sin(angle)) * 1.0)

	impact.polygon = points
	impact.color = Color(1.0, 0.35, 0.05, 0.8)
	impact.global_position = position
	impact.z_index = 9

	wave_spawner.get_parent().add_child(impact)

	var tween := impact.create_tween()
	tween.tween_property(
		impact,
		"scale",
		Vector2.ONE * impact_radius,
		0.2
	)
	tween.parallel().tween_property(impact, "modulate:a", 0.0, 0.2)
	tween.finished.connect(impact.queue_free)


func _end_meteor_shower() -> void:
	_event_active = false
	_active_wave = null

	if _meteor_timer != null:
		_meteor_timer.stop()

	if _event_timer != null:
		_event_timer.stop()
		
func _start_freeze() -> void:
	if _freeze_wave == null:
		return

	var enemies := get_tree().get_nodes_in_group("enemies")

	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.has_method("freeze"):
			enemy.freeze()

	_freeze_timer.start(maxf(_freeze_wave.freeze_duration, 0.1))
	
func _end_freeze() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.has_method("unfreeze"):
			enemy.unfreeze()
			
	_freeze_wave = null

func _hide_announcement() -> void:
	event_announcement.hide()
	
func _show_announcement(message: String) -> void:
	event_announcement.text = message
	event_announcement.show()
	_announcement_timer.start()
