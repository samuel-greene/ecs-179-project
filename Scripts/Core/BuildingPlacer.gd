extends Node2D
class_name BuildingPlacer
## Puts the player's buildings on the lots at the start of a battle. A building is
## only placed by hand once: its lot is saved in GameData.building_lots and it goes
## straight back there every battle after, until New Game. Newly bought buildings
## are placed by hand first, then FriendlyPlacer starts unit placement (it waits
## for `finished`). Damage carries over between waves, and a destroyed building is
## gone until the next battle. A built-on lot turns to grass.

signal finished

const LOT_HIGHLIGHT := Color(1.0, 0.92, 0.4)
const GRASS_LOT_PATH := "res://Sprites/grass_lot.png"

var placing := false

var _lots: Array[Sprite2D] = []
var _taken: Dictionary = {}  # lot -> building id
var _queue: Array[String] = []  # building ids still to place
var _building_lot: Dictionary = {}  # building id -> lot
var _preview: Building
var _hover_lot: Sprite2D

@onready var _prompt: Label = $"../HUD/FriendlyCounter"


## Buildings bought in the shop, in the order they get placed.
static func owned_building_ids() -> Array[String]:
	var ids: Array[String] = []
	if GameData.zapper_owned:
		ids.append("zapper")
	if GameData.sprinkler_owned:
		ids.append("sprinkler")
	return ids


func has_pending() -> bool:
	return not owned_building_ids().is_empty()


func _ready() -> void:
	_begin.call_deferred()


func _begin() -> void:
	var lots_node := get_tree().current_scene.find_child("Lots", true, false)
	if lots_node != null:
		for child in lots_node.get_children():
			if child is Sprite2D:
				_lots.append(child)

	# buildings with a saved lot go straight back on it; the rest wait to be placed
	_queue.clear()
	for id in owned_building_ids():
		var saved_lot := _lot_named(GameData.building_lots.get(id, ""))
		if saved_lot != null and not _taken.has(saved_lot):
			_taken[saved_lot] = id
			_building_lot[id] = saved_lot
			_spawn(id)
		else:
			_queue.append(id)
	if _queue.is_empty() or _lots.is_empty():
		finished.emit()
		return
	placing = true
	_prompt.show()
	_next_preview()


func _next_preview() -> void:
	if _queue.is_empty() or _free_lots().is_empty():
		placing = false
		_prompt.hide()
		queue_redraw()
		finished.emit()
		return

	_preview = _make_building(_queue[0])
	_preview.is_preview = true
	_preview.process_mode = Node.PROCESS_MODE_DISABLED
	_preview.modulate.a = 0.6
	add_child(_preview)
	_preview.global_position = get_global_mouse_position()
	_prompt.text = "Click a highlighted lot to build the %s\nBuildings left: %d" % [
		_preview.display_name, _queue.size()
	]


func _process(_delta: float) -> void:
	if not placing or not is_instance_valid(_preview):
		return
	var mouse := get_global_mouse_position()
	_hover_lot = _lot_at(mouse)
	# snap onto a lot when hovering one, otherwise follow the mouse
	_preview.global_position = _hover_lot.global_position if _hover_lot != null else mouse
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not placing or not (event is InputEventMouseButton) or not event.pressed:
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	get_viewport().set_input_as_handled()

	var lot := _lot_at(get_global_mouse_position())
	if lot == null:
		UISounds.play("error")
		return

	var id: String = _queue.pop_front()
	_preview.queue_free()
	_preview = null
	_taken[lot] = id
	_building_lot[id] = lot
	GameData.building_lots[id] = String(lot.name)  # remembered until New Game
	GameData.save_progress()
	_spawn(id)
	UISounds.play("friendly_spawn", 0.05)
	_next_preview()


func _spawn(id: String) -> void:
	var lot: Sprite2D = _building_lot[id]
	var building := _make_building(id)
	get_tree().current_scene.add_child(building)
	building.global_position = lot.global_position
	PlacementFX.play(building)
	# grass grows over the dirt once something's built on it
	if ResourceLoader.exists(GRASS_LOT_PATH):
		lot.texture = load(GRASS_LOT_PATH)


func _make_building(id: String) -> Building:
	match id:
		"zapper":
			return BugZapper.new()
		"sprinkler":
			return Sprinkler.new()
	return null


func _lot_named(lot_name: String) -> Sprite2D:
	for lot in _lots:
		if String(lot.name) == lot_name:
			return lot
	return null


func _free_lots() -> Array[Sprite2D]:
	var free: Array[Sprite2D] = []
	for lot in _lots:
		if not _taken.has(lot):
			free.append(lot)
	return free


func _lot_at(point: Vector2) -> Sprite2D:
	for lot in _free_lots():
		if _lot_rect(lot).has_point(point):
			return lot
	return null


func _lot_rect(lot: Sprite2D) -> Rect2:
	return lot.get_global_transform() * lot.get_rect()


# pulsing outline on every free lot while placing
func _draw() -> void:
	if not placing:
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 200.0)
	for lot in _free_lots():
		var rect := _lot_rect(lot)
		var local := Rect2(to_local(rect.position), rect.size)
		var alpha := 1.0 if lot == _hover_lot else 0.35 + 0.4 * pulse
		draw_rect(local, Color(LOT_HIGHLIGHT, alpha * 0.15))
		draw_rect(local, Color(LOT_HIGHLIGHT, alpha), false, 4.0)
