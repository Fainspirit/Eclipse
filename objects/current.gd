class_name Current extends Body

# Water that runs. Whatever lies loose on ice over it is carried along until something is in the way, also off the ice
# at its end. She keeps her footing. Turns around while all its triggers are on. Its own cell is its top left

const SPEED = 120.0 # Pixels per second it carries things, placeholder
const FLOW_SPEED = 24.0 # Pixels per second its lines move, placeholder
const SPACING = 16.0 # Pixels between them
const LINE = 8.0 # Pixels long
const COLOR = Color(0.86, 0.96, 0.98, 0.45)

@export var triggers: Array[Trigger] = []
@export var cells := Vector2i.ONE
@export var way := Vector2i.RIGHT

var _flowed := 0.0


func _ready() -> void:
	z_index = -1 # Over the ground, under everything that stands


# Which way it runs now
func flow() -> Vector2:
	var is_turned := triggers.size() > 0 and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	return Vector2(-way if is_turned else way)


func _decide(delta: float):
	_flowed = fposmod(_flowed + FLOW_SPEED * delta * (1.0 if flow() == Vector2(way) else -1.0), SPACING)
	queue_redraw()
	var area := Rect2i(space.cell_at(global_position), cells)
	for body in space.bodies:
		if body == self or body is Player or body.is_fixed or body.is_pushed() or body.is_under() or body.is_carried(): continue
		if not area.has_point(space.cell_at(body.global_position)) or not body.stands_on(Space.Ground.ICE): continue
		if not space.is_blocked(body, Rect2(body.bounds().position + flow() * 2.0, body.footprint), body.elevation): body.push(flow() * SPEED, Weight.NORMAL)


func _draw() -> void:
	if not space: return
	var first := space.cell_at(global_position)
	var forward := Vector2(way).abs()
	var side := Vector2(forward.y, forward.x)
	for y in cells.y:
		for x in cells.x:
			var cell := first + Vector2i(x, y)
			if space.ground_at(cell) not in [Space.Ground.WATER, Space.Ground.ICE]: continue
			var corner := to_local(space.center_of(cell)) - Vector2.ONE * Space.TILE / 2.0
			for row in 2:
				var across := 8.0 + row * SPACING
				var along := fposmod(_flowed + row * 7.0 + (x + y) * 5.0, Space.TILE - LINE)
				var start := (corner + forward * along + side * across).round()
				draw_line(start, start + forward * LINE, COLOR, 2.0)
