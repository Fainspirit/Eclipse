class_name WarmSpring extends Body

# Warm water, in which ice melts at once. Only runs while all its triggers are on, always without any. Its own cell is
# its top left

const BUBBLES = 3 # Of each cell
const RISE_SECONDS = 1.6 # Of a bubble, placeholder
const SIZE = 3.0 # Pixels of a bubble before it bursts
const COLOR = Color(1.0, 0.93, 0.78, 0.6)

@export var triggers: Array[Trigger] = []
@export var cells := Vector2i.ONE

var is_running := false

var _age := 0.0
var _bubbles := Node2D.new()


func _ready() -> void:
	y_sort_enabled = true
	_bubbles.z_index = -1 # Over the water, under everything that stands
	_bubbles.draw.connect(_draw_bubbles)
	add_child(_bubbles)


func appear():
	_follow_triggers()


func _decide(delta: float):
	_follow_triggers()
	_age += delta
	_bubbles.position.y = space.bounds().end.y - global_position.y + 0.5 # GroundVisual draws the water at the end of the room
	_bubbles.queue_redraw()


func _follow_triggers():
	var should_run := triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	if should_run == is_running: return
	is_running = should_run
	var first := space.cell_at(global_position)
	for y in cells.y: for x in cells.x: space.set_warm(first + Vector2i(x, y), is_running)


func _draw_bubbles():
	if not space or not is_running: return
	var first := space.cell_at(global_position)
	for y in cells.y:
		for x in cells.x:
			var cell := first + Vector2i(x, y)
			if space.ground_at(cell) != Space.Ground.WATER: continue
			var corner := _bubbles.to_local(space.center_of(cell)) - Vector2.ONE * Space.TILE / 2.0
			for i in BUBBLES:
				var chance := absi(hash(Vector3i(cell.x, cell.y, i)))
				var progress := fposmod(_age / RISE_SECONDS + (chance % 97) / 97.0, 1.0)
				@warning_ignore("integer_division")
				var place := corner + Vector2(4 + chance % 24, 28.0 - chance / 100 % 14 - progress * 10.0)
				_bubbles.draw_arc(place.round(), 1.0 + (SIZE - 1.0) * progress, 0.0, TAU, 8, Color(COLOR, COLOR.a * (1.0 - progress)), 1.0)
