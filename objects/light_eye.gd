class_name LightEye extends Trigger

# On while a revealing light reaches it, as a lamp of her own does. Torches don't count. With `stays_on`, from then on

@export var stays_on := false


func to_data() -> Dictionary:
	return {"is_on": true} if stays_on and is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", is_on)


func _decide(_delta: float):
	if stays_on and is_on: return
	is_on = space.bodies.any(func(body: Body) -> bool: return global_position.distance_to(body.global_position) < body.reveal_radius())
	glow = 24.0 if is_on else 8.0
