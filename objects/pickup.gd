class_name Pickup extends Body

# Something the player takes by touching it. Some lie under the ground, for Erupt to throw out

signal collected

@export var sound := &"scale" # File in assets/sound
@export var scales := 0 # Golden scales it is worth
@export var more_health := 0 # Added to the most she can have
@export var healing := 0 # Hearts. Stays where it is while she has all of hers
@export var mana := 0 # The same goes for this


func can_crush() -> bool:
	return false


func stays_gone() -> bool:
	return true


# For whoever decides itself what taking it gives, such as a multiworld
func clear_reward():
	scales = 0
	more_health = 0
	healing = 0
	mana = 0


# Gone without anyone taking it now
func mark_collected():
	queue_free()


# Jumps out of something, such as a defeated enemy
func pop_out():
	is_grounded = false
	rise_speed = UNEARTH_SPEED
