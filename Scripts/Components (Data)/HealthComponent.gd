extends Node
class_name Health

@export var max_health: float = 20
@export var starting_health: float = 20
@export var health_bar: ProgressBar
@export var damage_number_scene: PackedScene
@export var healing_number_scene: PackedScene

signal healed(amount: float)
signal received_damage(amount: float)
signal died

var current_health: float = 20

func _ready() -> void:
	current_health = starting_health
	update_health_bar()
	

func take_damage(amount: float, play_sound: bool = true):
	if current_health <= 0:
		return
	
	var damage_taken = 0
	if current_health - amount > 0:
		current_health -= amount
		update_health_bar()
		damage_taken = amount
		print(get_parent().name + ": " + str(current_health))
	else:
		damage_taken = current_health
		current_health = 0
		
		if health_bar != null:
				health_bar.visible = false
	
	received_damage.emit(damage_taken)
	show_damage_number(damage_taken)
	if play_sound:
		UISounds.play("hit", 0.1)
	
	if current_health == 0:
		died.emit()
		print(get_parent().name + " died")

func gain_health(amount: float):
	var old_health = current_health
	current_health = minf(current_health + amount, max_health)
	var health_gained = current_health - old_health
	
	update_health_bar()
	
	if health_gained > 0:
		healed.emit(health_gained)
		show_healing_number(health_gained)

#Updates the health bar of a character if they have one assigned through the 
#inspector	
func update_health_bar():
	#if character has a health bar assigned, update it
	if health_bar == null:
		return
	else:
		health_bar.max_value = max_health
		health_bar.value = current_health
		
		
func show_damage_number(amount:float):
	if damage_number_scene == null:
		return
		
	var damage_number = damage_number_scene.instantiate()
	get_tree().current_scene.add_child(damage_number)
	
	damage_number.global_position = get_parent().global_position + Vector2(0, -30)
	damage_number.setup(amount)
	
func show_healing_number(amount: float):
	if healing_number_scene == null or amount <= 0:
		return
		
	var healing_number = healing_number_scene.instantiate()
	get_tree().current_scene.add_child(healing_number)
	
	healing_number.global_position = get_parent().global_position + Vector2(0, -30)
	healing_number.setup(amount)
