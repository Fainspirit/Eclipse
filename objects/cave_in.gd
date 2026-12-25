class_name CaveIn extends Body

# A collapsed passage that a blast only clears from one side. From any other it settles, and no blast helps until she
# has been out of the room

@export var safe_side := Vector2.LEFT # Where she has to stand, seen from here

var is_packed := false: set = _set_packed


# She comes back into the room
func appear():
	is_packed = false
	super()


func _on_touched(element: Element.Kind):
	if element != Element.Kind.BLAST or is_packed: return
	for body in space.bodies:
		if body is not Player: continue
		if safe_side.dot(body.global_position - global_position) > footprint.x / 2.0: _break()
		else:
			is_packed = true
			Sound.play(&"quake")
		return


# It belongs to the wall
func can_be_lifted() -> bool:
	return false


func _set_packed(value: bool):
	is_packed = value
	if visual: visual.first_animation = "packed" if is_packed else "idle"
