class_name Bush extends Body

# A lush bush that stands in the way until the sword or fire cuts it down. It may hold something, and has grown again when she comes back

const ART = "res://assets/art/bushes/%s.png"
const USUAL_LAND = "field"
const KINDS = 4 # Side by side in the picture

@export var hurtbox: Hurtbox
@export var drops: DropTable

var _is_dressed := false
var _look := AtlasTexture.new()


func _enter_tree() -> void:
	_look.atlas = load(ART % USUAL_LAND) # Until the room knows its lands. Its visual reads it when it gets ready
	_look.region = Rect2(absi(hash(Vector2i(position))) % KINDS * Space.TILE, 0, Space.TILE, Space.TILE)
	visual.texture = _look


func _ready() -> void:
	hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): cut())


# Unlike other things that never move
func stays_gone() -> bool:
	return false


func hurt(_amount: int):
	cut()


func cut():
	if is_queued_for_deletion(): return
	Effect.play(space, _picture("_leaves"), global_position, elevation + tallness / 2.0)
	var scene := drops.pick(randf()) if drops else null
	if scene:
		var pickup: Pickup = scene.instantiate()
		pickup.position = global_position - space.global_position
		space.admit(pickup, elevation)
		pickup.pop_out()
	Sound.play(&"cut")
	broken.emit()
	queue_free()


func appear():
	_look.atlas = _picture("")
	super()


func _decide(_delta: float):
	if not _is_dressed: appear() # Grown again while she was there
	_is_dressed = true
	hurtbox.elevation = elevation


# Of the land it grows in
func _picture(part: String) -> Texture2D:
	var room := get_parent() as Room
	var trees := room.land_at(room.cell_at(global_position)).trees if room else null
	var land := trees.resource_path.get_file().trim_suffix("_trees.png") if trees else USUAL_LAND
	var file := ART % (land + part)
	return load(file if ResourceLoader.exists(file) else ART % (USUAL_LAND + part))
