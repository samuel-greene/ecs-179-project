extends Node

const SAVE_PATH := "user://highscore.cfg"
const PROGRESS_PATH := "user://progress.cfg"
const STARTING_GOLD := 100
const STARTING_SCRAPS := 1
const STARTING_FRIENDLIES := 1

var currency: int = STARTING_GOLD
var friendly_count: int = STARTING_FRIENDLIES
var wizard_count: int = 0
var healer_count: int = 0
var mower_count: int = 0
var shop_tutorial_seen := false
## the battle's emergency alert only shows on the first battle of a save
var intro_seen := false

# one-time Abilities tab purchases (saved between launches)
var bomb_unlocked: bool = false
var knockback_unlocked: bool = false
# NEW: Buildings tab purchases (saved between launches)
var zapper_owned: bool = false
var sprinkler_owned: bool = false
# NEW: which lot each building was placed on (building id -> lot name), kept until New Game
var building_lots: Dictionary = {}

# wave tracking for the end screen (WaveIndicator keeps these up to date)
var current_wave: int = 0
var total_waves: int = 0

# furthest wave ever reached (saved between launches)
var best_wave: int = 0
# wave reached in the most recent run (saved with the progress, cleared by New Game)
var last_wave: int = 0

# unit purchase currency and skill levels (saved between launches)
var scraps: int = STARTING_SCRAPS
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
	scraps = int(config.get_value("skills", "scraps", STARTING_SCRAPS))
	skill_levels = config.get_value("skills", "levels", {})
	bomb_unlocked = bool(config.get_value("unlocks", "bomb", false))
	knockback_unlocked = bool(config.get_value("unlocks", "knockback", false))
	zapper_owned = bool(config.get_value("buildings", "zapper", false))  # NEW
	sprinkler_owned = bool(config.get_value("buildings", "sprinkler", false))  # NEW
	building_lots = config.get_value("buildings", "lots", {})  # NEW
	last_wave = int(config.get_value("run", "last_wave", 0))
	currency = int(config.get_value("run", "gold", STARTING_GOLD))
	friendly_count = int(config.get_value("run", "friendly_count", STARTING_FRIENDLIES))
	wizard_count = int(config.get_value("run", "wizard_count", 0))
	mower_count = int(config.get_value("run", "mower_count", 0))
	# Older progress resets wrote a zero balance even when there was no run to continue.
	if not config.has_section_key("run", "gold") and scraps == 0 and last_wave == 0 \
			and skill_levels.is_empty() and not bomb_unlocked and not knockback_unlocked:
		scraps = STARTING_SCRAPS
		
	shop_tutorial_seen = bool(config.get_value("tutorial", "shop_seen", false))
	intro_seen = bool(config.get_value("tutorial", "intro_seen", false))


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("skills", "scraps", scraps)
	config.set_value("skills", "levels", skill_levels)
	config.set_value("unlocks", "bomb", bomb_unlocked)
	config.set_value("unlocks", "knockback", knockback_unlocked)
	config.set_value("buildings", "zapper", zapper_owned)  # NEW
	config.set_value("buildings", "sprinkler", sprinkler_owned)  # NEW
	config.set_value("buildings", "lots", building_lots)  # NEW
	config.set_value("run", "last_wave", last_wave)
	config.set_value("run", "gold", currency)
	config.set_value("run", "friendly_count", friendly_count)
	config.set_value("run", "wizard_count", wizard_count)
	config.set_value("run", "mower_count", mower_count)
	config.set_value("tutorial", "shop_seen", shop_tutorial_seen)
	config.set_value("tutorial", "intro_seen", intro_seen)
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
	return last_wave > 0 or not skill_levels.is_empty() or bomb_unlocked or knockback_unlocked \
		or zapper_owned or sprinkler_owned \
		or currency != STARTING_GOLD or scraps != STARTING_SCRAPS \
		or friendly_count != STARTING_FRIENDLIES or wizard_count != 0 or mower_count != 0


# New Game: drops the saved progress (the best wave high score is kept)
func start_new_game() -> void:
	reset_progress()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESS_PATH))


# restores the starting resources and clears progression (testing helper in the Upgrades tab)
func reset_progress() -> void:
	currency = STARTING_GOLD
	scraps = STARTING_SCRAPS
	friendly_count = STARTING_FRIENDLIES
	wizard_count = 0
	mower_count = 0
	last_wave = 0
	skill_levels = {}
	bomb_unlocked = false
	knockback_unlocked = false
	zapper_owned = false  # NEW
	sprinkler_owned = false  # NEW
	building_lots = {}  # NEW
	shop_tutorial_seen = false
	intro_seen = false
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
