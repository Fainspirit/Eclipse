class_name Zone extends Trigger

# On once the player was there, or something of one kind. Can't be seen

@export var cells := Vector2i.ONE # Its size, with its own cell at the top left
@export var only := "" # Who has to be there, by kind, such as an animal that is led. The player without one


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func _decide(_delta: float):
	if not is_on: is_on = _is_kind_inside() if only else _is_player_inside()


func _is_player_inside() -> bool:
	var area := Rect2(global_position - Vector2.ONE * Space.TILE / 2.0, cells * Space.TILE)
	return space.bodies.any(func(body: Body) -> bool: return body is Player and area.encloses(body.bounds()))


func _is_kind_inside() -> bool:
	var area := Rect2(global_position - Vector2.ONE * Space.TILE / 2.0, cells * Space.TILE)
	return space.bodies.any(func(body: Body) -> bool: return body.is_kind(only) and area.has_point(body.global_position))
