class_name WorldLayout extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# Where the rooms of a world lie and which of their plots lead to the next room. All rooms have
# the same size and lie in one grid. A region with obstacles is entered through one plot, which
# only leads on to the north, through its lock. Regions inside lie apart from the others, and entrances lead there

const PLOTS = Vector2i(3, 2) # In each room
const FREE_PER_PLOT = 2 # Locations without a lock
const TRIES = 200
const APART = 12 # Rooms to the right. Leaves space for what grows to the left
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const NO_PLOT = Vector2i(-1, -1)

var spots: Array[Spot] = []

var _taken: Dictionary[Vector2i, Spot] = {}


# Regions need `room_count`, `is_locked`, `is_inside` and `group`, which `from` names: regions with no lock
# between them lie anywhere beside each other. Null when it found no way
static func find(regions: Array[Dictionary], random: GeneratorRandom) -> WorldLayout:
	for i in TRIES:
		var layout := WorldLayout.new()
		if layout._place_all(regions, random): return layout
	return null


func spots_of(region: String) -> Array[Spot]:
	return spots.filter(func(spot: Spot) -> bool: return spot.region == region)


func _place_all(regions: Array[Dictionary], random: GeneratorRandom) -> bool:
	for region in regions:
		for i in region.room_count:
			var spot := Spot.new()
			spot.region = region.name
			var is_locked: bool = region.is_locked and i == 0
			spot.group = region.group
			var beside := spots_of(region.name)
			if i == 0: beside = spots.filter(func(other: Spot) -> bool: return other.group == region.from)
			if not spots: _add(spot, Vector2i.ZERO)
			elif region.is_inside and i == 0: _place_apart(spot, random)
			elif not _place_beside(beside, spot, is_locked, random): return false
	for spot in spots:
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var other: Spot = _taken.get(spot.cell + side)
			if other and other.region == spot.region and not spot.leads(side): _link(spot, other, side, false, random)
	return true


# Prefers places with much room around them, so later regions still fit
func _place_beside(others: Array[Spot], spot: Spot, is_locked: bool, random: GeneratorRandom) -> bool:
	var best: Array = []
	var most := -1
	for other: Spot in others:
		for side in SIDES:
			var cell := other.cell + side
			if _taken.has(cell) or is_locked and side == Vector2i.DOWN or not _plots_for(other, spot, side, is_locked): continue
			var free := SIDES.filter(func(next: Vector2i) -> bool: return not _taken.has(cell + next)).size()
			if free > most: best = []
			if free >= most: best.append([other, side])
			most = maxi(most, free)
	if not best: return false
	var choice: Array = random.pick(best)
	_add(spot, choice[0].cell + choice[1])
	_link(choice[0], spot, choice[1], is_locked, random)
	return true


# Past everything so far, with a room of nothing between them. Entered at the bottom
func _place_apart(spot: Spot, random: GeneratorRandom):
	var right := 0
	for cell in _taken: right = maxi(right, cell.x)
	_add(spot, Vector2i(right + APART, 0))
	spot.entry = Vector2i(random.below(PLOTS.x), PLOTS.y - 1)


func _add(spot: Spot, cell: Vector2i):
	spot.cell = cell
	spots.append(spot)
	_taken[cell] = spot


func _link(from: Spot, to: Spot, side: Vector2i, is_locked: bool, random: GeneratorRandom):
	var plots := _plots_for(from, to, side, is_locked)
	if not plots: return
	var plot: Vector2i = random.pick(plots)
	var beyond := _across(plot, side)
	if is_locked: to.entry = beyond
	from.open(plot, side)
	to.open(beyond, -side)


# Those of `from` that can lead to `to`. A locked room is entered at the bottom, and no way leads
# past a lock
func _plots_for(from: Spot, to: Spot, side: Vector2i, is_locked: bool) -> Array[Vector2i]:
	var plots: Array[Vector2i] = []
	for i in PLOTS.y if side.x else PLOTS.x:
		var plot := Vector2i(PLOTS.x - 1 if side.x > 0 else 0, i) if side.x else Vector2i(i, PLOTS.y - 1 if side.y > 0 else 0)
		var beyond := _across(plot, side)
		if plot == from.entry or beyond == to.entry or is_locked and beyond.y != PLOTS.y - 1: continue
		plots.append(plot)
	return plots


# The plot of the next room on the other side of the edge
func _across(plot: Vector2i, side: Vector2i) -> Vector2i:
	return Vector2i(PLOTS.x - 1 - plot.x, plot.y) if side.x else Vector2i(plot.x, PLOTS.y - 1 - plot.y)


# One room
class Spot:
	var region: String
	var group: String
	var cell: Vector2i # Rooms from the first one
	var entry := NO_PLOT # Where the way in is locked
	var openings: Dictionary[Vector2i, Array] = {} # Sides of each plot that lead to other rooms


	func open(plot: Vector2i, side: Vector2i):
		openings.get_or_add(plot, []).append(side)


	func leads(side: Vector2i) -> bool:
		return openings.values().any(func(sides: Array) -> bool: return side in sides)


	func opens(plot: Vector2i, side: Vector2i) -> bool:
		return side in openings.get(plot, [])
