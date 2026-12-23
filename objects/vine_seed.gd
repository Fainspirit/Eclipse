extends Seed

# Grows up the cliff or pillar to the north, which can then be climbed

var _cell: Vector2i
var _pillar: Body # Null when it grows on a cliff


func _grow() -> bool:
	_cell = space.cell_at(global_position) + Vector2i.UP
	_pillar = _find_pillar()
	if _pillar: _pillar.has_vines = true
	elif space.ground_at(_cell) == Space.Ground.WALL or space.height_at(_cell) <= elevation + Space.STEP: return false
	else: space.set_vine(_cell, true)
	return true


func _is_growth_there() -> bool:
	return space.can_climb(_cell) or (is_instance_valid(_pillar) and _pillar.has_vines)


func _wither():
	if space.can_climb(_cell): space.set_vine(_cell, false)
	if is_instance_valid(_pillar): _pillar.has_vines = false


func _find_pillar() -> Body:
	for body in space.bodies:
		if body.can_hold_vines and space.cell_at(body.global_position) == _cell: return body
	return null
