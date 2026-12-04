extends Node

const SAVE_PATH := "user://highscore.cfg"
const PROGRESS_PATH := "user://progress.cfg"

var currency: int = 300
var friendly_count: int = 1
var wizard_count: int = 0
# one-time Abilities tab purchases (saved between launches)
var bomb_unlocked: bool = false
var knockback_unlocked: bool = false

# wave tracking for the end screen (WaveIndicator keeps these up to date)
var current_wave: int = 0
var total_waves: int = 0

# furthest wave ever reached (saved between launches)
var best_wave: int = 0
# wave reached in the most recent run (saved with the progress, cleared by New Game)
var last_wave: int = 0

# skill tree currency and levels, track id -> level (saved between launches, see SkillTree.gd)
var scraps: int = 0
var skill_levels: Dictionary = {}


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_wave = int(config.get_value("scores", "best_wave", 0))
	load_progress()


func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(PROGRESS_PATH) != OK:
		return
	scraps = int(config.get_value("skills", "scraps", 0))
	skill_levels = config.get_value("skills", "levels", {})
	bomb_unlocked = bool(config.get_value("unlocks", "bomb", false))
	knockback_unlocked = bool(config.get_value("unlocks", "knockback", false))
	last_wave = int(config.get_value("run", "last_wave", 0))


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("skills", "scraps", scraps)
	config.set_value("skills", "levels", skill_levels)
	config.set_value("unlocks", "bomb", bomb_unlocked)
	config.set_value("unlocks", "knockback", knockback_unlocked)
	config.set_value("run", "last_wave", last_wave)
	config.save(PROGRESS_PATH)


func record_last_wave(wave: int) -> void:
	if wave == last_wave:
		return
	last_wave = wave
	save_progress()


# true when a save holds any progress worth continuing (the title screen asks Continue or New Game)
func has_save() -> bool:
	if not FileAccess.file_exists(PROGRESS_PATH):
		return false
	return last_wave > 0 or scraps > 0 or not skill_levels.is_empty() or bomb_unlocked or knockback_unlocked


# New Game: drops the saved progress (the best wave high score is kept)
func start_new_game() -> void:
	reset_progress()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESS_PATH))


# clears scraps, skill levels and the one-time unlocks (testing helper in the Upgrades tab)
func reset_progress() -> void:
	scraps = 0
	last_wave = 0
	skill_levels = {}
	bomb_unlocked = false
	knockback_unlocked = false
	save_progress()


# returns true if this is a new best
func record_wave(wave: int) -> bool:
	if wave <= best_wave:
		return false
	best_wave = wave
	var config := ConfigFile.new()
	config.set_value("scores", "best_wave", best_wave)
	config.save(SAVE_PATH)
	return true
