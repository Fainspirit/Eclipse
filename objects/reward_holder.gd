class_name RewardHolder extends Body

# Something the player takes a reward from once, with the pick up button, such as a chest or a
# pedestal. It stays, empty. Has the animations `full`,
# `take` and `taken`

signal collected

@export var reward: Reward # Null when someone else decides what taking it gives, such as a run

var is_taken := false


func to_data() -> Dictionary:
	return {"is_taken": true} if is_taken else {}


func load_data(data: Dictionary):
	if data.get("is_taken", false): mark_collected()


# May return null, also the first time
func take() -> Reward:
	if is_taken: return null
	mark_collected()
	visual.play_once("take")
	collected.emit()
	return reward


# Empty without anyone taking it now
func mark_collected():
	is_taken = true
	visual.first_animation = "taken"


func clear_reward():
	reward = null
