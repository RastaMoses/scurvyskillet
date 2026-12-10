class_name Map
extends Node
#PARAMS
@export var encounter_node_bp:PackedScene
@export var encounter_nodes: Array[MapEncounter]
@export var encounter_bleuprint_scenes:Dictionary[GlobalEnums.EncounterType, PackedScene]
@export var map_difficulty:int
#CACHED COMPS
var map_bg
var map_loader
var ship
var event_manager

#STATE
var current_encounter:MapEncounter

func init():
	map_bg = $BG
	map_loader = get_parent()
	ship = $PlayerShip
	event_manager = get_tree().get_first_node_in_group("event_manager")
	for i in encounter_nodes:
		i.init_encounter_node(self, ship)
	event_manager.large_view_toggled.connect(toggle_large_view)
	event_manager.big_inventory_toggled.connect(toggle_large_view)

func populate_map():
	var temp = 0
	for i in encounter_nodes:
		i.encounter_index = temp
		if (i != null):
			i.randomize_encounter()
		temp += 1
	#Start first encounter
	encounter_nodes[0].activate_encounter()

func set_available_encounters():
	for i in encounter_nodes.size():
		if i != null:
			encounter_nodes[i].toggle_button(false)
	if encounter_nodes[ship.current_pos].destinations.size() != 0: 
		for active_node in encounter_nodes[ship.current_pos].destinations:
			#activate nodes the player can access
			encounter_nodes[active_node].toggle_button(true)
	else:
		#if this is last node generate new map
		map_loader.load_map(map_loader.pick_random_map(map_difficulty + 1))

func toggle_map_visible(value):
	map_bg.visible = value
	ship.toggle_ship_visible(value)
	for i in encounter_nodes:
		if i != encounter_nodes[ship.current_pos]:
			i.toggle_visuals(value)
			i.visible = value
		else:
			i.toggle_visuals(value)

func toggle_large_view(value):
	if value:
		toggle_disabled_buttons(!value)
	else:
		set_available_encounters()

func toggle_disabled_buttons(value):
	for i in encounter_nodes:
		i.toggle_button(value)
