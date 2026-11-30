extends Resource
class_name WaveData

@export var entries: Array[SpawnEntry] = []
@export var delay_before_wave: float = 2.0
@export var spawn_interval: float = 0.25 # Set to 0.0 for instant burst
