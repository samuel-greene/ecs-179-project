extends Label

## Seconds between the "wave cleared" and "wave start" sounds, so they don't overlap
const START_SOUND_DELAY := 0.8

@export var spawner: WaveSpawner


func _ready() -> void:
	spawner.wave_started.connect(_on_wave_started)
	spawner.wave_completed.connect(_on_wave_completed)
	spawner.all_waves_completed.connect(_show_completed)
	_show_wave(maxi(0, spawner.current_wave_index))


# the timer doesn't run while paused, so wave 1's sound waits until friendlies are placed
func _on_wave_started(index: int) -> void:
	_show_wave(index)
	var delay := 0.1 if index == 0 else START_SOUND_DELAY
	get_tree().create_timer(delay, false).timeout.connect(UISounds.play.bind("wave_start"))


# the last wave gets the bigger "all cleared" sound instead
func _on_wave_completed(index: int) -> void:
	if index < spawner.waves.size() - 1:
		UISounds.play("wave_cleared")


func _show_wave(index: int) -> void:
	text = "Wave %d / %d" % [index + 1, spawner.waves.size()]


func _show_completed() -> void:
	text = "All %d waves cleared" % spawner.waves.size()
	UISounds.play("all_waves_cleared")
