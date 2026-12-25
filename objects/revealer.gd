class_name Revealer extends Body

# Hides things until all its triggers are on, such as a chest that appears after a fight. Can't be seen itself

const PUFF = preload("res://assets/art/effects/blink/hit.png")

@export var triggers: Array[Trigger] = []
@export var shows: Array[Body] = []

var _is_shown := false
var _is_new := true


func to_data() -> Dictionary:
	return {"is_shown": true} if _is_shown else {}


func load_data(data: Dictionary):
	_is_shown = data.get("is_shown", false)


func appear():
	if not _is_new: return
	_is_new = false
	if not _is_shown: for body in _there(): _set_there(body, false)


func _decide(_delta: float):
	appear()
	if _is_shown or not triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on): return
	_is_shown = true
	Sound.play(&"quest")
	for body in _there():
		_set_there(body, true)
		Effect.play(space, PUFF, body.global_position, body.elevation)


# Some may have been taken before
func _there() -> Array[Body]:
	return shows.filter(func(body: Body) -> bool: return is_instance_valid(body) and not body.is_queued_for_deletion())


func _set_there(body: Body, is_there: bool):
	body.visible = is_there
	body.process_mode = PROCESS_MODE_INHERIT if is_there else PROCESS_MODE_DISABLED
	space.bodies.erase(body)
	if is_there: space.bodies.append(body)
