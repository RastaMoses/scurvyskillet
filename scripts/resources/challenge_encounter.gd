extends Encounter
class_name ChallengeEncounter
@export var description_title:String
@export var description_body:String

@export_category("Requirements")
@export_group("Success")
@export var req_nutrition:int
@export var req_flavours:Dictionary[GlobalEnums.Flavour, int] = {GlobalEnums.Flavour.SWEET: 0, GlobalEnums.Flavour.SPICY: 0,GlobalEnums.Flavour.HEARTY: 0,GlobalEnums.Flavour.FRESH: 0}
@export_group("Partial")
@export var par_nutrition:int
@export var par_flavours:Dictionary[GlobalEnums.Flavour, int] = {GlobalEnums.Flavour.SWEET: 0, GlobalEnums.Flavour.SPICY: 0,GlobalEnums.Flavour.HEARTY: 0,GlobalEnums.Flavour.FRESH: 0}
@export_group("Tag Restrictions")
@export var restricted_tags: Array[GlobalEnums.Tags]
@export_category("Results")
@export_group("Success")
@export var success_title:String = "VICTORY"
@export_multiline() var success_description:String
@export var success_morale: int
@export var success_money: int
@export var s_next_encounter:PackedScene
@export_subgroup("Ingredients")
@export var s_specific_ingredients:Array[Ingredient]
@export var s_random_ingredients:Array[IngredientQuery]

@export_group("Partial")
@export var partial_title:String = "PARTIAL VICTORY"
@export_multiline() var partial_description:String
@export var partial_morale: int
@export var partial_money: int
@export var p_next_encounter:PackedScene
@export_subgroup("Ingredients")
@export var p_specific_ingredients:Array[Ingredient]
@export var p_random_ingredients:Array[IngredientQuery]

@export_group("Failure")
@export var failure_title:String = "DEFEAT"
@export_multiline() var failure_description:String
@export var failure_morale: int
@export var failure_money: int
@export var f_next_encounter:PackedScene
@export_subgroup("Ingredients")
@export var f_specific_ingredients:Array[Ingredient]
@export var f_random_ingredients:Array[IngredientQuery]
