class_name MireHand extends Enemy

# Frozen, it is so brittle that one hit defeats it


func hurt(amount: int):
	super(health.current if amount > 0 and _has_status(&"is_slippery") else amount)
