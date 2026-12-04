extends RefCounted
class_name SkillTree
## Skill tree data and effects. Levels live in GameData.skill_levels and are bought with scraps.
## Each track has 4 stat levels, then a capstone perk at level 5.

## Scrap cost of each level in order; the last one is the capstone
const COSTS: Array[int] = [5, 10, 15, 25, 40]
const MAX_LEVEL := 5
const STAT_LEVELS := 4
## A cleared wave pays its wave number times this
const SCRAPS_PER_WAVE := 1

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
## Cursor Reach: circle radius per level, Rapid Pulse multiplies the time between pulses
const MOUSE_RADIUS_STEP := 0.1
const RAPID_PULSE := 0.8
## Bomb: damage and radius per level, Quick Fuse cooldown multiplier
const BOMB_DAMAGE_STEP := 0.15
const BOMB_RADIUS_STEP := 0.1
const QUICK_FUSE := 0.6
## Knockback: force and radius per level, Shock damage
const KNOCKBACK_FORCE_STEP := 0.15
const KNOCKBACK_RADIUS_STEP := 0.1
const SHOCK_DAMAGE := 5.0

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
		"level_text": "+10% circle size",
		"capstone": "Rapid Pulse", "capstone_text": "The circle pulses 25% faster",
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
	var current := level(id)
	return COSTS[current] if current < MAX_LEVEL else -1


static func is_unlocked(id: String) -> bool:
	match _track(id).get("requires", ""):
		"bomb":
			return GameData.bomb_unlocked
		"knockback":
			return GameData.knockback_unlocked
	return true


static func try_upgrade(id: String) -> bool:
	var cost := next_cost(id)
	if cost < 0 or not is_unlocked(id) or GameData.scraps < cost:
		return false
	GameData.scraps -= cost
	GameData.skill_levels[id] = level(id) + 1
	GameData.save_progress()
	return true


# a cleared wave's scraps, dropped as pickups by WaveSpawner
static func scraps_for_wave(wave_index: int) -> int:
	return (wave_index + 1) * SCRAPS_PER_WAVE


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
	return base * mult("mouse", MOUSE_RADIUS_STEP)


static func mouse_pulse_time(base: float) -> float:
	return base * RAPID_PULSE if has_capstone("mouse") else base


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


static func _track(id: String) -> Dictionary:
	for track in TRACKS:
		if track.id == id:
			return track
	return {}
