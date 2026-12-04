extends Area2D
class_name Projectile

@onready var collider: CollisionShape2D = $Collider
@export var explosion_radius: float = 0.0

var velocity: Vector2 = Vector2.ZERO
var damage: float
var speed: float
var target_group: StringName

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func fire(direction: Vector2) -> void:
	velocity = direction.normalized() * speed
	rotation = direction.angle()
	
func _physics_process(delta: float) -> void:
	global_position += velocity * delta

func _on_body_entered(body: Node2D) -> void:
	handle_collision(body)

func _on_area_entered(area: Area2D) -> void:
	handle_collision(area)

func handle_collision(target: Node2D) -> void:
	if not target.is_in_group(target_group):
		return
		
	if explosion_radius > 0.0:
		var enemies = get_tree().get_nodes_in_group(target_group)
		
		for enemy in enemies:
			if not enemy is Node2D:
				continue
				
			if global_position.distance_to(enemy.global_position) <= explosion_radius:
				var enemy_health := enemy.get_node_or_null("Health") as Health
				if enemy_health != null:
					enemy_health.take_damage(damage)
					
		Effects.burst(global_position, Color.WHITE, 5, 80.0)
		Effects.blast_ring(global_position, explosion_radius, Color(0.55, 0.8, 1.0))
		queue_free()
		return
		
	var health := target.get_node_or_null("Health") as Health
	if health == null:
		return
		
	health.take_damage(damage)
	Effects.burst(global_position, Color.WHITE, 5, 80.0)
	queue_free()
