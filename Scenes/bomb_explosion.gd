extends Node2D

@onready var explosion_sprite = $ExplosionSprite

func _ready():
	# the old frame-by-frame sprite is replaced by the code-built mushroom cloud
	explosion_sprite.hide()

	var cloud := MushroomCloud.new()
	add_child(cloud)
	cloud.finished.connect(queue_free)
