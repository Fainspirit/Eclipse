class_name Counterweight extends Trigger

# A weight on a chain. The sword throws it up, and it is on until it has sunk back to the floor

const SECONDS = 1.2 # Placeholder

@export var hurtbox: Hurtbox
@export var seconds := SECONDS

var height := 0.0 # From 0 to 1, for show


func _ready() -> void:
	hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): _throw_up())


func hurt(_amount: int):
	_throw_up()


func _decide(delta: float):
	hurtbox.elevation = elevation
	height = maxf(height - delta / seconds, 0.0)
	is_on = height > 0.0


func _throw_up():
	if is_stopped(): return
	height = 1.0
	is_on = true
