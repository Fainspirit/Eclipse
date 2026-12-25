class_name RainState extends AttackState

# Lets things fall from the ceiling, around the target and onto it, and is spent afterwards

@export var drop: PackedScene # A FallingEmber
@export var seconds := 3.0 # Placeholder
@export var pause := 0.28 # Seconds between two of them, placeholder
@export var height := 200.0 # Pixels
@export var spread := 3.0 # Tiles from the target

var _until_next := 0.0
var _count := 0


func exit(actor: Actor):
	(actor as EmberLord).is_raining = false
	super(actor)


func _strike(enemy: Enemy) -> bool:
	(enemy as EmberLord).is_raining = true
	_until_next = 0.0
	_count = 0
	return true


# Every third one falls right on the target
func _go_on(enemy: Enemy, delta: float) -> bool:
	if (enemy as EmberLord).is_spent(): return false # Startled out of it
	_until_next -= delta
	var target := enemy.find_target()
	if _until_next <= 0.0 and target:
		_until_next = pause * enemy.haste()
		var place := target.global_position if _count % 3 == 0 else enemy.find_place_near(target.global_position, 1.0, spread)
		_count += 1
		if place != Vector2.INF: _let_fall(enemy, place)
	return _age < seconds


func _rest(enemy: Enemy):
	super(enemy)
	(enemy as EmberLord).is_raining = false
	(enemy as EmberLord).spend()


func _let_fall(enemy: Enemy, place: Vector2):
	var ember: FallingEmber = drop.instantiate()
	ember.thrower = enemy
	ember.position = place - enemy.space.global_position
	enemy.space.admit(ember, height)
