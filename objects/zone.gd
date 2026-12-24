class_name Zone extends Trigger

# On once the player was there. Can't be seen

@export var cells := Vector2i.ONE # Its size, with its own cell at the top left


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func _decide(_delta: float):
	if not is_on: is_on = _is_player_inside()


func _is_player_inside() -> bool:
	var area := Rect2(global_position - Vector2.ONE * Space.TILE / 2.0, cells * Space.TILE)
	return space.bodies.any(func(body: Body) -> bool: return body is Player and area.encloses(body.bounds()))
