class_name FrostShell extends Enemy

# Its mirror shell takes no harm from the front, and throws back what would hurt it from there. Fire cracks it

@export var mirror_shot: ShotData

var is_cracked := false


func look() -> StringName:
	return &"cracked" if is_cracked else &""


func start_over():
	super()
	is_cracked = false


func hurt(amount: int):
	var target := find_target()
	if is_cracked or amount <= 0 or not target or facing.dot(global_position.direction_to(target.global_position)) <= SHIELD_ARC:
		super(amount)
		return
	fire(mirror_shot, 1, 0.0)
	Sound.play(&"clang")


func _on_touched(element: Element.Kind):
	super(element)
	if element == Element.Kind.FIRE: is_cracked = true


func _blocks(_attack: AttackData, away: Vector2, _element: Element.Kind) -> bool:
	return not is_cracked and away.dot(facing) < -SHIELD_ARC


func _deflect(_attack: AttackData, _away: Vector2):
	Sound.play(&"clang")
