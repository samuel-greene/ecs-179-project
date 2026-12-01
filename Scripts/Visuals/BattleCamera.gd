extends Camera2D
class_name BattleCamera

var _random := RandomNumberGenerator.new()
var _shake_tween: Tween
var _rest_offset := Vector2.ZERO
var _strength := 0.0


static func shake_viewport(viewport: Viewport, strength: float, duration: float) -> void:
	var camera := viewport.get_camera_2d() as BattleCamera
	if camera != null:
		camera.shake(strength, duration)


func shake(strength: float, duration: float) -> void:
	if strength <= 0.0 or duration <= 0.0:
		return
	if _shake_tween and _shake_tween.is_running():
		if strength < _strength:
			return
		_shake_tween.kill()
	else:
		_rest_offset = offset

	_apply_shake(strength)
	_shake_tween = create_tween()
	_shake_tween.tween_method(_apply_shake, strength, 0.0, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _apply_shake(strength: float) -> void:
	_strength = strength
	var direction := Vector2.from_angle(_random.randf_range(0.0, TAU))
	offset = _rest_offset + direction * strength / zoom
