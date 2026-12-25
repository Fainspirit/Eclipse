class_name Pillar extends Body

# Rises out of the ground, and stays until it is told to sink back. The ground goes up, so everything on it or in it
# goes along, also what never moves otherwise, such as switches and hook posts. That is down again before it is gone

const FULL_HEIGHT = 64.0 # Pixels, two levels
const SPEED = 80.0 # Pixels per second, placeholder. Slow enough for things to stay on it
const FIRST_HEIGHT = 1.0 # Pixels

var _is_sinking := false
var _lifted: Array[Body] = [] # Fixed or buried


# What a pillar in a cell would lift though it never moves by itself, or null as soon as one of them can't go along:
# what belongs to a wall, reaches past the cell, or hangs over it
static func fixed_things_at(space: Space, cell: Vector2i) -> Variant:
	var area := Rect2(space.center_of(cell), Vector2.ZERO).grow(Space.TILE / 2.0)
	var found: Array[Body] = []
	for body in space.bodies:
		if not (body.is_fixed or body.is_buried) or not body.visual or body.is_queued_for_deletion() or not body.bounds().intersects(area): continue
		if not body.can_be_lifted() or not area.grow(0.5).encloses(body.bounds()) or absf(body.elevation - space.height_at(cell)) > Space.STEP: return null
		found.append(body)
	return found


func lift(things: Array[Body]):
	_lifted = things
	for body in things: body.is_lifted = true


func sink():
	_is_sinking = true


# From 0 to 1
func progress() -> float:
	return tallness / FULL_HEIGHT


func _decide(delta: float):
	var before := top()
	var is_moving := tallness != (0.0 if _is_sinking else FULL_HEIGHT)
	tallness = move_toward(tallness, 0.0 if _is_sinking else FULL_HEIGHT, SPEED * delta)
	if _is_sinking: has_vines = false
	if is_moving: _carry(before)
	if tallness == 0.0: queue_free()


# All in the same tick, so a plate still feels what stands on it
func _carry(before: float):
	for body: Variant in _lifted.duplicate():
		if not is_instance_valid(body) or not (body.is_fixed or body.is_buried): _lifted.erase(body)
	for body in _lifted: body.elevation = top()
	for body in space.bodies:
		if body.is_fixed or not body.is_grounded or body.is_under() or body.is_carried(): continue
		if absf(body.elevation - before) <= FIRST_HEIGHT and body.bounds().intersects(bounds()): body.elevation = top()
	if tallness > 0.0: return
	for body in _lifted: body.is_lifted = false
	_lifted.clear()
