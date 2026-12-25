class_name GroundPicture extends Body

# One row of cells of a large picture that lies on the ground, such as the top of a stump. Each row needs one of these, so
# that things further north and south are drawn in the right order

const SEAM = 2

@export var row := 0: set = _set_row
@export var tall := 1: set = _set_tall # Rows of the picture it shows, such as its whole front below the last row


func _set_row(value: int):
	row = value
	_cut()


func _set_tall(value: int):
	tall = value
	_cut()


func _cut():
	var whole: Texture2D = (visual.texture as AtlasTexture).atlas
	var part := AtlasTexture.new()
	part.atlas = whole
	# Rounding to whole pixels would leave a line of ground between the rows, so they overlap
	var seam := SEAM if row > 0 else 0
	part.region = Rect2(0, row * Space.TILE - seam, whole.get_width(), tall * Space.TILE + seam)
	visual.art_offset.y = (tall - 1) * Space.TILE / 2.0 - seam / 2.0
	visual.texture = part


# Part of something larger
func can_be_lifted() -> bool:
	return false
