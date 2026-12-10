
extends CanvasLayer

@onready var highlight_overlay = $HighlightOverlay
@onready var dialogue_text = $Dialogue/DialoguePanel/VBoxContainer/Text
@onready var continue_button = $Dialogue/DialoguePanel/VBoxContainer/Continue
@onready var skip_button = $Skip
@onready var name_label = $Dialogue/DialoguePanel/VBoxContainer/Name
@onready var shop = get_parent()
@onready var allies_button = shop.get_node("ShopLayout/Categories/AlliesButton")
@onready var shop_content = shop.get_node("Content")
@onready var start_game_button = shop.get_node("StartGameButton")
@onready var scrap_counter = shop.get_node("ScrapCounter")
@onready var coin_counter = shop.get_node("CoinCounter")
@onready var buildings_button = shop.get_node("ShopLayout/Categories/BuildingsButton")
@onready var upgrades_button = shop.get_node("ShopLayout/Categories/UpgradesButton")
@onready var abilities_button = shop.get_node("ShopLayout/Categories/AbilitiesButton")


var dialogue = [
	"Welcome to Alien Invasion!",
	"In this game, you will place troops and build up your army in order to defend your home from aliens.",
	"In order to build up your army, you need scraps! Scraps are your currency to buy troops. You currently have one scrap.",
	"Spend your scraps on allies by pressing buy on the troop you want to purchase.",
	"When your army defeats aliens, you will earn scraps and coins.",
	"Coins are your currency to buy upgrades, buildings, and abilities!",
	"Purchase a troop and press begin game to begin the fight!"
]

var current_line = 0

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_on_continue_pressed()

func _ready():	
	if GameData.shop_tutorial_seen:
		queue_free()
		return
		
	GameData.shop_tutorial_seen = true
	GameData.save_progress()
	
	name_label.text = "Henchman"
	
	
	skip_button.pressed.connect(_on_skip_pressed)
	show_dialogue()

func setup(shop_node: Control):
	shop = shop_node
	
	allies_button = shop.get_node("ShopLayout/Categories/AlliesButton")
	shop_content = shop.get_node("Content")
	start_game_button = shop.get_node("StartGameButton")
	
	
func show_dialogue():
	dialogue_text.text = dialogue[current_line]
	update_highlight()

func update_highlight():
	match current_line:
		0, 1:
			highlight_overlay.clear_highlights()
			
		2 :
			var rects: Array[Rect2] = [
				scrap_counter.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, scrap_counter.size)
				]
			highlight_overlay.highlight_areas(rects)
		3:
			var rects: Array[Rect2] = [
				shop_content.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, shop_content.size)
			]
			highlight_overlay.highlight_areas(rects)
		5:
			var rects1: Array[Rect2] = [
				coin_counter.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, coin_counter.size),
				
				buildings_button.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, buildings_button.size),
				
				upgrades_button.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, upgrades_button.size),
				
				abilities_button.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, abilities_button.size)
				]
				
			highlight_overlay.highlight_areas(rects1)

		6:
			var rects: Array[Rect2] = [
				start_game_button.get_global_transform_with_canvas() *
				Rect2(Vector2.ZERO, start_game_button.size)
			]
			highlight_overlay.highlight_areas(rects)

func _on_continue_pressed():
	current_line += 1
	
	if current_line >= dialogue.size():
		queue_free()
		return
		
	show_dialogue()
	
func _on_skip_pressed():
	queue_free()
