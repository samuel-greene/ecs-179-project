extends HBoxContainer

@onready var _label: Label = $Count

var _shown: int = -1


func _process(_delta: float) -> void:
	if GameData.currency == _shown:
		return

	# small pop when coins are collected
	if _shown != -1:
		pivot_offset = size / 2.0
		scale = Vector2(1.2, 1.2)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.15)

	_shown = GameData.currency
	_label.text = str(_shown)


func animate_pickup(coin: Sprite2D) -> void:
	var icon: TextureRect = $Icon
	var viewport_to_hud := get_canvas_transform().affine_inverse()
	var start := viewport_to_hud * coin.get_global_transform_with_canvas()
	var start_scale := start.get_scale().abs()

	var flying_coin := Sprite2D.new()
	flying_coin.texture = coin.texture
	flying_coin.position = start.origin
	flying_coin.scale = start_scale
	flying_coin.z_index = 1
	get_canvas_layer_node().add_child(flying_coin)

	var flight := flying_coin.create_tween()
	flight.tween_method(func(progress: float) -> void:
		var goal := viewport_to_hud * (
			icon.get_global_transform_with_canvas() * (icon.size * 0.5)
		)
		var arc := Vector2.UP * sin(progress * PI) * 32.0
		flying_coin.position = start.origin.lerp(goal, progress) + arc
		flying_coin.scale = start_scale.lerp(Vector2.ONE, progress)
	, 0.0, 1.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	flight.tween_callback(flying_coin.queue_free)
