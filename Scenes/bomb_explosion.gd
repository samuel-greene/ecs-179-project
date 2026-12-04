extends Node2D

@onready var explosion_sprite = $ExplosionSprite

# blast radius, set by AbilityManager so the shockwave ring matches the damage area
var radius: float = 150.0

func _ready():
	# the old frame-by-frame sprite is replaced by the code-built mushroom cloud
	explosion_sprite.hide()

	var cloud := MushroomCloud.new()
	cloud.shockwave_radius = radius
	add_child(cloud)
	cloud.finished.connect(queue_free)
