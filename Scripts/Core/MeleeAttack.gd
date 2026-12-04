extends Attack
class_name MeleeAttack

# above 0, hits push the target away (Henchman Brawler)
@export var knockback_force: float = 0.0


func _perform_attack(target: Node2D) -> bool:
	var health := target.get_node_or_null("Health") as Health
	if health == null:
		push_warning("Target " + target.name + " has no valid Health component")
		return false

	UISounds.play("melee", 0.1)
	health.take_damage(damage, false)
	if knockback_force > 0.0 and target.has_method("apply_knockback"):
		target.apply_knockback(global_position.direction_to(target.global_position), knockback_force)
	return true
