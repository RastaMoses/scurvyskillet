extends Encounter
class_name ShopEncounter

@export var rarity_prices:Array[int] = [1,2,3,5]
@export var hidden_item_price:int = 1
@export var morale_gain:int = 2
@export var morale_price:int = 3

@export var button_item_queries:Array[IngredientQuery]
