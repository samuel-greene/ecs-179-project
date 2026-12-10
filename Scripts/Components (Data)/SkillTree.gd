extends RefCounted
class_name SkillTree
## Skill tree data and effects. Levels live in GameData.skill_levels and are bought with gold.
## Each track has 4 stat levels, then a capstone perk at level 5.

## Gold cost of each level in order, so later levels cost more; the last one is the capstone
const LEVEL_COSTS: Array[int] = [50, 100, 150, 250, 400]
const MAX_LEVEL := 5
const STAT_LEVELS := 4
## A cleared wave pays its wave number, up to this cap.
const MAX_SCRAPS_PER_WAVE := 5

## Allies: every level raises all of a unit's base stats by these amounts
const ALLY_HEALTH_STEP := 0.15  # max health
const ALLY_POWER_STEP := 0.15  # damage, or healing for the Nurse
const ALLY_RATE_STEP := 0.1  # attack speed, or heal speed for the Nurse
const ALLY_MOVE_STEP := 0.05  # move speed
const ALLY_LEVEL_TEXT := "+15% health and damage, +10% speed"
## Ally capstones: Brawler knockback force, Fireburst blast radius (Tom's Mulcher and the
## Nurse's Group Heal are tuned in Mower.gd and Healer.gd)
const BRAWLER_FORCE := 250.0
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
		"level_text": ALLY_LEVEL_TEXT,
		"capstone": "Brawler", "capstone_text": "Punches knock aliens back",
		"requires": "",
	},
	{
		"id": "wizard", "name": "Wizard", "branch": "allies",
		"icon": preload("res://Sprites/Wizard.png"),
		"level_text": ALLY_LEVEL_TEXT,
		"capstone": "Fireburst", "capstone_text": "Fireballs explode on impact",
		"requires": "",
	},
	{
		"id": "mower", "name": "Tom", "branch": "allies",
		"icon": preload("res://Sprites/mower.png"),
		"level_text": ALLY_LEVEL_TEXT,
		"capstone": "Mulcher", "capstone_text": "Leaves cut grass that slows aliens",
		"requires": "",
	},
	{
		"id": "nurse", "name": "Nurse", "branch": "allies",
		"icon": preload("res://Sprites/Healer.png"),
		"level_text": "+15% health and healing, +10% speed",
		"capstone": "Group Heal", "capstone_text": "Heals every ally near her patient",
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
	var current := level(id)
	return LEVEL_COSTS[current] if current < MAX_LEVEL else -1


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

## Scales a freshly spawned ally by its track's level: every level raises health, damage
## (or healing), attack (or heal) speed and move speed, then the capstone adds a perk.
static func apply_to_ally(unit: Node2D) -> void:
	var id := _ally_track(unit)
	if id == "":
		return
	var power := mult(id, ALLY_POWER_STEP)
	var rate := mult(id, ALLY_RATE_STEP)

	var health := unit.get_node_or_null("Health") as Health
	if health != null:
		health.max_health = roundf(health.max_health * mult(id, ALLY_HEALTH_STEP))
		health.current_health = health.max_health
		health.update_health_bar()
	if "move_speed" in unit:
		unit.move_speed *= mult(id, ALLY_MOVE_STEP)

	match id:
		"mower":
			unit.damage_mult = power
			unit.rate_mult = rate
			unit.speed_mult = mult(id, ALLY_MOVE_STEP)
			unit.mulcher = has_capstone(id)
		"nurse":
			unit.heal_amount *= power
			unit.heal_cooldown /= rate
			unit.group_heal = has_capstone(id)
		_:
			var attack: Attack = unit.get("attack")
			if attack == null:
				return
			attack.damage = roundf(attack.damage * power)
			attack.cooldown_time /= rate
			if has_capstone(id) and attack is RangeAttack:
				attack.explosion_radius = FIREBURST_RADIUS
			if has_capstone(id) and attack is MeleeAttack:
				attack.knockback_force = BRAWLER_FORCE


# which ally track a unit belongs to (Tom is checked first since Mower extends Friendly)
static func _ally_track(unit: Node2D) -> String:
	if unit is Mower:
		return "mower"
	if unit is Wizard:
		return "wizard"
	if unit is Healer:
		return "nurse"
	if unit is Friendly:
		return "henchman"
	return ""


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
