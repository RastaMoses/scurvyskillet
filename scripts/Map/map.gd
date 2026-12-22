class_name Map
extends Node2D
#CONSTS
const SCROLL_SPEED := 120
#PARAMS
@export var encounter_node_bp:PackedScene
@export var map_line_bp:PackedScene
@export var map_difficulty:int = 0
#CACHED COMPS
var map_bg
var map_loader
var ship
var event_manager
var map_generator:MapGenerator
var visuals:Node2D
var lines:Node2D
var camera:Camera2D
var encounter:Node2D
var encounter_pool:EncounterPool

#STATE
var current_encounter:MapEncounter
var map_data:Array[Array]
var floors_climbed:int = 0
var last_room: Room
var camera_edge_x:float
var can_scroll:bool = true

func init():
	map_bg = $BG
	map_loader = get_parent()
	ship = $PlayerShip
	map_generator = $MapGenerator
	event_manager = get_tree().get_first_node_in_group("event_manager")
	encounter_pool = get_tree().get_first_node_in_group("encounter_pool")
	visuals = $Visuals
	lines = $Visuals/Lines
	camera = $Camera2D
	encounter = $Visuals/Encounter
	
	event_manager.large_view_toggled.connect(toggle_large_view)
	event_manager.big_inventory_toggled.connect(toggle_large_view)
	
	camera_edge_x = MapGenerator.X_DIST * (MapGenerator.FLOORS - 1)
	
	

func _input(event: InputEvent) -> void:
	if !can_scroll:
		return
	if event.is_action_pressed("scroll_down"):
		camera.position.x += SCROLL_SPEED
	elif event.is_action_pressed("scroll_up"):
		camera.position.x -= SCROLL_SPEED
	
	camera.position.x = clamp(camera.position.x, 0, 1808.0)
	var raw_position: Vector2 = camera.global_position 
	# Snap to multiples of your chosen pixel size
	camera.global_position = Vector2(
		round(raw_position.x / 8) * 8,
		round(raw_position.y / 8) * 8
	)
	

func populate_map(difficulty:int):
	map_difficulty = difficulty
	floors_climbed = 0
	map_data = map_generator.generate_map()
	create_map()
	populate_encounters()
	unlock_floor(0)
	

func create_map() -> void:
	for current_floor:Array in map_data:
		for room:Room in current_floor:
			if room.next_rooms.size() > 0:
				_spawn_room(room)
	
	#Boss room in middle and since it has no next room needs to do seperately
	var middle := floori(MapGenerator.MAP_WIDTH * 0.5)
	_spawn_room(map_data[MapGenerator.FLOORS - 1][middle])
	
	#var map_width_pixels := MapGenerator.Y_DIST * (MapGenerator.MAP_WIDTH - 1)
	#visuals.position.y = (get_viewport_rect().size.y - map_width_pixels) / 2
	#visuals.position.x = get_viewport_rect().size.x / 2

func unlock_floor(which_floor:int = floors_climbed) -> void:
	for map_encounter:MapEncounter in encounter.get_children():
		if map_encounter.room.row == which_floor:
			map_encounter.available = true
	toggle_disabled_buttons(true)

func unlock_next_rooms() -> void:
	for map_encounter:MapEncounter in encounter.get_children():
		if last_room.next_rooms.has(map_encounter.room):
			map_encounter.available = true
	toggle_disabled_buttons(true)

func _spawn_room(room:Room) -> void:
	var new_map_encounter:MapEncounter = encounter_node_bp.instantiate() as MapEncounter
	encounter.add_child(new_map_encounter)
	new_map_encounter.room = room
	new_map_encounter.init_encounter_node(self, ship)
	
	_connect_lines(room)
	

func _connect_lines(room:Room) -> void:
	if room.next_rooms.is_empty():
		return
	for next:Room in room.next_rooms:
		var new_map_line:=map_line_bp.instantiate() as Line2D
		new_map_line.add_point(room.position)
		new_map_line.add_point(next.position)
		lines.add_child(new_map_line)

func populate_encounters():
	var encounter_on_map:Array[Encounter] = []
	for map_encounter:MapEncounter in encounter.get_children():
		var new_encounter := encounter_pool.get_random_encounter(map_encounter.room.type, map_difficulty, encounter_on_map)
		if new_encounter != null:
			map_encounter.set_encounter(new_encounter)
			if encounter_on_map.count(new_encounter) >= new_encounter.per_map_possible - 1:
				encounter_on_map.append(new_encounter)

func on_encounter_selected(selected:MapEncounter) -> void:
	for map_encounter:MapEncounter in encounter.get_children():
		if map_encounter.room.row == selected.room.row:
			map_encounter.available = false
	
	current_encounter = selected
	last_room = selected.room
	floors_climbed += 1
	toggle_map_visible(false)
	unlock_next_rooms()

func toggle_map_visible(value):
	can_scroll = value
	map_bg.visible = value
	ship.toggle_ship_visible(value)
	camera.enabled = value
	visible = value

func toggle_large_view(value):
	toggle_disabled_buttons(!value)

func toggle_disabled_buttons(value):
	for i:MapEncounter in encounter.get_children():
		if i.available:
			i.toggle_button(value)


func _on_scroll_mouse_area_mouse_entered() -> void:
	can_scroll = true


func _on_scroll_mouse_area_mouse_exited() -> void:
	can_scroll = false
