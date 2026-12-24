class_name LurkState extends State

# Sinks away, and comes up again in a puddle or beside water near the target. It stays under without such a place

@export var next_state: State # Once it is up
@export var sink_seconds := 0.4 # To go down, and to come up, placeholder
@export var under_seconds := 1.2 # Placeholder
@export var notice_distance := 192.0 # Pixels, placeholder
@export var nearest := 1.5 # Tiles from the target, placeholder
@export var furthest := 4.0
@export var pose := &"sink"

const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var _age := 0.0
var _is_rising := false


func enter(actor: Actor):
	_age = 0.0
	_is_rising = false
	actor.direction = Vector2.ZERO


func exit(actor: Actor):
	var enemy := actor as Enemy
	enemy.pose = &""
	enemy.pose_progress = -1.0
	if enemy.is_hidden: enemy.set_hidden(false)


func tick(actor: Actor, delta: float):
	var enemy := actor as Enemy
	_age += delta
	if _is_rising:
		enemy.pose_progress = 1.0 - _age / sink_seconds
		if _age >= sink_seconds: finished.emit(next_state)
	elif not enemy.is_hidden:
		enemy.pose = pose
		enemy.pose_progress = _age / sink_seconds
		# Where it is dry it is under from the start
		if _age >= sink_seconds or not _is_wet(enemy, enemy.space.cell_at(enemy.global_position)):
			enemy.set_hidden(true)
			_age = 0.0
	elif _age >= under_seconds * enemy.haste(): _come_up(enemy)


func _come_up(enemy: Enemy):
	var target := enemy.find_target()
	if not target or enemy.global_position.distance_to(target.global_position) > notice_distance: return
	var places := _wet_places(enemy, target.global_position)
	if not places: return
	enemy.teleport(places.pick_random(), enemy.layer())
	enemy.face(target.global_position)
	enemy.pose = pose
	enemy.pose_progress = 1.0
	enemy.set_hidden(false)
	_is_rising = true
	_age = 0.0


func _wet_places(enemy: Enemy, point: Vector2) -> Array[Vector2]:
	var space := enemy.space
	var places: Array[Vector2] = []
	for cell in space.cells_in(Rect2(point, Vector2.ZERO).grow(furthest * Space.TILE)):
		var place := space.center_of(cell)
		var distance := place.distance_to(point) / Space.TILE
		if distance < nearest or distance > furthest or not space.has_cell(cell) or not _is_wet(enemy, cell): continue
		if space.bodies_in(Rect2(place - enemy.footprint / 2, enemy.footprint), enemy.layer(), enemy.layer() + enemy.tallness, enemy).is_empty(): places.append(place)
	return places


# A puddle, or floor beside water, at its height
func _is_wet(enemy: Enemy, cell: Vector2i) -> bool:
	var space := enemy.space
	if space.height_at(cell) != enemy.layer(): return false
	if space.ground_at(cell) == Space.Ground.PUDDLE: return true
	return space.ground_at(cell) == Space.Ground.FLOOR and SIDES.any(func(side: Vector2i) -> bool: return space.ground_at(cell + side) == Space.Ground.WATER)
