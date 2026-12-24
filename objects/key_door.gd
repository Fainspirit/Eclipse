class_name KeyDoor extends Gate

# Opens for a key of its area, by walking against it or with the pick up button, and stays open

const REACH = 4.0 # Pixels in front of it

@export var key := Reward.SMALL_KEY


func _init() -> void:
	stays_open = true


func is_usable() -> bool:
	return is_always_solid


func be_used(user: Body, _dialog: Control):
	var player := user as Player
	if _unlock(player): return
	player.noticed.emit("It needs a big key" if key == Reward.BIG_KEY else "It needs a small key")
	Sound.play(&"refuse")


func _decide(delta: float):
	if is_always_solid:
		for body in space.bodies_in(bounds().grow(REACH), elevation - 1.0, top(), self):
			if body is Player and body.is_grounded and body.direction and body.facing.dot(body.global_position.direction_to(global_position)) > 0.8: _unlock(body)
	super(delta)


func _should_be_open() -> bool:
	return not is_always_solid


func _unlock(player: Player) -> bool:
	if not player.use_key((space as Room).area_name(), key): return false
	_set_open(true)
	return true
