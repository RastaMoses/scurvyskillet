class_name IngredientPool
extends Node

var all_ingredients:Array[Ingredient]
@onready var random = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var dir_path := "res://resources/ingredients/in_game/"
	var paths : PackedStringArray = ResourceLoader.list_directory(dir_path)
	if paths == null: printerr("Could not get ingredient folder")
	for path in paths:
		var ingr:Ingredient= ResourceLoader.load(dir_path + path) as Ingredient
		if ingr:
			all_ingredients.append(ingr)

func get_random_ingredient(rand_query:IngredientQuery) -> Ingredient:
	var possible_ingredients = query_ingredients(all_ingredients, rand_query)
	if possible_ingredients.size() != 0:
		var rand_ingr:Ingredient = possible_ingredients[random.randi_range(0, possible_ingredients.size()-1)]
		return rand_ingr
	else:
		printerr("No ingredient fitting the reqs was found")
		return(null)
	
func get_ingredient_by_name(ing_name:String) -> Ingredient:
	for i in all_ingredients:
		if i.name == ing_name:
			return i
	printerr("Could not find ingredient with this name: " + ing_name)
	return null

func search_cards_in_inventory(inv:Inventory, query:IngredientQuery) -> Array[Card]:
	var inv_ingr:Array[Ingredient]
	for card in inv.current_cards:
		inv_ingr.append(card.committed_stats)
	var found_ingr = query_ingredients(inv_ingr, query)
	var found_cards:Array[Card]
	for i in found_ingr:
		found_cards.append(inv.current_cards[inv_ingr.find(i)])
	return found_cards
	

func query_ingredients(ingredients:Array[Ingredient], query:IngredientQuery) -> Array[Ingredient]:
	var possible_ingredients:Array[Ingredient]
	for i in ingredients:
		var can_add:bool
		#if all req
		if query.and_req:
			#check if rarity is given
			can_add = true
			if !query.rarity.is_empty():
				if !query.rarity.has(i.rarity):
					can_add = false
			#check if a tag is in the ingredients tags
			if !query.tags.is_empty():
				var has_tag = false
				for j in i.tags:
					if query.tags.has(j):
						has_tag = true
				if !has_tag:
					can_add = false
			if !query.ability.is_empty():
				#check abilities
				var has_ability = false
				for j in i.abilities:
					if query.ability.has(j):
						has_ability = true
				if !has_ability:
					can_add = false
			for flavour in query.min_flavours:
				if i.flavours[flavour] < query.min_flavours[flavour]:
					can_add = false
			if query.min_nutrition != -1:
				if i.nutrition < query.min_nutrition:
					can_add = false
		else:
			#any must suffice
			#check if rarity is given
			can_add = false
			if !query.rarity.is_empty():
				if query.rarity.has(i.rarity):
					can_add = true
			#check if a tag is in the ingredients tags
			if !query.tag.is_empty():
				var has_tag = false
				for j in i.tags:
					if query.tag.has(j):
						has_tag = true
				if has_tag:
					can_add = true
			if !query.ability.is_empty():
				#check abilities
				var has_ability = false
				for j in i.abilities:
					if query.ability.has(j):
						has_ability = true
				if has_ability:
					can_add = true
			for flavour in query.min_flavours:
				if i.flavours[flavour] >= query.min_flavours[flavour]:
					can_add = true
			if query.min_nutrition != -1:
				if i.nutrition >= query.min_nutrition:
					can_add = true
			if query.tag.is_empty() and query.rarity.is_empty() and query.ability.is_empty() and query.min_nutrition == -1 and query.min_flavours.is_empty():
				can_add = true
		if can_add:
			possible_ingredients.append(i)
	return possible_ingredients
