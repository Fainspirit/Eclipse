class_name Switch extends Trigger

# Changes with every hit of the sword, a thrown thing or a spell that hurts

@export var stays_on := false # Only the first hit counts
@export var hurtbox: Hurtbox


func _ready() -> void:
	hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): _flip())


func to_data() -> Dictionary:
	return {"is_on": is_on} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func hurt(_amount: int):
	_flip()


func _decide(_delta: float):
	hurtbox.elevation = elevation


func _flip():
	if not (stays_on and is_on): is_on = not is_on
