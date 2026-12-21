extends Node
class_name EncounterPool

var all_encounters:Array[Encounter]
var available_encounters_with_prerequisites:Array[Encounter]
@onready var random = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var dir_paths:Array
	dir_paths.append("res://resources/encounter/challenges/")
	dir_paths.append("res://resources/encounter/decisions/")
	dir_paths.append("res://resources/encounter/shops/")
	for dir_p in dir_paths:
		var paths : PackedStringArray = ResourceLoader.list_directory(dir_p)
		if paths == null: printerr("Could not get an encounter folder")
		for path in paths:
			var enc:Encounter= ResourceLoader.load(dir_p + path) as Encounter
			if enc:
				all_encounters.append(enc)

func get_random_encounter(type:GlobalEnums.EncounterType, difficulty:int, exclude_list:Array[Encounter] = [], terrain:GlobalEnums.EncounterTerrain = GlobalEnums.EncounterTerrain.NONE) -> Encounter:
	var possible_encounters:Array[Encounter]
	for i in all_encounters:
		if not exclude_list.has(i):
			possible_encounters.append(i)
	possible_encounters = _query_encounters(possible_encounters, type, difficulty, terrain)
	if possible_encounters.size() != 0:
		var rand_enc:Encounter = possible_encounters[random.randi_range(0, possible_encounters.size()-1)]
		return rand_enc
	else:
		printerr("No encounter fitting the reqs was found")
		return(null)

func get_encounter_by_name(enc_name:String) -> Encounter:
	for i in all_encounters:
		if i.name == enc_name:
			return i
	printerr("Could not find ingredient with this name: " + enc_name)
	return null

func _query_encounters(encounters:Array[Encounter],type:GlobalEnums.EncounterType, difficulty:int, terrain:GlobalEnums.EncounterTerrain) -> Array[Encounter]:
	var possible_encounters:Array[Encounter]
	for i in encounters:
		var can_add:bool = true
		if i.requires_pre:
			if not available_encounters_with_prerequisites.has(i):
				can_add = false
		if not type == i.type:
			can_add = false
		if not terrain == i.terrain and terrain != GlobalEnums.EncounterTerrain.NONE:
			can_add = false
		if not difficulty == i.difficulty:
			can_add = false
		
		if can_add:
			possible_encounters.append(i)
	return possible_encounters
