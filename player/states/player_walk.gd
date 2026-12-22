extends State

# Walks where the buttons point, on the ground and in the air

@export var attack_state: State
@export var cast_states: Array[State] # One per spell button


func tick(actor: Actor, _delta: float):
	var player := actor as Player
	player.direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"jump"): player.jump_with_feather()
	if Input.is_action_just_pressed(&"attack"): finished.emit(attack_state)
	for i in cast_states.size():
		if Input.is_action_just_pressed(&"next_spell_%d" % (i + 1)): player.spellbook.equip_next(i)
		if Input.is_action_just_pressed(&"spell_%d" % (i + 1)): finished.emit(cast_states[i])
