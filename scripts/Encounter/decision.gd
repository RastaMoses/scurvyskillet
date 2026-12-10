extends Control

var decision_resource:DecisionEncounter

@onready var description_text = $description/text
@onready var description_title = $description/title
@onready var bg_island = $BGLand
@onready var bg_ocean = $BGWater
@onready var player_inventory = get_tree().get_first_node_in_group("player")
@onready var event_manager = get_tree().get_first_node_in_group("event_manager")

@export var choices: Array[Choices]

func _ready() -> void:
	event_manager.large_view_toggled.connect(toggle_large_view)
	event_manager.big_inventory_toggled.connect(toggle_large_view)

func start():
	match decision_resource.choices.size():
		0:
			printerr("No Choices assigned to decision")
		1:
			for i in range(choices.size()):
				if i == 1:
					choices[i].choice_resource = decision_resource.choices[0]
		2:
			for i in range(choices.size()):
				if i == 0:
					choices[i].choice_resource = decision_resource.choices[0]
				elif i == 2:
					choices[i].choice_resource = decision_resource.choices[1]
		3:
			for i in range(choices.size()):
				choices[i].choice_resource = decision_resource.choices[i]

	for i in choices:
		i.decision_encounter = self
		i.start()

func toggle_bg():
	match decision_resource.terrain_type:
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
