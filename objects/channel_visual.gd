class_name ChannelVisual extends BodyVisual

# Draws a channel piece from its sheets: what lies under the groove, the groove with what flows in it, and what
# stands on it, such as a spring or a basin. Everything about the look follows from the piece

const CHANNEL = preload("res://assets/art/channels/channel.png") # A column for each set of sides, rows as flows say
const PARTS = preload("res://assets/art/channels/parts.png")
const LIFT = 6.0 # Pixels the top of a loose slab is above the floor

enum Part { NONE, TURN, COGS, CARRIAGE, HOLE, SLAB, LAID, SPRING, COIL, BASIN, BASIN_FULL, CRYSTAL, CRYSTAL_LIT }

var _base := Sprite2D.new()
var _cap := Sprite2D.new()


func _ready() -> void:
	super()
	for sprite: Sprite2D in [_base, _cap]:
		sprite.texture = PARTS
		sprite.hframes = Part.size()
		sprite.position = art_offset
		_sprite.get_parent().add_child(sprite)
	_sprite.get_parent().move_child(_base, 0)
	_sprite.get_parent().move_child(_cap, 2)
	_sprite.texture = CHANNEL
	_sprite.hframes = CHANNEL.get_width() / Space.TILE
	_sprite.vframes = CHANNEL.get_height() / Space.TILE


func show_body(body: Body, surface_height: float):
	var piece := body as ChannelPiece
	if piece and not piece.is_stopped(): _show_piece(piece)
	super(body, surface_height)


func _show_piece(piece: ChannelPiece):
	var mask := piece.mask()
	_sprite.frame_coords = Vector2i(mask, piece.shown_row())
	_sprite.visible = mask != 0
	var slab := piece as ChannelSlab
	_sprite.position = art_offset + Vector2(0, -LIFT if slab and not slab.is_laid else 0.0)
	_sprite.rotation = piece.spin
	_base.rotation = piece.spin
	_base.frame = _base_of(piece)
	_cap.frame = _cap_of(piece)


func _base_of(piece: ChannelPiece) -> Part:
	if piece is ChannelSlab: return Part.LAID if piece.is_laid else Part.SLAB
	if piece.is_hole: return Part.HOLE
	if not piece.track.is_empty(): return Part.CARRIAGE
	if piece.turn_way != 0: return Part.TURN if piece.by_hand or piece.by_sword else Part.COGS
	return Part.NONE


func _cap_of(piece: ChannelPiece) -> Part:
	if piece.source: return Part.SPRING if piece.source == "water" else Part.COIL
	if not piece.is_end: return Part.NONE
	if piece.only == "water": return Part.BASIN_FULL if piece.holds else Part.BASIN
	return Part.CRYSTAL_LIT if piece.holds else Part.CRYSTAL
