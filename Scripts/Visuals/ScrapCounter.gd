extends "res://Scripts/Visuals/CoinCounter.gd"
## Shows GameData.scraps. Inherits the coin counter's pop and its pickup fly-in animation.


func _process(_delta: float) -> void:
	if GameData.scraps == _shown:
		return

	if _shown != -1:
		pivot_offset = size / 2.0
		scale = Vector2(1.2, 1.2)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.15)

	_shown = GameData.scraps
	_label.text = str(_shown)
