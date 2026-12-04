class_name NodeUtils

## Finds the closest node in a specific group relative to a source position.
static func get_closest_node_in_group(
	source_node: Node2D,
	group_name: StringName,
	can_target: Callable = Callable(),
	max_distance_squared: float = INF
) -> Node2D:
	var closest_node: Node2D = null
	var shortest_distance_squared := INF
	var source_pos: Vector2 = source_node.global_position
	var viewport := source_node.get_viewport()

	for node in source_node.get_tree().get_nodes_in_group(group_name):
		if not node is Node2D or node.is_queued_for_deletion() or node.get_viewport() != viewport:
			continue

		var distance_squared := source_pos.distance_squared_to(node.global_position)
		if distance_squared > max_distance_squared or distance_squared >= shortest_distance_squared:
			continue
		if can_target.is_valid() and not can_target.call(node):
			continue

		shortest_distance_squared = distance_squared
		closest_node = node

	return closest_node


## Squared radius of a world-space circle covering a fraction of the viewport.
static func viewport_radius_squared(node: Node2D, area_fraction: float) -> float:
	var viewport_area := node.get_viewport_rect().get_area()
	var canvas_area_scale := absf(node.get_canvas_transform().determinant())
	return viewport_area * area_fraction / (PI * canvas_area_scale)
