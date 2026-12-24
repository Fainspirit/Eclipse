class_name ShootState extends AttackState

# Fires shots at the target, maybe several times. With a full circle of spread, all around

@export var shot: ShotData
@export var count := 1 # At once
@export var spread := 0.6 # Radians between the outermost ones
@export var volleys := 1
@export var pause := 0.35 # Seconds between volleys, placeholder

var _fired := 0


func _strike(enemy: Enemy) -> bool:
	_fired = 1
	enemy.fire(shot, count, spread)
	return true


func _go_on(enemy: Enemy, _delta: float) -> bool:
	_wind_up(enemy)
	if _age >= pause and _fired < volleys:
		_age = 0.0
		_fired += 1
		enemy.fire(shot, count, spread, _fired % 2 == 0)
	return _fired < volleys or _age < pause
