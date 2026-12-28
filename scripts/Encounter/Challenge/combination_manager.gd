class_name CombinationManager
extends Node

#Params

#Comps
@onready var challenge:Challenge = get_parent() 
@onready var item_pool:IngredientPool = get_tree().get_first_node_in_group("ingredient_pool")
@onready var ability_manager:AbilityManager = get_tree().get_first_node_in_group("ability_manager")
@onready var player:PlayerInventory = get_tree().get_first_node_in_group("player")

#State
var dish:Dish
var upgraded_dish:Dish
var all_combinations:Array[Combination]
var active_combinations:Dictionary[Combination, Array]
var reward_ingredients:Dictionary[Combination, Array]
var money_rewards:Dictionary[Combination, int]
var morale_rewards:Dictionary[Combination, int]
var reward_random_removed_cards:Dictionary[Combination, Array]

var all_cards_used:Array[Card]

var mult_flavours:Dictionary[GlobalEnums.Flavour, Array]  = {GlobalEnums.Flavour.SWEET : [1.0],
GlobalEnums.Flavour.SPICY : [1.0], GlobalEnums.Flavour.HEARTY : [1.0], GlobalEnums.Flavour.FRESH : [1.0]}
var mult_nutrition:Array[float] = [1.0]

#Combination Specific Activator Bools
var brain_freeze_timeout:bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var dir_path := "res://resources/combinations/ingame/"
	var paths : PackedStringArray = ResourceLoader.list_directory(dir_path)
	if paths == null: printerr("Could not get Combination folder")
	for path in paths:
		var comb:Combination= ResourceLoader.load(dir_path + path) as Combination
		if comb:
			all_combinations.append(comb)
func start_combinations(new_dish:Dish):
	dish = new_dish
	check_combinations()
	var ordered_combs := order_active_combinations()
	for combination:Combination in ordered_combs:
		activate_effects(combination)
		apply_multipliers()
		#UI Combination
		challenge.ui.add_combination_result(combination, active_combinations[combination])
		#Wait for animation end
		await get_tree().create_timer(1).timeout
		if brain_freeze_timeout:
			challenge.ui.set_brain_freeze()
			brain_freeze_timeout = false
	challenge.ui.combinations_done()
	
#region Requirements
func check_combinations():

#Check if dish empty
	if dish.current_cards.size() == 0:
		set_comb_active("Admit Defeat")
		return
#region Stats
#Check for stats
	#Calculated
	var calculated:bool = true
	for flavour in GlobalEnums.Flavour:
		if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
			continue
		if dish.flavours[GlobalEnums.Flavour[flavour]] != challenge.resource.req_flavours[GlobalEnums.Flavour[flavour]]:
			calculated = false
	if dish.nutrition != challenge.resource.req_nutrition:
		calculated = false
	if calculated:
		set_comb_active("Calculated")
	
	#Certainly Enough
	var enough:bool = true
	for flavour in GlobalEnums.Flavour:
		if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
			continue
		if dish.flavours[GlobalEnums.Flavour[flavour]] < challenge.resource.req_flavours[GlobalEnums.Flavour[flavour]]:
			enough = false
	if dish.nutrition < challenge.resource.req_nutrition:
		enough = false
	if enough:
		set_comb_active("Certainly Enough")
	
	#Lacking
	if (dish.flavours[GlobalEnums.Flavour.SWEET] < 0
	or dish.flavours[GlobalEnums.Flavour.SPICY] < 0
	or dish.flavours[GlobalEnums.Flavour.HEARTY] < 0
	or dish.flavours[GlobalEnums.Flavour.FRESH] < 0):
		set_comb_active("Lacking")
	
	#Jam
	var fruit_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.FRUIT)
	if (dish.flavours[GlobalEnums.Flavour.SWEET] > dish.flavours[GlobalEnums.Flavour.SPICY]
	and dish.flavours[GlobalEnums.Flavour.SWEET] > dish.flavours[GlobalEnums.Flavour.HEARTY]
	and dish.flavours[GlobalEnums.Flavour.SWEET] > dish.flavours[GlobalEnums.Flavour.FRESH]
	and fruit_cards.size() >= 3):
		set_comb_active("Jam", [fruit_cards])
	
	#Overabundance
	if dish.nutrition >= floori(challenge.resource.req_nutrition * 1.5):
		set_comb_active("Overabundance")
	
	#Residual
	var highest_stat:int = 0
	var highest_req_flavour:GlobalEnums.Flavour
	for flavour in challenge.resource.req_flavours:
		if challenge.resource.req_flavours[flavour] > highest_stat:
			highest_req_flavour = flavour
			highest_stat = challenge.resource.req_flavours[flavour]
	if highest_stat < challenge.resource.req_nutrition:
		highest_stat = challenge.resource.req_nutrition
		highest_req_flavour = GlobalEnums.Flavour.NONE
	if highest_req_flavour != GlobalEnums.Flavour.NONE:
		if dish.flavours[highest_req_flavour] >= challenge.resource.req_flavours[highest_req_flavour] * 2:
			set_comb_active("Residual")
	elif dish.nutrition >= challenge.resource.req_nutrition * 2:
		set_comb_active("Residual")
	
	#Roast
	var roast_card:Card = null
	var highest_nutrition:int = -5
	for card in dish.current_cards:
		if card == null:
			continue
		if card.committed_stats.nutrition >= highest_nutrition:
			highest_nutrition = card.committed_stats.nutrition
			if card.committed_stats.tags.has(GlobalEnums.Tags.MEAT):
				if card.committed_stats.nutrition > highest_nutrition:
					roast_card = card
				elif card.committed_stats.nutrition == highest_nutrition:
					if roast_card != null:
						#Take larger flavour meat as roast
						var new_card_flavour_sum:int = 0
						var roast_card_flavour_sum:int = 0
						for flavour in GlobalEnums.Flavour:
							if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
								continue
							new_card_flavour_sum += card.committed_stats.flavours[GlobalEnums.Flavour[flavour]]
							roast_card_flavour_sum += roast_card.committed_stats.flavours[GlobalEnums.Flavour[flavour]]
						if new_card_flavour_sum > roast_card_flavour_sum:
							roast_card = card
					else:
						roast_card = card
			elif roast_card != null:
				if card.committed_stats.nutrition > roast_card.committed_stats.nutrition:
					roast_card = null
	if roast_card != null:
		set_comb_active("Roast", [roast_card])
	
	#Scoville Hell
	if dish.flavours[GlobalEnums.Flavour.SPICY] > dish.flavours[GlobalEnums.Flavour.FRESH] + dish.flavours[GlobalEnums.Flavour.HEARTY] + dish.flavours[GlobalEnums.Flavour.SWEET]:
		set_comb_active("Scoville Hell")
	
	#Snack
	if dish.nutrition < 6:
		set_comb_active("Snack")
	
	#Sufficient
	var sufficient:bool = true
	for flavour in GlobalEnums.Flavour:
		if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
			continue
		if dish.flavours[GlobalEnums.Flavour[flavour]] < challenge.resource.par_flavours[GlobalEnums.Flavour[flavour]]:
			sufficient = false
	if dish.nutrition < challenge.resource.par_nutrition:
		sufficient = false
	if sufficient:
		set_comb_active("Sufficient")
#endregion
#region Tags
#Check for tags
	#Cannibalism
	if dish.get_all_cards_with_tag(GlobalEnums.Tags.MONSTER).size() >= 7:
		set_comb_active("Cannibalism")
	
	#Carnivorous
	var carnivorous = true
	for tag in dish.get_tags_in_inventory():
		if (tag != GlobalEnums.Tags.MEAT and tag != GlobalEnums.Tags.FISH
		and tag != GlobalEnums.Tags.MONSTER and tag != GlobalEnums.Tags.DAIRY
		and tag != GlobalEnums.Tags.EGG):
			carnivorous = false
	if carnivorous:
		set_comb_active("Carnivorous")
	
	#Deep Fried
	var deep_fried_cards = dish.get_cards_with_tags([GlobalEnums.Tags.MEAT,GlobalEnums.Tags.FISH, 
	GlobalEnums.Tags.MONSTER, GlobalEnums.Tags.FRUIT, GlobalEnums.Tags.VEGETABLE])
	var deep_oil_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.OIL)
	var oil_amount = deep_oil_cards.size()
	if (oil_amount > dish.get_all_cards_with_tag(GlobalEnums.Tags.MEAT).size()
	and oil_amount > dish.get_all_cards_with_tag(GlobalEnums.Tags.FISH).size()
	and oil_amount > dish.get_all_cards_with_tag(GlobalEnums.Tags.MONSTER).size()
	and oil_amount > dish.get_all_cards_with_tag(GlobalEnums.Tags.FRUIT).size()
	and oil_amount > dish.get_all_cards_with_tag(GlobalEnums.Tags.VEGETABLE).size()
	and deep_fried_cards.size() > 0):
		set_comb_active("Deep Fried", [deep_fried_cards,deep_oil_cards])
	
	#Dry
	if (dish.get_all_cards_with_tag(GlobalEnums.Tags.DRINK).size() == 0
	and dish.get_all_cards_with_tag(GlobalEnums.Tags.OIL).size() == 0
	and dish.get_all_cards_with_tag(GlobalEnums.Tags.FERMENT).size() == 0
	and dish.get_all_cards_with_tag(GlobalEnums.Tags.FRUIT).size() == 0):
		set_comb_active("Dry")
	
	#Fruitarian
	
	if (dish.get_cards_with_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.MONSTER,
	 GlobalEnums.Tags.DAIRY, GlobalEnums.Tags.EGG, GlobalEnums.Tags.FISH, GlobalEnums.Tags.LEAF,
	 GlobalEnums.Tags.OIL, GlobalEnums.Tags.PASTRY, GlobalEnums.Tags.SPICE, GlobalEnums.Tags.SWEETS]).size() == 0):
		set_comb_active("Fruitarian")
	
	#Hunger For More
	if dish.get_all_cards_with_tag(GlobalEnums.Tags.MONSTER).size() >= 5:
		set_comb_active("Hunger For More")
	
	#Overseasoned
	var spice_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.SPICE)
	if spice_cards.size() >= 5:
		set_comb_active("Overseasoned", [spice_cards])
	
	#Parfait
	if (dish.can_cover_tags([GlobalEnums.Tags.GRAINS, GlobalEnums.Tags.DAIRY, GlobalEnums.Tags.FRUIT])):
		set_comb_active("Parfait", [dish.get_all_cards_with_tag(GlobalEnums.Tags.GRAINS),dish.get_all_cards_with_tag(GlobalEnums.Tags.DAIRY), dish.get_all_cards_with_tag(GlobalEnums.Tags.FRUIT)])
	
	#Pescatarian
	if dish.get_cards_with_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.MONSTER]).size() == 0:
		set_comb_active("Pescatarian")
	
	#Pure
	for tag in dish.get_tags_in_inventory():
		var tag_cards = dish.get_all_cards_with_tag(tag)
		if dish.current_cards.size() == tag_cards.size():
			set_comb_active("Pure", [tag_cards])
			break
	#Quishe
	var egg_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.EGG)
	if (egg_cards.size() >= dish.current_cards.size()/2
	 and dish.current_cards.size() > 1):
		set_comb_active("Quishe", [egg_cards])
	
	#Salmonella
	if (dish.can_cover_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.FISH, GlobalEnums.Tags.MONSTER])):
		set_comb_active("Salmonella", [dish.get_cards_with_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.FISH, GlobalEnums.Tags.MONSTER])])
	
	#Salad
	var salad_cards = dish.get_cards_with_tags([GlobalEnums.Tags.FRUIT, GlobalEnums.Tags.VEGETABLE])
	if (dish.current_cards.size() > 1
	and salad_cards.size() >= dish.current_cards.size()/2):
		set_comb_active("Salad", [salad_cards])
	
	#Sandwich
	var hamwich_cards = dish.get_cards_with_tags([GlobalEnums.Tags.FISH, GlobalEnums.Tags.MEAT])
	if (dish.can_cover_tags([GlobalEnums.Tags.PASTRY, GlobalEnums.Tags.PASTRY, GlobalEnums.Tags.VEGETABLE])
	and hamwich_cards.size() >= 1):
		var sandwich_cards = [dish.get_all_cards_with_tag(GlobalEnums.Tags.PASTRY), dish.get_cards_with_tags([GlobalEnums.Tags.VEGETABLE]), hamwich_cards]
		set_comb_active("Sandwich", sandwich_cards)
	
	#Smoothie
	var smoothie_fruit_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.FRUIT)
	var smoothie_drink_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.DRINK)
	if (dish.current_cards.size() > 1
	and smoothie_fruit_cards.size() == smoothie_drink_cards.size()
	and smoothie_fruit_cards.size() > 0
	and dish.can_cover_tags([GlobalEnums.Tags.FRUIT, GlobalEnums.Tags.DRINK])):
		set_comb_active("Smoothie", [smoothie_drink_cards, smoothie_fruit_cards])
	
	#Soup
	var soup_cards:Array[Card] = dish.get_cards_with_tags([GlobalEnums.Tags.DRINK, GlobalEnums.Tags.VEGETABLE])
	if soup_cards.size() >= 3 and dish.can_cover_tags([GlobalEnums.Tags.DRINK, GlobalEnums.Tags.VEGETABLE]):
		set_comb_active("Soup", soup_cards)
	
	#Stew
	var stew_tags:Array[GlobalEnums.Tags] = [GlobalEnums.Tags.MEAT, GlobalEnums.Tags.VEGETABLE, 
	GlobalEnums.Tags.OIL, GlobalEnums.Tags.SPICE, GlobalEnums.Tags.FISH, GlobalEnums.Tags.LEFTOVERS]
	if dish.get_cards_with_tags(stew_tags).size() == dish.current_cards.size():
		set_comb_active("Stew")
	
	#Suspicious Brew
	var suspicious_cards:Array[Card] = dish.get_all_cards_with_tag(GlobalEnums.Tags.MONSTER)
	if suspicious_cards.size() >= 2:
		set_comb_active("Suspicious Brew", suspicious_cards)
	
	#Reinheitsgebot
	if (dish.can_cover_tags([GlobalEnums.Tags.GRAINS, GlobalEnums.Tags.FERMENT, GlobalEnums.Tags.DRINK])
	and dish.current_cards.size() <= 3):
		var beer_cards = dish.get_cards_with_tags([GlobalEnums.Tags.GRAINS, GlobalEnums.Tags.FERMENT, GlobalEnums.Tags.DRINK])
		set_comb_active("Reinheitsgebot", [beer_cards])
	
	#Vegan
	if (dish.get_cards_with_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.MONSTER,
	 GlobalEnums.Tags.DAIRY, GlobalEnums.Tags.EGG, GlobalEnums.Tags.FISH]).size() == 0):
		set_comb_active("Vegan")
	
	#Vegetarian
	if (dish.get_cards_with_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.MONSTER, GlobalEnums.Tags.FISH]).size() == 0):
		set_comb_active("Vegetarian")
#endregion
#region Rarity
#Check for Rarity
	var dish_rarities:Array[GlobalEnums.Rarity]
	if dish.get_rarity_amount_in_inventory(GlobalEnums.Rarity.COMMON) > 0:
		dish_rarities.append(GlobalEnums.Rarity.COMMON)
	if dish.get_rarity_amount_in_inventory(GlobalEnums.Rarity.UNCOMMON) > 0:
		dish_rarities.append(GlobalEnums.Rarity.UNCOMMON)
	if dish.get_rarity_amount_in_inventory(GlobalEnums.Rarity.RARE) > 0:
		dish_rarities.append(GlobalEnums.Rarity.RARE)
	if dish.get_rarity_amount_in_inventory(GlobalEnums.Rarity.LEGENDARY) > 0:
		dish_rarities.append(GlobalEnums.Rarity.LEGENDARY)
	
	#Diverse Palette
	if (dish_rarities.has(GlobalEnums.Rarity.COMMON) and dish_rarities.has(GlobalEnums.Rarity.UNCOMMON)
	 and dish_rarities.has(GlobalEnums.Rarity.RARE) and dish_rarities.has(GlobalEnums.Rarity.LEGENDARY)):
		set_comb_active("Diverse Palette")
	#Fine Dining
	if (not dish_rarities.has(GlobalEnums.Rarity.COMMON)
	and not dish_rarities.has(GlobalEnums.Rarity.UNCOMMON)
	and dish.current_cards.size() > 0):
		set_comb_active("Fine Dining")
	
	#Cheap
	if (not dish_rarities.has(GlobalEnums.Rarity.UNCOMMON)
	and not dish_rarities.has(GlobalEnums.Rarity.RARE)
	and not dish_rarities.has(GlobalEnums.Rarity.LEGENDARY)
	and dish.current_cards.size() > 0):
		set_comb_active("Cheap")
#endregion
#region Countries
#check for countries
	#Curry
	var curry_country_cards = dish.get_all_cards_with_country(GlobalEnums.Country.ASIAN)
	var curry_spice_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.SPICE)
	if curry_country_cards.size() >= 2 and curry_spice_cards.size() >= 2:
		for card in curry_country_cards:
			if not curry_spice_cards.has(card):
				curry_spice_cards.append(card)
		set_comb_active("Curry", curry_spice_cards)
	#Fusion Kitchen
	var dish_countries:Array[GlobalEnums.Country] = dish.get_countries_in_inventory()
	if dish.can_cover_countries(dish_countries) and dish_countries.size() >= 4:
		set_comb_active("Fusion Kitchen")
	#Tex-Mex
	var meso_cards:Array[Card] = dish.get_all_cards_with_country(GlobalEnums.Country.JUNGLE)
	var tex_mex_cards:Array[Card] = []
	for card:Card in meso_cards:
		if card.committed_stats.country.size() >= 2:
			tex_mex_cards.append(card)
	if tex_mex_cards.size() == meso_cards.size():
		set_comb_active("Tex-Mex", tex_mex_cards)
#endregion
#region Abilities
#3-Course Meal
	var course_cards = dish.get_cards_with_abilities([ability_manager.get_ability_by_name("Starter"), ability_manager.get_ability_by_name("Dessert")])
	if (dish.can_cover_abilities([ability_manager.get_ability_by_name("Starter"), ability_manager.get_ability_by_name("Dessert")])
	and dish.current_cards.size() >= 3):
		set_comb_active("3-Course Meal", [course_cards])

#Antipasti
	var antipasti_cards = dish.get_cards_with_abilities([ability_manager.get_ability_by_name("Starter")])
	antipasti_cards.append(dish.get_cards_with_tags([GlobalEnums.Tags.PASTRY, GlobalEnums.Tags.MEAT]))
	if (dish.get_cards_with_abilities([ability_manager.get_ability_by_name("Starter")]).size() != 0 
	and dish.get_cards_with_tags([GlobalEnums.Tags.PASTRY, GlobalEnums.Tags.MEAT]).size() != 0):
		set_comb_active("Antipasti", antipasti_cards)
#endregion
#region Specific Ingredients
#Check if certain ingredients are in the dish
	#Buttercob
	var corn_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Corn"))
	var butter_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Butter"))
	if (corn_cards.size() > 0
	and butter_cards.size() > 0):
		set_comb_active("Buttercob", [corn_cards, butter_cards])
	
	#Barely Cooked
	if (dish.get_unique_base_ingredients().size() == 1):
		set_comb_active("Barely Cooked")
	
	#Pizza
	var pizza_dough_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Dough"))
	var pizza_tomato_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Tomato"))
	var pizza_cheese_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Cheese"))
	if (pizza_dough_cards.size() > 0
	and pizza_tomato_cards.size() > 0
	and pizza_cheese_cards.size() > 0
	and dish.current_cards.size() >= 4):
		set_comb_active("Pizza",[pizza_dough_cards, pizza_tomato_cards, pizza_cheese_cards])
	
	#Sushi
	var sushi_seaweed_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Seaweed"))
	var sushi_rice_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Rice"))
	var sushi_fish_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.FISH)
	if (sushi_seaweed_cards.size() > 0
	and sushi_rice_cards.size() > 0
	and sushi_fish_cards.size() > 0):
		set_comb_active("Sushi", [sushi_seaweed_cards, sushi_rice_cards, sushi_fish_cards])
	
	#Mayan Hot Cocoa
	var mayan_cocoa_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Cacao"))
	var mayan_drink_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.DRINK)
	if (mayan_cocoa_cards.size() > 0
	and mayan_drink_cards.size() > 0):
		set_comb_active("Mayan Hot Cocoa", [mayan_drink_cards, mayan_cocoa_cards])
	
	#Chocolate
	var chocolate_cocoa_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Cacao"))
	var chocolate_sugar_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Sugar"))
	var chocolate_dairy_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.DAIRY)
	if (chocolate_cocoa_cards.size() > 0
	and chocolate_sugar_cards.size() > 0
	and chocolate_dairy_cards.size() > 0):
		set_comb_active("Chocolate", [chocolate_cocoa_cards, chocolate_dairy_cards, chocolate_sugar_cards])
	
	#Rum
	var rum_sugarcane_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Sugarcane"))
	var rum_ferment_cards = dish.get_all_cards_with_tag(GlobalEnums.Tags.FERMENT)
	if (rum_sugarcane_cards.size() > 0
	and rum_ferment_cards.size() > 0):
		set_comb_active("Rum", [rum_sugarcane_cards, rum_ferment_cards])

	#Dolmades
	var wine_leaves_indexes = dish.get_indexes_of_ingredient(item_pool.get_ingredient_by_name("Wine Leaves"))
	var rice_indexes = dish.get_indexes_of_ingredient(item_pool.get_ingredient_by_name("Rice"))
	var dolmades_activates = false
	var dolmades_used_cards
	if wine_leaves_indexes.size() > 0 and rice_indexes.size() > 0:
		for wine_leaves in wine_leaves_indexes:
			for rice in rice_indexes:
				if wine_leaves == rice - 1:
					dolmades_used_cards = [dish.current_cards[wine_leaves], dish.current_cards[rice]]
					dolmades_activates = true
					break
		if dolmades_activates:
			set_comb_active("Dolmades", [dolmades_used_cards])
	
	#Topping
	if (dish.current_cards.size() >= 2
	and dish.current_cards.back().committed_stats.tags.has(GlobalEnums.Tags.SPICE)):
		set_comb_active("Topping",[[dish.current_cards.back()],[dish.current_cards[dish.current_cards.size()-2]]])
	
	#Watered-Down
	var drinks_cards:Array[Card] = dish.get_all_cards_with_tag(GlobalEnums.Tags.DRINK)
	var water_cards:Array[Card] = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Water"))
	if drinks_cards.size() >= 3 and water_cards.size() >= 1:
		var non_water_drinks := drinks_cards.duplicate()
		for card:Card in drinks_cards:
			if card.base_stats.name == "Water":
				non_water_drinks.erase(card)
		if non_water_drinks.size() >= 2:
			set_comb_active("Watered-Down", drinks_cards)
#endregion
#region Count
	#Brain Freeze
	if (float(dish.current_cards.size())/2.0 <= dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Ice")).size()):
		set_comb_active("Brain Freeze")
	#Fast Food
	var fast_food_counter:int = 0
	var fast_food_cards:Array[Card]
	for card in dish.current_cards:
		var cards_of_ingredient:Array[Card] = dish.get_cards_of_ingredient(card.base_stats)
		if cards_of_ingredient.size() >= 2:
			fast_food_counter += 1
			fast_food_cards.append(cards_of_ingredient)
	if fast_food_counter >= 3:
		set_comb_active("Fast Food", fast_food_cards)
#endregion
#region Order
#Check for order that ingredients were used in
	#Beef Wellington
	if dish.can_cover_tags([GlobalEnums.Tags.MEAT, GlobalEnums.Tags.VEGETABLE, GlobalEnums.Tags.SPICE, GlobalEnums.Tags.PASTRY]):
		var meat_index = dish.get_first_index_with_tag(GlobalEnums.Tags.MEAT)
		var vegetable_index = dish.get_first_index_with_tag(GlobalEnums.Tags.VEGETABLE, meat_index + 1)
		var spice_index = dish.get_first_index_with_tag(GlobalEnums.Tags.SPICE, vegetable_index + 1)
		var pastry_index = dish.get_first_index_with_tag(GlobalEnums.Tags.PASTRY, spice_index + 1)
		if  meat_index != -1 and vegetable_index != -1 and spice_index != -1 and pastry_index != -1:
			var beefw_cards = [dish.current_cards[meat_index], dish.current_cards[vegetable_index], dish.current_cards[spice_index], dish.current_cards[pastry_index]]
			set_comb_active("Beef Wellington", beefw_cards)
			
	#Lasagna
	var lasagna_pasta_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Pasta"))
	if lasagna_pasta_cards.size() >= 3:
		var pasta_indexes = dish.get_indexes_of_ingredient(item_pool.get_ingredient_by_name("Pasta"))
		for i in pasta_indexes.size():
			#Check for at least 1 gap between the pasta indexes
			if i + 2 < pasta_indexes.size(): #only run this if there are still two more pastas with higher indexes
				if pasta_indexes[i] + 1 < pasta_indexes[i+1] and pasta_indexes[i+1] + 1 < pasta_indexes[i+2]:
					var lasagna_cards:Array[Card]
					for j in range(pasta_indexes[i+2]-pasta_indexes[i]):
						lasagna_cards.append(dish.current_cards[pasta_indexes[i] + j])
					set_comb_active("Lasagna", lasagna_cards)
					break
					
#endregion
#region Dice
	#Mild
	var spicy_rolls_sum:int = 0
	var spicy_dice:Array[Dice] = dish.get_all_dice_of_flavours([GlobalEnums.Flavour.SPICY])
	for die:Dice in spicy_dice:
		spicy_rolls_sum += die.number
	if floori(float(spicy_rolls_sum)/float(spicy_dice.size())) <= 2:
		set_comb_active("Mild")
	
	#Sialagogue
	var hearty_dice := dish.get_all_dice_of_flavours([GlobalEnums.Flavour.HEARTY])
	var sialagogue_dice:Array[Dice]
	for die:Dice in hearty_dice:
		if die.number == 6:
			sialagogue_dice.append(die)
	if sialagogue_dice.size() >= 4:
		set_comb_active("Sialagogue")
#endregion
#region Other Combinations
#check for other combinations HAS TO BE LAST TO BE CHECKED
	#Crabby Patty
	var random_secret_recipe_ingredient_query = IngredientQuery.new()
	var random_secret_recipe_ingredient = item_pool.get_random_ingredient(random_secret_recipe_ingredient_query)
	var secret_recipe_dish_cards = dish.get_cards_of_ingredient(random_secret_recipe_ingredient)
	if active_combinations.has(get_combination_by_name("Sandwich") and secret_recipe_dish_cards.size() > 0):
		set_comb_active("Crabby Patty", [secret_recipe_dish_cards[0]])
	
	#Split Opinion
	var split_opinion_cards = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Pineapple"))
	if (active_combinations.has(get_combination_by_name("Pizza"))
	and split_opinion_cards.size() > 0):
		set_comb_active("Split Opinion", [split_opinion_cards])
	
	#----------------------Check Ingredients in combs--------
	#Sourdough Rising 
	var dough = item_pool.get_ingredient_by_name("Dough")
	var dough_cards = dish.get_cards_of_ingredient(dough)
	if (not dough_cards.is_empty()
	and dish.get_cards_of_ingredient(dough, all_cards_used).is_empty()):
		set_comb_active("Sourdough Rising", [dough_cards])
	#--------------------------Check all combs-----------------
	#Based 
	var based_cards:Dictionary[Card, int]
	#Get combination amount card is used in (no duplicates per combination)
	for combination in active_combinations:
		var combination_cards:Array[Card]
		for card_array:Array in active_combinations[combination]:
			for card:Card in card_array:
				if not combination_cards.has(card):
					if not based_cards.has(card):
						based_cards[card] = 0
					based_cards[card] += 1
					combination_cards.append(card)
	var based_cards_finalists:Array[Card]
	for card in based_cards:
		if based_cards[card] >= 5:
			based_cards_finalists.append(card)
	if not based_cards_finalists.is_empty():
		set_comb_active("Based", [based_cards_finalists])
	
	#check for slop (no other active combinations) -----------LAST
	if active_combinations.is_empty():
		set_comb_active("Slop")
	
#endregion



#region Effects
func activate_effects(combination:Combination):
	upgraded_dish = dish.duplicate()
	#DEBUGGING
	print(combination.name + " is active in dish")
	
	match combination.name:
	#region Buffs
		"Antipasti":
			var starter_cards := dish.get_all_cards_with_ability(ability_manager.get_ability_by_name("Starter"))
			for card:Card in starter_cards:
				for i in card.committed_stats.nutrition:
					mult_nutrition.append(1.1)
		"3-Course Meal":
			mult_nutrition.append(1.5)
			for flav in mult_flavours:
				mult_flavours[flav].append(1.5)
		"Beef Wellington":
			mult_flavours[GlobalEnums.Flavour.HEARTY].append(2.0)
		"Buttercob":
			mult_nutrition.append(1.25)
		"Curry":
			mult_flavours[GlobalEnums.Flavour.SPICY].append(1.3)
			mult_flavours[GlobalEnums.Flavour.HEARTY].append(1.2)
		"Deep Fried":
			mult_flavours[GlobalEnums.Flavour.HEARTY].append(2.0)
			mult_nutrition.append(2.0)
			mult_flavours[GlobalEnums.Flavour.FRESH].append(0.5)
		"Diverse Palette":
			var lowest_cards_amount:int = 1
			for rarity:GlobalEnums.Rarity in GlobalEnums.Rarity:
				var rarity_amount = dish.get_rarity_amount_in_inventory(rarity)
				if rarity_amount <= lowest_cards_amount:
					lowest_cards_amount = rarity_amount
			for i in lowest_cards_amount:
				for flavour in GlobalEnums.Flavour:
					if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
						continue
					mult_flavours[GlobalEnums.Flavour[flavour]].append(1.3)
		"Dolmades":
			mult_flavours[GlobalEnums.Flavour.HEARTY].append(1.5)
		"Fine Dining":
			for flavour in dish.get_greatest_flavours(dish.flavours):
				mult_flavours[flavour].append(2.5)
		"Fusion Kitchen":
			for flavour in dish.get_greatest_flavours(dish.flavours):
				mult_flavours[flavour].append(1.5)
			for flavour in dish.get_lowest_flavours(dish.flavours):
				mult_flavours[flavour].append(1.5)
		"Mild":
			mult_flavours[GlobalEnums.Flavour.FRESH].append(1.25)
		"Pure":
			var pure_greatest_flavours = dish.get_greatest_flavours(dish.flavours)
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				if pure_greatest_flavours.has(GlobalEnums.Flavour[flavour]):
					continue
				else:
					mult_flavours[GlobalEnums.Flavour[flavour]].append(1.3)
		"Quishe":
			mult_nutrition.append(2.0)
		"Roast":
			for card:Card in active_combinations[combination]:
				for flavour in GlobalEnums.Flavour:
					if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
						continue
					for i in card.committed_stats.flavours[GlobalEnums.Flavour[flavour]]:
						mult_flavours[GlobalEnums.Flavour[flavour]].append(1.05)
				for i in card.committed_stats.nutrition:
					mult_nutrition.append(1.05)
				
		"Salad":
			mult_flavours[GlobalEnums.Flavour.FRESH].append(1.3)
		"Sialagogue":
			mult_nutrition.append(1.5)
		"Snack":
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				for i in dish.nutrition:
					mult_flavours[GlobalEnums.Flavour[flavour]].append(1.1)
		"Stew":
			mult_nutrition.append(1.3)
			mult_flavours[GlobalEnums.Flavour.HEARTY].append(1.3)
		"Sushi":
			var sushi_mult:float
			var unique_cards = []
			for card_array in active_combinations[get_combination_by_name("Sushi")]:
				for card in card_array:
					if not unique_cards.has(card):
						unique_cards.append(card)
			sushi_mult = 1.0 + (float(unique_cards.size()) * 0.1)
			mult_nutrition.append(sushi_mult)
		"Topping":
			#Get second to last card
			var second_last_card_flavours = dish.current_cards[dish.current_cards.size()-2].get_flavours()
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				if second_last_card_flavours[GlobalEnums.Flavour[flavour]] > 0:
					mult_flavours[GlobalEnums.Flavour[flavour]].append(1.3)
		
			
	#endregion
	#region Debuffs
		"Barely Cooked":
			for flavour in mult_flavours:
				mult_flavours[flavour].append(0.5)
			mult_nutrition.append(0.5)
		"Brain Freeze":
			brain_freeze_timeout = true
		"Dry":
			mult_flavours[GlobalEnums.Flavour.FRESH].append(float(3.0/4.0))
		"Fast Food":
			var most_duplicates:Array[Card] = []
			for card:Card in active_combinations[combination]:
				var card_duplicates:Array[Card] = dish.get_cards_of_ingredient(card.base_stats,active_combinations[combination])
				if card_duplicates.size() > most_duplicates.size():
					most_duplicates = card_duplicates
			for i in most_duplicates.size():
				mult_nutrition.append(0.9)
		"Hunger For More":
			for i in 3:
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
			for card:Card in player.current_cards:
				if (card.committed_stats.tags.has(GlobalEnums.Tags.MEAT) or
				card.committed_stats.tags.has(GlobalEnums.Tags.MONSTER) or
				card.committed_stats.tags.has(GlobalEnums.Tags.FISH) or
				card.committed_stats.tags.has(GlobalEnums.Tags.EGG) or
				card.committed_stats.tags.has(GlobalEnums.Tags.LEFTOVERS)):
					card.committed_stats.nutrition += 1
				else:
					card.committed_stats.nutrition -= 1
		"Lacking":
			mult_nutrition.append(float(2.0/3.0))
		"Overseasoned":
			var spices = dish.get_all_cards_with_tag(GlobalEnums.Tags.SPICE)
			var lowest_flav = dish.get_lowest_flavours(spices)
			for flavour in lowest_flav:
				mult_flavours[flavour].append(0.0)
		"Scoville Hell":
			mult_nutrition.append(0.5)
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.SPICY:
					mult_flavours[GlobalEnums.Flavour[flavour]].append(2.0)
				else:
					mult_flavours[GlobalEnums.Flavour[flavour]].append(0.75)
		"Slop":
			mult_nutrition.append(0.5)
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				mult_flavours[GlobalEnums.Flavour[flavour]].append(0.5)
		"Tex-Mex":
			for i in active_combinations[combination].size():
				mult_flavours[GlobalEnums.Flavour.SWEET].append(1.1)
			mult_flavours[GlobalEnums.Flavour.SPICY].append(0.6)
		"Watered-Down":
			var non_water_drinks := active_combinations[combination].duplicate()
			for card:Card in active_combinations[combination]:
				if card.base_stats.name == "Water":
					non_water_drinks.erase(card)
			var random_drink_used:Ingredient = non_water_drinks[randi_range(0, non_water_drinks.size()-1)].base_stats
			add_ingredients_to_player([random_drink_used], combination)
			var most_dice_flavour:GlobalEnums.Flavour = GlobalEnums.Flavour.NONE
			var dice_amount:int = -1
			for flavour in GlobalEnums.Flavour:
				if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
					continue
				var amount_per_flavour:int = dish.get_all_dice_of_flavours(GlobalEnums.Flavour[flavour]).size()
				if amount_per_flavour > dice_amount:
					most_dice_flavour = GlobalEnums.Flavour[flavour]
					dice_amount = amount_per_flavour
				elif amount_per_flavour == dice_amount:
					#On tie take lower flavour to debuff
					if dish.flavours[GlobalEnums.Flavour[flavour]] <= dish.flavours[most_dice_flavour]:
						most_dice_flavour = GlobalEnums.Flavour[flavour]
						dice_amount = amount_per_flavour
			mult_flavours[most_dice_flavour].append(0.8)
			
	#endregion
	#region Player
		"Admit Defeat":
			add_morale(-1, combination)
		"Calculated":
			add_money(+10, combination)
			add_morale(+1, combination)
		"Cheap":
			add_money(+5, combination)
		"Crabby Patty":
			add_money(+20, combination)
		"Salmonella":
			add_morale(-1, combination)
		"Split Opinion":
			add_morale(-1 * ceili(float(player.current_morale)/2.0), combination)
			add_money(player.current_money, combination)
		
	#endregion
	#region Create
		"Based":
			#Get Comb Card Tags
			var comb_cards = active_combinations[get_combination_by_name("Based")]
			var activation_tags:Array[GlobalEnums.Tags]
			var rarity:Array[GlobalEnums.Rarity] = [GlobalEnums.Rarity.LEGENDARY]
			for card_array in comb_cards:
				for card in card_array:
					for tag in card.committed_stats.tags:
						if not activation_tags.has(tag):
							activation_tags.append(tag)
			var querie = IngredientQuery.new()
			querie.rarity = rarity
			querie.tags = activation_tags
			for i in 2:
				add_ingredients_to_player([item_pool.get_random_ingredient(querie)], combination)
		"Carnivorous":
			for i in dish.current_cards.size():
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Cannibalism":
			add_morale(-1, combination)
			for i in range(3):
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Carnivorous":
			for card in dish.current_cards:
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Certainly Enough":
			for i in 3:
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Chocolate":
			var lowest:int = dish.get_all_cards_with_tag(GlobalEnums.Tags.DAIRY).size()
			var sugar = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Sugar")).size()
			var cacao = dish.get_cards_of_ingredient(item_pool.get_ingredient_by_name("Cacao")).size()
			if lowest > sugar:
				lowest = sugar
			if lowest > cacao:
				lowest = cacao
			for i in lowest:
				add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Fruitarian":
			for i in clampi(floori(float(dish.current_cards.size())/2.0),1,dish.current_cards.size()):
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Jam":
			for i in 2:
				add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Mayan Hot Cocoa":
			add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Overabundance":
			for i in 3:
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Pescatarian":
			var leftover:Ingredient = item_pool.get_random_ingredient(combination.create_queries[0])
			var overflow:int = 0
			while leftover.tags.has(GlobalEnums.Tags.MEAT) and overflow < 30:
				leftover = item_pool.get_random_ingredient(combination.create_queries[0])
				overflow += 1
			add_ingredients_to_player([leftover], combination)
		"Reinheitsgebot":
			for i in 3:
				add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Residual":
			var highest_stat:int = 0
			var highest_req_flavour:GlobalEnums.Flavour
			for flavour in challenge.resource.req_flavours:
				if challenge.resource.req_flavours[flavour] > highest_stat:
					highest_req_flavour = flavour
					highest_stat = challenge.resource.req_flavours[flavour]
			if highest_stat < challenge.resource.req_nutrition:
				highest_stat = challenge.resource.req_nutrition
				highest_req_flavour = GlobalEnums.Flavour.NONE
			
			var query = IngredientQuery.new()
			if highest_req_flavour != GlobalEnums.Flavour.NONE:
				query.min_flavours[highest_req_flavour] = 2
			else:
				query.min_nutrition = 2
			for i in 2:
				add_ingredients_to_player([item_pool.get_random_ingredient(query)], combination)
		"Rum":
			add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Sourdough Rising":
			add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Soup":
			var soup_cards:Array[Card] = active_combinations[combination]
			for i in floori(float(soup_cards.size())/3.0):
				add_ingredients_to_player([combination.create_queries[0].specific_ingredient], combination)
		"Sufficient":
			add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Suspicious Brew":
			add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Vegan":
			for i in clampi(floori(float(dish.current_cards.size())/2.0),1,dish.current_cards.size()):
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		"Vegetarian":
			for i in clampi(floori(float(dish.current_cards.size())/2.0),1,dish.current_cards.size()):
				add_ingredients_to_player([item_pool.get_random_ingredient(combination.create_queries[0])], combination)
		
	#endregion
	
	#region Effects Based on other Effects
	#Effects based on other combination effects
	#NEED TO BE LAST
		"Lasagna":
			var all_reward_ingredients:Array[Ingredient]
			for combination_ingredients in reward_ingredients:
				all_reward_ingredients.append_array(reward_ingredients[combination_ingredients])
			add_ingredients_to_player(all_reward_ingredients, combination)
	
	#endregion
	
func apply_multipliers():
	for flavour in GlobalEnums.Flavour:
		if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
			continue
		var modified_flav:float = float(dish.flavours[GlobalEnums.Flavour[flavour]])
		for mult in mult_flavours[GlobalEnums.Flavour[flavour]]:
			modified_flav = modified_flav * mult
			#Here all single modifiers are applied (FOR animation relevant?)
		upgraded_dish.flavours[GlobalEnums.Flavour[flavour]] = floori(modified_flav)
	var modified:float = float(dish.nutrition)
	for mult in mult_nutrition:
		modified = modified * mult
		#Here all single modifiers are applied (FOR animation relevant?)
	upgraded_dish.nutrition = floori(modified)
	

#endregion

#region Helper
func set_comb_active(c_name, cards = [[]]):
	var combination = get_combination_by_name(c_name)
	if combination == null:
		return
	active_combinations[combination] = cards
	#Cards Used by combination
	for cards_array:Array in cards:
		for card in cards_array:
			if not all_cards_used.has(card):
				all_cards_used.append(card)

func get_combination_by_name(c_name) -> Combination:
	var comb:Combination
	for i in all_combinations:
		if i.name == c_name:
			comb = i
	if comb == null:
		printerr("Couldnt find the combination named: " + c_name)
		return null
	else:
		return comb

func get_current_flavour_multiplier_sum(as_percent = false) ->Dictionary:
	var mult_flavours_sum:Dictionary[GlobalEnums.Flavour, float]
	var mult_flavours_sum_int:Dictionary[GlobalEnums.Flavour, int]
	for flavour in GlobalEnums.Flavour:
		if GlobalEnums.Flavour[flavour] == GlobalEnums.Flavour.NONE:
			continue
		var mult_sum:float = 1.0
		for mult in mult_flavours[GlobalEnums.Flavour[flavour]]:
			if mult > 1.0:
				var temp = mult - 1.0
				mult_sum = temp + mult_sum
			else:
				var temp = 1.0 - mult
				mult_sum = mult_sum - temp
		mult_flavours_sum[GlobalEnums.Flavour[flavour]] = mult_sum
		mult_flavours_sum_int[GlobalEnums.Flavour[flavour]] = int(mult_sum * 100)
	if as_percent:
		return mult_flavours_sum_int
	return mult_flavours_sum

func get_current_nutrition_multiplier_sum(as_percent = false):
	var mult_sum:float = 1.0
	for mult in mult_nutrition:
		if mult > 1.0:
			var temp = mult - 1.0
			mult_sum = temp + mult_sum
		else:
			var temp = 1.0 - mult
			mult_sum = mult_sum - temp
	if as_percent:
		return int(mult_sum * 100)
	return mult_sum

func order_active_combinations() -> Array[Combination]:
	#Sort the active combinations based on effec type and specific dependencies (addition before multiply)
	var combinations_ordered:Array[Combination]
	for comb in active_combinations.duplicate(true):
		combinations_ordered.append(comb)
		#Exclusive based on rarity (only activate highest rarity combination of comb group)
		if comb.rarity_exclusive:
			for i in active_combinations:
				if i != comb and i.combination_group == comb.combination_group:
					if i.rarity > comb.rarity:
						active_combinations.erase(comb)
						combinations_ordered.erase(comb)
						break
	combinations_ordered.sort_custom(sort_by_priority)
	return combinations_ordered

func sort_by_priority(a, b): 
	if not a or not b:
		return false
	if a.end_priority < b.end_priority:
		return true
	return false

func add_ingredients_to_player(ingredients:Array[Ingredient], combination:Combination):
	if ingredients == [] or ingredients == null or ingredients.has(null):
		printerr(combination.name + " - Reward Ingredients could not be found!")
	else:
		reward_ingredients[combination] = ingredients
func remove_random_from_player(cards:Array[Card], combination:Combination):
	reward_random_removed_cards[combination] = cards
func add_money(amount:int, combination:Combination):
	money_rewards[combination] = amount
func add_morale(amount:int, combination:Combination):
	morale_rewards[combination] = amount
#endregion
