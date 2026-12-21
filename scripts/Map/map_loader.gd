extends Node
class_name MapLoader

#PARAMS
@export var map:PackedScene
#CACHED
@onready var random = RandomNumberGenerator.new()

#STATE
var current_map
var map_difficulty:int = 0

func load_map():
	if (get_child_count() != 0):
		for i in get_children():
			remove_child.call_deferred(i)
			i.queue_free()
	current_map = map.instantiate()
	add_child(current_map)
	current_map.init()
	current_map.populate_map(map_difficulty)
	
	map_difficulty += 1

func start_game():
	await get_tree().process_frame
	load_map()
