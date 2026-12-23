class_name Enemy extends Actor

# Base for enemies. Disappears when it dies, and stays away from edges, water and pits

const TARGET_GROUP = &"enemy_targets" # The player, and things that pass for them
const FOLLOW_DISTANCE = 48.0 # Pixels, placeholder

@export var hitbox: Hitbox
@export var drops: DropTable # Nothing without one


# The closest target it can see, or null
func find_target() -> Body:
	var candidates: Array[Body] = []
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var body := node as Body
		if body.space == space and not body.is_unseen(): candidates.append(body)
	return _closest(candidates)


func _act(delta: float):
	hitbox.elevation = layer()
	match _mood():
		StatusData.Mood.NONE: super(delta)
		StatusData.Mood.FRIENDLY: _follow(find_target())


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
	else: queue_free()


func _on_died():
	visual.leave_behind("die")
	if drops: _leave(drops.pick(randf()))
	queue_free()


func _leave(scene: PackedScene):
	if not scene: return
	var pickup: Pickup = scene.instantiate()
	pickup.position = global_position - space.global_position
	space.admit(pickup, elevation)
	pickup.pop_out()
