extends State

# Rolls two tiles ahead, across gaps and past attacks. Never up. Pressing the button again
# during a roll adds another one right after it

@export var walk_state: State

var _rolls_on := false


func enter(actor: Actor):
	_rolls_on = false
	(actor as Player).roll()


func tick(actor: Actor, _delta: float):
	var player := actor as Player
	if Input.is_action_just_pressed(&"roll"): _rolls_on = true
	if player.is_rolling(): return
	if not _rolls_on or not player.can_roll():
		finished.emit(walk_state)
		return
	player.direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	enter(player)
