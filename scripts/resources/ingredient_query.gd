class_name IngredientQuery
extends Resource
@export var and_req:bool = true
@export var rarity:Array[GlobalEnums.Rarity]
@export var tags:Array[GlobalEnums.Tags]
@export var ability:Array[Ability]
@export var min_nutrition:int = -1
@export var min_flavours:Dictionary[GlobalEnums.Flavour,int] = {}
@export var specific_ingredient:Ingredient
@export var ingredient_by_name:String
