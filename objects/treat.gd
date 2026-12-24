class_name Treat extends Body

# Food for animals, which she carries and throws. It is back where it was once it is eaten or lost in water, so there
# is always more

const OFFERED_DISTANCE = 16.0 # Pixels from home. Food in its basket tempts nobody
const SOAK_SECONDS = 1.5 # In water, until it is back

@export var kind := "turnip"

var _soaked := 0.0


func is_offered() -> bool:
	if is_carried() or not is_grounded or stands_on(Space.Ground.WATER): return false
	return Vector2(home().x, home().y).distance_to(global_position) > OFFERED_DISTANCE


func eaten():
	go_home()


func _decide(delta: float):
	_soaked = _soaked + delta if stands_on(Space.Ground.WATER) else 0.0
	if _soaked > SOAK_SECONDS: go_home()
