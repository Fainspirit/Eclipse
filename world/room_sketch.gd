class_name RoomSketch extends RefCounted

# A room from far above, one pixel per cell, in the average colors of the tiles it is drawn with. For the map

const T = Space.Ground
const GROUNDS: Dictionary[Space.Ground, Vector2i] = {T.WATER: GroundVisual.WATER, T.PIT: GroundVisual.PIT, T.ICE: GroundVisual.ICE, T.WEAK: GroundVisual.WEAK, T.STAIRS: GroundVisual.STAIRS}
const SAMPLE_STEP = 3 # Pixels between those that count
const LEVEL_LIGHT = 0.1
const CLIFF_SHADE = 0.3
const NO_ART_COLOR = Color.DIM_GRAY

static var _colors: Dictionary[String, Color] = {} # Of parts of sheets, once known


static func of(room: Room) -> Image:
	var size := Vector2i(room.size) / Space.TILE
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x: image.set_pixel(x, y, _color_at(room, Vector2i(x, y)))
	return image


static func _color_at(room: Room, cell: Vector2i) -> Color:
	var land := room.land_at(cell)
	if room.bridge_height(cell) > -INF: return _tile_color(land.art, Rect2i(GroundVisual.BRIDGE_ACROSS, Vector2i.ONE))
	var ground := room.ground_at(cell)
	var look := room.look_of(cell)
	var level := room.level_at(cell)
	var color: Color
	if ground == T.WALL:
		var top := GroundVisual.WALL_TOP[0]
		if GroundVisual.BUILT_WALLS.has(look): top.position.y += GroundVisual.BUILT_WALLS[look] - GroundVisual.FIRST_WALL_ROW
		elif land.trees: return _average(land.trees, Rect2i(Vector2i.ZERO, GroundVisual.TREE_SIZE))
		return _tile_color(land.art, top)
	elif GROUNDS.has(ground): color = _tile_color(land.art, Rect2i(GROUNDS[ground], Vector2i.ONE))
	elif GroundVisual.BUILT_FLOORS.has(look): color = _tile_color(land.art, Rect2i(GroundVisual.BUILT_FLOORS[look], Vector2i.ONE))
	else: color = _tile_color(land.art, GroundVisual.FLOOR)
	color = color.lightened(level * LEVEL_LIGHT)
	var south := cell + Vector2i.DOWN
	var is_edge := room.has_cell(south) and room.level_at(south) < level and room.ground_at(south) not in [T.STAIRS, T.WALL]
	return color.darkened(CLIFF_SHADE) if is_edge and ground != T.STAIRS else color


static func _tile_color(art: Texture2D, tiles: Rect2i) -> Color:
	return _average(art, Rect2i(tiles.position * Space.TILE, tiles.size * Space.TILE))


static func _average(sheet: Texture2D, part: Rect2i) -> Color:
	if not sheet: return NO_ART_COLOR
	var key := "%s %s" % [sheet.resource_path, part]
	if _colors.has(key): return _colors[key]
	var image := sheet.get_image()
	if image.is_compressed(): image.decompress()
	var sum := Vector3.ZERO
	var count := 0
	for y in range(part.position.y, part.end.y, SAMPLE_STEP):
		for x in range(part.position.x, part.end.x, SAMPLE_STEP):
			var pixel := image.get_pixel(x, y)
			if pixel.a < 0.5: continue
			sum += Vector3(pixel.r, pixel.g, pixel.b)
			count += 1
	var color := Color(sum.x / count, sum.y / count, sum.z / count) if count else NO_ART_COLOR
	_colors[key] = color
	return color
