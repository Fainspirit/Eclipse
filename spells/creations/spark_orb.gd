extends Body

# Keeps everything near it charged

const RADIUS = 40.0 # Pixels, placeholder


func _decide(_delta: float):
	for body in space.bodies:
		if body != self and body.global_position.distance_to(global_position) <= RADIUS: body.touch(Element.Kind.SPARK)
