extends Resource
class_name ChoiceResource

@export_group("Choice Result")
@export var title:String
@export_multiline() var description:String
@export var button_text:String
@export_group("Reward")
@export var r_money:int
@export var r_morale:int
@export var specific_ingredients:Array[Ingredient]
@export var random_queries:Array[IngredientQuery]
@export_group("Cost")
@export var c_money:int
@export var c_morale:int
@export_subgroup("Ingredient Cost Requirements")
@export var drop_ingredients:bool
@export var req_specific_ingredients:Array[Ingredient]
@export var ingredient_amount:int
@export var req_rarity:Array[GlobalEnums.Rarity]
@export var req_tags:Array[GlobalEnums.Tags]
@export var req_ability:Array[Ability]
@export var randomIngredients:int
@export var req_flavours:Dictionary[GlobalEnums.Flavour, int] = {GlobalEnums.Flavour.SWEET : 0,
GlobalEnums.Flavour.SPICY : 0, GlobalEnums.Flavour.HEARTY : 0, GlobalEnums.Flavour.FRESH : 0}
@export var req_nutrition:int
@export_subgroup("New Encounter")
@export var new_encounter:PackedScene
