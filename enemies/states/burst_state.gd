class_name BurstState extends AttackState

# Gives an element to everything around it, such as cold that puts out torches

@export var element := Element.Kind.COLD
@export var reach := 480.0 # Pixels, placeholder


func _strike(enemy: Enemy) -> bool:
	SpellRing.show_at(enemy.space, enemy.global_position, enemy.layer(), Color(0.6, 0.85, 1), reach)
	enemy.burst(element, reach)
	Sound.play(&"ice")
	return false
