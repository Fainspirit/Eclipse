class_name ThornBeetle extends Enemy

# Its shell stops the sword, except from behind. Pushed into something, or burnt, it lies on its back for a while,
# where anything hurts it

const FLIPPED: StatusData = preload("data/placeholder_flipped.tres")


func is_flipped() -> bool:
	return has_status(FLIPPED)


func helpless_pose() -> StringName:
	return &"flip" if is_flipped() else &""


# Also what only moves light things, such as wind
func push(push_velocity: Vector2, strength := Weight.NORMAL, is_blowing := false):
	super(push_velocity, maxi(strength, weight()) as Weight, is_blowing)


func _slide(motion: Vector2) -> bool:
	var is_blocked := super(motion)
	if is_blocked and is_pushed(): add_status(FLIPPED)
	return is_blocked


func _on_touched(element: Element.Kind):
	super(element)
	if element == Element.Kind.FIRE: add_status(FLIPPED)


func _blocks(_attack: AttackData, away: Vector2, element: Element.Kind) -> bool:
	return not is_flipped() and element == Element.Kind.NONE and away.dot(facing) <= SHIELD_ARC


# No push, so the sword can't flip it
func _deflect(_attack: AttackData, _away: Vector2):
	Sound.play(&"clang")
