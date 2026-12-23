class_name SpellEffect extends Node2D

# Plays an animation somewhere in a space and disappears: square frames from left to right

const FRAMES_PER_SECOND = 18.0 # Placeholder
const LAYER = 3 # Above darkness, so spells can be seen in the dark

var _sprite := Sprite2D.new()
var _age := 0.0
var _loops := false


# Nothing happens without a texture. A delay is in seconds
static func play(space: Space, texture: Texture2D, point: Vector2, elevation: float, delay := 0.0, direction := Vector2.RIGHT):
	if not texture: return
	var effect := SpellEffect.new()
	effect._sprite.texture = texture
	effect._age = -delay
	effect._turn(direction)
	effect._place(space, point, elevation)


# Like play, but flat on a tile, under whoever stands there
static func play_on_ground(space: Space, texture: Texture2D, cell: Vector2i, delay: float, direction: Vector2):
	var effect := SpellEffect.new()
	effect._sprite.texture = texture
	effect._age = -delay
	effect._turn(direction)
	var height := space.height_at(cell)
	effect._place(space, space.center_of(cell), height)
	effect.z_index = 0
	effect._shift_sorting(2.0 * height - Space.TILE / 2.0 + 0.5)


# Flat on the ground too. Goes on until it is freed
static func play_on(space: Space, texture: Texture2D, point: Vector2, elevation: float) -> SpellEffect:
	var effect := SpellEffect.new()
	effect._sprite.texture = texture
	effect._loops = true
	effect._place(space, point, elevation)
	effect.z_index = 0
	effect._shift_sorting(2.0 * elevation - Space.TILE / 2.0 + 0.5)
	return effect


# How often a square fits into a strip of frames
static func frames_of(texture: Texture2D) -> int:
	return texture.get_width() / texture.get_height()


# Art faces right. To the left it is mirrored instead of turned upside down
static func turn_sprite(sprite: Sprite2D, direction: Vector2):
	sprite.flip_h = direction.x < 0.0
	sprite.rotation = 0.0 if direction.x != 0.0 else direction.angle()


func _process(delta: float) -> void:
	_age += delta
	visible = _age >= 0.0
	var frame := int(maxf(_age, 0.0) * FRAMES_PER_SECOND)
	if frame >= _sprite.hframes and not _loops: queue_free()
	else: _sprite.frame = frame % _sprite.hframes


func _turn(direction: Vector2):
	turn_sprite(_sprite, direction)


# Moves where y-sorting puts it, but not its picture
func _shift_sorting(distance: float):
	position.y += distance
	_sprite.position.y -= distance


func _place(space: Space, point: Vector2, elevation: float):
	_sprite.hframes = frames_of(_sprite.texture)
	add_child(_sprite)
	visible = _age >= 0.0
	z_index = LAYER
	position = point - space.global_position - Vector2(0, elevation)
	space.add_child(self)
