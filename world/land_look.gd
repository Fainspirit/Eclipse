class_name LandLook extends RefCounted

# What the ground of a land is drawn with. A room has one of its own, and cells near its edge may have a neighbor's

const MASK = preload("res://assets/art/land_mask.png") # One tile per GroundVisual.Shape. Where it is solid, the floor stays

static var _ragged: Dictionary[String, Texture2D] = {} # Ragged tiles, by the sheet and the place they come from

var art: Texture2D # Arranged as GroundVisual says
var trees: Texture2D # Null for walls of rock
var prints := &"" # What feet leave: a kind of Footprints


func _init(own_art: Texture2D, own_trees: Texture2D = null, own_prints := &"") -> void:
	art = own_art
	trees = own_trees
	prints = own_prints


# Some of its tiles as they end over another land's: all of them once per Shape, below each other
func ragged(part_of_sheet: Rect2i) -> Texture2D:
	var key := "%s %s" % [art.resource_path, part_of_sheet]
	if _ragged.has(key): return _ragged[key]
	var tiles := part_of_sheet.size
	var sheet := _image_of(art)
	var mask := _image_of(MASK)
	var shapes := GroundVisual.Shape.size()
	var result := Image.create_empty(tiles.x * Space.TILE, tiles.y * Space.TILE * shapes, false, Image.FORMAT_RGBA8)
	for shape in shapes:
		var part := Rect2i(shape * Space.TILE, 0, Space.TILE, Space.TILE)
		var stencil := mask.get_region(part)
		for y in tiles.y:
			for x in tiles.x:
				var tile := sheet.get_region(Rect2i((part_of_sheet.position + Vector2i(x, y)) * Space.TILE, part.size))
				result.blit_rect_mask(tile, stencil, Rect2i(Vector2i.ZERO, part.size), Vector2i(x, y + shape * tiles.y) * Space.TILE)
	_ragged[key] = ImageTexture.create_from_image(result)
	return _ragged[key]


static func _image_of(texture: Texture2D) -> Image:
	var image := texture.get_image()
	if image.is_compressed(): image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image
