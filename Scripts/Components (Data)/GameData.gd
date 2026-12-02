extends Node

const SAVE_PATH := "user://highscore.cfg"

var currency: int = 300
var friendly_count: int = 1
var wizard_count: int = 0
var bomb_unlocked: bool = false
var knockback_unlocked: bool = false

# wave tracking for the end screen (WaveIndicator keeps these up to date)
var current_wave: int = 0
var total_waves: int = 0

# furthest wave ever reached (saved between launches)
var best_wave: int = 0


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_wave = int(config.get_value("scores", "best_wave", 0))


# returns true if this is a new best
func record_wave(wave: int) -> bool:
	if wave <= best_wave:
		return false
	best_wave = wave
	var config := ConfigFile.new()
	config.set_value("scores", "best_wave", best_wave)
	config.save(SAVE_PATH)
	return true
