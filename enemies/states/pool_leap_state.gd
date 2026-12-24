class_name PoolLeapState extends LeapState

# Jumps from pool to pool, round and round in the same order, so where it comes down next can be foreseen. A pool is
# water that hangs together, frozen or not. With fewer than two of them it leaps at the target

const SMALLEST_POOL = 4 # Cells
const WAYS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _goal := Vector2.INF # INF while it leaps at the target


func enter(actor: Actor):
	super(actor)
	_goal = _next_pool(actor as Enemy)


func _wind_up(enemy: Enemy):
	if _goal == Vector2.INF: super(enemy)
	else: enemy.face(_goal)


func _strike(enemy: Enemy) -> bool:
	if _goal == Vector2.INF: return super(enemy)
	Sound.play(&"jump")
	var way := _goal - enemy.global_position
	var seconds := 2.0 * rise / Body.GRAVITY
	enemy.pace = way.length() / seconds / enemy.speed
	enemy.is_grounded = false
	enemy.rise_speed = rise
	enemy.direction = way.normalized()
	return true


func _go_on(enemy: Enemy, delta: float) -> bool:
	if _goal == Vector2.INF: return super(enemy, delta)
	if enemy.is_grounded and _age > 0.1:
		if shot and not (enemy.slip_status and enemy.has_status(enemy.slip_status)): enemy.fire(shot, count, TAU)
		return false
	if enemy.global_position.distance_to(_goal) <= enemy.speed * enemy.pace * delta: enemy.direction = Vector2.ZERO
	return true


# The middle of the pool after the one nearest to it, going round the middle of them all. INF without two
func _next_pool(enemy: Enemy) -> Vector2:
	var pools := _pools(enemy.space)
	if pools.size() < 2: return Vector2.INF
	var middle := Vector2.ZERO
	for pool in pools: middle += pool / pools.size()
	pools.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a - middle).angle() < (b - middle).angle())
	var here := 0
	for i in pools.size(): if pools[i].distance_to(enemy.global_position) < pools[here].distance_to(enemy.global_position): here = i
	return pools[(here + 1) % pools.size()]


# Where each one is: the middle of its cell closest to all of them
func _pools(space: Space) -> Array[Vector2]:
	var left := {}
	for cell in space.cells_in(Rect2(space.global_position, space.size)):
		if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.ICE]: left[cell] = true
	var found: Array[Vector2] = []
	while left:
		var cells: Array[Vector2i] = [left.keys()[0]]
		left.erase(cells[0])
		var next := 0
		while next < cells.size():
			for way in WAYS:
				if left.erase(cells[next] + way): cells.append(cells[next] + way)
			next += 1
		if cells.size() < SMALLEST_POOL: continue
		var middle := Vector2.ZERO
		for cell in cells: middle += Vector2(cell) / cells.size()
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).distance_squared_to(middle) < Vector2(b).distance_squared_to(middle))
		found.append(space.center_of(cells[0]))
	return found
