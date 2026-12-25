class_name Hammer extends Trigger

# A forge hammer over a piece of ground. While all its triggers are on it hangs above it and falls on whatever steps
# below, or keeps a beat. Otherwise it lies on its anvil, where it is a wall. Who gets under it is hurt and thrown back;
# something loose that is solid props it up, so there is room to pass beside that. On while it is down

enum Phase { DOWN, RISING, UP, FALLING }

const REACTION = 0.1 # Seconds something is below it before it falls. A roll takes longer to get through
const FALL_SECONDS = 0.08
const RISE_SECONDS = 0.5 # Placeholder
const PROPPED_LIFT = 0.45 # Where it rests on something
const DAMAGE = 1 # Placeholder
const LIVING_TALLNESS = 40.0 # Pixels above the ground where something counts as below it

@export var triggers: Array[Trigger] = [] # Without any it always works
@export var cells := Vector2i(3, 2) # What it strikes. Its own cell is the middle of the southern row
@export var beat_seconds := 0.0 # It hangs that long, then falls by itself. Never at 0
@export var rest_seconds := 0.7 # It stays down, placeholder

var lift := 0.0 # From 0, on the ground, to 1

var _phase := Phase.DOWN
var _left := 0.0 # Seconds until it goes on
var _outside := Vector3.INF # Where the player was before she got below it


func bounds() -> Rect2:
	var area := Vector2(cells * Space.TILE)
	return Rect2(global_position + Vector2(-area.x, Space.TILE - 2.0 * area.y) / 2.0, area)


# Held in time or not: only where it hangs makes it a wall
func is_solid() -> bool:
	return not is_queued_for_deletion() and (_phase == Phase.RISING or _phase == Phase.DOWN and not is_propped())


func is_propped() -> bool:
	return _phase == Phase.DOWN and lift > 0.0


func can_hold(_other: Body) -> bool:
	return false


# While it is held up, spells and shots go through below it
func _on_statuses_changed():
	can_be_targeted = not is_stopped() or is_solid()


func _decide(delta: float):
	_watch_player()
	var is_working := triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	match _phase:
		Phase.DOWN:
			_left -= delta
			var props := _props()
			for body in props: body.teleport(body.global_position, body.elevation) # Its weight holds them fast
			if props.is_empty():
				if is_propped(): _phase = Phase.FALLING
				elif is_working and _left <= 0.0: _phase = Phase.RISING
		Phase.RISING:
			lift = minf(lift + delta / RISE_SECONDS, 1.0)
			if lift >= 1.0:
				_phase = Phase.UP
				_left = beat_seconds if beat_seconds > 0.0 else REACTION
		Phase.UP:
			if beat_seconds > 0.0 or _below().size() > 0: _left -= delta
			else: _left = REACTION
			if _left <= 0.0 or not is_working: _phase = Phase.FALLING
		Phase.FALLING:
			lift -= delta / FALL_SECONDS
			var lowest := 0.0 if _props().is_empty() else PROPPED_LIFT
			if lift <= lowest: _strike(lowest)
	is_on = _phase == Phase.DOWN and not is_propped()


func _sound() -> StringName:
	return &"" # It has its own


func _strike(height: float):
	lift = height
	_phase = Phase.DOWN
	_left = rest_seconds
	Sound.play(&"clang")
	for body in _below():
		if not body.is_alive(): continue
		body.hurt(DAMAGE)
		if body is Player and height == 0.0 and _outside != Vector3.INF: body.teleport(Vector2(_outside.x, _outside.y), _outside.z)


func _watch_player():
	for body in space.bodies: if body is Player and not body.bounds().intersects(bounds()): _outside = Vector3(body.global_position.x, body.global_position.y, body.elevation)


# The living and what lies loose
func _below() -> Array[Body]:
	return space.bodies_in(bounds(), elevation - 1.0, elevation + LIVING_TALLNESS, self).filter(func(body: Body) -> bool: return body.is_alive() or body.is_solid() and not body.is_fixed)


func _props() -> Array[Body]:
	return _below().filter(func(body: Body) -> bool: return not body.is_alive())
