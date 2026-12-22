class_name BodyVisual extends Node2D

# Draws a body at its height, with a shadow on the surface below. Things further south or
# higher up are drawn later: y-sorting uses position plus height, and the picture is then
# moved back up. Its children move along with the picture

const DIRECTION_FRAMES = 3 # Down, up and right (mirrored for left)
const BLINK_TICKS = 4 # How long each half of a blink lasts, placeholder
const SHADOW_COLOR = Color(0, 0, 0, 0.35)

@export var texture: Texture2D
@export var frames := 1
@export var rows := 1
@export var art_offset := Vector2(0, -2) # Of the picture's center from the body's
@export var shadow_width := 10.0 # Pixels, 0 for none

var _shadow: Node2D
var _sorted: Node2D # Sits where y-sorting needs it
var _picture: Node2D # Sits where it is seen
var _sprite: Sprite2D
var _is_blinking := false


func _ready() -> void:
	y_sort_enabled = true
	_shadow = Node2D.new()
	_sorted = Node2D.new()
	_picture = Node2D.new()
	_sprite = Sprite2D.new()
	_sorted.add_child(_picture)
	add_child(_shadow)
	add_child(_sorted)
	for child in get_children():
		if child != _shadow and child != _sorted: child.reparent(_picture, false)
	_sprite.texture = texture
	_sprite.hframes = frames
	_sprite.vframes = rows
	_sprite.position = art_offset
	_picture.add_child(_sprite)
	_picture.move_child(_sprite, 0)
	_shadow.draw.connect(_draw_shadow)


func show_body(body: Body, surface_height: float):
	_sorted.position.y = body.elevation + 0.5
	_picture.position.y = -2.0 * body.elevation - 0.5
	_picture.scale = Vector2.ONE * body.size_factor()
	_shadow.position.y = surface_height
	_shadow.scale = Vector2.ONE * body.size_factor()
	modulate = body.tint()
	_picture.visible = not _is_blinking or Engine.get_physics_frames() % (BLINK_TICKS * 2) < BLINK_TICKS
	_shadow.queue_redraw()


func show_facing(facing: Vector2):
	if frames < DIRECTION_FRAMES: return
	_sprite.flip_h = facing == Vector2.LEFT
	match facing:
		Vector2.DOWN: _sprite.frame = 0
		Vector2.UP: _sprite.frame = 1
		_: _sprite.frame = 2


func blink(is_blinking: bool):
	_is_blinking = is_blinking


func _draw_shadow():
	if shadow_width <= 0.0: return
	var center := Vector2(0, -2.0 * _shadow.position.y / _shadow.scale.y + 4.0)
	_shadow.draw_set_transform(center, 0.0, Vector2(1.0, 0.5))
	_shadow.draw_circle(Vector2.ZERO, shadow_width / 2, SHADOW_COLOR)
