class_name ChannelSlab extends ChannelPiece

# A loose slab with a piece of channel on it. Pushed or carried onto a hole it drops in, lies flush and conducts.
# The pick up button takes it out again. It goes home when it falls somewhere, so nothing is ever lost

const SNAP = 12.0 # Pixels from the middle of a hole at most

var is_laid := false


func conducts() -> bool:
	return is_laid and super()


func is_usable() -> bool:
	return is_laid


func be_used(player: Body, _dialog: Control):
	unlay()
	player.pick_up(self)
	Sound.play(&"pick_up")


# Into the hole it is on
func lay(hole: ChannelPiece):
	teleport(hole.global_position, hole.elevation)
	_set_laid(true)


func unlay():
	if is_laid: _set_laid(false)


func go_home():
	unlay()
	super()


func reset():
	if is_carried():
		_carrier.carrying = null
		_carrier = null
	stopped = null
	fed = null
	go_home()
	_changed()


# Only where it was put matters, and only in a hole
func to_data() -> Dictionary:
	if not is_laid or space.cell_at(global_position) == _home_cell(): return {}
	var cell := space.cell_at(global_position)
	return {"cell": [cell.x, cell.y]}


func load_data(data: Dictionary):
	if not data.has("cell"): return
	var cell := Vector2i(int(data.cell[0]), int(data.cell[1]))
	teleport(space.center_of(cell), space.height_at(cell))
	_set_laid(true)


# The hole in a cell that nothing fills, or null
func free_hole(cell: Vector2i) -> ChannelPiece:
	var found: ChannelPiece = null
	for body in space.bodies:
		var piece := body as ChannelPiece
		if not piece or piece == self or space.cell_at(piece.global_position) != cell: continue
		if piece is ChannelSlab and piece.is_laid: return null
		if piece.is_hole: found = piece
	return found


func _decide(delta: float):
	super(delta)
	if is_laid or is_carried() or not is_grounded or is_pushed() or _nudge != Vector2.ZERO: return
	var hole := free_hole(space.cell_at(global_position))
	if hole and absf(hole.elevation - elevation) < 1.0 and hole.global_position.distance_to(global_position) <= SNAP:
		lay(hole)
		Sound.play(&"push")


# Fixed while laid, so it stays when she leaves the room and nothing knocks it out
func _set_laid(value: bool):
	is_laid = value
	is_fixed = value
	is_always_solid = not value
	if value: rise_speed = 0.0
	if visual: visual.is_flat = value
	_changed()
