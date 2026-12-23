class_name HiddenBlock extends Body

# Only there while a revealing light shines on it


func _ready() -> void:
	_show(false)


func _decide(_delta: float):
	_show(space.bodies.any(func(body: Body) -> bool: return global_position.distance_to(body.global_position) < body.reveal_radius()))


func _show(is_shown: bool):
	visible = is_shown
	is_always_solid = is_shown
