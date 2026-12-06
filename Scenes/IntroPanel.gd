extends PanelContainer

@onready var title_label: Label = $VBoxContainer/Title
@onready var story_label: Label = $VBoxContainer/StoryText
@onready var start_button: Button = $VBoxContainer/StartButton

func _ready() -> void:
	title_label.text = "EMERGENCY ALERT"

	story_label.text = "An unidentified alien force has entered the neighborhood!\n\nYour home is under threat. Recruit friendly defenders, prepare your defenses, and protect your house from the incoming invasion."

	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	start_button.text = "DEFEND YOUR HOME"
	start_button.pressed.connect(_on_start_button_pressed)


func _on_start_button_pressed() -> void:
	hide()

	var wave_spawner = get_parent().get_parent().get_node_or_null("WaveSpawner")

	if wave_spawner != null:
		wave_spawner.start_next_wave()
	else:
		push_error("WaveSpawner could not be found!")
