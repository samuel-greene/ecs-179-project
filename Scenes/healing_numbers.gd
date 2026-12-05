extends Node2D

@onready var label: Label = $Label

@export var duration: float = 0.6
@export var pixels: int = 40

func setup(amount: float):
	label.text = "+%d" % roundi(amount)
	z_index = 6

	var tween = create_tween().set_parallel(true)

	tween.tween_property(self, "position:y", position.y - pixels, duration)
	tween.tween_property(self, "modulate:a", 0.0, duration)

	tween.chain().tween_callback(queue_free)
