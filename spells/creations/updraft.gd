extends Body

# A column of wind that lifts everything in it, except heavy things

const LIFT_HEIGHT = 80.0 # Pixels, placeholder
const LIFT_SPEED = 180.0 # Pixels per second, placeholder
const HOLD_SPEED = 20.0 # Cancels gravity for one tick


func _decide(_delta: float):
	for body in space.bodies_in(bounds(), elevation - 1.0, elevation + LIFT_HEIGHT, self):
		if body.is_fixed or body.weight() == Weight.HEAVY: continue
		body.is_grounded = false
		body.rise_speed = LIFT_SPEED if body.elevation < elevation + LIFT_HEIGHT - 12.0 else HOLD_SPEED
