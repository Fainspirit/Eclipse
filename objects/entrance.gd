class_name Entrance extends Body

# A way to another room, such as a door, a cave mouth or stairs. Whoever may leave rooms uses it by
# walking against the wall it is in, or by stepping on it when it is in the floor. It only reports
# that; the world brings them to the entrance it leads to

signal entered(entrance: Entrance)

const TOUCH = 3.0 # Pixels from the wall that still count
const REACH = 8.0 # Pixels from the middle of one in the floor

@export var leads_to := "" # Path of the other entrance, below the world
@export var way_in := Vector2.UP # Zero for one in the floor


# Where someone comes out of it
func way_out_place() -> Vector2:
	return global_position if way_in else global_position + Vector2.DOWN * Space.TILE


func _decide(_delta: float):
	for body in space.bodies_in(bounds(), elevation - 1.0, elevation + 1.0, self):
		if body is Actor and body.can_leave_room and body.is_grounded and _is_going_in(body):
			entered.emit(self)
			return


func _is_going_in(actor: Actor) -> bool:
	if not way_in: return actor.global_position.distance_to(global_position) < REACH
	var gap := (Space.TILE - actor.footprint.y) / 2.0 - (actor.global_position - global_position).dot(way_in)
	return gap < TOUCH and actor.facing.dot(way_in) > 0.9


# It belongs to the wall
func can_be_lifted() -> bool:
	return false
