extends Node2D

@onready var explosion_sprite = $ExplosionSprite

func _ready():
	explosion_sprite.play("explode")
	explosion_sprite.animation_finished.connect(_on_animation_finished)

func _on_animation_finished():
	queue_free()
