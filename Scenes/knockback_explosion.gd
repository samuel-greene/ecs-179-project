extends Node2D

@onready var knockback_sprite = $KnockbackSprite

func _ready():
	knockback_sprite.play("knockback")
	knockback_sprite.animation_finished.connect(_on_animation_finished)

func _on_animation_finished():
	queue_free()
