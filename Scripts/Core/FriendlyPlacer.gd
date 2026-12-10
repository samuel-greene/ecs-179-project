extends Node2D

const FRIENDLY_V1 = preload("res://Scenes/Friendlies/Friend_v1.tscn")
const WIZARD = preload("res://Scenes/Friendlies/Wizard.tscn")
const HEALER = preload("res://Scenes/Friendlies/Healer.tscn")
const MOWER = preload("res://Scenes/Friendlies/Mower.tscn")

const UNIT_SPACING := 44.0

var number_friendlies := 0
var units_per_click := 1
var placing := false
var preview: Node2D

@onready var friendly_counter: Label = $"../HUD/FriendlyCounter"
@onready var wave_spawner: WaveSpawner = $"../WaveSpawner"


func begin_placement() -> void:
	# Buildings go on their lots first, then units.
	var building_placer := get_node_or_null("../BuildingPlacer") as BuildingPlacer
	if building_placer == null:
		building_placer = BuildingPlacer.new()
		building_placer.name = "BuildingPlacer"
		get_parent().add_child.call_deferred(building_placer)
	if building_placer.has_pending():
		await building_placer.finished
	start_placing()


func start_placing() -> void:
	number_friendlies = GameData.friendly_count + GameData.wizard_count + GameData.healer_count + GameData.mower_count
	if number_friendlies <= 0:
		wave_spawner.start_next_wave.call_deferred()
		return

	placing = true
	_update_counter()
	friendly_counter.show()
	create_preview()


func _process(_delta: float) -> void:
	if placing and is_instance_valid(preview):
		preview.global_position = get_global_mouse_position()


func _input(event: InputEvent) -> void:
	if not placing or not (event is InputEventMouseButton) or not event.pressed:
		return

	match event.button_index:
		KEY_9:
			units_per_click = 9
			_update_counter()
		MOUSE_BUTTON_WHEEL_UP:
			units_per_click = mini(units_per_click + 1, number_friendlies)
			_update_counter()
		MOUSE_BUTTON_WHEEL_DOWN:
			units_per_click = maxi(units_per_click - 1, 1)
			_update_counter()
		MOUSE_BUTTON_LEFT:
			place_friendly()
			UISounds.play("friendly_spawn", 0.05)
		_:
			return
	get_viewport().set_input_as_handled()


func place_friendly() -> void:
	if not placing:
		return

	var count := mini(units_per_click, number_friendlies)
	var columns := ceili(sqrt(float(count)))
	var rows := ceili(float(count) / columns)
	var view_bounds := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var padding := minf(UNIT_SPACING * 0.5, minf(view_bounds.size.x, view_bounds.size.y) * 0.5)
	var placement_bounds := view_bounds.grow(-padding)
	var formation := Vector2(columns - 1, rows - 1)
	var room_per_unit := placement_bounds.size / formation.max(Vector2.ONE)
	var spacing := minf(UNIT_SPACING, minf(room_per_unit.x, room_per_unit.y))
	var margin := formation * spacing * 0.5
	var center := get_global_mouse_position().clamp(
		placement_bounds.position + margin, placement_bounds.end - margin
	)
	for index in count:
		var row := floori(float(index) / columns)
		var columns_in_row := mini(columns, count - row * columns)
		var offset := Vector2(
			index % columns - (columns_in_row - 1) * 0.5,
			row - (rows - 1) * 0.5
		) * spacing
		_spawn_friendly(center + offset)

	GameData.save_progress()
	number_friendlies -= count
	preview.queue_free()
	preview = null
	if number_friendlies > 0:
		units_per_click = mini(units_per_click, number_friendlies)
		_update_counter()
		create_preview()
	else:
		placing = false
		friendly_counter.hide()
		wave_spawner.start_next_wave.call_deferred()


func _spawn_friendly(at: Vector2) -> void:
	var scene := _get_next_unit_scene()
	if scene == FRIENDLY_V1:
		GameData.friendly_count -= 1
	elif scene == WIZARD:
		GameData.wizard_count -= 1
	elif scene == MOWER:
		GameData.mower_count -= 1
	else:
		GameData.healer_count -= 1
		
	var friendly := scene.instantiate() as Node2D
	var battle := get_tree().current_scene as Node2D
	friendly.position = battle.to_local(at)
	battle.add_child(friendly)
	SkillTree.apply_to_ally(friendly)
	PlacementFX.play(friendly)


func _update_counter() -> void:
	friendly_counter.text = "Units left: %d  |  Per click: %d\nScroll to adjust  |  Click to place" % [
		number_friendlies, units_per_click
	]


func create_preview() -> void:
	var scene := _get_next_unit_scene()
	preview = scene.instantiate() as Node2D
	preview.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(preview)
	preview.remove_from_group("friendlies")
	preview.global_position = get_global_mouse_position()
	preview.modulate.a = 0.5

func _get_next_unit_scene() -> PackedScene:
	if GameData.friendly_count > 0:
		return FRIENDLY_V1
	elif GameData.healer_count > 0:
		return HEALER
	elif GameData.wizard_count > 0:
		return WIZARD
	else:
		return MOWER
