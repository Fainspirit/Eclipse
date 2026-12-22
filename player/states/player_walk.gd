extends State

@export var mover: Mover

func tick(_delta: float) -> void:
	mover.direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"attack"): machine.go(&"Attack")
