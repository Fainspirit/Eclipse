class_name Gargoyle extends Enemy

# Stone while it sits: nothing hurts it, and it hurts nobody


func is_stone() -> bool:
	return pose == &"statue"


func is_harmless() -> bool:
	return is_stone() or super()


func hurt(amount: int):
	if not is_stone(): super(amount)


func _blocks(attack: AttackData, away: Vector2, element: Element.Kind) -> bool:
	return is_stone() or super(attack, away, element)


func _deflect(_attack: AttackData, _away: Vector2):
	Sound.play(&"clang")
