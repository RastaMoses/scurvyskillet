extends Control

@onready var description_text = $description/text
@onready var description_title = $description/title
@onready var bg_island = $BGLand
@onready var bg_ocean = $BGWater
@onready var player_inventory = get_tree().get_first_node_in_group("player")
@onready var event_manager = get_tree().get_first_node_in_group("event_manager")

@export var terrain_type:GlobalEnums.EncounterTerrain
@export var choices: Array[Choices]

func _ready() -> void:
	event_manager.large_view_toggled.connect(toggle_large_view)
	event_manager.big_inventory_toggled.connect(toggle_large_view)

func start():
	for i in choices:
		i.decision_encounter = self
		i.start()

func toggle_bg():
	match terrain_type:
		GlobalEnums.EncounterTerrain.OCEAN:
			bg_ocean.visible = true
			bg_island.visible = false
		GlobalEnums.EncounterTerrain.ISLAND:
			bg_ocean.visible = false
			bg_island.visible = true

func end():
	for i in choices:
		i.toggle_interactable(false)
	queue_free()

func toggle_large_view(value):
	for i in choices:
		i.toggle_interactable(!value)
