
extends Node2D

var stars: Array[Dictionary] = []
var spawn_timer := 0.0

func _ready() -> void:
	randomize()

func _process(delta: float) -> void:
	spawn_timer -= delta
	
	if spawn_timer <= 0:
		spawn_star()
		spawn_timer = randf_range(5, 10)
		
	for i in range(stars.size() - 1, -1, -1):
		stars[i].pos += stars[i].velocity * delta
		stars[i].life -= delta
		
		var pos: Vector2 = stars[i].pos
		var size = get_viewport_rect().size
		
		if (pos.x < -150 or pos.x > size.x + 150 or
			pos.y < -150 or pos.y > size.y + 150):
			stars.remove_at(i)
			
	queue_redraw()



func spawn_star() -> void:
	var screen_size = get_viewport_rect().size
	
	var edge = randi_range(0, 3)
	var pos: Vector2
	var direction: Vector2
	
	match edge:
		0:
			pos = Vector2(randf_range(0, screen_size.x), -50)
			direction = Vector2(randf_range(-0.7, 0.7), 1).normalized()
			
		1:
			pos = Vector2(randf_range(0, screen_size.x), screen_size.y + 50)
			direction = Vector2(randf_range(-0.7, 0.7), -1).normalized()
			
		2: 
			pos = Vector2(-50, randf_range(0, screen_size.y))
			direction = Vector2(1, randf_range(-0.7, 0.7)).normalized()
			
		3: 
			pos = Vector2(screen_size.x + 50, randf_range(0, screen_size.y))
			direction = Vector2(-1, randf_range(-0.7, 0.7)).normalized()
			
	var speed = randf_range(300.0, 600.0)
	
	stars.append({
		"pos": pos,
		"velocity": direction * speed,
		"length": randf_range(35.0, 80.0),
		"life": 5.0
	})


func _draw() -> void:
	for star in stars:
		var pos: Vector2 = star.pos
		var trail = pos - star.velocity.normalized() * star.length
		
		var alpha = clamp(star.life / 0.3, 0.0, 1.0)
		
		draw_line(
			trail, pos,
			Color(0.55, 0.75, 1.0, alpha * 0.25),
			5.0, true
		)
		
		draw_line(
			trail, pos,
			Color(0.85, 0.93, 1.0, alpha),
			2.0, true
		)
