class_name Zone extends Trigger

# On once the player was there, or something of one kind. Can't be seen. One that asks for a spell is only on while she
# is there and knows it, such as for a gate that shuts behind her once she has what lets her leave another way

@export var cells := Vector2i.ONE # Its size, with its own cell at the top left
@export var only := "" # Who has to be there, by kind, such as an animal that is led. The player without one
@export var is_held := false # Only on while they are there, so nobody can be there and somewhere else, such as on a plate
@export var knows := "" # File name of a spell, such as freeze


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func _decide(_delta: float):
	if knows: is_on = _is_player_inside() and _player().spellbook.known.any(func(spell: Spell) -> bool: return spell.resource_path.get_file().get_basename() == knows)
	elif is_held or not is_on: is_on = _is_kind_inside() if only else _is_player_inside()


# Null when she is elsewhere
func _player() -> Player:
	for body in space.bodies: if body is Player: return body
	return null


func _is_player_inside() -> bool:
	var area := Rect2(global_position - Vector2.ONE * Space.TILE / 2.0, cells * Space.TILE)
	return space.bodies.any(func(body: Body) -> bool: return body is Player and area.encloses(body.bounds()))


func _is_kind_inside() -> bool:
	var area := Rect2(global_position - Vector2.ONE * Space.TILE / 2.0, cells * Space.TILE)
	return space.bodies.any(func(body: Body) -> bool: return body.is_kind(only) and area.has_point(body.global_position))
