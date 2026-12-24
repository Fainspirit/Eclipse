extends BodyVisual

# Walks while the animal moves


func _animate(body: Body):
	play("walk" if body.last_motion.length() > 0.2 else "idle")
