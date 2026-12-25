class_name Ferry extends Body

# Something flat that travels back and forth along a track, such as a pan on chains over lava. Whoever stands on it goes
# along, and stopped in time it stays where it is. It stands still until all its triggers are on

@export var triggers: Array[Trigger] = []
@export var track: PackedVector2Array # Cells from where it starts, in order
@export var speed := 128.0 # Pixels per second, placeholder
@export var rest_seconds := 0.6 # At both ends, placeholder

var _start := Vector2.INF
var _next := 0 # Of the track, where -1 is its start
var _way := 1 # Along the track
var _rest_left := 0.0


func _decide(delta: float):
	if _start == Vector2.INF: _start = global_position
	if track.is_empty() or not triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on): return
	_rest_left -= delta
	if _rest_left > 0.0: return
	var goal := _start + (track[_next] * Space.TILE if _next >= 0 else Vector2.ZERO)
	global_position = global_position.move_toward(goal, speed * delta)
	if global_position != goal: return
	if _next == (track.size() - 1 if _way > 0 else -1):
		_way = -_way
		_rest_left = rest_seconds
	_next += _way
