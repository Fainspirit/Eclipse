class_name MagmaCrab extends Enemy

# Armoured while it is hot. Water or cold cool it for a while: it crawls, can be pushed like a block, holds
# pressure plates and can be hurt

const COOLED: StatusData = preload("data/placeholder_cooled.tres")


func is_cooled() -> bool:
	return has_status(COOLED)


func look() -> StringName:
	return &"cooled" if is_cooled() else &""


func is_harmless() -> bool:
	return is_cooled() or super()


# Nothing makes it lighter, so it keeps holding a plate when frozen
func add_status(status: StatusData):
	if status.weight == StatusData.WeightChange.KEEP: super(status)


func hurt(amount: int):
	if is_cooled(): super(amount)


func _on_touched(element: Element.Kind):
	super(element)
	if element in [Element.Kind.WATER, Element.Kind.COLD]: add_status(COOLED)


func _blocks(_attack: AttackData, _away: Vector2, _element: Element.Kind) -> bool:
	return not is_cooled()


func _deflect(attack: AttackData, away: Vector2):
	push(away * attack.knockback / 2.0)
	Sound.play(&"clang")
