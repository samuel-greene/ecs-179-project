extends Resource
class_name WaveData

@export var entries: Array[SpawnEntry] = []
@export var delay_before_wave: float = 2.0
@export var spawn_interval: float = 0.25 # Set to 0.0 for instant burst

# Environmental event settings
@export_group("Meteor Shower")
@export var meteor_shower_enabled: bool = false
@export var meteor_duration: float = 10.0
@export var meteor_interval: float = 1.5
@export var meteor_impact_radius: float = 65.0
@export var meteor_damage: float = 8.0

# Freeze event settings
@export_group("Freeze")
@export var freeze_enabled: bool = false
@export var freeze_duration: float = 5.0
@export var freeze_interval: float = 1.5
