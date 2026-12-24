class_name WorldBuilder extends RefCounted

# Makes the rooms of a generated world from its plan. A room is a grid of plots, each with an
# open area in the south; a location with obstacles lies in a vault north of it, behind one lock
# per obstacle. The same plan always gives the same rooms. What there is to build with comes from
# the files in data/

const VERSION = 3 # Raise it when plans give other rooms than before. Saves then only keep the player
const FOLDER = "res://world/generator/data"
const ART = "res://assets/art"
const BURIED = "buried_treasure" # Needs no lock: the location itself is under the ground
const BURIED_SCENE = "placeholder_golden_scale"
const DEFAULT_SCENE = "placeholder_pedestal"
const PLOT = Vector2i(18, 26) # Cells
const AREA_LEFT = 1 # Columns of the open area and the vault
const AREA_WIDTH = 16
const AREA_TOP = 2 # Rows from the top of the plot, without a vault
const AREA_BOTTOM = 24 # The first row of the wall below
const WAY_NORTH = Vector2i(13, 4) # First column and width of the way to the next plot
const WAY_EAST = Vector2i(20, 3) # First row and width
const LOCK_EXIT = Vector2i(5, 2) # First column and width of the way on behind the lock of a region
const CHAMBER = ["##......##", "##......##"] # Holds the location
const CHAMBER_CELL = Vector2i(4, 1)
const BETWEEN = ".........." # Below the chamber and every lock
const NEXT_PER_ROOM = 2 # Locked regions that fit beside one room, on average
const START_SPACE = Vector2i(3, 3)
const BOSS_SPACE = Vector2i(3, 3)
const DEFAULT_BOSS = "placeholder_slime_king"
const TRIES = 30 # To find a place for something
const PIECES = 5 # Of terrain tried in each plot, placeholder
const MOST_ENEMIES = 3 # In each plot, placeholder
const CRATE_PERCENT = 40 # Of plots, placeholder
const TORCHES = 3 # In each plot of a dark room, placeholder
const LIT = {"is_on": true, "glow": Torch.LIGHT}
const LOOP_PERCENT = 40 # Of the plots that need no more way between them, placeholder

var rooms: Array[RoomBlueprint] = []
var start := Vector2.ZERO # Pixels
var places: Dictionary[int, NodePath] = {} # Of each location, from the world

var _locks: Dictionary = _read("locks")
var _terrain: Dictionary = _read("terrain")
var _biomes := _by_name(_read("biomes"))
var _areas := _by_name(_read("areas"))
var _scenes: Dictionary[String, String] = {} # Of each kind of location
var _guarded_kinds: Array[String] = [] # Kinds of locations that a boss guards
var _random: GeneratorRandom
var _plan: Dictionary
var _start_plot: Vector2i


# The one that knows how to make the rooms of a plan. Null when they are scenes made by hand
static func for_plan(plan: Dictionary) -> WorldBuilder:
	if not can_build(plan): return null
	return MapBuilder.new() if plan.has("map") else WorldBuilder.new()


# Whether its rooms aren't scenes made by hand
static func can_build(plan: Dictionary) -> bool:
	return plan.has("regions") and plan.has("locations") and not plan.locations.any(func(location: Dictionary) -> bool: return location.has("node"))


# Saves made with another one only keep the player
func version() -> int:
	return VERSION


# Returns whether it found a way to lay out the rooms
func build(plan: Dictionary) -> bool:
	_read_scenes()
	_plan = plan
	_random = GeneratorRandom.new(int(plan.get("seed", 0)))
	_start_plot = Vector2i(_random.below(WorldLayout.PLOTS.x), _random.below(WorldLayout.PLOTS.y))
	var regions: Array[Dictionary] = []
	var groups := {} # Regions with no lock between them, by region: the name of the first
	for region in plan.regions:
		var is_locked: bool = not region.obstacles.is_empty()
		groups[region.name] = region.name if is_locked or not region.from else groups[region.from]
		regions.append({"name": region.name, "from": groups.get(region.from, ""), "group": groups[region.name], "is_locked": is_locked, "room_count": _rooms_for(region)})
	for region in regions: if region.group == region.name: _make_room_for_next(region, regions)
	var layout := WorldLayout.find(regions, _random)
	if not layout: return false
	for region in plan.regions: _build_region(region, layout)
	return true


# --- Regions ---


# So all the locked regions entered from its group can lie beside it
func _make_room_for_next(region: Dictionary, regions: Array[Dictionary]):
	var next := regions.filter(func(other: Dictionary) -> bool: return other.is_locked and other.from == region.name).size()
	var there := 0
	for other in regions: if other.group == region.name: there += other.room_count
	region.room_count += maxi(0, ceili(next / float(NEXT_PER_ROOM)) - there)


# Enough for its locations
func _rooms_for(region: Dictionary) -> int:
	var here := _locations_in(region)
	var locked := here.filter(func(location: Dictionary) -> bool: return not _locks_of(location).is_empty()).size()
	var crowded := here.filter(func(location: Dictionary) -> bool: return _locks_of(location).size() > 1).size()
	var count := 1
	while true:
		var plots := count * WorldLayout.PLOTS.x * WorldLayout.PLOTS.y
		if region.obstacles or region == _plan.regions[0]: plots -= 1
		if plots >= locked and (plots - crowded) * WorldLayout.FREE_PER_PLOT >= here.size() - locked: break
		count += 1
	return count


func _build_region(region: Dictionary, layout: WorldLayout):
	var plots: Array[Plot] = []
	for spot in layout.spots_of(region.name):
		var room := _new_room(region, spot)
		var here := _plots_of(room, spot)
		if room == rooms[0]: here[_start_plot].is_start = true
		_connect_plots(here, spot)
		plots.append_array(here.values())
	_share_out(_locations_in(region), plots)
	for plot in plots:
		_draw_plot(plot, region.obstacles)
	for plot in plots: _fill_plot(plot, region)


func _new_room(region: Dictionary, spot: WorldLayout.Spot) -> RoomBlueprint:
	var biome: Dictionary = _biomes.get(region.biome, _biomes.values()[0])
	var room := RoomBlueprint.new(PLOT * WorldLayout.PLOTS)
	room.name = "Room%d" % (rooms.size() + 1)
	room.area = region.name
	room.position = Vector2(spot.cell * room.size * Space.TILE)
	_dress(room, biome, _areas.get(region.kind, {}).get("has_trees", false))
	room.fill(Rect2i(Vector2i.ZERO, room.size), Space.Ground.WALL)
	rooms.append(room)
	return room


func _plots_of(room: RoomBlueprint, spot: WorldLayout.Spot) -> Dictionary[Vector2i, Plot]:
	var plots: Dictionary[Vector2i, Plot] = {}
	for y in WorldLayout.PLOTS.y:
		for x in WorldLayout.PLOTS.x:
			var plot := Plot.new()
			plot.room = room
			plot.index = Vector2i(x, y)
			plot.is_entry = plot.index == spot.entry
			plot.ways.assign(spot.openings.get(plot.index, []))
			plots[plot.index] = plot
	return plots


# A tree of ways between all plots, and some more. The entry only leads on through its lock
func _connect_plots(plots: Dictionary[Vector2i, Plot], spot: WorldLayout.Spot):
	var pairs := []
	for index in plots:
		for side: Vector2i in [Vector2i.RIGHT, Vector2i.UP]:
			if plots.has(index + side) and spot.entry not in [index, index + side]: pairs.append([index, side])
	var groups: Dictionary[Vector2i, Vector2i] = {}
	for index in plots: groups[index] = index
	for pair in _random.sample(pairs, pairs.size()):
		var one: Vector2i = groups[pair[0]]
		var other: Vector2i = groups[pair[0] + pair[1]]
		if one == other and _random.below(100) >= LOOP_PERCENT: continue
		for index in groups: if groups[index] == other: groups[index] = one
		plots[pair[0]].ways.append(pair[1])
		plots[pair[0] + pair[1]].ways.append(-pair[1])


# Those behind locks get a plot each, the others go where there is most room
func _share_out(locations: Array, plots: Array[Plot]):
	var free_plots := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and not plot.is_start)
	free_plots = _random.sample(free_plots, free_plots.size())
	for location in locations: if _locks_of(location): free_plots.pop_back().vault = location
	var hosts := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and (not plot.vault or _locks_of(plot.vault).size() < 2))
	hosts = _random.sample(hosts, hosts.size())
	for location in locations:
		if _locks_of(location): continue
		var best: Plot = hosts[0]
		for plot: Plot in hosts: if plot.crowd() < best.crowd(): best = plot
		best.locations.append(location)


func _locations_in(region: Dictionary) -> Array:
	return _plan.locations.filter(func(location: Dictionary) -> bool: return location.region == region.name)


func _locks_of(location: Dictionary) -> Array:
	return location.obstacles.filter(func(obstacle: String) -> bool: return obstacle != BURIED)


# --- Plots ---


# The ground: open area, ways, vault
func _draw_plot(plot: Plot, region_obstacles: Array):
	var room := plot.room
	plot.top = AREA_TOP
	var locks: Array = region_obstacles if plot.is_entry else _locks_of(plot.vault) if plot.vault else []
	if locks:
		if plot.is_entry: room.fill(plot.area(LOCK_EXIT.x, -2, LOCK_EXIT.y, 2 + plot.top), Space.Ground.FLOOR)
		else: plot.top = _draw_rows(plot, CHAMBER, "")
		plot.top = _draw_rows(plot, [BETWEEN], "")
		for obstacle: String in locks:
			plot.top = _draw_rows(plot, _locks[obstacle], obstacle)
			plot.top = _draw_rows(plot, [BETWEEN], "")
		if plot.vault: _add_location(plot.room, plot.vault, plot.origin() + Vector2i(AREA_LEFT, AREA_TOP) + CHAMBER_CELL)
	room.fill(plot.area(AREA_LEFT, plot.top, AREA_WIDTH, AREA_BOTTOM - plot.top), Space.Ground.FLOOR)
	if Vector2i.UP in plot.ways: room.fill(plot.area(WAY_NORTH.x, 0, WAY_NORTH.y, plot.top), Space.Ground.FLOOR)
	if Vector2i.DOWN in plot.ways: room.fill(plot.area(WAY_NORTH.x, AREA_BOTTOM, WAY_NORTH.y, PLOT.y - AREA_BOTTOM), Space.Ground.FLOOR)
	if Vector2i.LEFT in plot.ways: room.fill(plot.area(0, WAY_EAST.x, AREA_LEFT, WAY_EAST.y), Space.Ground.FLOOR)
	if Vector2i.RIGHT in plot.ways: room.fill(plot.area(AREA_LEFT + AREA_WIDTH, WAY_EAST.x, PLOT.x - AREA_LEFT - AREA_WIDTH, WAY_EAST.y), Space.Ground.FLOOR)
	if not locks: _cut_corner(plot, AREA_LEFT, plot.top)
	if Vector2i.UP not in plot.ways: _cut_corner(plot, -1, plot.top)
	if Vector2i.LEFT not in plot.ways: _cut_corner(plot, AREA_LEFT, AREA_BOTTOM - 2)
	if Vector2i.RIGHT not in plot.ways and Vector2i.DOWN not in plot.ways: _cut_corner(plot, -1, AREA_BOTTOM - 2)


# Returns the row below
func _draw_rows(plot: Plot, rows: Array, obstacle: String) -> int:
	plot.room.draw(rows, plot.origin() + Vector2i(AREA_LEFT, plot.top), obstacle)
	return plot.top + rows.size()


# Fills a corner of the open area, so it isn't always a rectangle. Column -1: at the right
func _cut_corner(plot: Plot, column: int, row: int):
	var width := 2 * _random.below(3)
	if AREA_BOTTOM - plot.top < 6: return
	plot.room.fill(plot.area(column if column >= 0 else AREA_LEFT + AREA_WIDTH - width, row, width, 2), Space.Ground.WALL)


# What lies in the open area. Everything keeps plain floor around it, so no way is ever blocked
func _fill_plot(plot: Plot, region: Dictionary):
	var biome: Dictionary = _biomes.get(region.biome, _biomes.values()[0])
	if plot.is_start:
		var middle := _find_place(plot, START_SPACE) + START_SPACE / 2
		plot.room.taken[middle] = true
		start = plot.room.position + (Vector2(middle) + Vector2(0.5, 0.5)) * Space.TILE
	for location in plot.locations: _add_location(plot.room, location, _find_place(plot, Vector2i.ONE))
	if plot.room.is_dark: for i in TORCHES: _scatter(plot, "placeholder_torch", LIT)
	if plot.is_entry: return
	var treasure := plot.guarded(_guarded_kinds)
	if treasure: # Nothing else, so there is room to fight
		_add_guardian(plot.room, int(treasure.id), biome.get("boss", DEFAULT_BOSS), _find_place(plot, BOSS_SPACE) + BOSS_SPACE / 2)
		return
	for i in PIECES:
		var piece: Array = _random.pick(_terrain[_random.pick(biome.terrain)])
		var size := Vector2i(piece[0].length(), piece.size())
		var corner := _try_place(plot, size)
		if corner != WorldLayout.NO_PLOT: plot.room.draw(piece, corner)
	if _random.below(100) < CRATE_PERCENT: _scatter(plot, "placeholder_crate")
	if plot.is_start: return
	var enemies: Array = biome.get("enemies", ["placeholder_slime", "placeholder_bat"]) + _areas.get(region.kind, {}).get("enemies", [])
	for i in _random.below(MOST_ENEMIES + 1): _scatter(plot, _random.pick(enemies))


func _scatter(plot: Plot, scene: String, properties := {}):
	var cell := _try_place(plot, Vector2i.ONE)
	if cell != WorldLayout.NO_PLOT: plot.room.add_body(scene, cell, properties)


func _add_location(room: RoomBlueprint, location: Dictionary, cell: Vector2i):
	var body_name := "Location%d" % int(location.id)
	var is_buried: bool = BURIED in location.obstacles
	room.add_body(BURIED_SCENE if is_buried else _scenes.get(location.kind, DEFAULT_SCENE), cell, {"is_buried": true} if is_buried else {}, body_name)
	places[int(location.id)] = NodePath(room.name + "/" + body_name)


# It has to be defeated to get what is at the location, and stays gone
func _add_guardian(room: RoomBlueprint, location: int, scene: String, cell: Vector2i):
	var guardian := room.add_body(scene, cell, {}, "Guardian%d" % location)
	for body in room.bodies: if body.name == "Location%d" % location: body.guarded_by = guardian


# Somewhere with plain floor around it. NO_PLOT when it found nothing
func _try_place(plot: Plot, size: Vector2i) -> Vector2i:
	var rows := AREA_BOTTOM - plot.top - size.y + 1
	var columns := AREA_WIDTH - size.x + 1
	if rows <= 0 or columns <= 0: return WorldLayout.NO_PLOT
	for i in TRIES:
		var corner := plot.origin() + Vector2i(AREA_LEFT + _random.below(columns), plot.top + _random.below(rows))
		if plot.room.is_plain(Rect2i(corner, size).grow(1)): return corner
	return WorldLayout.NO_PLOT


# Looks everywhere if it has to
func _find_place(plot: Plot, size: Vector2i) -> Vector2i:
	var found := _try_place(plot, size)
	if found != WorldLayout.NO_PLOT: return found
	for y in range(plot.top, AREA_BOTTOM):
		for x in range(AREA_LEFT, AREA_LEFT + AREA_WIDTH):
			if plot.room.is_plain(Rect2i(plot.origin() + Vector2i(x, y), size).grow(1)): return plot.origin() + Vector2i(x, y)
	assert(false, "no place in a plot")
	return plot.origin()


func _dress(room: RoomBlueprint, biome: Dictionary, has_trees: bool):
	room.art = load(ART.path_join(biome.tiles + ".png"))
	if biome.has("trees") and has_trees: room.trees = load(ART.path_join(biome.trees + ".png"))
	room.is_dark = biome.get("is_dark", false)


func _read_scenes():
	for feature in _read("features"):
		_scenes[feature.kind] = feature.get("scene", DEFAULT_SCENE)
		if feature.get("has_guardian", false): _guarded_kinds.append(feature.kind)


func _by_name(parts: Array) -> Dictionary:
	var result := {}
	for part in parts: result[part.name] = part
	return result


func _read(file: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(file + ".json")))


# A part of a room, with at most one vault
class Plot:
	var room: RoomBlueprint
	var index: Vector2i
	var ways: Array[Vector2i] = [] # Sides that lead on
	var is_entry := false # Only holds the lock of the region
	var is_start := false
	var vault := {} # The location behind locks, or nothing
	var locations: Array[Dictionary] = [] # In the open area
	var top := 0 # First row of the open area


	func origin() -> Vector2i:
		return index * PLOT


	# In cells of the room, from ones of the plot
	func area(x: int, y: int, width: int, height: int) -> Rect2i:
		return Rect2i(origin() + Vector2i(x, y), Vector2i(width, height))


	# A location in it that a boss should guard, or nothing
	func guarded(kinds: Array[String]) -> Dictionary:
		for location in locations + ([vault] if vault else []): if location.kind in kinds: return location
		return {}


	func crowd() -> int:
		return locations.size() * 2 + (1 if vault or is_start else 0)
