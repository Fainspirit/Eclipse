class_name BuiltRoom extends Room

# BOTH: used for random worlds and for drawn ones.
#
# A room made from a blueprint instead of a scene with tile layers

var blueprint: RoomBlueprint


# Ties its bodies to those in other rooms, once those are there
func link_to(world: Node):
	for plan in blueprint.bodies:
		for property: String in plan.links:
			if plan.links[property] is String: continue
			for other: String in plan.links[property]: if other.contains("/"): get_node(NodePath(plan.name)).get(property).append(world.get_node(NodePath(other)))


func _fresh_copy() -> Room:
	return blueprint.to_room()


func _read_layers():
	_ground.assign(blueprint.ground)
	_levels.assign(blueprint.levels)
	_bridges.assign(blueprint.bridges)
	_looks.assign(blueprint.looks)
	_lands.assign(blueprint.lands)
