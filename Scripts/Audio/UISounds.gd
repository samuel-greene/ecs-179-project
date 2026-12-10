extends Node

const SOUNDS := {
	"hover": preload("res://Sounds/UI/hover.ogg"),
	"click": preload("res://Sounds/UI/click.ogg"),
	"tab": preload("res://Sounds/UI/tab.ogg"),
	"buy": preload("res://Sounds/UI/buy.ogg"),
	"error": preload("res://Sounds/UI/error.ogg"),
	"start": preload("res://Sounds/UI/game_start.wav"),
	"transition": preload("res://Sounds/UI/transition_woosh.wav"),
	"mouse_attack": preload("res://Sounds/Game/mouse_attack.ogg"),
	"friendly_spawn": preload("res://Sounds/Game/friendly_spawn.ogg"),
	"hit": preload("res://Sounds/Game/hit.wav"),
	"enemy_death": preload("res://Sounds/Game/enemy_death.wav"),
	"friendly_death": preload("res://Sounds/Game/friendly_death.wav"),
	"coin": preload("res://Sounds/Game/coin.wav"),
	"coin_pickup": preload("res://Sounds/Game/coin_pickup.ogg"),
	"scrap_land": preload("res://Sounds/Game/scrap_land.wav"),
	"scrap_pickup": preload("res://Sounds/Game/scrap_pickup.wav"),
	"mower_chop": preload("res://Sounds/Game/mower_chop.wav"),
	"mower_overheat": preload("res://Sounds/Game/mower_overheat.wav"),
	"shot": preload("res://Sounds/Game/shot.wav"),
	"melee": preload("res://Sounds/Game/melee.wav"),
	"tower_destroyed": preload("res://Sounds/Game/tower_destroyed.wav"),
	"core_destroyed": preload("res://Sounds/Game/game_over.wav"),
	"type": preload("res://Sounds/UI/type.ogg"),
	"wave_start": preload("res://Sounds/Game/wave_start.wav"),
	"wave_cleared": preload("res://Sounds/Game/wave_cleared.wav"),
	"all_waves_cleared": preload("res://Sounds/Game/all_waves_cleared.wav"),
	"bomb": preload("res://Sounds/Game/bomb.wav"),
	"knockback": preload("res://Sounds/Game/knockback.wav"),
	"alien_beam": preload("res://Sounds/Game/alien_beam.wav"),
	"title_slam": preload("res://Sounds/UI/title_slam.wav"),
	"ufo": preload("res://Sounds/UI/ufo.wav"),
	"ufo_impact": preload("res://Sounds/Game/bomb.wav"),
}

const VOLUMES := {
	"hover": -8.0,
	"tab": -6.0,
	"hit": -6.0,
	"shot": -17.0,
	"melee": -4.0,
	"coin": -14.0,
	"coin_pickup": -7.0,
	"scrap_land": -8.0,
	"scrap_pickup": -9.0,
	"mower_chop": -9.0,
	"mower_overheat": -8.0,
	"mouse_attack": -7.0,
	"friendly_spawn": -9.0,
	"enemy_death": -1.0,
	"friendly_death": -3.0,
	"tower_destroyed": 1.0,
	"core_destroyed": 1.0,
	"start": 6.0,
	"type": -6.0,
	"wave_start": -4.0,
	"wave_cleared": -5.0,
	"all_waves_cleared": -4.0,
	"bomb": 1.0,
	"knockback": -5.0,
	"alien_beam": -6.0,
	"title_slam": 2.0,
	"ufo": -6.0,
	"ufo_impact": 4.0,
}

const PITCHES := {
	"hover": 0.85,
}

const MENU_MUSIC := preload("res://Sounds/Music/menu_music.mp3")
const MUSIC_VOLUME := -14.0
const BATTLE_MUSIC := preload("res://Sounds/Music/battle_music.mp3")
## Lower than the menu track so it sits under the sound effects
const BATTLE_MUSIC_VOLUME := -20.0
const MUSIC_FADE_TIME := 0.5

const HOVER_BUS := "UI Hover"
const HOVER_CUTOFF_HZ := 1200.0
const PLAYER_COUNT := 16
const SFX_VOLUME := -3.0
## Seconds before the same sound can play again, so bursts don't stack
const SAME_SOUND_GAP := 0.05

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_player: AudioStreamPlayer
var _music_tween: Tween
var _last_played: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_add_hover_bus()

	for i in PLAYER_COUNT:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)

	_music_player = AudioStreamPlayer.new()
	_music_player.stream = MENU_MUSIC
	add_child(_music_player)

	get_tree().node_added.connect(_on_node_added)
	_hook_up_existing(get_tree().root)

func play(sound_name: String, pitch_variation: float = 0.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_played.get(sound_name, -1.0) < SAME_SOUND_GAP:
		return
	_last_played[sound_name] = now

	var player := _free_player()

	player.stream = SOUNDS[sound_name]
	player.volume_db = SFX_VOLUME + VOLUMES.get(sound_name, 0.0)
	player.pitch_scale = PITCHES.get(sound_name, 1.0) + randf_range(-pitch_variation, pitch_variation)
	player.bus = HOVER_BUS if sound_name == "hover" else "Master"
	player.play()

# an idle player if there is one, so long sounds like the bomb aren't cut short
func _free_player() -> AudioStreamPlayer:
	for i in PLAYER_COUNT:
		var player := _players[(_next_player + i) % PLAYER_COUNT]
		if not player.playing:
			_next_player = (_next_player + i + 1) % PLAYER_COUNT
			return player
	var oldest := _players[_next_player]
	_next_player = (_next_player + 1) % PLAYER_COUNT
	return oldest

func play_music(track: AudioStream = MENU_MUSIC, volume: float = MUSIC_VOLUME) -> void:
	_kill_music_tween()
	if _music_player.stream != track:
		_music_player.stop()
		_music_player.stream = track
	if not _music_player.playing:
		_music_player.volume_db = -60.0
		_music_player.play()
	_music_tween = create_tween()
	_music_tween.tween_property(_music_player, "volume_db", volume, MUSIC_FADE_TIME)

func stop_music() -> void:
	_kill_music_tween()
	_music_tween = create_tween()
	_music_tween.tween_property(_music_player, "volume_db", -60.0, MUSIC_FADE_TIME)
	_music_tween.tween_callback(_music_player.stop)

func _kill_music_tween() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()

func _add_hover_bus() -> void:
	AudioServer.add_bus()
	var bus_index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, HOVER_BUS)
	AudioServer.set_bus_send(bus_index, "Master")

	var low_pass := AudioEffectLowPassFilter.new()
	low_pass.cutoff_hz = HOVER_CUTOFF_HZ
	AudioServer.add_bus_effect(bus_index, low_pass)

func _on_node_added(node: Node) -> void:
	# a button moved to a new parent is added again, so skip ones already hooked up
	if node is BaseButton and not node.has_meta("ui_sounds_hooked"):
		node.set_meta("ui_sounds_hooked", true)
		node.mouse_entered.connect(_on_button_hovered.bind(node))
		node.pressed.connect(_on_button_pressed.bind(node))

func _hook_up_existing(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_hook_up_existing(child)

func _on_button_hovered(button: BaseButton) -> void:
	if button.disabled or not button.get_meta("ui_hover_sound", true):
		return
	play("hover", 0.05)

func _on_button_pressed(button: BaseButton) -> void:
	var sound_name: String = button.get_meta("ui_sound", "click")
	if sound_name != "":
		play(sound_name)
