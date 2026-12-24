class_name ChannelNet extends Node

# Spreads what flows through the channel pieces of one space. Works it out anew only when a piece says something changed

const NAME = "ChannelNet"
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT] # In the order of the sides

var space: Space

var _is_marked := true


# The one of a space, made when first asked for
static func of(a_space: Space) -> ChannelNet:
	var net := a_space.get_node_or_null(NAME) as ChannelNet
	if net: return net
	net = ChannelNet.new()
	net.name = NAME
	net.space = a_space
	net.process_physics_priority = -1 # Before anything that follows the ends
	a_space.touched_ground.connect(net._on_touched_ground)
	a_space.add_child(net)
	return net


func mark():
	_is_marked = true


func pieces() -> Array[ChannelPiece]:
	var found: Array[ChannelPiece] = []
	for body in space.bodies:
		if body is ChannelPiece and not body.is_queued_for_deletion(): found.append(body)
	return found


# Which piece holds what, as things are now. Changes nothing
func flows() -> Dictionary[ChannelPiece, Flow]:
	var cells: Dictionary[Vector2i, ChannelPiece] = {}
	for piece in pieces(): if piece.conducts(): cells[space.cell_at(piece.global_position)] = piece
	var held: Dictionary[ChannelPiece, Flow] = {}
	for flow in Flow.all():
		var reached: Array[Vector2i] = []
		for cell in cells:
			var piece := cells[cell]
			if not held.has(piece) and piece.takes(flow) and piece.gives(flow):
				held[piece] = flow
				reached.append(cell)
		var next := 0
		while next < reached.size():
			var cell := reached[next]
			next += 1
			for side in 4:
				if not cells[cell].mask() & (1 << side): continue
				var other: ChannelPiece = cells.get(cell + STEPS[side])
				if not other or held.has(other) or not other.takes(flow): continue
				if not other.mask() & (1 << (side + 2) % 4) or absf(other.elevation - cells[cell].elevation) >= 1.0: continue
				held[other] = flow
				reached.append(cell + STEPS[side])
	return held


func solve():
	_is_marked = false
	var held := flows()
	var all := pieces()
	for piece in all:
		var flow: Flow = held.get(piece)
		var has_arrived := flow != null and piece.holds != flow
		piece.holds = flow
		piece.is_on = flow != null
		if has_arrived: _touch(piece)
		if piece.is_hole and piece.visual:
			piece.visual.visible = not all.any(func(other: ChannelPiece) -> bool: return other is ChannelSlab and other.is_laid and other.global_position.distance_to(piece.global_position) < 1.0)


func _physics_process(_delta: float) -> void:
	if _is_marked: solve()
	for piece in pieces(): if piece.holds and piece.holds.keeps_touching: _touch(piece)


func _touch(piece: ChannelPiece):
	var cell := space.cell_at(piece.global_position)
	for body in space.bodies.duplicate():
		if body is not ChannelPiece and space.cell_at(body.global_position) == cell and absf(body.elevation - piece.elevation) < Body.LAYER_REACH: body.touch(piece.holds.element)


func _on_touched_ground(cell: Vector2i, element: Element.Kind):
	for piece in pieces(): if space.cell_at(piece.global_position) == cell: piece.take_element(element)
