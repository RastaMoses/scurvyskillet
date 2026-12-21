extends Resource
class_name Room

@export var type:GlobalEnums.EncounterType = GlobalEnums.EncounterType.NONE
@export var row:int
@export var column:int
@export var position:Vector2
@export var next_rooms:Array[Room]
@export var selected := false

func _to_string() -> String:
	return "%s (%s)" % [column, GlobalEnums.EncounterType.keys()[type][0]]
