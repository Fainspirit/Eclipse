class_name Body extends Node2D

# Anything with a place and a height: actors, objects and what spells create. It moves, falls,
# carries statuses and reacts to elements. A Space has to admit it first

signal bond_broken # By getting too far away
signal broken # By fire, rot, a quake or a blast

enum Weight { LIGHT, NORMAL, HEAVY }

const GRAVITY = 1200.0 # Pixels per second, per second. Placeholder
const FASTEST_FALL = 600.0 # Pixels per second
const HOVER_SPEED = 120.0 # Pixels per second
const FLIGHT_SPEED = 520.0 # Pixels per second, when pulled somewhere
const CLIMB_SPEED = 120.0 # Pixels per second
const HISTORY_TICKS = 300 # How far back rewinding goes
const CRUSHING_DROP = 16.0 # Things hurt who they fall on from more than this many pixels
const CRUSH_DAMAGE = 3 # Placeholder
const LAYER_REACH = 16.0 # Pixels up or down that count as the same height for attacks
const LIGHT_PUSH_FACTOR = 1.5 # Placeholder
const AIR_FRICTION_FACTOR = 0.25 # Placeholder
const NUDGE_SPEED = 80.0 # Pixels per second, placeholder
const CRUMBLE_SECONDS = 1.0 # Until something that burns or rots is gone. Placeholder
const SINK_SECONDS = 0.6 # Placeholder
const STRUGGLE_SECONDS = 1.4 # For the living, in water. Placeholder
const SPLASH_SECONDS = 0.25 # Between splashes while they struggle. Placeholder
const SINK_DRIFT = 60.0 # Pixels per second towards the middle of what it sinks in
const UNEARTH_SPEED = 300.0 # Pixels per second, placeholder
const GLIDE_SPEED = 320.0 # Pixels per second, once time goes on again. Placeholder

@export var visual: BodyVisual
@export var footprint := Vector2(20, 20) # Pixels of ground it covers
@export var tallness := 28.0 # Pixels
@export var own_weight := Weight.NORMAL
@export var is_dense := false # No status makes it lighter, so it still holds a plate down when frozen
@export var swims := false # Water carries it
@export var carry_gap := 0.0 # Pixels between its top and what it carries
@export var push_friction := 1600.0 # Pixels per second lost each second, placeholder
@export var flight_height := 0.0 # Pixels above the ground, for things that fly
@export var glow := 0.0 # Pixels of light around it
@export_multiline var thought := "" # What Mind Read hears

@export_group("Traits")
@export var is_always_solid := false
@export var is_fixed := false # Never moves
@export var is_part_of_wall := false # Or of a counter. The ground can't go up with it
@export var is_metal := false
@export var is_burnable := false # And rots
@export var is_fragile := false # Breaks in a quake or a blast
@export var is_breakable := false # Breaks in a blast
@export var is_buried := false # Under the ground, where little reaches it
@export var can_hold_vines := false # On its south side, to climb it
@export var can_be_targeted := true
@export var can_leave_room := false

var space: Space
var elevation := 0.0 # Pixels
var rise_speed := 0.0 # Pixels per second, negative when falling
var is_grounded := false
var is_lifted := false: set = _set_lifted # By a pillar under it, though it never moves by itself
var last_motion := Vector2.ZERO
var carrying: Body
var bound_to: Body # Copies how this one moves
var has_vines := false
var seconds_left := INF

var _statuses: Dictionary[StatusData, float] = {} # Seconds left of each
var _push := Vector2.ZERO
var _saved_push := Vector2.ZERO
var _is_blown := false # The push goes on until something is in the way
var _nudge := Vector2.ZERO # Pixels it still has to be moved
var _saved_steps := Vector2.ZERO # Tiles it was pushed by hand while its time stood still
var _glide := Vector2.ZERO # Pixels it still flies because of them, straight on over gaps
var _carrier: Body
var _support: Body
var _thrower: Body # Is not crushed by it
var _has_dropped := false # And still has to snap to its tile
var _surface_height := 0.0
var _peak := 0.0 # Highest point since leaving the ground
var _home := Vector3.INF # Where it returns to after falling into a hole
var _flight_goal := Vector3.INF
var _is_climbing := false
var _burn := 0.0
var _bond_length := INF # Pixels it can be away from what it is bound to
var _was_let_go := false # From a bond, and not landed since
var _went_ahead := Vector2.ZERO # Of who it is bound to, this tick
var _bond_height := 0.0 # Pixels above what it is bound to
var _buried_left := INF # Seconds
var _sink_left := 0.0 # Seconds
var _sink_seconds := SINK_SECONDS # All of it
var _sink_cell: Vector2i
var _history := PackedVector3Array() # Oldest first: x, y, height


func _physics_process(delta: float) -> void:
	if not space: return
	_tick_time(delta)
	if is_queued_for_deletion(): return
	var before := global_position
	if is_carried(): _follow_carrier()
	elif is_buried: _tick_burial(delta)
	elif is_sinking(): _tick_sinking(delta)
	elif is_bound(): _follow_bond(delta)
	elif not _has_status(&"stops_time"):
		_remember()
		_decide(delta)
		if not is_fixed:
			if _flight_goal != Vector3.INF: _fly(delta)
			else:
				_move(delta)
				_rise_and_fall(delta)
			_snap()
			if is_grounded and not _is_held_up(): _check_ground()
	last_motion = global_position - before
	if visual: visual.show_body(self, _surface_height)


func _exit_tree() -> void:
	if is_instance_valid(space): space.bodies.erase(self)


# --- Saving ---


# Hook: whether it never comes back once it is gone
func stays_gone() -> bool:
	return is_fixed


# Hook: after a whole save was loaded, before anyone moves
func settle():
	pass


# Hook: plain data that load_data gets back. Empty when it is as it was at the start
func to_data() -> Dictionary:
	return {}


# Hook
func load_data(_data: Dictionary):
	pass


# --- Measures ---


func bounds() -> Rect2:
	return Rect2(global_position - footprint / 2, footprint)


func top() -> float:
	return elevation + tallness


# The height it belongs to for attacks. What flies belongs to the ground below it
func layer() -> float:
	return maxf(elevation - flight_height, minf(elevation, _surface_height))


# Whether it is too low to be reached from a height
func is_below(height: float) -> bool:
	return layer() < height - LAYER_REACH and layer() + tallness <= height + Space.STEP


# Whether it hurts who it falls on. Such things fall past actors instead of landing on them
func can_crush() -> bool:
	return true


func can_hold(_other: Body) -> bool:
	return true


func weight() -> Weight:
	var result := own_weight
	for status in _statuses:
		if status.weight != StatusData.WeightChange.KEEP: result = (status.weight - 1) as Weight
	if is_dense: result = maxi(result, own_weight) as Weight
	return result


func is_solid() -> bool:
	return (is_always_solid or _has_status(&"is_solid")) and not is_carried() and not is_under() and not is_queued_for_deletion()


func is_carried() -> bool:
	return is_instance_valid(_carrier)


func is_sinking() -> bool:
	return _sink_left > 0.0


# From 0 to 1. What is carried goes down with whoever carries it
func sink_progress() -> float:
	if is_carried(): return _carrier.sink_progress()
	return 1.0 - _sink_left / _sink_seconds if is_sinking() else 0.0


# Whether it fights to stay above the water
func is_struggling() -> bool:
	return is_alive() and is_sinking_in_water()


func is_alive() -> bool:
	return false


# Enemies and animals have a `kind`, such as boar, for what only reacts to some
func is_kind(wanted: String) -> bool:
	return str(get(&"kind")) == wanted


func is_swimming() -> bool:
	return _has_status(&"can_swim") and stands_on(Space.Ground.WATER)


func is_sinking_in_water() -> bool:
	return is_sinking() and space.ground_at(_sink_cell) == Space.Ground.WATER


# Buried or sinking, where nothing else touches it
func is_under() -> bool:
	return is_buried or is_sinking()


func is_bound() -> bool:
	return is_instance_valid(bound_to)


# Whether sparks jump to it
func is_conductive() -> bool:
	return is_metal or _has_status(&"is_wet") or stands_on(Space.Ground.PUDDLE)


func is_unseen() -> bool:
	return _has_status(&"is_unseen")


func is_pushed() -> bool:
	return _push != Vector2.ZERO or is_gliding()


func is_gliding() -> bool:
	return _glide != Vector2.ZERO


func is_stopped() -> bool:
	return _has_status(&"stops_time")


func can_act() -> bool:
	return not is_under() and not _has_status(&"stops_acting") and not _has_status(&"stops_time")


# Whether spells can reach it
func is_reachable() -> bool:
	return can_be_targeted and not is_under() and not is_carried() and not is_queued_for_deletion()


func light_radius() -> float:
	var radius := glow
	for status in _statuses: radius = maxf(radius, status.glow)
	return radius


# Pixels around it where hidden things show
func reveal_radius() -> float:
	return light_radius() if _has_status(&"reveals") else 0.0


func tint() -> Color:
	var color := Color.WHITE
	for status in _statuses: color *= status.tint
	return color


# --- Statuses ---


# Starts over when it already has it. Something wet only dries instead of catching fire
func add_status(status: StatusData):
	if Element.Kind.WATER in status.ended_by and _has_status(&"is_wet"):
		for other: StatusData in _statuses.keys():
			if other.is_wet: remove_status(other)
		return
	_statuses[status] = status.seconds if status.seconds > 0.0 else INF
	_on_statuses_changed()


func remove_status(status: StatusData):
	if not _statuses.erase(status): return
	if status.stops_time:
		_push = _saved_push
		_saved_push = Vector2.ZERO
		_glide += _saved_steps * Space.TILE
		_saved_steps = Vector2.ZERO
	_on_statuses_changed()


func statuses() -> Array[StatusData]:
	return _statuses.keys()


func has_status(status: StatusData) -> bool:
	return _statuses.has(status)


# --- Being seen ---


# Hook: before its room can be seen, and before its first tick. Whoever shows or hides others does it here
func appear():
	if is_grounded or is_fixed or is_buried: _surface_height = space.surface_under(self, bounds(), elevation).height
	if visual: visual.show_body(self, _surface_height)


# --- Things done to it ---


# Things heavier than `strength` don't budge. Blown things don't slow down or fall until
# something is in the way
func push(push_velocity: Vector2, strength := Weight.NORMAL, is_blowing := false):
	if is_fixed or weight() > strength: return
	_is_blown = is_blowing
	if weight() == Weight.LIGHT: push_velocity *= LIGHT_PUSH_FACTOR
	if _has_status(&"stops_time"): _saved_push += push_velocity
	else: _push = push_velocity


# Moves it slowly by an exact distance, or until something is in the way
func nudge(motion: Vector2):
	if can_be_nudged(): _nudge = motion


func can_be_nudged() -> bool:
	return not is_fixed and not is_bound() and weight() != Weight.HEAVY and _nudge == Vector2.ZERO and not is_pushed() and not _has_status(&"stops_time")


# A push by hand while its time stands still. It flies as many tiles as there were, all at once, when time goes on
func save_step(way: Vector2):
	if not is_fixed and weight() != Weight.HEAVY: _saved_steps += way


func teleport(point: Vector2, height: float):
	global_position = point
	elevation = height
	rise_speed = 0.0
	is_grounded = is_fixed
	_push = Vector2.ZERO
	_nudge = Vector2.ZERO
	_glide = Vector2.ZERO
	_saved_steps = Vector2.ZERO
	_peak = height
	_flight_goal = Vector3.INF
	_sink_left = 0.0
	reset_physics_interpolation()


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


func home() -> Vector3:
	return _home


func go_home():
	if _home != Vector3.INF: teleport(Vector2(_home.x, _home.y), _home.z)


func forget_past():
	_history.clear()


# Under the ground, until it is dug out or the time is up. Not in water, ice or weak floors,
# nor on bridges and other bodies
func bury(seconds := INF):
	if is_fixed or not (stands_on(Space.Ground.FLOOR) or stands_on(Space.Ground.PUDDLE)): return
	is_buried = true
	_buried_left = seconds
	_push = Vector2.ZERO
	_nudge = Vector2.ZERO
	_on_statuses_changed()


# Jumps out of the ground
func unearth():
	if not is_buried: return
	is_buried = false
	is_grounded = false
	rise_speed = UNEARTH_SPEED
	_peak = elevation
	_on_statuses_changed()


# Unearths it by force, such as by a spell, and not because its time was up
func dig_up():
	if not is_buried: return
	unearth()
	_on_dug_up()


# Copies every movement of another body from now on, at the same distance, until they are
# further apart than `length`, which only happens by magic: walking stops there. Null ends that
func bind_to(body: Body, length := INF):
	bound_to = body
	_was_let_go = body == null
	_went_ahead = Vector2.ZERO
	_nudge = Vector2.ZERO
	_bond_length = length
	if body: _bond_height = maxf(elevation - body.elevation, 0.0)
	is_grounded = false
	_peak = elevation
	_push = Vector2.ZERO


func pick_up(body: Body):
	carrying = body
	body._carrier = self
	body.is_grounded = false


func throw(throw_velocity: Vector2, rise: float):
	var body := carrying
	carrying = null
	if not is_instance_valid(body): return
	body._carrier = null
	body._thrower = self
	body.teleport(global_position, top() + carry_gap)
	body.push(throw_velocity, Weight.HEAVY)
	body.rise_speed = rise


func touch(element: Element.Kind):
	if element == Element.Kind.NONE: return
	for status: StatusData in _statuses.keys():
		if element in status.ended_by: remove_status(status)
	var is_withering := element == Element.Kind.DECAY or (element == Element.Kind.FIRE and not _has_status(&"is_wet"))
	if is_withering and is_burnable: seconds_left = minf(seconds_left, CRUMBLE_SECONDS)
	if element in [Element.Kind.QUAKE, Element.Kind.BLAST] and is_fragile: _break()
	elif element == Element.Kind.BLAST and is_breakable: _break()
	_on_touched(element)


# --- Hooks ---


# Whether the player can do something with it by the pick up button. It then gets the player and the dialog in
# `be_used`, and may take as long as it wants
func is_usable() -> bool:
	return false


func be_used(_player: Body, _dialog: Control):
	pass


# Whether the ground can go up with it, for what never moves by itself. Not when it belongs to a wall
func can_be_lifted() -> bool:
	return not is_part_of_wall


func _set_lifted(value: bool):
	is_lifted = value


# Something else threw it out of the ground
func _on_dug_up():
	pass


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
	return is_gliding() or _is_blown and is_pushed()


func _floats() -> bool:
	return swims or weight() == Weight.LIGHT or _has_status(&"can_swim")


# At the end of sinking in water or a pit. Heavy things fill it, others come back
func _on_sank(cell: Vector2i):
	if space is Room and _home != Vector3.INF and not is_alive() and space.is_drop(cell):
		(space as Room).dropped.emit(self, cell)
		return
	if weight() == Weight.HEAVY:
		space.set_ground(cell, Space.Ground.FLOOR)
		queue_free()
	elif _home != Vector3.INF: go_home()
	else: queue_free()


# --- Moving ---


func _move(delta: float):
	if is_gliding():
		_go_on_gliding(delta)
		return
	var walking := _walk_velocity(delta)
	var motion := (_push if is_pushed() else walking) * delta
	if is_instance_valid(_support) and is_grounded: motion += _support.last_motion
	var nudging := _nudge.limit_length(NUDGE_SPEED * delta)
	_nudge -= nudging
	motion += nudging
	var is_x_blocked := _slide(Vector2(motion.x, 0))
	var is_y_blocked := _slide(Vector2(0, motion.y))
	if is_x_blocked or is_y_blocked: _nudge = Vector2.ZERO
	if is_pushed():
		if is_x_blocked: _push.x = 0.0
		if is_y_blocked: _push.y = 0.0
		if not is_sliding() and not _is_blown: _push = _push.move_toward(Vector2.ZERO, _current_push_friction() * delta)
	elif is_x_blocked or is_y_blocked: _on_walk_blocked(walking, delta)


func _go_on_gliding(delta: float):
	var motion := _glide.limit_length(GLIDE_SPEED * delta)
	_glide -= motion
	if _slide(Vector2(motion.x, 0)): _glide.x = 0.0
	if _slide(Vector2(0, motion.y)): _glide.y = 0.0
	if not is_gliding(): _has_dropped = true # So it snaps to its tile


# Moves until something is in the way, and returns whether something was
func _slide(motion: Vector2) -> bool:
	if motion == Vector2.ZERO: return false
	var steps := ceili(motion.length())
	var step := motion / steps
	for i in steps:
		if _go(step): continue
		for part: float in [0.5, 0.25, 0.125]:
			_go(step * part)
		return true
	return false


# Returns whether it could
func _go(step: Vector2) -> bool:
	if not _can_go(step) and not _leads(step): return false
	if is_bound() and is_solid() and not _shoves(step): return false
	global_position += step
	return true


# Moves the living out of its way, except who it is bound to. Returns whether they all could go
func _shoves(step: Vector2) -> bool:
	var area := bounds()
	area.position += step
	var ahead := space.bodies_in(area, elevation, top(), self).filter(func(body: Body) -> bool:
		return body.is_alive() and body != bound_to and step.dot(body.global_position - global_position) > 0.0)
	for body: Body in ahead:
		var goal := body.bounds()
		goal.position += step
		if body.is_fixed or space.is_blocked(body, goal, body.elevation): return false
	for body: Body in ahead: body.global_position += step
	return true


# Whether it can go once what is bound to it has gone ahead. That stays where it is otherwise
func _leads(step: Vector2) -> bool:
	for body in space.bodies:
		if body.bound_to != self or not body._go(step): continue
		if _can_go(step):
			body._went_ahead += step
			return true
		body.global_position -= step
	return false


func _can_go(step: Vector2) -> bool:
	var area := bounds()
	area.position += step
	return not space.is_blocked(self, area, elevation) and not _fears(step) and not _is_held_back(step)


# Whether a step leads too far away from something bound to it
func _is_held_back(step: Vector2) -> bool:
	for body in space.bodies:
		if body.bound_to != self: continue
		var distance := body.global_position.distance_to(global_position + step)
		if distance > body._bond_length and distance > body.global_position.distance_to(global_position): return true
	return false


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
		return
	if is_grounded or _is_held_up():
		is_grounded = false
		_peak = elevation
	if _is_held_up():
		rise_speed = 0.0
		return
	rise_speed = maxf(rise_speed - GRAVITY * delta, -FASTEST_FALL)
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
	if can_crush() and drop > CRUSHING_DROP:
		_has_dropped = not _was_let_go
		for body in space.bodies_in(bounds(), elevation - 1.0, top(), self):
			if body != _thrower: body.hurt(CRUSH_DAMAGE)
	_thrower = null
	_was_let_go = false


# To the middle of the tile it was dropped on, once it lies still. Not when a bond let it go
func _snap():
	if not _has_dropped or not is_grounded or is_pushed(): return
	_has_dropped = false
	if is_fixed or not can_crush(): return
	_nudge = space.center_of(space.cell_at(global_position)) - global_position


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
		_start_sinking(space.cell_at(global_position))
	elif stands_on(Space.Ground.WEAK) and weight() == Weight.HEAVY:
		space.set_ground(space.cell_at(global_position), Space.Ground.PIT)


func _follow_carrier():
	global_position = _carrier.global_position + Vector2(0, 0.1)
	elevation = _carrier.top() + _carrier.carry_gap
	_surface_height = elevation


func _start_sinking(cell: Vector2i):
	_sink_cell = cell
	_sink_seconds = STRUGGLE_SECONDS if is_alive() and space.ground_at(cell) == Space.Ground.WATER else SINK_SECONDS
	_sink_left = _sink_seconds
	_push = Vector2.ZERO
	_glide = Vector2.ZERO
	_nudge = Vector2.ZERO
	_on_statuses_changed()
	if is_sinking_in_water(): space.splashed.emit(self)
	Sound.play(&"splash" if is_sinking_in_water() else &"fall")


func _tick_sinking(delta: float):
	if is_struggling() and fmod(_sink_left, SPLASH_SECONDS) < delta: space.splashed.emit(self)
	_sink_left -= delta
	global_position = global_position.move_toward(space.center_of(_sink_cell), SINK_DRIFT * delta)
	if is_sinking(): return
	_on_statuses_changed()
	_on_sank(_sink_cell)


func _tick_burial(delta: float):
	_buried_left -= delta
	_surface_height = elevation
	if _buried_left <= 0.0: unearth()


# Floats over water and pits, and up along with the other one, but never into the ground
func _follow_bond(delta: float):
	var motion := bound_to.last_motion - _went_ahead
	_went_ahead = Vector2.ZERO
	_slide(Vector2(motion.x, 0))
	_slide(Vector2(0, motion.y))
	var surface := space.surface_under(self, bounds(), elevation)
	_surface_height = surface.height
	var goal := maxf(surface.height, bound_to.elevation + _bond_height)
	var next := move_toward(elevation, goal, FLIGHT_SPEED * delta)
	if next < elevation or not space.is_blocked(self, bounds(), next): elevation = next
	if global_position.distance_to(bound_to.global_position) <= _bond_length + 1.0: return
	bind_to(null)
	bond_broken.emit()


# --- Helpers ---


func _break():
	if is_queued_for_deletion(): return
	broken.emit()
	Sound.play(&"break")
	queue_free()


func _tick_time(delta: float):
	seconds_left -= delta
	if seconds_left <= 0.0:
		_break()
		return
	for status: StatusData in _statuses.keys():
		_burn += status.damage_per_second * delta
		_statuses[status] -= delta
		if _statuses[status] > 0.0: continue
		remove_status(status)
	if _burn < 1.0: return
	_burn -= 1.0
	hurt(1)


func _remember():
	_history.append(Vector3(global_position.x, global_position.y, elevation))
	if _history.size() > HISTORY_TICKS: _history.remove_at(0)


func _has_status(property: StringName) -> bool:
	for status in _statuses:
		if status.get(property): return true
	return false


func _status_factor(property: StringName) -> float:
	var factor := 1.0
	for status in _statuses: factor *= status.get(property)
	return factor
