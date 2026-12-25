class_name WorldBuilder extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds. Also the base of `MapBuilder`, for drawn ones
#
# Makes the rooms of a generated world from its plan. A room is a grid of plots, each with an
# open area in the south; a location with obstacles lies in a vault north of it, behind one lock
# per obstacle. The same plan always gives the same rooms. What there is to build with comes from
# the files in data/

const VERSION = 7 # Raise it when plans give other rooms than before. Saves then only keep the player
const FOLDER = "res://world/generator/data"
const ART = "res://assets/art"
const BURIED = "buried_treasure" # Needs no lock: the location itself is under the ground
const BURIED_SCENE = "placeholder_golden_scale"
const OUTSIDE = "overworld" # The kind of region whose lands blend into each other
const DEFAULT_SCENE = "placeholder_pedestal"
const PLOT = Vector2i(18, 32) # Cells. Tall enough to fight a boss below any two locks
const AREA_LEFT = 1 # Columns of the open area and the vault
const AREA_WIDTH = 16
const AREA_TOP = 2 # Rows from the top of the plot, without a vault
const AREA_BOTTOM = 30 # The first row of the wall below
const WAY_NORTH = Vector2i(13, 4) # First column and width of the way to the next plot
const WAY_EAST = Vector2i(26, 3) # First row and width
const LOCK_EXIT = Vector2i(5, 2) # First column and width of the way on behind the lock of a region
const GATEWAY_COLUMNS = Vector2i(7, 4) # First column and how many a way in may be at, clear of corners and ways
const GATEWAY_WALL = Rect2i(-2, -4, 5, 4) # Masonry around it, in cells from the way in
const WAY_OUT = Vector2i(9, AREA_BOTTOM) # In the wall below the entry
const CHAMBER = ["##......##", "##......##"] # Holds the location
const CHAMBER_CELL = Vector2i(4, 1)
const BETWEEN = ".........." # Below the chamber and every lock
const NEXT_PER_ROOM = 2 # Locked regions that fit beside one room, on average
const START_SPACE = Vector2i(3, 3)
const PEDDLER_SPACE = Vector2i(3, 2)
const BOSS_SPACE = Vector2i(3, 3)
const DEFAULT_BOSS = "placeholder_slime_king"
const DEFAULT_ENEMIES = ["placeholder_slime", "placeholder_bat"]
const LOST_SCENE = "placeholder_keepsake" # What a quest asks to find
const PAID_QUEST = "any_toll" # When there is no place for what others need
const MOST_WARES = 4 # On one counter, besides hearts and mana
const TRIES = 30 # To find a place for something
const PIECES = 5 # Of terrain tried in each plot, placeholder
const LEDGE_PERCENT = 65 # Of hills that lean on a wall, placeholder
const FINDS = ["placeholder_golden_scales_5", "placeholder_golden_scales_10", "placeholder_heart", "placeholder_mana_orb"] # On hills, so there is a reason to go up
const BUSH = "placeholder_bush" # Only where there are trees
const BUSH_GROUPS = 3 # In each plot, placeholder
const MOST_BUSHES = 4 # In each group
const HEDGE_PERCENT = 30 # Of ways north inside a room that bushes close, placeholder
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
var _ways_in: Dictionary[String, RoomBlueprint.BodyPlan] = {} # To regions inside, by their names
var _paths: Dictionary[RoomBlueprint.BodyPlan, String] = {} # Of those, from the world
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
		var is_locked: bool = not region.obstacles.is_empty() or _is_inside(region)
		groups[region.name] = region.name if is_locked or not region.from else groups[region.from]
		regions.append({"name": region.name, "from": groups.get(region.from, ""), "group": groups[region.name], "is_locked": is_locked, "is_inside": _is_inside(region), "room_count": _rooms_for(region)})
	for region in regions: if region.group == region.name: _make_room_for_next(region, regions)
	var layout := WorldLayout.find(regions, _random)
	if not layout: return false
	for region in plan.regions: _build_region(region, layout)
	LandBlender.blend(rooms)
	return true


# --- Regions ---


# So all the locked regions entered from its group can lie beside it
func _make_room_for_next(region: Dictionary, regions: Array[Dictionary]):
	var next := regions.filter(func(other: Dictionary) -> bool: return other.is_locked and not other.is_inside and other.from == region.name).size()
	var there := 0
	for other in regions: if other.group == region.name: there += other.room_count
	region.room_count += maxi(0, ceili(next / float(NEXT_PER_ROOM)) - there)


# Enough for its locations
func _rooms_for(region: Dictionary) -> int:
	var here := _locations_in(region)
	var locked := here.filter(func(location: Dictionary) -> bool: return not _locks_of(location).is_empty()).size()
	var crowded := here.filter(func(location: Dictionary) -> bool: return _locks_of(location).size() > 1).size()
	var ways_in := _regions_inside(region).size()
	var count := 1
	while true:
		var plots := count * WorldLayout.PLOTS.x * WorldLayout.PLOTS.y
		var southern := count * WorldLayout.PLOTS.x # Where ways in can be
		if region.obstacles or _is_inside(region) or region == _plan.regions[0]:
			plots -= 1
			southern -= 1
		if southern >= ways_in and plots - ways_in >= locked and (plots - crowded) * WorldLayout.FREE_PER_PLOT >= here.size() - locked: break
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
	var next := _regions_inside(region)
	for plot: Plot in _random.sample(plots.filter(_can_have_way_in), next.size()): plot.way_in = next.pop_back().name
	_share_out(_locations_in(region), plots)
	for plot in plots:
		_draw_plot(plot, region.obstacles)
		if plot.way_in: _add_way_in(plot)
		if plot.is_entry and _is_inside(region): _add_way_out(plot, region.name)
	for plot in plots: _fill_plot(plot, region)
	_add_peddler(region, plots)
	for location in _locations_in(region): if location.kind == "quest" and BURIED not in location.obstacles: _add_details(location, region, plots)


func _is_inside(region: Dictionary) -> bool:
	return region.from != "" and _areas.get(region.kind, {}).get("is_inside", false)


func _regions_inside(region: Dictionary) -> Array:
	return _plan.regions.filter(func(other: Dictionary) -> bool: return other.from == region.name and _is_inside(other))


# With a whole wall above it
func _can_have_way_in(plot: Plot) -> bool:
	return plot.index.y > 0 and not plot.is_entry and not plot.is_start


# Where it leads to is known once that region is built
func _add_way_in(plot: Plot):
	var cell := Vector2i(GATEWAY_COLUMNS.x + _random.below(GATEWAY_COLUMNS.y), plot.top) + plot.origin()
	for y in GATEWAY_WALL.size.y:
		for x in GATEWAY_WALL.size.x: plot.room.looks[cell + GATEWAY_WALL.position + Vector2i(x, y)] = GroundVisual.Look.MASONRY
	for y in 2: plot.room.looks[cell + Vector2i(0, y)] = GroundVisual.Look.PAVING
	var body := plot.room.add_body("placeholder_gateway", cell)
	if plot.room.is_dark: for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]: plot.room.add_body("placeholder_torch", cell + side * 2, LIT)
	_ways_in[plot.way_in] = body
	_paths[body] = plot.room.name + "/" + body.name


func _add_way_out(plot: Plot, region: String):
	var cell := plot.origin() + WAY_OUT
	plot.room.fill(Rect2i(cell - Vector2i(1, 0), Vector2i(3, 1)), Space.Ground.FLOOR)
	plot.room.add_body("placeholder_way_out", cell, {"leads_to": _paths[_ways_in[region]]}, "WayOut")
	_ways_in[region].properties = {"leads_to": plot.room.name + "/WayOut"}


func _new_room(region: Dictionary, spot: WorldLayout.Spot) -> RoomBlueprint:
	var biome: Dictionary = _biomes.get(region.biome, _biomes.values()[0])
	var room := RoomBlueprint.new(PLOT * WorldLayout.PLOTS)
	room.name = "Room%d" % (rooms.size() + 1)
	room.area = region.name
	room.map_name = region.name
	room.position = Vector2(spot.cell * room.size * Space.TILE)
	_dress(room, biome, _areas.get(region.kind, {}).get("has_trees", false))
	room.is_outside = region.kind == OUTSIDE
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
	var free_plots := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and not plot.is_start and not plot.way_in)
	free_plots = _random.sample(free_plots, free_plots.size())
	for location in locations: if _locks_of(location): free_plots.pop_back().vault = location
	var hosts := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and (not plot.vault or _locks_of(plot.vault).size() < 2))
	hosts = _random.sample(hosts, hosts.size())
	var shop: Plot # Takes all that is sold here, as long as the counter has room
	for location in locations:
		if _locks_of(location): continue
		var best: Plot = hosts[0]
		for plot: Plot in hosts: if plot.crowd() < best.crowd(): best = plot
		if _is_ware(location):
			if shop and shop.wares().size() < MOST_WARES: best = shop
			else:
				for plot: Plot in hosts: if not plot.vault and not plot.is_start and (best.vault or best.is_start or plot.crowd() < best.crowd()): best = plot
				shop = best
		best.locations.append(location)


func _locations_in(region: Dictionary) -> Array:
	return _plan.locations.filter(func(location: Dictionary) -> bool: return location.region == region.name)


func _locks_of(location: Dictionary) -> Array:
	return location.obstacles.filter(func(obstacle: String) -> bool: return obstacle != BURIED)


# Someone with a rug, who sells hearts and mana. Only in some regions, and away from a boss
func _add_peddler(region: Dictionary, plots: Array[Plot]):
	if _random.below(100) >= int(_areas.get(region.kind, {}).get("peddler_percent", 0)): return
	var quiet := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and not plot.guarded(_guarded_kinds))
	for plot: Plot in _random.sample(quiet, quiet.size()):
		var corner := _search_place(plot, PEDDLER_SPACE)
		if corner == WorldLayout.NO_PLOT: continue
		var middle := corner + Vector2i(1, 1)
		plot.room.add_body("placeholder_peddler", middle + Vector2i.UP)
		plot.room.add_body("placeholder_rug", middle)
		plot.room.add_body("placeholder_rug_heart", middle + Vector2i.LEFT)
		plot.room.add_body("placeholder_rug_mana", middle + Vector2i.RIGHT)
		return


# What someone's quest is about
func _add_details(location: Dictionary, region: Dictionary, plots: Array[Plot]):
	var body: RoomBlueprint.BodyPlan
	for plot in plots: for other in plot.room.bodies: if other.name == "Location%d" % int(location.id): body = other
	body.properties = _find_quest(int(location.id), region, plots)


# With all it needs lying around in the region, since nothing else leads there for sure
func _find_quest(id: int, region: Dictionary, plots: Array[Plot]) -> Dictionary:
	var quest: Dictionary = _random.pick(QuestGiver.all().values().filter(func(other: Dictionary) -> bool: return other.get("is_generic", false)))
	var details := {"quest": quest.name, "look": quest.look}
	if quest.kind == "pay": return details
	var scene: String = LOST_SCENE if quest.kind == "fetch" else _random.pick(_enemies_in(region))
	var wanted := int(quest.get("count", 1))
	var thing := "%s_%d" % [scene.trim_prefix("placeholder_"), id] if quest.kind == "fetch" else scene.trim_prefix("placeholder_")
	var count := 0
	var open := plots.filter(func(plot: Plot) -> bool: return not plot.is_entry and not plot.is_start and not plot.guarded(_guarded_kinds))
	for i in wanted if open else 0: count += int(_scatter(_random.pick(open), scene, {"item": thing} if quest.kind == "fetch" else {}))
	if count == 0: return {"quest": PAID_QUEST, "look": QuestGiver.all()[PAID_QUEST].look}
	details.merge({"what": thing, "count": count})
	return details


func _enemies_in(region: Dictionary) -> Array:
	return _biomes.get(region.biome, _biomes.values()[0]).get("enemies", DEFAULT_ENEMIES) + _areas.get(region.kind, {}).get("enemies", [])


# --- Plots ---


# The ground: open area, ways, vault
func _draw_plot(plot: Plot, region_obstacles: Array):
	var room := plot.room
	plot.top = AREA_TOP
	var locks: Array = region_obstacles if plot.is_entry else _locks_of(plot.vault) if plot.vault else []
	if locks or plot.is_entry:
		if plot.is_entry: room.fill(plot.area(LOCK_EXIT.x, -2, LOCK_EXIT.y, 2 + plot.top), Space.Ground.FLOOR)
		else: plot.top = _draw_rows(plot, CHAMBER, "")
		plot.top = _draw_rows(plot, [BETWEEN], "")
		for obstacle: String in locks:
			plot.top = _draw_rows(plot, _locks[obstacle], obstacle)
			plot.top = _draw_rows(plot, [BETWEEN], "")
		if plot.vault:
			var cell := plot.origin() + Vector2i(AREA_LEFT, AREA_TOP) + CHAMBER_CELL
			if _is_ware(plot.vault): _add_shop(plot.room, [plot.vault], cell)
			else: _add_location(plot.room, plot.vault, cell)
	room.fill(plot.area(AREA_LEFT, plot.top, AREA_WIDTH, AREA_BOTTOM - plot.top), Space.Ground.FLOOR)
	if Vector2i.UP in plot.ways: room.fill(plot.area(WAY_NORTH.x, 0, WAY_NORTH.y, plot.top), Space.Ground.FLOOR)
	if Vector2i.DOWN in plot.ways: room.fill(plot.area(WAY_NORTH.x, AREA_BOTTOM, WAY_NORTH.y, PLOT.y - AREA_BOTTOM), Space.Ground.FLOOR)
	if Vector2i.LEFT in plot.ways: room.fill(plot.area(0, WAY_EAST.x, AREA_LEFT, WAY_EAST.y), Space.Ground.FLOOR)
	if Vector2i.RIGHT in plot.ways: room.fill(plot.area(AREA_LEFT + AREA_WIDTH, WAY_EAST.x, PLOT.x - AREA_LEFT - AREA_WIDTH, WAY_EAST.y), Space.Ground.FLOOR)
	if not locks and not plot.is_entry: _cut_corner(plot, AREA_LEFT, plot.top)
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
	var wares := plot.wares()
	if wares:
		var size := Vector2i(wares.size() + 3, 2)
		var corner := _search_place(plot, size)
		if corner != WorldLayout.NO_PLOT: _add_shop(plot.room, wares, corner + Vector2i(2, 1))
		else: wares = [] # They lie around instead
	for location in plot.locations: if location not in wares: _add_location(plot.room, location, _find_place(plot, Vector2i.ONE))
	if plot.room.is_dark: for i in TORCHES: _scatter(plot, "placeholder_torch", LIT)
	if plot.is_entry: return
	var treasure := plot.guarded(_guarded_kinds)
	if treasure: # Nothing else, so there is room to fight
		_add_guardian(plot.room, int(treasure.id), biome.get("boss", DEFAULT_BOSS), _find_place(plot, BOSS_SPACE) + BOSS_SPACE / 2)
		return
	for i in PIECES:
		var kind: Variant = _terrain[_random.pick(biome.terrain)]
		if kind is Dictionary:
			_add_shape(plot, kind)
			continue
		var piece: Array = _random.pick(kind)
		var size := Vector2i(piece[0].length(), piece.size())
		var corner := _try_place(plot, size)
		if corner != WorldLayout.NO_PLOT: plot.room.draw(piece, corner)
	if plot.room.trees: _add_bushes(plot)
	if _random.below(100) < CRATE_PERCENT: _scatter(plot, "placeholder_crate")
	if plot.is_start: return
	for i in _random.below(MOST_ENEMIES + 1): _scatter(plot, _random.pick(_enemies_in(region) + biome.get("tough", [])))


# Something grown. What is raised leans on a wall if it can, and has stairs and something to find
func _add_shape(plot: Plot, kind: Dictionary):
	var is_raised: bool = kind.get("is_raised", false)
	var size := Vector2i(_random.between(int(kind.width[0]), int(kind.width[1])), _random.between(int(kind.height[0]), int(kind.height[1])))
	var foot := Vector2i(0, 1) if is_raised else Vector2i.ZERO # Row for the stairs
	var flush := Vector2i.ZERO
	var corner := WorldLayout.NO_PLOT
	if is_raised and _random.below(100) < LEDGE_PERCENT:
		flush = _random.pick([Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT])
		corner = _find_ledge(plot, size + foot, flush)
	if corner == WorldLayout.NO_PLOT:
		flush = Vector2i.ZERO
		corner = _try_place(plot, size + foot)
	if corner == WorldLayout.NO_PLOT: return
	var rows := ShapeGrower.grow(size, kind.symbol, _random, flush, int(kind.get("deepest", ShapeGrower.THINNEST)))
	plot.room.draw(rows, corner)
	if is_raised: _add_stairs(plot, corner, rows)


# Below its southern edge, where a cell beside it belongs to the hill, too. What it is worth going up for lies far from them
func _add_stairs(plot: Plot, corner: Vector2i, rows: PackedStringArray):
	var top: Array[Vector2i] = []
	for y in rows.size(): for x in rows[y].length(): if rows[y][x] != RoomBlueprint.NOTHING: top.append(Vector2i(x, y))
	var feet := top.filter(func(cell: Vector2i) -> bool: return cell + Vector2i.DOWN not in top and cell + Vector2i.LEFT in top and cell + Vector2i.RIGHT in top)
	if not feet: feet = top.filter(func(cell: Vector2i) -> bool: return cell + Vector2i.DOWN not in top)
	var stairs: Vector2i = _random.pick(feet) + Vector2i.DOWN
	plot.room.draw(["S"], corner + stairs)
	var find: Vector2i = top[0]
	for cell in top: if cell.distance_squared_to(stairs) > find.distance_squared_to(stairs): find = cell
	plot.room.add_body(_random.pick(FINDS), corner + find)


# Where a hill of this size leans on the wall at that side, and leaves a way around itself. NO_PLOT when there is none
func _find_ledge(plot: Plot, size: Vector2i, side: Vector2i) -> Vector2i:
	for i in TRIES:
		var corner := Vector2i(AREA_LEFT + _random.below(AREA_WIDTH - size.x + 1), plot.top + _random.below(maxi(1, AREA_BOTTOM - plot.top - size.y + 1)))
		if side == Vector2i.UP: corner.y = plot.top
		elif side == Vector2i.LEFT: corner.x = AREA_LEFT
		else: corner.x = AREA_LEFT + AREA_WIDTH - size.x
		if _is_ledge(plot.room, Rect2i(plot.origin() + corner, size), side): return plot.origin() + corner
	return WorldLayout.NO_PLOT


# Whether only wall lies on that side, and plain floor on all others
func _is_ledge(room: RoomBlueprint, area: Rect2i, side: Vector2i) -> bool:
	if not room.is_plain(area): return false
	var around := area.grow(1)
	for y in range(around.position.y, around.end.y):
		for x in range(around.position.x, around.end.x):
			var cell := Vector2i(x, y)
			if area.has_point(cell): continue
			var is_wall: bool = room.ground.get(cell, Space.Ground.WALL) == Space.Ground.WALL and not room.looks.has(cell)
			var is_there: bool = y < area.position.y if side == Vector2i.UP else x < area.position.x if side == Vector2i.LEFT else x >= area.end.x
			if is_wall != is_there or not is_wall and not room.is_plain(Rect2i(cell, Vector2i.ONE)): return false
	return true


# In small groups, and sometimes across the way to the next plot. The sword gets through
func _add_bushes(plot: Plot):
	for i in BUSH_GROUPS:
		var size := Vector2i(_random.between(1, MOST_BUSHES), _random.between(1, 2))
		var corner := _try_place(plot, size)
		if corner == WorldLayout.NO_PLOT: continue
		for y in size.y: for x in size.x: if _random.below(100) < 75: plot.room.add_body(BUSH, corner + Vector2i(x, y))
	if Vector2i.UP not in plot.ways or plot.index.y == 0 or _random.below(100) >= HEDGE_PERCENT: return
	var hedge := plot.area(WAY_NORTH.x, 1, WAY_NORTH.y, 1)
	if plot.room.is_plain(hedge): for x in hedge.size.x: plot.room.add_body(BUSH, hedge.position + Vector2i(x, 0))


# Returns whether it found a place
func _scatter(plot: Plot, scene: String, properties := {}) -> bool:
	var cell := _try_place(plot, Vector2i.ONE)
	if cell != WorldLayout.NO_PLOT: plot.room.add_body(scene, cell, properties)
	return cell != WorldLayout.NO_PLOT


# The properties are for the scene of its kind
func _add_location(room: RoomBlueprint, location: Dictionary, cell: Vector2i, properties := {}):
	var body_name := "Location%d" % int(location.id)
	var is_buried: bool = BURIED in location.obstacles
	var scene: String = properties.get("scene", _scenes.get(location.kind, DEFAULT_SCENE)) # A drawn map may name another
	var rest := properties.duplicate()
	rest.erase("scene")
	room.add_body(BURIED_SCENE if is_buried else scene, cell, {"is_buried": true} if is_buried else rest, body_name)
	places[int(location.id)] = NodePath(room.name + "/" + body_name)


# A counter with the wares from this cell on, and hearts and mana. The keeper stands behind it, where nothing
# lies
func _add_shop(room: RoomBlueprint, wares: Array, first: Vector2i):
	room.add_body("placeholder_shopkeeper", first + Vector2i(-1, -1))
	room.add_body("placeholder_counter", first + Vector2i.LEFT)
	room.add_body("placeholder_heart_ware", first + Vector2i.LEFT * 2)
	for i in wares.size(): _add_location(room, wares[i], first + Vector2i(i, 0), {"price": ShopWare.PRICE_STEP * _random.between(ShopWare.PRICES.x, ShopWare.PRICES.y)})
	room.add_body("placeholder_mana_ware", first + Vector2i(wares.size(), 0))


static func _is_ware(location: Dictionary) -> bool:
	return location.kind == "shop" and BURIED not in location.obstacles


# It has to be defeated to get what is at the location, and stays gone
func _add_guardian(room: RoomBlueprint, location: int, scene: String, cell: Vector2i, properties := {}):
	var guardian := room.add_body(scene, cell, properties, "Guardian%d" % location)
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


# For what has to be somewhere
func _find_place(plot: Plot, size: Vector2i) -> Vector2i:
	var found := _search_place(plot, size)
	assert(found != WorldLayout.NO_PLOT, "no place in a plot")
	return found if found != WorldLayout.NO_PLOT else plot.origin()


# Looks everywhere if it has to
func _search_place(plot: Plot, size: Vector2i) -> Vector2i:
	var found := _try_place(plot, size)
	if found != WorldLayout.NO_PLOT: return found
	for y in range(plot.top, AREA_BOTTOM):
		for x in range(AREA_LEFT, AREA_LEFT + AREA_WIDTH):
			if plot.room.is_plain(Rect2i(plot.origin() + Vector2i(x, y), size).grow(1)): return plot.origin() + Vector2i(x, y)
	return WorldLayout.NO_PLOT


func _dress(room: RoomBlueprint, biome: Dictionary, has_trees: bool):
	room.art = load(ART.path_join(biome.tiles + ".png"))
	if biome.has("trees") and has_trees: room.trees = load(ART.path_join(biome.trees + ".png"))
	room.is_dark = biome.get("is_dark", false)
	room.music = biome.get("music", "field")
	room.prints = biome.get("prints", "")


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
	var way_in := "" # The region that a gateway in its north wall leads to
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


	# What is sold in the open area
	func wares() -> Array:
		return locations.filter(WorldBuilder._is_ware)


	func crowd() -> int:
		return locations.size() * 2 + (1 if vault or is_start or way_in else 0)
