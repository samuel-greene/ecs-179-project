extends Control

const MAX_HIGHLIGHTS = 8
var shader_material: ShaderMaterial

func _ready():
	shader_material = material as ShaderMaterial
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shader_material.set_shader_parameter("overlay_size", size)
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)

func highlight_areas(rects: Array[Rect2]):
	shader_material.set_shader_parameter("overlay_size", size)
	print("Highlight areas received: ", rects)
	print("Overlay size: ", size)
	var count = min(rects.size(), MAX_HIGHLIGHTS)
	var shader_rects = PackedVector4Array()

	for i in range(count):
		var rect = rects[i]
		shader_rects.append(Vector4(
			rect.position.x,
			rect.position.y,
			rect.end.x,
			rect.end.y
		))

	shader_material.set_shader_parameter("highlight_rects", shader_rects)
	shader_material.set_shader_parameter("highlight_count", count)
	print("Shader highlight count: ", shader_material.get_shader_parameter("highlight_count"))
	print("Shader rectangles: ", shader_material.get_shader_parameter("highlight_rects"))

func clear_highlights():
	shader_material.set_shader_parameter("highlight_count", 0)
