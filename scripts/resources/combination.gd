class_name Combination
extends Resource


@export var name:String
@export_multiline() var description:String
@export var requirements:Array[GlobalEnums.CombinationRequirement]
@export var rarity:GlobalEnums.Rarity
@export_group("Group")
@export var combination_group:GlobalEnums.CombinationGroup = GlobalEnums.CombinationGroup.NONE
@export var rarity_exclusive:bool = false
@export var end_priority:int = 0
@export_group("Effect")
@export var types:Array[GlobalEnums.CombinationType]
@export var create_queries:Array[IngredientQuery]
