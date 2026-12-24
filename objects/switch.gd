class_name Switch extends Trigger

# Changes with every hit of the sword, a thrown thing or a spell that hurts. Several can share one thing, as the winches
# of one weight do: the one that goes on turns its rivals off, and others can call it from elsewhere

@export var stays_on := false # Only the first hit counts
@export var hurtbox: Hurtbox
@export var turns_off: Array[Trigger] = [] # Once it goes on, so only one of them is
@export var turns_on: Array[Trigger] = [] # With every hit, instead of changing itself. They are switches

var _was_on := false # At the start



func _ready() -> void:
	_was_on = is_on
	hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): _flip())


func to_data() -> Dictionary:
	return {"is_on": is_on} if is_on != _was_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func hurt(_amount: int):
	_flip()


func _decide(_delta: float):
	hurtbox.elevation = elevation


# As if it was hit and went on. Also from a room that isn't running
func switch_on():
	if is_on: return
	is_on = true
	for other in turns_off: other.is_on = false


func _flip():
	if turns_on:
		Sound.play(_sound())
		for other in turns_on: (other as Switch).switch_on()
	elif not is_on: switch_on()
	elif not stays_on: is_on = false
