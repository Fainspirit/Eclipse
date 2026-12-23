class_name Enemy extends Actor

# Base for enemies. Disappears when it dies, and stays away from edges, water and pits

const TARGET_GROUP = &"enemy_targets" # The player, and things that pass for them
const FOLLOW_DISTANCE = 48.0 # Pixels, placeholder
const PLAYER_LAYER = 4 # Bit value of "player_attacks": hurts enemies
const ENEMY_LAYER = 8 # Bit value of "enemy_attacks": hurts the player

@export var hitbox: Hitbox


# The closest target it can see, or null
func find_target() -> Body:
	var candidates: Array[Body] = []
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		var body := node as Body
		if body.space == space and not body.is_unseen(): candidates.append(body)
	return _closest(candidates)


func _act(delta: float):
	hitbox.elevation = elevation
	match _mood():
		StatusData.Mood.NONE: super(delta)
		StatusData.Mood.FRIENDLY: _walk_relative_to(find_target(), 1.0, FOLLOW_DISTANCE)
		StatusData.Mood.AFRAID: _walk_relative_to(find_target(), -1.0, 0.0)
		StatusData.Mood.ANGRY: _walk_relative_to(_closest_enemy(), 1.0, 0.0)


func _mood() -> StatusData.Mood:
	for status in _statuses:
		if status.mood != StatusData.Mood.NONE: return status.mood
	return StatusData.Mood.NONE


func _walk_relative_to(body: Body, way: float, stop_distance: float):
	direction = Vector2.ZERO
	if not body or global_position.distance_to(body.global_position) < stop_distance: return
	direction = global_position.direction_to(body.global_position) * way


func _closest_enemy() -> Body:
	var enemies: Array[Body] = []
	for body in space.bodies:
		if body is Enemy and body != self: enemies.append(body)
	return _closest(enemies)


func _closest(candidates: Array[Body]) -> Body:
	var best: Body = null
	for body in candidates:
		if not best or global_position.distance_to(body.global_position) < global_position.distance_to(best.global_position): best = body
	return best


func _on_statuses_changed():
	var is_dangerous := can_act() and _mood() != StatusData.Mood.FRIENDLY
	if hitbox.is_active != is_dangerous: hitbox.is_active = is_dangerous
	hitbox.collision_layer = ENEMY_LAYER | PLAYER_LAYER if _mood() == StatusData.Mood.ANGRY else ENEMY_LAYER


func _fears(step: Vector2) -> bool:
	if is_pushed() or not is_grounded or not can_act(): return false
	var cell := space.cell_at(global_position + step)
	if space.bridge_height(cell) == elevation: return false
	if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]: return true
	return space.height_at(cell) < elevation - Space.STEP - (Space.TILE if space.ground_at(cell) == Space.Ground.STAIRS else 0)


func _on_sank(cell: Vector2i):
	if weight() == Weight.HEAVY: super(cell)
	else: _on_died()


func _on_died():
	visual.leave_behind("die")
	queue_free()
