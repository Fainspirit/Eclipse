class_name Pickup extends Body

# Something the player takes by touching it. Some lie under the ground, for Erupt to throw out.
# A guardian keeps it there while it stands

signal collected

@export var sound := &"scale" # File in assets/sound
@export var reward: Reward # Null when someone else decides what it gives, such as a run

var guard: Body # Nobody guards it without one


func dig_up():
	if is_instance_valid(guard) and not guard.is_queued_for_deletion(): Sound.play(&"refuse")
	else: super()


func can_crush() -> bool:
	return false


func stays_gone() -> bool:
	return true


# For whoever decides itself what taking it gives, such as a multiworld
func clear_reward():
	reward = null


# Gone without anyone taking it now
func mark_collected():
	queue_free()


# Jumps out of something, such as a defeated enemy
func pop_out():
	is_grounded = false
	rise_speed = UNEARTH_SPEED
