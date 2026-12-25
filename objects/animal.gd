class_name Animal extends Body

# A shy animal that can be led. It goes to food that was thrown or put down nearby, runs from a swung sword and from
# enemies, and never walks into water, pits or off ledges. Nothing hurts it. Once its triggers are on it is home

const ARRIVAL = 14.0 # Pixels from food at which it eats

@export var kind := "" # What plates and zones call it
@export var food := "" # Kind of Treat it follows
@export var speed := 70.0 # Pixels per second, placeholder
@export var run_speed := 120.0 # When frightened
@export var smell_distance := 400.0 # Pixels, much further than she throws, placeholder
@export var scare_distance := 80.0 # Pixels from a swing or an enemy, placeholder
@export var fright_seconds := 0.7 # It keeps running this long, placeholder
@export var chew_seconds := 0.6
@export var settled: Array[Trigger] = [] # Once all are on, it stays at its den
@export var den := Vector2i.ZERO # A cell of its room

var facing := Vector2.DOWN

var _going := Vector2.ZERO # Where it wants to walk, at most 1 long
var _fright := 0.0 # Seconds left
var _away := Vector2.ZERO
var _chewing := 0.0


func is_alive() -> bool:
	return true


func is_home() -> bool:
	return not settled.is_empty() and settled.all(func(trigger: Trigger) -> bool: return trigger.is_on)


func _decide(delta: float):
	_going = Vector2.ZERO
	if is_home():
		if global_position.distance_to(space.center_of(den)) > Space.TILE * 3: teleport(space.center_of(den), space.height_at(den))
		return
	_fright -= delta
	_chewing -= delta
	var threat := _threat()
	if threat != Vector2.INF:
		_fright = fright_seconds
		_away = threat.direction_to(global_position)
	if _fright > 0.0: _going = _clear_way(_away)
	elif _chewing <= 0.0: _go_to_food()
	if _going != Vector2.ZERO:
		if absf(_going.x) > absf(_going.y): facing = Vector2(signf(_going.x), 0)
		else: facing = Vector2(0, signf(_going.y))
	if visual: visual.show_facing(facing)


func _walk_velocity(_delta: float) -> Vector2:
	return _going * (run_speed if _fright > 0.0 else speed)


# Where the nearest frightening thing is, or INF
func _threat() -> Vector2:
	var best := Vector2.INF
	for body in space.bodies:
		var is_frightening: bool = body is Enemy and body.visible or body is Player and body.weapon.is_swinging()
		if not is_frightening or global_position.distance_to(body.global_position) > scare_distance: continue
		if best == Vector2.INF or global_position.distance_to(body.global_position) < global_position.distance_to(best): best = body.global_position
	return best


# Along the wall or the water when the straight way is shut
func _clear_way(way: Vector2) -> Vector2:
	for turn: Vector2 in [way, Vector2(signf(way.x), 0), Vector2(0, signf(way.y))]:
		if turn != Vector2.ZERO and _can_go(turn * 4.0): return turn
	return Vector2.ZERO


func _go_to_food():
	var best: Treat = null
	for body in space.bodies:
		var treat := body as Treat
		if not treat or treat.kind != food or not treat.is_offered(): continue
		var distance := global_position.distance_to(treat.global_position)
		if distance <= smell_distance and (not best or distance < global_position.distance_to(best.global_position)): best = treat
	if not best: return
	if global_position.distance_to(best.global_position) <= ARRIVAL:
		best.eaten()
		_chewing = chew_seconds
		Sound.play(&"pick_up")
	else: _going = _clear_way(global_position.direction_to(best.global_position))


func _fears(step: Vector2) -> bool:
	if is_pushed() or not is_grounded: return false
	var cell := space.cell_at(global_position + step + step.sign() * footprint / 2.0)
	if space.bridge_height(cell) == elevation: return false
	if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]: return true
	return space.height_at(cell) < elevation - Space.STEP
