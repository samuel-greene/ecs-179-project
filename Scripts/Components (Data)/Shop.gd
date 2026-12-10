extends Control

const SHOP_ITEM = preload("res://Scenes/ShopItem.tscn")
const FRIENDLY_V1_ITEM = preload("res://Scenes/Friendlies/Friend_v1.tscn")
const WIZARD_ITEM = preload("res://Scenes/Friendlies/Wizard.tscn")
const HEALER_ITEM = preload("res://Scenes/Friendlies/Healer.tscn")


var _skill_panel: SkillTreePanel
var _empty_label: Label

# NEW: shop-only wallet in the top-right corner. The battle HUD keeps the small counters.
const WALLET_MARGIN := 16.0
var _coin_counter: Control
var _scrap_counter: Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# spacing so a hovered card has room to grow without touching the tabs/neighbours
	$ShopLayout.add_theme_constant_override("separation", 14)
	_build_wallet_bar()  # NEW
	$Content.add_theme_constant_override("h_separation", 16)
	$Content.add_theme_constant_override("v_separation", 16)
	
	# connects the tab buttons: Allies, Abilities, Buildings, Upgrades
	$ShopLayout/Categories/AlliesButton.pressed.connect(items_button_pressed)
	$ShopLayout/Categories/AbilitiesButton.pressed.connect(upgrade_button_pressed)
	$ShopLayout/Categories/BuildingsButton.pressed.connect(buildings_button_pressed)
	$ShopLayout/Categories/UpgradesButton.pressed.connect(skills_button_pressed)
	$StartGameButton.pressed.connect(start_game_pressed)
	$StartGameButton.set_meta("ui_sound", "start")
	for tab in $ShopLayout/Categories.get_children():
		tab.set_meta("ui_sound", "tab")

	# shown when a tab has nothing in it yet (Buildings for now)
	_empty_label = Label.new()
	_empty_label.text = "Coming soon"
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.add_theme_font_size_override("font_size", 24)
	_empty_label.add_theme_color_override("font_color", Color(0.75, 0.78, 0.9))
	add_child(_empty_label)
	_empty_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_empty_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_empty_label.hide()

	# skill tree tab, sits in the same area as the cards
	_skill_panel = SkillTreePanel.new()
	_skill_panel.spent.connect(func(amount: int) -> void:
		_float_text_at_currency("-" + str(amount), Color(1.0, 0.85, 0.2)))
	_skill_panel.failed.connect(func(message: String) -> void:
		_float_text_at_currency(message, Color(1.0, 0.4, 0.4)))
	add_child(_skill_panel)
	_skill_panel.offset_top = 170.0
	_skill_panel.offset_bottom = -80.0
	_skill_panel.hide()

	# allies cost scraps (last argument), so each run's army grows a little at a time
	add_item("Henchmen", "A henchmen that beats up the aliens for you", preload("res://Sprites/friendly.png"), 0, 0, 2)
	add_item("Wizard", "The wizard has a powerful fireball attack with a slower hit speed.", preload("res://Sprites/Wizard.png"), 0, 0, 3)
	add_item("Nurse", "Follows other friendlies and heals them.", preload("res://Sprites/Healer.png"), 0, 0, 3)
	add_item("Tom", "Your crazy neighbor on his riding mower. Mows down every alien in his path.", preload("res://Sprites/mower.png"), 0, 0, 8)
	
	# abilities (the descriptions are about the same length so the Buy buttons line up)
	add_item("Bomb Ability", "Press A to explode at your cursor. 5 second cooldown", preload("res://Sprites/bomb.png"), 1, 150)

	add_item("Knockback Ability", "Press D to push enemies away from your cursor. 7 second cooldown", preload("res://Sprites/knockback.png"), 1, 100)

	# NEW: buildings (placed on a lot once, then they go back there every battle)
	add_item("Bug Zapper", "Lightning that jumps between up to 3 aliens. Build it on a lot.", _building_icon("res://Sprites/bug_zapper.png"), 2, 275)
	add_item("Sprinkler", "Sprays and slows every alien near it. Build it on a lot.", _building_icon("res://Sprites/sprinkler.png"), 2, 300)
	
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
	
# item types: 0 for allies, 1 for abilities, 2 for buildings
func add_item(item_name: String, item_description: String, icon: Texture2D, item_type: int, gold_price: int = 0, scrap_price: int = 1) -> void:
	var item = SHOP_ITEM.instantiate()
	$Content.add_child(item)
	item.setup(item_name, item_description, icon, item_type, gold_price, scrap_price)
	# bind(item) passes the card along so we can animate it on success/failure
	item.buy_pressed.connect(item_bought.bind(item))
	if item_name == "Bomb Ability" and GameData.bomb_unlocked:
		item.set_purchased()
	if item_name == "Knockback Ability" and GameData.knockback_unlocked:
		item.set_purchased()
	if item_name == "Bug Zapper" and GameData.zapper_owned:  # NEW
		item.set_purchased()
	if item_name == "Sprinkler" and GameData.sprinkler_owned:  # NEW
		item.set_purchased()


# NEW: the building's sprite once it exists, the lot sprite until then
func _building_icon(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else preload("res://Sprites/lot.png")


# controls which items are visible.
func filter_items(type: int) -> void:
	$Content.show()
	if _skill_panel != null:
		_skill_panel.hide()
	var shown := 0
	for item in $Content.get_children():
		if item.item_type == type:
			item.visible = true
			item.play_intro(shown * 0.06)  # cards appear one after another
			shown += 1
		else:
			item.visible = false
	_empty_label.visible = shown == 0

	
# upgrade button connector	
func upgrade_button_pressed() -> void:
	filter_items(1)

# items button connector
func items_button_pressed() -> void:
	filter_items(0)

# buildings button connector (type 2)
func buildings_button_pressed() -> void:
	filter_items(2)

# upgrades (skill tree) button connector
func skills_button_pressed() -> void:
	$Content.hide()
	_empty_label.hide()
	_skill_panel.show()
	_skill_panel.play_intro()



func item_bought(item: Node) -> void:
	if item.item_name == "Bomb Ability" and GameData.bomb_unlocked:
		item.set_purchased()
		return
	if item.item_name == "Knockback Ability" and GameData.knockback_unlocked:
		item.set_purchased()
		return
	if item.item_name == "Bug Zapper" and GameData.zapper_owned:  # NEW
		item.set_purchased()
		return
	if item.item_name == "Sprinkler" and GameData.sprinkler_owned:  # NEW
		item.set_purchased()
		return
	var uses_scraps: bool = item.uses_scraps()
	var counter: Control = _scrap_counter if uses_scraps else _coin_counter
	if not item.can_afford():
		item.play_fail()
		UISounds.play("error")
		var message := "Not enough scraps" if uses_scraps else "Not enough gold"
		_float_text_at_currency(message, Color(1.0, 0.4, 0.4), counter)
		return

	var price: int = item.item_price
	if uses_scraps:
		GameData.scraps -= price
	else:
		GameData.currency -= price

	match item.item_name:
		"Henchmen":
			_on_friendly_purchased()
		"Wizard":
			GameData.wizard_count += 1
		"Bomb Ability":
			GameData.bomb_unlocked = true
			item.set_purchased()
		"Knockback Ability":
			GameData.knockback_unlocked = true
			item.set_purchased()
		"Bug Zapper":  # NEW
			GameData.zapper_owned = true
			item.set_purchased()
		"Sprinkler":  # NEW
			GameData.sprinkler_owned = true
			item.set_purchased()
		"Nurse":
			GameData.healer_count += 1
		"Tom":
			GameData.mower_count += 1

	GameData.save_progress()
	item.play_success(price)
	UISounds.play("buy")
	var color := Color(0.616, 1.0, 0.541) if uses_scraps else Color(1.0, 0.85, 0.2)
	_float_text_at_currency("-" + str(price), color, counter)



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


# moves the shop's coin and scrap counters into big pills in the top-right
# corner. Only the shop runs this, so the battle HUD is unchanged.
func _build_wallet_bar() -> void:
	_coin_counter = $CoinCounter
	_scrap_counter = $ScrapCounter

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	bar.add_child(_make_wallet_pill(_coin_counter, Color(0.95, 0.76, 0.19)))  # gold border
	bar.add_child(_make_wallet_pill(_scrap_counter, Color(0.31, 0.88, 0.42)))  # green border
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bar.grow_horizontal = Control.GROW_DIRECTION_BEGIN  # grows leftward as numbers get longer
	bar.offset_right = -WALLET_MARGIN
	bar.offset_top = WALLET_MARGIN


func _make_wallet_pill(counter: Control, border: Color) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(28)
	style.content_margin_left = 20.0
	style.content_margin_right = 24.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", style)
	counter.reparent(pill, false)

	# bigger icon and number (shop only)
	(counter.get_node("Icon") as TextureRect).custom_minimum_size = Vector2(40, 40)
	(counter.get_node("Count") as Label).add_theme_font_size_override("font_size", 36)
	return pill


# small floating message that appears next to the coin counter (or another counter) and drifts down as it fades
func _float_text_at_currency(text: String, color: Color, counter: Control = null) -> void:
	var currency_label: Control = counter if counter != null else _coin_counter
	var label := Label.new()
	label.text = text
	label.top_level = true  # containers ignore top-level nodes, so it stays where we put it
	label.z_index = 10
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 16)
	add_child(label)

	# just under the counter (the wallet sits against the right edge of the screen)
	var start := currency_label.global_position + Vector2(0.0, currency_label.size.y + 14.0)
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
