class_name DropTable extends Resource

# What an enemy may leave behind when it dies: at most one thing

@export var chances: Dictionary[PackedScene, float] = {} # From 0 to 1. What is missing to 1 is nothing


# From 0 to 1. Returns null for nothing
func pick(roll: float) -> PackedScene:
	for scene in chances:
		if roll < chances[scene]: return scene
		roll -= chances[scene]
	return null
