extends Control
class_name EncounterObject

var resource
var map_encounter:MapEncounter

func set_encounter(resource_data, map_enc_data):
	match resource_data.type:
		GlobalEnums.EncounterType.SHOP:
			resource = resource_data as ShopEncounter
		GlobalEnums.EncounterType.DECISION:
			resource = resource_data as DecisionEncounter
		GlobalEnums.EncounterType.CHALLENGE:
			resource = resource_data as ChallengeEncounter
		GlobalEnums.EncounterType.BOSS:
			resource = resource_data as ChallengeEncounter
	map_encounter = map_enc_data
