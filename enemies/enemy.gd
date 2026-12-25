class_name Enemy extends Actor

# Base for enemies. Disappears when it dies, and stays away from edges, water and pits. Its states decide how
# it fights

signal fell(enemy: Enemy) # Defeated, by anything

const TARGET_GROUP = &"enemy_targets" # The player, and things that pass for them
const FOLLOW_DISTANCE = 48.0 # Pixels, placeholder
const PLACE_TRIES = 24
const SHIELD_ARC = 0.5 # How straight from the front a hit has to come, from 0 to 1
const WEAKNESS_DAMAGE = 2 # Placeholder
const SIGHT_STEP = 8.0 # Pixels between checks along a line of sight

@export var hitbox: Hitbox
@export var drops: DropTable # Nothing without one
@export var kind := "" # What quests call it, such as slime
@export var hurt_by: Array[Element.Kind] = [] # Each touch costs it health
@export var flare_reach := 0.0 # Pixels. What its weakness strikes it with bursts out this far, such as fire that lights torches
@export var has_shield := false # Stops hits from the front while it isn't attacking
@export var shield_arc := SHIELD_ARC # How straight from the front such a hit comes. All round below -1
@export var guards_attacking := false # The shield is up while it attacks too, so only a status gets past it
@export var is_armored := false # The sword and thrown things do nothing while it can act
@export var dug_up_status: StatusData # What it suffers when something throws it out of the ground
@export var slip_status: StatusData # What it suffers when it comes down from a jump on ice
@export var turn_seconds := 0.0 # It stands this long before it faces another way. Placeholder
@export var route: PackedVector2Array # Cells from where it starts, walked in a loop by a PatrolState
@export var aloft_height := 0.0 # Pixels it floats higher between its attacks, out of the sword's reach

var pace := 1.0 # Of its speed, set by its states
var pose := &"" # The animation its state wants
var pose_progress := -1.0 # From 0 to 1, or negative to play it by time
var is_hidden := false # Nothing sees or reaches it. Set by set_hidden

var _turning := 0.0 # Seconds it has wanted to face another way


func _ready() -> void:
	super()
	if is_buried: _on_statuses_changed() # Placed under the ground, where it can't hurt


# The closest target it can see, or null
func find_target() -> Body:
	var candidates: Array[Body] = []
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var body := node as Body
		if body.space == space and not body.is_unseen(): candidates.append(body)
	return _closest(candidates)


# Whether it looks towards a body close enough, with nothing in between. The angle is in radians to each side
func sees(body: Body, distance: float, half_angle: float) -> bool:
	var way := body.global_position - global_position
	if way.length() > distance or absf(facing.angle_to(way)) > half_angle or absf(body.layer() - layer()) > LAYER_REACH: return false
	return sight_length(way.normalized(), way.length()) >= way.length()


# Pixels it can see one way, up to a distance. Walls, higher ground and solid objects are in the way
func sight_length(way: Vector2, distance: float) -> float:
	var line := Rect2(global_position, Vector2.ONE).merge(Rect2(global_position + way * distance, Vector2.ONE))
	var in_the_way := space.bodies_in(line, layer(), layer() + tallness, self).filter(func(body: Body) -> bool: return body.is_solid() and body is not Actor)
	var length := 0.0
	while length < distance:
		var point := global_position + way * minf(length + SIGHT_STEP, distance)
		var cell := space.cell_at(point)
		if space.ground_at(cell) == Space.Ground.WALL or space.height_at(cell) > layer() + Space.STEP: break
		if in_the_way.any(func(body: Body) -> bool: return body.bounds().intersects(Rect2(point, Vector2.ONE))): break
		length += SIGHT_STEP
	return minf(length, distance)


# Hidden enemies can't be seen, hit or targeted, and don't hurt
func set_hidden(value: bool):
	is_hidden = value
	can_be_targeted = not value
	visual.visible = not value
	_on_statuses_changed()


# Call when what is_harmless says has changed
func update_harm():
	_on_statuses_changed()


# Whether it floats out of reach now. It comes down to attack, and when it can't act
func is_aloft() -> bool:
	return aloft_height > 0.0 and not pose and can_act()


# Hook: its patrol saw the target
func notice(_target: Body):
	pass


# Hook: whether touching it does no harm for now
func is_harmless() -> bool:
	return is_hidden


# Hook: added to the names of its animations, where it has them, for another look
func look() -> StringName:
	return &""


# Hook: its animation while it can't act. Without one it stands still
func helpless_pose() -> StringName:
	return &""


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
		if space.ground_at(cell) in [Space.Ground.PIT, Space.Ground.WALL] or space.ground_at(cell) == Space.Ground.WATER and not swims: return false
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


func _decide(delta: float):
	super(delta)
	if is_aloft(): hurtbox.elevation = elevation # Else it counts as at the ground below


func _hover_height() -> float:
	return super() + (aloft_height if is_aloft() else 0.0)


func _act(delta: float):
	hitbox.elevation = elevation if is_aloft() else layer()
	match _mood():
		StatusData.Mood.NONE:
			var before := facing
			super(delta)
			if turn_seconds > 0.0: _turn_slowly(before, delta)
		StatusData.Mood.FRIENDLY: _follow(find_target())


func _walk_velocity(delta: float) -> Vector2:
	return super(delta) * pace


func _on_hit(attack: AttackData, away: Vector2, element: Element.Kind):
	if _blocks(attack, away, element): _deflect(attack, away)
	else: super(attack, away, element)


# Hook: whether a hit does nothing. With its shield up, only spells and hits from the side or behind get through
func _blocks(_attack: AttackData, away: Vector2, element: Element.Kind) -> bool:
	if is_armored and can_act() and element == Element.Kind.NONE: return true
	return has_shield and (guards_attacking or not pose) and can_act() and element == Element.Kind.NONE and away.dot(facing) < -shield_arc


# Hook: what a blocked hit does instead
func _deflect(attack: AttackData, away: Vector2):
	push(away * attack.knockback / 2.0)
	Sound.play(&"clang")


# Stands and keeps facing the old way until it has wanted the new one long enough
func _turn_slowly(before: Vector2, delta: float):
	if facing == before:
		_turning = 0.0
		return
	_turning += delta
	if _turning >= turn_seconds: _turning = 0.0
	else:
		facing = before
		direction = Vector2.ZERO


func _on_dug_up():
	if dug_up_status: add_status(dug_up_status)


func _land():
	var fell_from := _peak - elevation
	super()
	if not slip_status or fell_from <= Space.STEP or not _is_on_ice(): return
	add_status(slip_status)
	_walking = Vector2.ZERO # It lies where it came down instead of sliding on
	direction = Vector2.ZERO


# Any part of it, since it is large and a path of ice is narrow
func _is_on_ice() -> bool:
	return space.cells_in(bounds()).any(func(cell: Vector2i) -> bool: return space.ground_at(cell) == Space.Ground.ICE and absf(space.height_at(cell) - elevation) < 1.0)


# Gives an element to everything around it that can't act for itself, such as torches
func burst(element: Element.Kind, reach: float):
	for body in space.bodies.duplicate():
		if body != self and body is not Actor and body.is_reachable() and body.global_position.distance_to(global_position) <= reach: body.touch(element)


func _on_touched(element: Element.Kind):
	if element not in hurt_by: return
	hurt(WEAKNESS_DAMAGE)
	if flare_reach > 0.0: burst(element, flare_reach)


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
	var is_dangerous := can_act() and _mood() != StatusData.Mood.FRIENDLY and not is_harmless()
	if is_hidden: hurtbox.is_dodging = true
	if hitbox.is_active != is_dangerous: hitbox.is_active = is_dangerous


func _fears(step: Vector2) -> bool:
	if is_pushed() or not is_grounded or not can_act(): return false
	var cell := space.cell_at(global_position + step)
	if space.bridge_height(cell) == elevation: return false
	if space.ground_at(cell) == Space.Ground.WATER: return not swims
	if space.ground_at(cell) == Space.Ground.PIT: return true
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
