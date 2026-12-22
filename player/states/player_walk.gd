extends State

# Walks where the buttons point

@export var attack_state: State


func tick(actor: Actor, _delta: float):
	actor.direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"attack"): finished.emit(attack_state)
