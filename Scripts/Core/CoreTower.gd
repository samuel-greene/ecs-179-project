extends Tower


func _ready() -> void:
	super()
	UISounds.play_music(UISounds.BATTLE_MUSIC, UISounds.BATTLE_MUSIC_VOLUME)


# Replaces Tower's death handler, so only the game over sound plays
# (not the regular tower_destroyed sound as well).
func _on_health_died() -> void:
	UISounds.stop_music()
	UISounds.play("core_destroyed")
	BattleCamera.shake_viewport(get_viewport(), 12.0, 0.4)
	_end_game()
	# the end screen lives in the battle scene, so it outlives this tower
	EndScreen.show_result(false, GameData.current_wave, GameData.total_waves)
	queue_free()
