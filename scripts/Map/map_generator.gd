extends Node
class_name MapGenerator

const X_DIST := 300
const Y_DIST := 200
const PLACEMENT_RANDOMNESS := 5
const FLOORS := 15
const MAP_WIDTH := 7
const PATHS := 6
const DECISION_ENCOUNTER_WEIGHT := 10
const SHOP_ENCOUNTER_WEIGHT := 2.5
const CHALLENGE_ENCOUNTER_WEIGHT := 2.5

var random_encounter_type_weights = {
	GlobalEnums.EncounterType.DECISION: 0.0,
	GlobalEnums.EncounterType.SHOP: 0.0,
	GlobalEnums.EncounterType.CHALLENGE: 0.0
}
var random_encounter_type_total_weight := 0
var map_data: Array[Array]

func generate_map() -> Array[Array]:
	map_data = _generate_initial_grid()
	var starting_points := _get_random_starting_points()
	
	for j in starting_points:
		var current_j := j
		for i in FLOORS -1:
			current_j = _setup_connection(i, current_j)
	
	_setup_boss_room()
	_setup_random_room_weight()
	_setup_room_types()
	
	return map_data
	
	#Debug (move return down to activate)
	var i:= 0
	for floor in map_data:
		print("floor %s" % i)
		var used_rooms = floor.filter(
			func(room:Room): return room.next_rooms.size()>0
		)
		print(used_rooms)
		i += 1
	
	

func _generate_initial_grid() -> Array[Array]:
	var result: Array[Array] = []
	
	for i in FLOORS:
		var adjacent_rooms:Array[Room] = []
		
		for j in MAP_WIDTH:
			var current_room := Room.new()
			var offset := Vector2(randf(), randf()) * PLACEMENT_RANDOMNESS
			current_room.position = Vector2(j * X_DIST, i * -Y_DIST) #* offset
			current_room.row = i
			current_room.column = j
			current_room.next_rooms = []
			
			#Boss Room has a non-random Y
			if i == FLOORS -1:
				current_room.position.y = (i+1) * -Y_DIST
				
			adjacent_rooms.append(current_room)
		result.append(adjacent_rooms)
	return result

func _get_random_starting_points() -> Array[int]:
	var y_coordinates :Array[int]
	var unique_points:int = 0
	
	while unique_points < 2:
		unique_points = 0
		y_coordinates = []
		
		for i in PATHS:
			var starting_point := randi_range(0, MAP_WIDTH - 1)
			if not y_coordinates.has(starting_point):
				unique_points += 1
				
			y_coordinates.append(starting_point)
	return y_coordinates

func _setup_connection(i:int, j:int) -> int:
	var next_room:Room
	var current_room := map_data[i][j] as Room
	
	while not next_room or _would_cross_existing_path(i,j,next_room):
		var random_j := clampi(randi_range(j-1, j+1), 0, MAP_WIDTH -1)
		next_room = map_data[i+1][random_j]
		
	current_room.next_rooms.append(next_room)
	
	return next_room.column

func _would_cross_existing_path(i:int,j:int,room:Room) -> bool:
	var left_neighbour:Room
	var right_neighbour:Room
	
	#if j==0 theres no left neighbbour
	if j > 0:
		left_neighbour = map_data[i][j - 1]
	#if j == MAP_WIDTH - 1 there is no right neighbour
	if j < MAP_WIDTH - 1:
		right_neighbour = map_data[i][j + 1]
	
	#cant cross in right dir if right neighbour goes to left
	if right_neighbour and room.column > j:
		for next_room:Room in right_neighbour.next_rooms:
			if next_room.column < room.column:
				return true
	
	#cant cross in left dir if left neighbour goes to right
	if left_neighbour and room.column < j:
		for next_room:Room in left_neighbour.next_rooms:
			if next_room.column > room.column:
				return true
	return false

func _setup_boss_room() -> void:
	var middle:= floori(MAP_WIDTH * 0.5)
	var boss_room:= map_data[FLOORS -1][middle] as Room
	
	for j in MAP_WIDTH:
		var current_room = map_data[FLOORS -2][j] as Room
		if current_room.next_rooms:
			current_room.next_rooms = [] as Array[Room]
			current_room.next_rooms.append(boss_room)
	boss_room.type = GlobalEnums.EncounterType.BOSS

func _setup_random_room_weight() -> void:
	random_encounter_type_weights[GlobalEnums.EncounterType.DECISION] = DECISION_ENCOUNTER_WEIGHT
	random_encounter_type_weights[GlobalEnums.EncounterType.SHOP] = DECISION_ENCOUNTER_WEIGHT + SHOP_ENCOUNTER_WEIGHT
	random_encounter_type_weights[GlobalEnums.EncounterType.CHALLENGE] = SHOP_ENCOUNTER_WEIGHT + DECISION_ENCOUNTER_WEIGHT + CHALLENGE_ENCOUNTER_WEIGHT
	
	random_encounter_type_total_weight = random_encounter_type_weights[GlobalEnums.EncounterType.CHALLENGE]

func _setup_room_types() -> void:
	#first 2 floors always decision
	for floor in range(1):
		for room:Room in map_data[floor]:
			if room.next_rooms.size() > 0:
				room.type = GlobalEnums.EncounterType.DECISION
	
	#rest of rooms
	for current_floor in map_data:
		for room:Room in current_floor:
			for next_room:Room in room.next_rooms:
				if next_room.type == GlobalEnums.EncounterType.NONE:
					_set_room_randomly(next_room)
		

func _set_room_randomly(room_to_set:Room) -> void:
	#rules that are not allowed
	var consecutive_shop:= true
	
	var type_candidate: GlobalEnums.EncounterType
	
	while consecutive_shop:
		type_candidate = _get_random_room_type_by_weight()
		
		var is_shop:= type_candidate == GlobalEnums.EncounterType.SHOP
		var has_shop_parent := _room_has_parent_of_type(room_to_set, GlobalEnums.EncounterType.SHOP)
		
		consecutive_shop = is_shop and has_shop_parent
		
	room_to_set.type = type_candidate

func _room_has_parent_of_type(room:Room, type:GlobalEnums.EncounterType) -> bool:
	var  parents:Array[Room] = []
	#left parent
	if room.column > 0 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column - 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	#parent below
	if room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	#right parent
	if room.column < MAP_WIDTH - 1 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column + 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	
	for parent:Room in parents:
		if parent.type == type:
			return true
	
	return false

func _get_random_room_type_by_weight() -> GlobalEnums.EncounterType:
	var roll := randf_range(0.0, random_encounter_type_total_weight)
	
	for type: GlobalEnums.EncounterType in random_encounter_type_weights:
		if random_encounter_type_weights[type] > roll:
			return type
	
	return GlobalEnums.EncounterType.DECISION
