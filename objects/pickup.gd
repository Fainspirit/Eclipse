class_name Pickup extends Body

# Something the player takes by touching it. Some lie under the ground, for Erupt to throw out

@export var scales := 0 # Golden scales it is worth
@export var more_health := 0 # Added to the most she can have
@export var healing := 0 # Hearts. Stays where it is while she has all of hers


func can_crush() -> bool:
	return false


# Jumps out of something, such as a defeated enemy
func pop_out():
	is_grounded = false
	rise_speed = UNEARTH_SPEED
