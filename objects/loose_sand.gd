class_name LooseSand extends Body

# Heaps of sand that run down through a grate, or lie where they fell. Only shows what a Shifter with the same triggers does
# to the ground: how sand sinks away or piles up. Its own cell is its top left

const SHEET = preload("res://assets/art/loose_sand/heap.png") # Edges and middle, 3 x 3 tiles, and its front below
const SLOPE = preload("res://assets/art/loose_sand/slope.png")
const GRATE = preload("res://assets/art/loose_sand/grate.png")
const SECONDS = 1.2 # To run down or pile up, placeholder
const FALL_SPEED = 220.0 # Pixels per second
const FALL_HEIGHT = 200.0 # Pixels it can be seen falling
const GRAINS = 14 # In a stream
const LIGHT = Color("fff0a0")
const DARK = Color("dc9c3c")

@export var triggers: Array[Trigger] = []
@export var cells := Vector2i.ONE
@export var level := 0 # Of the ground under it while it is heaped up
@export var while_on := false # Lies there while its triggers are on, instead of while they are off
@export var is_slope := false # One cell that leads up to raised ground north of it
@export var grates: PackedVector2Array = [] # Cells it runs down through
@export var streams: PackedVector2Array = [] # Cells where some falls from above

var amount := 0.0 # From 0 to 1

var _age := 0.0
var _is_known := false
var _rows: Array[Node2D] = [] # One for each row, so whoever stands beside it is drawn in the right order


func _exit_tree() -> void:
	super()
	for row in _rows: if is_instance_valid(row): row.queue_free()
	_rows.clear()


# It belongs to the hall
func can_be_lifted() -> bool:
	return false


func settle():
	amount = _goal()
	_is_known = true


func _goal() -> float:
	var is_on := triggers.size() > 0 and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	return 1.0 if is_on == while_on else 0.0


func _decide(delta: float):
	if not _is_known: settle()
	if _rows.is_empty(): _add_rows()
	_age += delta
	amount = move_toward(amount, _goal(), delta / SECONDS)
	for row in _rows: row.queue_redraw()


func _is_running() -> bool:
	return amount != _goal()


func _add_rows():
	var first := space.cell_at(global_position)
	for i in cells.y:
		_add_canvas(first, Space.ground_sorting(first.y + i, level) + 0.1 if level > 0 or is_slope else 2.0, _draw_row.bind(i), level == 0 and not is_slope)
	if grates: _add_canvas(first, 1.0, _draw_grates, true) # Under the sand
	if streams: _add_canvas(first, (first.y + cells.y + 1) * Space.TILE, _draw_streams, false)


# `draw_action` gets the canvas first, with its origin at the top left of the first cell
func _add_canvas(first: Vector2i, sorting: float, draw_action: Callable, is_on_floor: bool) -> Node2D:
	var canvas := Node2D.new()
	canvas.position = Vector2(first.x * Space.TILE, sorting)
	if is_on_floor: canvas.z_index = -1 # Over the floor, under everything that stands
	canvas.draw.connect(func():
		canvas.draw_set_transform(Vector2(0, first.y * Space.TILE - sorting))
		draw_action.call(canvas))
	_rows.append(canvas)
	space.add_child(canvas)
	return canvas


func _draw_row(canvas: Node2D, row: int):
	if amount == 0.0: return
	var tint := Color(1, 1, 1, minf(1.0, amount * 3.0))
	if is_slope:
		canvas.draw_texture(SLOPE, Vector2(-8, -Space.TILE), tint)
		return
	var rise := level * Space.TILE * amount
	var row_tile := 0 if row == 0 else 2 if row == cells.y - 1 else 1
	for x in cells.x:
		var tile := 0 if x == 0 else 2 if x == cells.x - 1 else 1
		canvas.draw_texture_rect_region(SHEET, Rect2(x * Space.TILE, row * Space.TILE - rise, Space.TILE, Space.TILE), Rect2(tile * Space.TILE, row_tile * Space.TILE, Space.TILE, Space.TILE), tint)
		if row == cells.y - 1 and rise > 0.0: canvas.draw_texture_rect_region(SHEET, Rect2(x * Space.TILE, (row + 1) * Space.TILE - rise, Space.TILE, rise), Rect2(tile * Space.TILE, 3 * Space.TILE, Space.TILE, Space.TILE), tint)
	if _is_running() and not while_on: _draw_ripples(canvas, row, rise)


# Grains that slide to the nearest grate while it runs down
func _draw_ripples(canvas: Node2D, row: int, rise: float):
	for i in cells.x * 4:
		var place := Vector2(fposmod(i * 23.0 + row * 13.0, cells.x * Space.TILE), row * Space.TILE + fposmod(i * 17.0 + _age * 90.0, Space.TILE) - rise)
		canvas.draw_rect(Rect2(place.floor(), Vector2(2, 1)), LIGHT if i % 2 == 0 else DARK)


func _draw_grates(canvas: Node2D):
	for cell in grates: canvas.draw_texture(GRATE, cell * Space.TILE)


# A thin trickle while the sand is still above, and much while it comes down
func _draw_streams(canvas: Node2D):
	var is_pouring := _is_running() and _goal() == 1.0
	if not is_pouring and _goal() == 1.0: return
	var width := 14.0 if is_pouring else 3.0
	for cell in streams:
		var foot := (cell + Vector2(0.5, 0.7)) * Space.TILE
		for part in 5:
			var shade := LIGHT if is_pouring else DARK
			canvas.draw_rect(Rect2(foot.x - width / 2, foot.y - FALL_HEIGHT * (part + 1) / 5.0, width, FALL_HEIGHT / 5.0), Color(shade, 0.75 - part * 0.17))
		for i in GRAINS:
			var height := fposmod(i * 37.0 - _age * FALL_SPEED, FALL_HEIGHT)
			canvas.draw_rect(Rect2(floorf(foot.x + sin(i * 2.4) * width * 0.6), floorf(foot.y - height), 2, 3), Color(DARK if i % 2 == 0 else LIGHT, 1.0 - height / FALL_HEIGHT))
		for i in 6:
			var spread := fposmod(_age * 1.6 + i / 6.0, 1.0)
			canvas.draw_rect(Rect2((foot + Vector2((i - 2.5) * width * 0.4 * (0.5 + spread), -sin(spread * PI) * 6.0)).floor(), Vector2(2, 2)), Color(LIGHT, 1.0 - spread))
