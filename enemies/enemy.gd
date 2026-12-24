class_name Enemy extends Actor

# Base for enemies. Disappears when it dies, and stays away from edges, water and pits. Its states decide how
# it fights

signal fell(enemy: Enemy) # Defeated, by anything

const TARGET_GROUP = &"enemy_targets" # The player, and things that pass for them
const FOLLOW_DISTANCE = 48.0 # Pixels, placeholder
const PLACE_TRIES = 24
const SHIELD_ARC = 0.5 # How straight from the front a hit has to come, from 0 to 1
const WEAKNESS_DAMAGE = 2 # Placeholder

@export var hitbox: Hitbox
@export var drops: DropTable # Nothing without one
@export var kind := "" # What quests call it, such as slime
@export var hurt_by: Array[Element.Kind] = [] # Each touch costs it health
@export var has_shield := false # Stops hits from the front while it isn't attacking

var pace := 1.0 # Of its speed, set by its states
var pose := &"" # The animation its state wants
var pose_progress := -1.0 # From 0 to 1, or negative to play it by time


# The closest target it can see, or null
func find_target() -> Body:
	var candidates: Array[Body] = []
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var body := node as Body
		if body.space == space and not body.is_unseen(): candidates.append(body)
	return _closest(candidates)


# Factor for its pauses and warnings
func haste() -> float:
	return 1.0


func wake():
	pass


func face(point: Vector2):
	var way := global_position.direction_to(point)
	if absf(way.x) > absf(way.y): facing = Vector2(signf(way.x), 0)
	elif way.y: facing = Vector2(0, signf(way.y))


# Shots at the target, evenly spread. A shifted volley fills the gaps of the one before
func fire(shot: ShotData, count: int, spread: float, is_shifted := false):
	Sound.play(&"shot")
	var target := find_target()
	var middle := global_position.direction_to(target.global_position).angle() if target else facing.angle()
	var step := spread / count if spread >= TAU else spread / maxi(1, count - 1)
	var first := middle - (spread / 2.0 if count > 1 else 0.0) + (step / 2.0 if is_shifted and spread >= TAU else 0.0)
	for i in count: space.add_child(EnemyShot.new(shot, space, global_position, layer(), Vector2.from_angle(first + step * i)))


# Whether a step, also in the air, stays over ground as high as below it
func is_safe_ahead(step: Vector2) -> bool:
	for cell in space.cells_in(Rect2(bounds().position + step, bounds().size)):
		if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT, Space.Ground.WALL]: return false
		if absf(space.height_at(cell) - _surface_height) > Space.STEP: return false
	return true


# The middle of a free tile at its own height, some tiles from a point. INF when it finds none
func find_place_near(point: Vector2, nearest: float, furthest: float) -> Vector2:
	for i in PLACE_TRIES:
		var place := space.center_of(space.cell_at(point + Vector2.from_angle(randf() * TAU) * randf_range(nearest, furthest) * Space.TILE))
		var area := Rect2(place - footprint / 2, footprint)
		if not space.cells_in(area).all(func(cell: Vector2i) -> bool: return space.has_cell(cell) and space.ground_at(cell) == Space.Ground.FLOOR and space.height_at(cell) == layer()): continue
		if space.bodies_in(area, layer(), layer() + tallness, self).is_empty(): return place
	return Vector2.INF


func _act(delta: float):
	hitbox.elevation = layer()
	match _mood():
		StatusData.Mood.NONE: super(delta)
		StatusData.Mood.FRIENDLY: _follow(find_target())


func _walk_velocity(delta: float) -> Vector2:
	return super(delta) * pace


# With its shield up, only spells and hits from the side or behind get through
func _on_hit(attack: AttackData, away: Vector2, element: Element.Kind):
	if has_shield and not pose and can_act() and element == Element.Kind.NONE and away.dot(facing) < -SHIELD_ARC:
		push(away * attack.knockback / 2.0)
		Sound.play(&"clang")
	else: super(attack, away, element)


func _on_touched(element: Element.Kind):
	if element in hurt_by: hurt(WEAKNESS_DAMAGE)


func _mood() -> StatusData.Mood:
	for status in _statuses:
		if status.mood != StatusData.Mood.NONE: return status.mood
	return StatusData.Mood.NONE


func _follow(body: Body):
	direction = Vector2.ZERO
	if not body or global_position.distance_to(body.global_position) < FOLLOW_DISTANCE: return
	direction = global_position.direction_to(body.global_position)


func _closest(candidates: Array[Body]) -> Body:
	var best: Body = null
	for body in candidates:
		if not best or global_position.distance_to(body.global_position) < global_position.distance_to(best.global_position): best = body
	return best


func _on_statuses_changed():
	super()
	var is_dangerous := can_act() and _mood() != StatusData.Mood.FRIENDLY
	if hitbox.is_active != is_dangerous: hitbox.is_active = is_dangerous


func _fears(step: Vector2) -> bool:
	if is_pushed() or not is_grounded or not can_act(): return false
	var cell := space.cell_at(global_position + step)
	if space.bridge_height(cell) == elevation: return false
	if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]: return true
	return space.height_at(cell) < elevation - Space.STEP - (Space.TILE if space.ground_at(cell) == Space.Ground.STAIRS else 0)


func _on_sank(cell: Vector2i):
	if weight() == Weight.HEAVY: super(cell)
	else:
		fell.emit(self)
		queue_free()


func _on_died():
	fell.emit(self)
	Sound.play(_death_sound())
	visual.leave_behind("die")
	if drops: _leave(drops.pick(randf()))
	queue_free()


func _death_sound() -> StringName:
	return &"defeat"


# Null without a scene
func _leave(scene: PackedScene) -> Pickup:
	if not scene: return null
	var pickup: Pickup = scene.instantiate()
	pickup.position = global_position - space.global_position
	space.admit(pickup, elevation)
	pickup.pop_out()
	return pickup
