extends PanelContainer

signal started


func _on_start_button_pressed() -> void:
	hide()
	started.emit()
