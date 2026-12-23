class_name Body extends Node2D

# Anything with a place and a height: actors, objects and what spells create. It moves, falls,
# carries statuses and reacts to elements. A Space has to admit it first

enum Weight { LIGHT, NORMAL, HEAVY }

const GRAVITY = 1200.0 # Pixels per second, per second. Placeholder
const FASTEST_FALL = 600.0 # Pixels per second
const BOUNCE_SPEED = 430.0 # Reaches a bit over two levels. Placeholder
const HOVER_SPEED = 120.0 # Pixels per second
const FLIGHT_SPEED = 520.0 # Pixels per second, when pulled somewhere
const CLIMB_SPEED = 120.0 # Pixels per second
const HISTORY_TICKS = 180 # How far back rewinding goes
const TIE_LENGTH = 64.0 # Pixels
const CRUSHING_DROP = 16.0 # Heavy things hurt when falling further than this many pixels
const CRUSH_DAMAGE = 2 # Placeholder
const LIGHT_PUSH_FACTOR = 1.5 # Placeholder
const AIR_FRICTION_FACTOR = 0.25 # Placeholder
const NUDGE_SPEED = 80.0 # Pixels per second, placeholder
const BURN_SECONDS = 1.0 # Until something burnable is gone. Placeholder

@export var visual: BodyVisual
@export var footprint := Vector2(20, 20) # Pixels of ground it covers
@export var tallness := 28.0 # Pixels
@export var own_weight := Weight.NORMAL
@export var carry_gap := 0.0 # Pixels between its top and what it carries
@export var push_friction := 1600.0 # Pixels per second lost each second, placeholder
@export var flight_height := 0.0 # Pixels above the ground, for things that fly
@export var glow := 0.0 # Pixels of light around it
@export_multiline var thought := "" # What Mind Read hears

@export_group("Traits")
@export var is_always_solid := false
@export var is_always_bouncy := false
@export var is_fixed := false # Never moves
@export var is_metal := false
@export var is_burnable := false
@export var is_fragile := false # Breaks in a quake
@export var can_be_targeted := true
@export var can_leave_room := false

var space: Space
var elevation := 0.0 # Pixels
var rise_speed := 0.0 # Pixels per second, negative when falling
var is_grounded := false
var last_motion := Vector2.ZERO
var carrying: Body
var tied_to: Body
var seconds_left := INF

var _statuses: Dictionary[StatusData, float] = {} # Seconds left of each
var _push := Vector2.ZERO
var _saved_push := Vector2.ZERO
var _nudge := Vector2.ZERO # Pixels it still has to be moved
var _carrier: Body
var _support: Body
var _surface_height := 0.0
var _peak := 0.0 # Highest point since leaving the ground
var _home := Vector3.INF # Where it returns to after falling into a hole
var _flight_goal := Vector3.INF
var _is_climbing := false
var _burn := 0.0
var _history := PackedVector3Array() # Oldest first: x, y, height


func _physics_process(delta: float) -> void:
	if not space: return
	_tick_time(delta)
	if is_queued_for_deletion(): return
	var before := global_position
	if is_carried(): _follow_carrier()
	elif not _has_status(&"stops_time"):
		_remember()
		_decide(delta)
		if not is_fixed:
			if _flight_goal != Vector3.INF: _fly(delta)
			else:
				_move(delta)
				_rise_and_fall(delta)
			_follow_tie()
			if is_grounded and not _is_held_up(): _check_ground()
	last_motion = global_position - before
	if visual: visual.show_body(self, _surface_height)


func _exit_tree() -> void:
	if is_instance_valid(space): space.bodies.erase(self)


# --- Measures ---


func bounds() -> Rect2:
	var area := footprint * size_factor()
	return Rect2(global_position - area / 2, area)


func tall() -> float:
	return tallness * size_factor()


func top() -> float:
	return elevation + tall()


func size_factor() -> float:
	return _status_factor(&"size_factor")


func weight() -> Weight:
	var result := own_weight
	for status in _statuses:
		if status.weight != StatusData.WeightChange.KEEP: result = (status.weight - 1) as Weight
	return result


func is_solid() -> bool:
	return (is_always_solid or _has_status(&"is_solid")) and not is_carried() and not is_queued_for_deletion()


func is_bouncy() -> bool:
	return is_always_bouncy or _has_status(&"is_bouncy")


func is_carried() -> bool:
	return is_instance_valid(_carrier)


func is_unseen() -> bool:
	return _has_status(&"is_unseen")


func is_pushed() -> bool:
	return _push != Vector2.ZERO


func can_walk() -> bool:
	return can_act() and not _has_status(&"stops_walking")


func can_act() -> bool:
	return not _has_status(&"stops_acting") and not _has_status(&"stops_time")


func light_radius() -> float:
	var radius := glow
	for status in _statuses: radius = maxf(radius, status.glow)
	return radius


func tint() -> Color:
	var color := Color.WHITE
	for status in _statuses: color *= status.tint
	return color


# --- Statuses ---


# Starts over when it already has it. Refused when growing would not fit
func add_status(status: StatusData):
	var is_new := not _statuses.has(status)
	_statuses[status] = status.seconds
	if is_new and status.size_factor > 1.0 and not _make_room(): _statuses.erase(status)
	_on_statuses_changed()


func remove_status(status: StatusData):
	if not _statuses.erase(status): return
	if status.stops_time:
		_push = _saved_push
		_saved_push = Vector2.ZERO
	_on_statuses_changed()


func has_status(status: StatusData) -> bool:
	return _statuses.has(status)


# --- Things done to it ---


# Things heavier than `strength` don't budge
func push(push_velocity: Vector2, strength := Weight.NORMAL):
	if is_fixed or weight() > strength: return
	if weight() == Weight.LIGHT: push_velocity *= LIGHT_PUSH_FACTOR
	if _has_status(&"stops_time"): _saved_push += push_velocity
	else: _push = push_velocity


# Moves it slowly by an exact distance, or until something is in the way
func nudge(motion: Vector2):
	if can_be_nudged(): _nudge = motion


func can_be_nudged() -> bool:
	return not is_fixed and weight() != Weight.HEAVY and _nudge == Vector2.ZERO and not is_pushed() and not _has_status(&"stops_time")


func teleport(point: Vector2, height: float):
	global_position = point
	elevation = height
	rise_speed = 0.0
	is_grounded = is_fixed
	_push = Vector2.ZERO
	_nudge = Vector2.ZERO
	_peak = height
	_flight_goal = Vector3.INF


# Pulls it through the air until it arrives or gets stuck
func fly_to(point: Vector2, height: float):
	if is_fixed: return
	_flight_goal = Vector3(point.x, point.y, height)
	is_grounded = false


# Goes back to where it was a few seconds ago
func rewind():
	if _history.is_empty() or is_fixed: return
	var past := _history[0]
	_history.clear()
	teleport(Vector2(past.x, past.y), past.z)


func set_home():
	_home = Vector3(global_position.x, global_position.y, elevation)


func go_home():
	if _home != Vector3.INF: teleport(Vector2(_home.x, _home.y), _home.z)


func forget_past():
	_history.clear()


func pick_up(body: Body):
	carrying = body
	body._carrier = self
	body.is_grounded = false


func throw(throw_velocity: Vector2, rise: float):
	var body := carrying
	carrying = null
	if not is_instance_valid(body): return
	body._carrier = null
	body.teleport(global_position, top() + carry_gap)
	body.push(throw_velocity, Weight.HEAVY)
	body.rise_speed = rise


func touch(element: Element.Kind):
	if element == Element.Kind.NONE: return
	if element == Element.Kind.FIRE:
		for status: StatusData in _statuses.keys():
			if status.ends_in_fire: remove_status(status)
		if is_burnable: seconds_left = minf(seconds_left, BURN_SECONDS)
	if element == Element.Kind.QUAKE and is_fragile: queue_free()
	_on_touched(element)


# --- Hooks ---


# Every tick, before moving
func _decide(_delta: float):
	pass


# Pixels per second it moves by itself
func _walk_velocity(_delta: float) -> Vector2:
	return Vector2.ZERO


func _on_walk_blocked(_walking: Vector2, _delta: float):
	pass


func _on_statuses_changed():
	pass


func _on_touched(_element: Element.Kind):
	pass


# Only actors have health to lose
func hurt(_amount: int):
	pass


func _fears(_step: Vector2) -> bool:
	return false


# Things fly further than they slide
func _current_push_friction() -> float:
	return push_friction * (1.0 if is_grounded or _hover_height() > 0.0 else AIR_FRICTION_FACTOR)


# Whether it crosses gaps, water and pits without falling
func _is_held_up() -> bool:
	return false


func _floats() -> bool:
	return weight() == Weight.LIGHT


# In water or a pit. Heavy things fill it, others come back
func _on_sank(cell: Vector2i):
	if weight() == Weight.HEAVY:
		space.set_ground(cell, Space.Ground.FLOOR)
		queue_free()
	elif _home != Vector3.INF: go_home()
	else: queue_free()


# --- Moving ---


func _move(delta: float):
	var walking := _walk_velocity(delta)
	var motion := (_push if is_pushed() else walking) * delta
	if is_instance_valid(_support) and is_grounded: motion += _support.last_motion
	var nudging := _nudge.limit_length(NUDGE_SPEED * delta)
	_nudge -= nudging
	motion += nudging
	if _has_status(&"freezes_water"): _freeze_water()
	var is_x_blocked := _slide(Vector2(motion.x, 0))
	var is_y_blocked := _slide(Vector2(0, motion.y))
	if is_x_blocked or is_y_blocked: _nudge = Vector2.ZERO
	if is_pushed():
		if is_x_blocked: _push.x = 0.0
		if is_y_blocked: _push.y = 0.0
		if not is_sliding(): _push = _push.move_toward(Vector2.ZERO, _current_push_friction() * delta)
	elif is_x_blocked or is_y_blocked: _on_walk_blocked(walking, delta)


# Moves until something is in the way, and returns whether something was
func _slide(motion: Vector2) -> bool:
	if motion == Vector2.ZERO: return false
	var steps := ceili(motion.length())
	var step := motion / steps
	for i in steps:
		if _can_go(step):
			global_position += step
			continue
		for part: float in [0.5, 0.25, 0.125]:
			if _can_go(step * part): global_position += step * part
		return true
	return false


func _can_go(step: Vector2) -> bool:
	var area := bounds()
	area.position += step
	return not space.is_blocked(self, area, elevation) and not _fears(step)


func is_sliding() -> bool:
	return _has_status(&"is_slippery") or stands_on(Space.Ground.ICE)


# Whether it stands on this kind of ground
func stands_on(ground: Space.Ground) -> bool:
	if not is_grounded or is_instance_valid(_support): return false
	var cell := space.cell_at(global_position)
	if absf(space.bridge_height(cell) - elevation) < 1.0: return false
	return space.ground_at(cell) == ground and absf(space.height_at(cell) - elevation) < 1.0


func _rise_and_fall(delta: float):
	var surface := space.surface_under(self, bounds(), elevation)
	_surface_height = surface.height
	_support = surface.body
	if _is_climbing:
		_is_climbing = false
		is_grounded = false
		rise_speed = 0.0
		_peak = elevation
		elevation += CLIMB_SPEED * delta
		return
	var hover := _hover_height()
	if hover > 0.0:
		is_grounded = false
		rise_speed = 0.0
		elevation = move_toward(elevation, surface.height + hover, HOVER_SPEED * delta)
		_peak = elevation
		return
	if (is_grounded or _is_held_up()) and elevation - surface.height <= Space.STEP:
		elevation = surface.height
		is_grounded = true
		if is_instance_valid(_support) and _support.is_bouncy(): _bounce()
		return
	if is_grounded or _is_held_up():
		is_grounded = false
		_peak = elevation
	if _is_held_up():
		rise_speed = 0.0
		return
	var fall_factor := _status_factor(&"fall_factor")
	rise_speed = maxf(rise_speed - GRAVITY * delta * (fall_factor if rise_speed <= 0.0 else 1.0), -FASTEST_FALL * fall_factor)
	var next := elevation + rise_speed * delta
	if rise_speed > 0.0 and space.is_blocked(self, bounds(), next):
		rise_speed = 0.0
	elif rise_speed <= 0.0 and next <= surface.height:
		elevation = surface.height
		_land()
	else:
		elevation = next
		_peak = maxf(_peak, elevation)


func _hover_height() -> float:
	var height := flight_height if weight() != Weight.HEAVY else 0.0
	for status in _statuses: height = maxf(height, status.lift)
	return height


func _land():
	var drop := _peak - elevation
	rise_speed = 0.0
	is_grounded = true
	if weight() == Weight.HEAVY and drop > CRUSHING_DROP:
		for body in space.bodies_in(bounds(), elevation - 1.0, top(), self): body.hurt(CRUSH_DAMAGE)
	if is_instance_valid(_support) and _support.is_bouncy(): _bounce()


func _bounce():
	if _support.visual: _support.visual.play_once("bounce")
	is_grounded = false
	rise_speed = BOUNCE_SPEED
	_peak = elevation


func _fly(delta: float):
	var step := FLIGHT_SPEED * delta
	elevation = move_toward(elevation, _flight_goal.z, step)
	_peak = elevation
	var goal := Vector2(_flight_goal.x, _flight_goal.y)
	var is_stuck := _slide(global_position.move_toward(goal, step) - global_position)
	if (is_stuck and elevation == _flight_goal.z) or global_position.is_equal_approx(goal):
		_flight_goal = Vector3.INF


func _check_ground():
	if stands_on(Space.Ground.WATER) and not _floats() or stands_on(Space.Ground.PIT):
		_on_sank(space.cell_at(global_position))
	elif stands_on(Space.Ground.WEAK) and weight() == Weight.HEAVY:
		space.set_ground(space.cell_at(global_position), Space.Ground.PIT)


func _freeze_water():
	for cell in space.cells_in(bounds().grow(12.0)):
		if space.ground_at(cell) == Space.Ground.WATER: space.change_ground(cell, Space.Ground.ICE, 3.0)


func _follow_carrier():
	global_position = _carrier.global_position + Vector2(0, 0.1)
	elevation = _carrier.top() + _carrier.carry_gap
	_surface_height = elevation


# The lighter one gives way
func _follow_tie():
	if not is_instance_valid(tied_to) or weight() > tied_to.weight(): return
	var offset := tied_to.global_position - global_position
	var excess := offset.length() - TIE_LENGTH
	if excess <= 0.0: return
	var pull := offset.normalized() * excess
	_slide(Vector2(pull.x, 0))
	_slide(Vector2(0, pull.y))


# --- Helpers ---


func _tick_time(delta: float):
	seconds_left -= delta
	if seconds_left <= 0.0:
		queue_free()
		return
	for status: StatusData in _statuses.keys():
		_burn += status.damage_per_second * delta
		_statuses[status] -= delta
		if _statuses[status] > 0.0: continue
		if status.size_factor < 1.0 and not _fits_without(status): continue
		remove_status(status)
	if _burn < 1.0: return
	_burn -= 1.0
	hurt(1)


func _remember():
	_history.append(Vector3(global_position.x, global_position.y, elevation))
	if _history.size() > HISTORY_TICKS: _history.remove_at(0)


# Growing back in a small gap would get it stuck
func _fits_without(status: StatusData) -> bool:
	var time_left := _statuses[status]
	_statuses.erase(status)
	var fits := not space.is_blocked(self, bounds(), elevation)
	_statuses[status] = time_left
	return fits


# Moves aside a little when it no longer fits
func _make_room() -> bool:
	if not space.is_blocked(self, bounds(), elevation): return true
	var start := global_position
	for distance in range(4, 25, 4):
		for x in [-1, 0, 1]:
			for y in [-1, 0, 1]:
				global_position = start + Vector2(x, y) * distance
				if not space.is_blocked(self, bounds(), elevation): return true
	global_position = start
	return false


func _has_status(property: StringName) -> bool:
	for status in _statuses:
		if status.get(property): return true
	return false


func _status_factor(property: StringName) -> float:
	var factor := 1.0
	for status in _statuses: factor *= status.get(property)
	return factor
