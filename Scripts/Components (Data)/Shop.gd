extends Control

const SHOP_ITEM = preload("res://Scenes/ShopItem.tscn")
const FRIENDLY_V1_ITEM = preload("res://Scenes/Friendlies/Friend_v1.tscn")
const WIZARD_ITEM = preload("res://Scenes/Friendlies/Wizard.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# spacing so a hovered card has room to grow without touching the tabs/neighbours
	$ShopLayout.add_theme_constant_override("separation", 14)
	$Content.add_theme_constant_override("h_separation", 16)
	$Content.add_theme_constant_override("v_separation", 16)
	
	# connects the item and upgrades buttons
	$ShopLayout/Categories/ItemsButton.pressed.connect(items_button_pressed)
	$ShopLayout/Categories/UpgradesButton.pressed.connect(upgrade_button_pressed)
	$StartGameButton.pressed.connect(start_game_pressed)
	$StartGameButton.set_meta("ui_sound", "start")
	$ShopLayout/Categories/ItemsButton.set_meta("ui_sound", "tab")
	$ShopLayout/Categories/UpgradesButton.set_meta("ui_sound", "tab")
	
	#test items
	add_item("Henchmen","A henchmen that beats up the aliens for you", 50, preload("res://Sprites/friendly.png"), 0)
	add_item("Wizard","The wizard has a powerful fireball attack with a slower hit speed.", 100, preload("res://Sprites/Wizard.png"), 0)
	
	# test upgrade
	# (the three upgrade descriptions are about the same length so the Buy buttons line up)
	add_item("Mouse Upgrade", "Adds +1 damage to your cursor attack circle", 100, preload("res://Sprites/mouseIcon.png"), 1)
	
	add_item("Bomb Ability", "Press A to explode at your cursor. 5 second cooldown", 100, preload("res://Sprites/bomb.png"),1)

	add_item("Knockback Ability", "Press D to push enemies away from your cursor. 7 second cooldown", 100, preload("res://Sprites/knockback.png"), 1)
	
	_pulse_start_button()
	UISounds.play_music()
	show()
	
	#sets default visibility to the items
	filter_items(0)
	
	# Abilities



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
	
# open shop should be called every time the shop is opened
func open_shop():
	modulate.a = 1.0
	show()
	
# this function adds a new item to the shop given a name, a description, a price, and 
# a path to where the icon is located.
# it also takes an item type. 0 is for items and 1 is for upgrades
func add_item(item_name: String, item_description: String, price: int, icon: Texture2D, item_type: int) -> void:
	var item = SHOP_ITEM.instantiate()
	$Content.add_child(item)
	item.setup(item_name, item_description, price, icon, item_type)
	# bind(item) passes the card along so we can animate it on success/failure
	item.buy_pressed.connect(item_bought.bind(item))
	if item_name == "Bomb Ability" and GameData.bomb_unlocked:
		item.set_purchased()
	if item_name == "Knockback Ability" and GameData.knockback_unlocked:
		item.set_purchased()


# controls which items are visible.
func filter_items(type: int) -> void:
	var shown := 0
	for item in $Content.get_children():
		if item.item_type == type:
			item.visible = true
			item.play_intro(shown * 0.06)  # cards appear one after another
			shown += 1
		else:
			item.visible = false
	
	
# upgrade button connector	
func upgrade_button_pressed() -> void:
	filter_items(1)

# items button connector	
func items_button_pressed() -> void:
	filter_items(0)



func item_bought(price: int, item: Node) -> void:
	if item.item_name == "Bomb Ability" and GameData.bomb_unlocked:
		item.set_purchased()
		return
	if item.item_name == "Knockback Ability" and GameData.knockback_unlocked:
		item.set_purchased()
		return
	if GameData.currency >= price:
		GameData.currency -= price
		
		if item.item_name == "Bomb Ability":
			GameData.bomb_unlocked = true
			item.set_purchased()
		if item.item_name == "Knockback Ability":
			GameData.knockback_unlocked = true
			item.set_purchased()
		item.play_success(price)
		UISounds.play("buy")
		_float_text_at_currency("-" + str(price), Color(1.0, 0.85, 0.2))
		if item.item_name == "Mouse Upgrade":
			Alien.upgrade_mouse_attack()
			
		if item.item_name == "Friendly V1":
			_on_friendly_purchased()
		
		if item.item_name == "Wizard":
			GameData.wizard_count += 1
	else:
		item.play_fail()
		UISounds.play("error")
		_float_text_at_currency("Not enough coins", Color(1.0, 0.4, 0.4))
		print("Purchase unsuccessful")



func start_game_pressed() -> void:
	$StartGameButton.disabled = true

	UISounds.play("transition")
	UISounds.stop_music()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	
	hide()
	modulate.a = 1.0
	
	get_tree().change_scene_to_file("res://Scenes/battle_scene.tscn")


# small floating message that appears next to the coin counter and drifts down as it fades
func _float_text_at_currency(text: String, color: Color) -> void:
	var currency_label: Control = $CoinCounter
	var label := Label.new()
	label.text = text
	label.top_level = true  # containers ignore top-level nodes, so it stays where we put it
	label.z_index = 10
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 16)
	add_child(label)

	var start := currency_label.global_position + Vector2(currency_label.size.x + 10.0, 0.0)
	label.global_position = start

	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "global_position:y", start.y + 16.0, 0.8) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tween.chain().tween_callback(label.queue_free)


# gentle pulse on the Start Game button
func _pulse_start_button() -> void:
	var button: Button = $StartGameButton
	button.resized.connect(func() -> void: button.pivot_offset = button.size / 2.0)
	await get_tree().process_frame  # wait for layout so the pivot is correct
	button.pivot_offset = button.size / 2.0

	var tween := create_tween().set_loops()
	tween.tween_property(button, "scale", Vector2(1.06, 1.06), 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(button, "scale", Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_coin_collected(value: int):
	GameData.currency += value
	
func _on_friendly_purchased():
	GameData.friendly_count += 1
