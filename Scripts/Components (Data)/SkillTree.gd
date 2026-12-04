extends RefCounted
class_name SkillTree
## Skill tree data and effects. Levels live in GameData.skill_levels and are bought with gold.
## Each track has 4 stat levels, then a capstone perk at level 5.

const GOLD_PER_LEVEL := 50
const MAX_LEVEL := 5
const STAT_LEVELS := 4
## A cleared wave pays its wave number, up to this cap.
const MAX_SCRAPS_PER_WAVE := 5

## Henchman: damage and health per level, Brawler knockback force
const HENCHMAN_STEP := 0.2
const BRAWLER_FORCE := 250.0
## Wizard: damage and fire rate per level, Fireburst blast radius
const WIZARD_DAMAGE_STEP := 0.2
const WIZARD_RATE_STEP := 0.1
const FIREBURST_RADIUS := 60.0
## Cursor Power: flat damage per level, Overcharge doubles every Nth pulse
const MOUSE_DAMAGE_STEP := 1
const OVERCHARGE_EVERY := 4
## Cursor Reach: maximum circle radius and the Rapid Pulse cooldown multiplier
const MOUSE_MAX_RADIUS := 150.0
const RAPID_PULSE := 0.8
## Coin Magnet: added pickup radius per rank, including the capstone
const COIN_MAGNET_STEP := 40.0
## Bomb: damage and radius per level, Quick Fuse cooldown multiplier
const BOMB_DAMAGE_STEP := 0.15
const BOMB_RADIUS_STEP := 0.1
const QUICK_FUSE := 0.6
## Knockback: force and radius per level, Shock damage
const KNOCKBACK_FORCE_STEP := 0.15
const KNOCKBACK_RADIUS_STEP := 0.1
const SHOCK_DAMAGE := 5.0
## NEW: buildings: range and damage per level, plus each capstone
const BUILDING_RANGE_STEP := 0.12
const BUILDING_DAMAGE_STEP := 0.15
const ZAPPER_TARGETS := 3
const OVERLOAD_TARGETS := 5
const SPRINKLER_SLOW := 0.6
const DEEP_FREEZE_SLOW := 0.35

const TRACKS: Array[Dictionary] = [
	{
		"id": "henchman", "name": "Henchman", "branch": "allies",
		"icon": preload("res://Sprites/friendly.png"),
		"level_text": "+20% damage and health",
		"capstone": "Brawler", "capstone_text": "Punches knock aliens back",
		"requires": "",
	},
	{
		"id": "wizard", "name": "Wizard", "branch": "allies",
		"icon": preload("res://Sprites/Wizard.png"),
		"level_text": "+20% damage, +10% fire rate",
		"capstone": "Fireburst", "capstone_text": "Fireballs explode on impact",
		"requires": "",
	},
	{
		"id": "mouse_damage", "name": "Cursor Power", "branch": "base",
		"icon": preload("res://Sprites/mouseIcon.png"),
		"level_text": "+1 damage",
		"capstone": "Overcharge", "capstone_text": "Every 4th pulse hits twice as hard",
		"requires": "",
	},
	{
		"id": "mouse", "name": "Cursor Reach", "branch": "base",
		"icon": preload("res://Sprites/mouseIcon.png"),
		"level_text": "Larger damage circle",
		"capstone": "Rapid Pulse", "capstone_text": "150 px radius and 25% faster pulses",
		"requires": "",
	},
	{
		"id": "coin_magnet", "name": "Coin Magnet", "branch": "base",
		"icon": preload("res://Sprites/coin.png"),
		"level_text": "+40 px magnet radius",
		"capstone": "Wide Sweep", "capstone_text": "Collect gold within 200 px of the cursor",
		"requires": "",
	},
	{
		"id": "bomb", "name": "Bomb", "branch": "abilities",
		"icon": preload("res://Sprites/bomb.png"),
		"level_text": "+15% damage, +10% blast size",
		"capstone": "Quick Fuse", "capstone_text": "40% shorter cooldown",
		"requires": "bomb",
	},
	{
		"id": "knockback", "name": "Knockback", "branch": "abilities",
		"icon": preload("res://Sprites/knockback.png"),
		"level_text": "+15% push, +10% radius",
		"capstone": "Shock", "capstone_text": "Pushed aliens also take damage",
		"requires": "knockback",
	},
	# NEW: buildings (icons are placeholders until the building sprites exist)
	{
		"id": "zapper", "name": "Bug Zapper", "branch": "buildings",
		"icon": preload("res://Sprites/lot.png"),
		"level_text": "+12% range, +15% damage",
		"capstone": "Overload", "capstone_text": "Lightning jumps to 5 aliens",
		"requires": "zapper",
	},
	{
		"id": "sprinkler", "name": "Sprinkler", "branch": "buildings",
		"icon": preload("res://Sprites/lot.png"),
		"level_text": "+12% spray radius, +15% damage",
		"capstone": "Deep Freeze", "capstone_text": "Slows aliens to 35% speed",
		"requires": "sprinkler",
	},
]


static func level(id: String) -> int:
	return int(GameData.skill_levels.get(id, 0))


# level counting only the stat levels (the capstone doesn't add stats)
static func stat_level(id: String) -> int:
	return mini(level(id), STAT_LEVELS)


static func has_capstone(id: String) -> bool:
	return level(id) >= MAX_LEVEL


# -1 once the track is maxed
static func next_cost(id: String) -> int:
	return GOLD_PER_LEVEL if level(id) < MAX_LEVEL else -1


static func is_unlocked(id: String) -> bool:
	match _track(id).get("requires", ""):
		"bomb":
			return GameData.bomb_unlocked
		"knockback":
			return GameData.knockback_unlocked
		"zapper":
			return GameData.zapper_owned  # NEW
		"sprinkler":
			return GameData.sprinkler_owned  # NEW
	return true


static func try_upgrade(id: String) -> bool:
	var cost := next_cost(id)
	if cost < 0 or not is_unlocked(id) or GameData.currency < cost:
		return false
	GameData.currency -= cost
	GameData.skill_levels[id] = level(id) + 1
	GameData.save_progress()
	return true


# a cleared wave's scraps, dropped as pickups by WaveSpawner
static func scraps_for_wave(wave_index: int) -> int:
	return mini(wave_index + 1, MAX_SCRAPS_PER_WAVE)


static func mult(id: String, step: float) -> float:
	return 1.0 + step * stat_level(id)


# ---------- effects ----------

## Scales a freshly spawned Henchman or Wizard by its track's level.
static func apply_to_ally(unit: Node2D) -> void:
	var health := unit.get_node_or_null("Health") as Health
	var attack: Attack = unit.get("attack")
	if unit is Wizard:
		if attack != null:
			attack.damage = roundf(attack.damage * mult("wizard", WIZARD_DAMAGE_STEP))
			attack.cooldown_time /= mult("wizard", WIZARD_RATE_STEP)
			if has_capstone("wizard") and attack is RangeAttack:
				attack.explosion_radius = FIREBURST_RADIUS
		return

	var scale := mult("henchman", HENCHMAN_STEP)
	if health != null:
		health.max_health = roundf(health.max_health * scale)
		health.current_health = health.max_health
		health.update_health_bar()
	if attack != null:
		attack.damage = roundf(attack.damage * scale)
		if has_capstone("henchman") and attack is MeleeAttack:
			attack.knockback_force = BRAWLER_FORCE


static func mouse_damage(base: int) -> int:
	return base + stat_level("mouse_damage") * MOUSE_DAMAGE_STEP


static func mouse_radius(base: float) -> float:
	var rank := clampi(level("mouse"), 0, MAX_LEVEL)
	return lerpf(base, MOUSE_MAX_RADIUS, float(rank) / MAX_LEVEL)


static func mouse_pulse_time(base: float) -> float:
	return base * RAPID_PULSE if has_capstone("mouse") else base


static func coin_pickup_radius() -> float:
	return clampi(level("coin_magnet"), 0, MAX_LEVEL) * COIN_MAGNET_STEP


static func bomb_damage(base: float) -> float:
	return roundf(base * mult("bomb", BOMB_DAMAGE_STEP))


static func bomb_radius(base: float) -> float:
	return base * mult("bomb", BOMB_RADIUS_STEP)


static func bomb_cooldown(base: float) -> float:
	return base * QUICK_FUSE if has_capstone("bomb") else base


static func knockback_force(base: float) -> float:
	return base * mult("knockback", KNOCKBACK_FORCE_STEP)


static func knockback_radius(base: float) -> float:
	return base * mult("knockback", KNOCKBACK_RADIUS_STEP)


# NEW: buildings
static func building_range(id: String, base: float) -> float:
	return base * mult(id, BUILDING_RANGE_STEP)


static func building_damage(id: String, base: float) -> float:
	return roundf(base * mult(id, BUILDING_DAMAGE_STEP))


static func zapper_targets() -> int:
	return OVERLOAD_TARGETS if has_capstone("zapper") else ZAPPER_TARGETS


static func sprinkler_slow() -> float:
	return DEEP_FREEZE_SLOW if has_capstone("sprinkler") else SPRINKLER_SLOW


static func _track(id: String) -> Dictionary:
	for track in TRACKS:
		if track.id == id:
			return track
	return {}
