extends Resource
class_name Encounter

@export var difficulty:int
@export var terrain:GlobalEnums.EncounterTerrain
@export var type:GlobalEnums.EncounterType
@export var per_map_possible:int = 1
@export var requires_pre:bool = false

@export_group("Follow-Up Encounter")
@export var next_encounter:Encounter
@export var reward_title:String
@export var reward_description:String
