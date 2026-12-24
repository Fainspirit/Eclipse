extends RefCounted

# STATIC generation: helps to make the drawn dungeons. Never runs in the game.
#
# Walks through every state the channel pieces of one space can be in, with the flow rules of the game itself. A move is
# one hit of a lever (or one change of any trigger that moves or feeds a piece), one turn or slide of a piece by hand or
# sword, or taking a slab out of a hole or putting one in. It doesn't ask whether she can get there, and leaves spells out

const LIMIT = 100000 # States

var states: Array[PackedInt32Array] = [] # Every one that can be reached from the start, which is the first
var moves_of: Array = [] # Of each state: [state it leads to, what she does]
var solved: Array[int] = []
var is_complete := true # Else it gave up at the limit

var _net: ChannelNet
var _movers: Array[ChannelPiece] = [] # Turn or slide
var _slabs: Array[ChannelSlab] = []
var _holes: Array[ChannelPiece] = []
var _levers: Array[Trigger] = [] # Triggers she can change, not pieces
var _ends: Array[ChannelPiece] = [] # Pieces that move or feed others
var _on: Dictionary[String, bool] = {} # Goal: piece name to whether it has flow
var _index := {}
var _away := {} # Where slabs that are in no hole stay


func _init(net: ChannelNet) -> void:
	_net = net
	var pieces := net.pieces()
	pieces.sort_custom(func(one: ChannelPiece, other: ChannelPiece) -> bool: return String(one.name) < String(other.name))
	for piece in pieces:
		if piece is ChannelSlab: _slabs.append(piece)
		elif piece.is_hole: _holes.append(piece)
		if piece.moves(): _movers.append(piece)
		for trigger: Trigger in piece.moved_by + piece.fed_by:
			var list: Array = _ends if trigger is ChannelPiece else _levers
			if trigger not in list: list.append(trigger)
	for slab in _slabs: _away[slab] = slab.global_position


# Which pieces must have flow, such as ["Lamp", "!Other"]. All ends without one
func search(goal: Array = []):
	_on.clear()
	for wanted: String in goal: _on[wanted.trim_prefix("!")] = not wanted.begins_with("!")
	if not goal: for piece in _net.pieces(): if piece.is_end: _on[String(piece.name)] = true
	_add(_start())
	var next := 0
	while next < states.size():
		var state := states[next]
		var moves := []
		if _is_goal(_apply(state)): solved.append(next)
		for move in _moves(state):
			var found := _add(_settle(state, move[0]))
			if found < 0: is_complete = false
			elif found != next: moves.append([found, move[1]])
		moves_of.append(moves)
		next += 1


# Fewest moves from the start to a solution, as what she does. Empty when the start is one, [null] without a way
func shortest() -> Array:
	if solved.is_empty(): return [null]
	var from := {0: [-1, ""]}
	var queue := [0]
	for state: int in queue:
		if state in solved:
			var path := []
			while state != 0:
				path.push_front(from[state][1])
				state = from[state][0]
			return path
		for move: Array in moves_of[state]:
			if from.has(move[0]): continue
			from[move[0]] = [state, move[1]]
			queue.append(move[0])
	return [null]


# How many states can't get to any of these
func count_without_way_to(goals: Array) -> int:
	var back := {}
	for state in moves_of.size(): for move: Array in moves_of[state]: back.get_or_add(move[0], []).append(state)
	var found := {}
	var queue := goals.duplicate()
	for state: int in queue: found[state] = true
	for state: int in queue:
		for other: int in back.get(state, []):
			if found.has(other): continue
			found[other] = true
			queue.append(other)
	return states.size() - found.size()


# States with no move at all
func count_stuck() -> int:
	return moves_of.filter(func(moves: Array) -> bool: return moves.is_empty()).size()


# What differs between pieces and levers, in words
func describe(index: int) -> String:
	var state := states[index]
	var parts := PackedStringArray()
	var at := 0
	for piece in _movers:
		if state[at]: parts.append("%s turned %d" % [piece.name, state[at]])
		if state[at + 1]: parts.append("%s at place %d" % [piece.name, state[at + 1]])
		at += 3
	for slab in _slabs:
		parts.append("%s %s" % [slab.name, "out" if state[at] < 0 else "in " + _holes[state[at]].name])
		at += 1
	for lever in _levers:
		if state[at]: parts.append("%s on" % lever.name)
		at += 1
	return ", ".join(parts) if parts else "as at the start"


func _start() -> PackedInt32Array:
	var state := PackedInt32Array()
	for piece in _movers: state.append_array([piece.turns % _period(piece), piece.place, piece.direction() if piece.back_and_forth else 1])
	for slab in _slabs:
		var hole := -1
		for i in _holes.size(): if _holes[i].global_position.distance_to(slab.global_position) < 1.0: hole = i
		state.append(hole)
	for lever in _levers: state.append(int(lever.is_on))
	return state


func _add(state: PackedInt32Array) -> int:
	if _index.has(state): return _index[state]
	if states.size() >= LIMIT: return -1
	_index[state] = states.size()
	states.append(state)
	return states.size() - 1


# Quarter turns after which it looks the same again
func _period(piece: ChannelPiece) -> int:
	if piece.turn_way == 0: return 1
	var turns := piece.turns
	var masks := []
	for i in 4:
		piece.turns = i
		masks.append(piece.mask())
	piece.turns = turns
	if masks[0] != masks[2]: return 4
	return 2 if masks[0] != masks[1] else 1


# Puts the pieces into a state, and returns who holds what
func _apply(state: PackedInt32Array) -> Dictionary[ChannelPiece, Flow]:
	var at := 0
	for piece in _movers:
		piece.set_state(state[at], state[at + 1], state[at + 2])
		at += 3
	for slab in _slabs:
		if state[at] < 0:
			slab.unlay()
			slab.global_position = _away[slab]
		else: slab.lay(_holes[state[at]])
		at += 1
	for lever in _levers:
		lever.is_on = state[at] == 1
		at += 1
	var held := _net.flows()
	for piece in _ends: piece.is_on = held.has(piece)
	return _net.flows()


# Each: what changes (a mover or lever to act, or a slab and a hole) and what she does
func _moves(state: PackedInt32Array) -> Array:
	var moves := []
	var slabs_at := _movers.size() * 3
	var levers_at := slabs_at + _slabs.size()
	for piece in _movers:
		if piece.by_hand or piece.by_sword: moves.append([{"act": [piece]}, "%s %s" % ["turn" if piece.turn_way else "slide", piece.name]])
	for i in _levers.size():
		var lever := _levers[i]
		if lever.get(&"stays_on") and state[levers_at + i]: continue
		var moved := _movers.filter(func(piece: ChannelPiece) -> bool: return lever in piece.moved_by)
		moves.append([{"lever": levers_at + i, "act": moved}, "change " + lever.name])
	for i in _slabs.size():
		if state[slabs_at + i] >= 0:
			moves.append([{"slab": slabs_at + i, "hole": -1}, "take %s out" % _slabs[i].name])
			continue
		for hole in _holes.size():
			if Array(state.slice(slabs_at, levers_at)).has(hole): continue
			moves.append([{"slab": slabs_at + i, "hole": hole}, "put %s into %s" % [_slabs[i].name, _holes[hole].name]])
	return moves


# The state after a move, with whatever ends move in turn
func _settle(state: PackedInt32Array, move: Dictionary) -> PackedInt32Array:
	var next := state.duplicate()
	var before := _apply(state)
	if move.has("slab"): next[move.slab] = move.hole
	if move.has("lever"): next[move.lever] = 1 - next[move.lever]
	for piece: ChannelPiece in move.get("act", []): _step(next, piece)
	for i in 8:
		var after := _apply(next)
		var changed := _ends.filter(func(end: ChannelPiece) -> bool: return before.has(end) != after.has(end))
		if not changed: break
		for end: ChannelPiece in changed: for piece in _movers: if end in piece.moved_by: _step(next, piece)
		before = after
	return next


func _step(state: PackedInt32Array, piece: ChannelPiece):
	var at := _movers.find(piece) * 3
	if piece.turn_way: state[at] = posmod(state[at] + piece.turn_way, _period(piece))
	if piece.track.is_empty(): return
	var last := piece.track.size()
	if not piece.back_and_forth:
		state[at + 1] = (state[at + 1] + 1) % (last + 1)
		return
	if state[at + 1] + state[at + 2] < 0 or state[at + 1] + state[at + 2] > last: state[at + 2] = -state[at + 2]
	state[at + 1] += state[at + 2]
	if state[at + 1] == 0 or state[at + 1] == last: state[at + 2] = 1 if state[at + 1] == 0 else -1


func _is_goal(held: Dictionary[ChannelPiece, Flow]) -> bool:
	var names := held.keys().map(func(piece: ChannelPiece) -> String: return String(piece.name))
	return _on.keys().all(func(wanted: String) -> bool: return names.has(wanted) == _on[wanted])
