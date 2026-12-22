class_name Shop
extends EncounterObject
#PARAMS
#@export var specific_sell_items:Array[Resource]
#@export var random_ingredient_amount:int = 1

@export var buy_button_sample:PackedScene
@export_group("Nodes")
@export var buy_buttons:Array[BuyButton]
@export var shop_ui:ShopUI
@export var sell_box:Inventory


#CACHED COMPS
@onready var player_inventory = get_tree().get_first_node_in_group("player")
@onready var event_manager = get_tree().get_first_node_in_group("event_manager")

#STATE
var morale_sold_out = false
var interactable = true

func _ready() -> void:
	event_manager.large_view_toggled.connect(toggle_large_view)
	event_manager.big_inventory_toggled.connect(toggle_large_view)
	sell_box.init_inventory()
	sell_box.checking_drop.connect(on_checking_drop)
	sell_box.dropping_ingredient.connect(player_sell_ingredient)
	for buy_button in buy_buttons:
		buy_button.shop = self
	

func player_sell_ingredient(origin,card):
	if origin != self:
		return
	player_inventory.add_money(resource.rarity_prices[card.stats.rarity])
	check_buy_buttons_available()

func on_checking_drop(origin, data):
	if origin != sell_box:
		return
	if !interactable:
		sell_box.can_drop_card = false
		return

func buy_card(buy_button):
	if buy_button.sell_card != null:
		player_inventory.add_card(buy_button.sell_card)
		player_inventory.add_money(-buy_button.price)
	buy_button.sell_out()
	check_buy_buttons_available()

func buy_morale():
	player_inventory.add_morale(resource.morale_gain)
	player_inventory.add_money(-resource.morale_price)
	shop_ui.toggle_buy_round_foam(false)
	shop_ui.buy_round_button.toggle_disabled(true)
	morale_sold_out = true
	
func check_buy_buttons_available():
	for buy_button in buy_buttons:
		if buy_button.sold_out:
			return
		if buy_button.price > player_inventory.current_money:
			buy_button.can_buy = false
		else:
			buy_button.can_buy = true

func populate_shop():
	for i in buy_buttons.size():
		if i < resource.button_item_queries.size():
			buy_buttons[i].populate(resource.button_item_queries[i])
		else:
			buy_buttons[i].sell_out()
			print("not enough queries to fill shop")
	check_buy_buttons_available()

func get_card_price(card):
	return resource.rarity_prices[card.stats.rarity]

func start():
	#display visuals
	populate_shop()
	shop_ui.init()

func end():
	interactable = false
	shop_ui.toggle_interactable()
	queue_free()
	if resource.next_encounter != null:
		var reward_screen:RewardScreen = get_tree().get_first_node_in_group("reward_screen")
		reward_screen.start(resource.reward_title, resource.reward_description, 0, 0,[],[], {}, {},{}, {}, resource.next_encounter)
	else:
		map_encounter.end_encounter()

func toggle_large_view(value):
	interactable = !value
	shop_ui.toggle_interactable()
