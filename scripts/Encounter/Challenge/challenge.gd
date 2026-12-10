class_name Challenge
extends Control
#PARAMS
var challenge_resorce:ChallengeEncounter

#CACHED COMPS
@onready var player_inventory = get_tree().get_first_node_in_group("player")
@onready var reward_screen:RewardScreen = get_tree().get_first_node_in_group("reward_screen")
@onready var event_manager = get_tree().get_first_node_in_group("event_manager")
@onready var item_pool = get_tree().get_first_node_in_group("ingredient_pool")
@onready var ability_manager = get_tree().get_first_node_in_group("ability_manager")
@onready var combination_manager:CombinationManager = get_tree().get_first_node_in_group("combination_manager")
@onready var current_dish = $Dish
@onready var map_node = get_parent()
@onready var ui = $UI
@onready var dice_disp = $Dish/Dice_Display

#SIGNAL CONNECTIONS


#STATE
var reward_title
var reward_description
var reward_money:int
var reward_morale:int
var reward_next_encounter:PackedScene
var reward_specific_ingredients:Array[Ingredient]
var reward_random_ingredients:Array[IngredientQuery]

var combination_reward_ingredients:Dictionary[Combination, Array]
var combination_money_reward:Array[int]
var combination_morale_reward:Array[int]



func _ready() -> void:
	ui.finish_dish_pressed.connect(finish_dish)
	ui.reset_dish_pressed.connect(reset_dish)
#region Helper
func is_restricted_tag(tag):
	return challenge_resorce.restricted_tags.has(tag)
#endregion
func start():
	current_dish.start()
	ability_manager.on_challenge_start(current_dish)
	ui.update_requirement_stats(current_dish)
func end():
	await ui.end_challenge_pressed
	compare_dish(combination_manager.upgraded_dish)
	give_rewards()
	queue_free()
	
	
func compare_dish(completed_dish):
	if (completed_dish.nutrition < challenge_resorce.req_nutrition
	or completed_dish.flavours[GlobalEnums.Flavour.SWEET] < challenge_resorce.req_flavours[GlobalEnums.Flavour.SWEET]
	or completed_dish.flavours[GlobalEnums.Flavour.SPICY] < challenge_resorce.req_flavours[GlobalEnums.Flavour.SPICY]
	or completed_dish.flavours[GlobalEnums.Flavour.HEARTY] < challenge_resorce.req_flavours[GlobalEnums.Flavour.HEARTY]
	or completed_dish.flavours[GlobalEnums.Flavour.FRESH] < challenge_resorce.req_flavours[GlobalEnums.Flavour.FRESH]
	or completed_dish.get_tags_in_inventory().any(is_restricted_tag)): #check if restricted tag is used
		if (completed_dish.nutrition < challenge_resorce.par_nutrition
		or completed_dish.flavours[GlobalEnums.Flavour.SWEET] < challenge_resorce.par_flavours[GlobalEnums.Flavour.SWEET]
		or completed_dish.flavours[GlobalEnums.Flavour.SPICY] < challenge_resorce.par_flavours[GlobalEnums.Flavour.SPICY]
		or completed_dish.flavours[GlobalEnums.Flavour.HEARTY] < challenge_resorce.par_flavours[GlobalEnums.Flavour.HEARTY]
		or completed_dish.flavours[GlobalEnums.Flavour.FRESH] < challenge_resorce.par_flavours[GlobalEnums.Flavour.FRESH]
		or completed_dish.get_tags_in_inventory().any(is_restricted_tag)): #check if restricted tag is used
			#fail
			on_failure()
		else:
			on_partial()
			#partial
			
	else:
		on_success()
		#success
func finish_dish():
	dice_disp.finish_dish()
	event_manager.dish_finish_animation_done()
	await event_manager.on_dish_finish_anim_done
	ui.toggle_result_screen(true)
	combination_manager.start_combinations(current_dish)
	end()
func reset_dish():
	current_dish.destroy_all_ingredients()

#region Results
func give_rewards():
	var ingredient_rewards:Array[Ingredient]
	for query in reward_random_ingredients:
		ingredient_rewards.append(item_pool.get_random_ingredient(query))
	for i in reward_specific_ingredients:
		ingredient_rewards.append(i)
	reward_screen.start(reward_title, reward_description, reward_money, reward_morale,
	 ingredient_rewards,[], combination_manager.reward_ingredients, 
	combination_manager.reward_random_removed_cards,combination_manager.money_rewards, 
	combination_manager.morale_rewards, reward_next_encounter)

func on_success():
	reward_title = challenge_resorce.success_title
	reward_description = challenge_resorce.success_description
	reward_money = challenge_resorce.success_money
	reward_morale = challenge_resorce.success_morale
	reward_next_encounter = challenge_resorce.s_next_encounter
	reward_specific_ingredients = challenge_resorce.s_specific_ingredients
	reward_random_ingredients = challenge_resorce.s_random_ingredients
	end()

func on_partial():
	reward_title = challenge_resorce.partial_title
	reward_description = challenge_resorce.partial_description
	reward_money = challenge_resorce.partial_money
	reward_morale = challenge_resorce.partial_morale
	reward_next_encounter = challenge_resorce.p_next_encounter
	reward_specific_ingredients = challenge_resorce.p_specific_ingredients
	reward_random_ingredients = challenge_resorce.p_random_ingredients
	end()

func on_failure():
	reward_title = challenge_resorce.failure_title
	reward_description = challenge_resorce.failure_description
	reward_money = challenge_resorce.failure_money
	reward_morale = challenge_resorce.failure_morale
	reward_next_encounter = challenge_resorce.f_next_encounter
	reward_specific_ingredients = challenge_resorce.f_specific_ingredients
	reward_random_ingredients = challenge_resorce.f_random_ingredients
	end()
	
#endregion
