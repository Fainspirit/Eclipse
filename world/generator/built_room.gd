class_name BuiltRoom extends Room

# A room made from a blueprint instead of a scene with tile layers

var blueprint: RoomBlueprint


func _fresh_copy() -> Room:
	return blueprint.to_room()


func _read_layers():
	_ground.assign(blueprint.ground)
	_levels.assign(blueprint.levels)
	_bridges.assign(blueprint.bridges)
	_looks.assign(blueprint.looks)
