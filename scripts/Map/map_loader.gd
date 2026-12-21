extends Node
class_name MapLoader

#PARAMS
@export var map:PackedScene
#CACHED
@onready var random = RandomNumberGenerator.new()

#STATE
var current_map

func load_map(map):
	if (get_child_count() != 0):
		for i in get_children():
			remove_child.call_deferred(i)
			i.queue_free()
	current_map = map.instantiate()
	add_child(current_map)
	current_map.init()

func start_game():
	await get_tree().process_frame
	load_map(map)
