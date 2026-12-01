extends Label

@export var spawner: WaveSpawner


func _ready() -> void:
	spawner.wave_started.connect(_show_wave)
	spawner.all_waves_completed.connect(_show_completed)
	_show_wave(maxi(0, spawner.current_wave_index))


func _show_wave(index: int) -> void:
	text = "Wave %d / %d" % [index + 1, spawner.waves.size()]


func _show_completed() -> void:
	text = "All %d waves cleared" % spawner.waves.size()
