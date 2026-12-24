class_name RewardHolder extends Body

# Something the player takes a reward from once, with the pick up button, such as a chest or a
# pedestal. It stays, empty. Has the animations `full`,
# `take` and `taken`. A guardian keeps it shut while it stands

signal collected

const SEALED = preload("res://objects/data/sealed.tres")

@export var reward: Reward # Null when someone else decides what taking it gives, such as a run

var guard: Body # Nobody guards it without one
var is_taken := false


func _decide(_delta: float):
	if is_sealed() != has_status(SEALED):
		if is_sealed(): add_status(SEALED)
		else: remove_status(SEALED)


func is_sealed() -> bool:
	return is_instance_valid(guard) and not guard.is_queued_for_deletion() and not is_taken


func to_data() -> Dictionary:
	return {"is_taken": true} if is_taken else {}


func load_data(data: Dictionary):
	if data.get("is_taken", false): mark_collected()


# May return null, also the first time
func take() -> Reward:
	if is_taken or is_sealed(): return null
	mark_collected()
	visual.play_once("take")
	Sound.play(&"open")
	collected.emit()
	return reward


# Empty without anyone taking it now
func mark_collected():
	is_taken = true
	visual.first_animation = "taken"


func clear_reward():
	reward = null
