class_name ChannelPiece extends Trigger

# A piece of channel in the floor, which joins some sides of its cell. It is on while something flows through it, so
# gates and the like can follow any piece, mostly one that is an end. She walks over it. The ChannelNet of its space
# works out what flows. Pieces can be sources, ends or holes for slabs, turn by a quarter, or slide along a track

const SIDES = "nesw" # Bit for bit, in this order
const SLIDE_SPEED = 96.0 # Pixels per second, placeholder
const TURN_SECONDS = 0.2 # Only for show

@export var sides := "" # Which it joins, such as ns or new
@export var only := "" # Takes only this flow, such as water. Any without one
@export var source := "" # The flow that comes out of it
@export var fed_by: Array[Trigger] = [] # A source only gives while all of these are on. Always without any
@export var is_end := false
@export var is_hole := false # A slab fits into it
@export var turn_way := 0 # Quarters it turns at a time, -1 the other way round. 0 doesn't turn
@export var track: PackedVector2Array = [] # Cells it can slide to, from where it starts, in order
@export var back_and_forth := false # Else from the last place of the track straight back to the start
@export var moved_by: Array[Trigger] = [] # Turns or slides once each time one of these changes
@export var by_hand := false # Also by the pick up button
@export var by_sword := false
@export var hurtbox: Hurtbox # For pieces the sword can move

var turns := 0 # Quarters clockwise from the start
var place := 0 # On its track, 0 where it started
var holds: Flow # What runs through it now. Set by the net
var stopped: Flow # Frozen or dried
var fed: Flow # A source for a moment
var spin := 0.0 # Radians its picture still has to turn

var _way := 1 # Along the track
var _goal := Vector2.INF # Where it is sliding to
var _stopped_element := Element.Kind.NONE
var _stopped_left := 0.0
var _fed_left := 0.0
var _seen: Array[bool] = [] # Of `moved_by`
var _fed_sources := false
var _net: ChannelNet
var _rails: Array[Node2D] = []


func _ready() -> void:
	if hurtbox: hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): if by_sword: act())


func _exit_tree() -> void:
	super()
	for rail in _rails: if is_instance_valid(rail): rail.queue_free()


# Which sides it joins now, as bits. None while it can't conduct
func mask() -> int:
	var bits := 0
	for side in sides: bits |= 1 << SIDES.find(side)
	var turned := posmod(turns, 4)
	return ((bits << turned) | (bits >> (4 - turned))) & 15


# Whether it takes part in the flow at all
func conducts() -> bool:
	return mask() != 0 and not is_moving() and not is_lifted


func is_moving() -> bool:
	return _goal != Vector2.INF


func moves() -> bool:
	return turn_way != 0 or not track.is_empty()


# Whether it gives a flow of its own now
func gives(flow: Flow) -> bool:
	if fed == flow: return true
	return source == flow.name and fed_by.all(func(trigger: Trigger) -> bool: return trigger.is_on)


func takes(flow: Flow) -> bool:
	if stopped == flow or (only and only != flow.name): return false
	return not source or source == flow.name


# One step: a quarter turn, or one place further
func act():
	if is_moving() or is_lifted and not track.is_empty(): return
	if turn_way != 0:
		turns = posmod(turns + turn_way, 4)
		spin = -turn_way * PI / 2
	if not track.is_empty():
		var last := track.size()
		if back_and_forth:
			if place + _way < 0 or place + _way > last: _way = -_way
			place += _way
		else: place = (place + 1) % (last + 1)
		if back_and_forth and (place == 0 or place == last): _way = 1 if place == 0 else -1
		_goal = place_of(place)
	Sound.play(&"switch")
	_changed()


# Where a place of its track is
func place_of(index: int) -> Vector2:
	var offset := Vector2i.ZERO if index == 0 else Vector2i(track[index - 1])
	return space.center_of(_home_cell() + offset)


# Turned and slid at once, for loading and checking
func set_state(new_turns: int, new_place: int, way := 1):
	turns = posmod(new_turns, 4)
	place = new_place
	_way = way
	_goal = Vector2.INF
	spin = 0.0
	if not track.is_empty(): teleport(place_of(place), elevation)
	_changed()


func can_be_lifted() -> bool:
	return not is_moving()


# Cut off from its neighbors, which stay where they are
func _set_lifted(value: bool):
	super(value)
	_changed()


func direction() -> int:
	return _way


# As it was at the start
func reset():
	stopped = null
	fed = null
	set_state(0, 0)


# What flows reaches it from the ground, such as a spell's cold or a bolt
func take_element(element: Element.Kind):
	if stopped:
		var flow := stopped
		if element in flow.freed_by and element != _stopped_element:
			stopped = null
			_changed()
			return
	if holds and element in holds.stopped_by:
		stopped = holds
		_stopped_element = element
		_stopped_left = holds.stop_seconds
		_changed()
		return
	if stopped and element == _stopped_element: _stopped_left = stopped.stop_seconds
	if is_end or is_hole or not conducts(): return
	for flow in Flow.all():
		if element not in flow.fed_by or not takes(flow): continue
		_fed_left = flow.feed_seconds
		if fed != flow:
			fed = flow
			_changed()


# The row of the channel sheet it shows
func shown_row() -> int:
	if stopped: return stopped.stopped_by[_stopped_element]
	if not holds: return 0
	return holds.row + int(Engine.get_physics_frames() * holds.frames_per_second / Engine.physics_ticks_per_second) % holds.frames


func is_usable() -> bool:
	return by_hand and moves() and not is_moving()


func be_used(_player: Body, _dialog: Control):
	act()


func to_data() -> Dictionary:
	if not turns and not place and _way == 1: return {}
	return {"turns": turns, "place": place, "way": _way}


func load_data(data: Dictionary):
	set_state(data.get("turns", 0), data.get("place", 0), data.get("way", 1))


# What moved it before is not news
func settle():
	_seen.assign(moved_by.map(func(trigger: Trigger) -> bool: return trigger.is_on))
	ChannelNet.of(space).solve()


func _sound() -> StringName:
	return &"switch" if is_end else &""


func _decide(delta: float):
	if not _net:
		_net = ChannelNet.of(space)
		_lay_rails()
	if hurtbox: hurtbox.elevation = elevation
	_watch()
	_tick(delta)
	spin = move_toward(spin, 0.0, PI / 2 / TURN_SECONDS * delta)
	if not is_moving(): return
	var goal := _goal
	global_position = global_position.move_toward(goal, SLIDE_SPEED * delta)
	if global_position == goal:
		_goal = Vector2.INF
		_changed()


# Turns and slides as its triggers change, and notices sources going on or off
func _watch():
	_seen.resize(moved_by.size())
	for i in moved_by.size():
		if moved_by[i].is_on == _seen[i] or is_moving(): continue
		_seen[i] = moved_by[i].is_on
		act()
	if not source: return
	var is_giving := gives(Flow.named(source))
	if is_giving != _fed_sources:
		_fed_sources = is_giving
		_changed()


func _tick(delta: float):
	if stopped:
		_stopped_left -= delta
		if _stopped_left <= 0.0:
			stopped = null
			_changed()
	if fed:
		_fed_left -= delta
		if _fed_left <= 0.0:
			fed = null
			_changed()


func _changed():
	if _net: _net.mark()


func _home_cell() -> Vector2i:
	return space.cell_at(Vector2(home().x, home().y))


# Pictures of the track under it
func _lay_rails():
	if track.is_empty(): return
	var cells: Array[Vector2i] = [_home_cell()]
	for offset in track: cells.append(_home_cell() + Vector2i(offset))
	var count := cells.size()
	for i in count:
		var other := cells[i + 1] if i + 1 < count else cells[i - 1]
		var rail := ChannelRail.new(absi(other.y - cells[i].y) > absi(other.x - cells[i].x), height_of_rail())
		rail.position = space.center_of(cells[i]) - space.global_position
		_rails.append(rail)
		space.add_child.call_deferred(rail)


func height_of_rail() -> float:
	return elevation
