class_name Gate extends Body

# Open while all its triggers are on, or from then on

const SECONDS = 0.4 # To open or close, placeholder

@export var triggers: Array[Trigger] = []
@export var stays_open := false # Once it was open
@export var opens_when_off := false # While all of them are off instead

var openness := 0.0 # From 0 to 1, only for show

var _is_new := true # Silent when the room starts


func to_data() -> Dictionary:
	return {"is_open": true} if stays_open and not is_always_solid else {}


func load_data(data: Dictionary):
	if data.get("is_open", false): is_always_solid = false


func _decide(delta: float):
	_look_at_triggers()
	_is_new = false
	can_be_targeted = is_always_solid # Spells go through an open one
	openness = move_toward(openness, 0.0 if is_always_solid else 1.0, delta / SECONDS)
	visible = openness < 1.0


# Hook
func _should_be_open() -> bool:
	return triggers.size() > 0 and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on != opens_when_off)


func _look_at_triggers():
	if stays_open and not is_always_solid: return
	_set_open(_should_be_open())


func _set_open(is_open: bool):
	if is_open != is_always_solid: return
	is_always_solid = not is_open
	if _is_new: openness = 1.0 if is_open else 0.0
	else: Sound.play(&"gate")


# It belongs to the wall
func can_be_lifted() -> bool:
	return false
