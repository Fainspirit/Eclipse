class_name BodyVisual extends Node2D

# Draws a body at its height, with a shadow on the surface below. Things further south or
# higher up are drawn later: y-sorting uses position plus height, and the picture is then
# moved back up. Its children move along with the picture. Either one still texture, or a
# folder of animations: one image each, named after it, with frames from left to right and
# one row, or a row per direction (down, up, right; left is mirrored)

const DIRECTION_ROWS = 3
const BLINK_TICKS = 4 # How long each half of a blink lasts, placeholder
const EFFECT_FRAMES_PER_SECOND = 10.0 # Of statuses, placeholder
const SHADOW_COLOR = Color(0, 0, 0, 0.35)

@export var texture: Texture2D # Without animations
@export_dir var animations_folder := ""
@export var frame_size := Vector2i(32, 32) # Pixels, of every animation
@export var first_animation := "idle"
@export var frames_per_second := 8.0 # Placeholder
@export var art_offset := Vector2(0, -4) # Of the picture's center from the body's
@export var shadow_width := 20.0 # Pixels, 0 for none

var _shadow: Node2D
var _sorted: Node2D # Sits where y-sorting needs it
var _picture: Node2D # Sits where it is seen
var _sprite: Sprite2D
var _effects: Dictionary[StatusData, Sprite2D] = {} # Over the picture
var _is_blinking := false
var _animations: Dictionary[String, Texture2D] = {}
var _animation := ""
var _once := "" # Plays to its end before anything else
var _age := 0.0 # Seconds since the animation started
var _row := 0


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
	_load_animations()
	if _animations: play(first_animation)
	_sprite.position = art_offset
	_picture.add_child(_sprite)
	_picture.move_child(_sprite, 0)
	_shadow.draw.connect(_draw_shadow)


# Goes on when it is already playing. Others keep looping unless `loops` is off
func play(animation: String, speed := frames_per_second, loops := true):
	if animation != _animation: _start(animation)
	else: _age += get_physics_process_delta_time()
	var frame := int(_age * speed)
	_show_frame(frame % _sprite.hframes if loops else mini(frame, _sprite.hframes - 1))


# For animations that follow something else than time. Progress goes from 0 to 1
func play_at(animation: String, progress: float):
	if animation != _animation: _start(animation)
	_show_frame(clampi(int(progress * _sprite.hframes), 0, _sprite.hframes - 1))


func play_once(animation: String):
	if not has_animation(animation): return
	_once = animation
	_start(animation)


# Plays an animation where it was last seen, after the body itself is gone
func leave_behind(animation: String):
	if not has_animation(animation): return
	_start(animation)
	_show_frame(0)
	var remains := Remains.new(_sprite.duplicate(), frames_per_second)
	get_parent().add_sibling(remains)
	remains.global_position = _sorted.global_position
	remains.show_at(_picture.position)


func has_animation(animation: String) -> bool:
	return _animations.has(animation)


func show_body(body: Body, surface_height: float):
	if _once: _go_on_once()
	elif _animations: _animate(body)
	_sorted.position.y = body.elevation + 0.5
	_picture.position.y = -2.0 * body.elevation - 0.5
	_shadow.position.y = surface_height
	_picture.modulate = body.tint()
	_shadow.visible = not body.is_buried
	var is_shown := not _is_blinking or Engine.get_physics_frames() % (BLINK_TICKS * 2) < BLINK_TICKS
	_picture.visible = is_shown and not body.is_buried
	_show_effects(body)
	_shadow.queue_redraw()


func show_facing(facing: Vector2):
	if _sprite.vframes < DIRECTION_ROWS: return
	_sprite.flip_h = facing == Vector2.LEFT
	match facing:
		Vector2.DOWN: _row = 0
		Vector2.UP: _row = 1
		_: _row = 2


func blink(is_blinking: bool):
	_is_blinking = is_blinking


# Hook: picks the animation, every tick
func _animate(_body: Body):
	play(first_animation)


func _show_effects(body: Body):
	for status: StatusData in _effects.keys():
		if not body.has_status(status): _remove_effect(status)
	for status in body.statuses():
		if not status.effect: continue
		if not _effects.has(status): _add_effect(status)
		var sprite := _effects[status]
		sprite.visible = not body.is_buried
		sprite.position = _picture.position + art_offset
		sprite.frame = int(Engine.get_physics_frames() * EFFECT_FRAMES_PER_SECOND / Engine.physics_ticks_per_second) % sprite.hframes


func _add_effect(status: StatusData):
	var sprite := Sprite2D.new()
	sprite.texture = status.effect
	sprite.hframes = status.effect.get_width() / status.effect.get_height()
	_sorted.add_child(sprite)
	_effects[status] = sprite


func _remove_effect(status: StatusData):
	_effects[status].queue_free()
	_effects.erase(status)


func _go_on_once():
	play(_once, frames_per_second, false)
	if _age * frames_per_second >= _sprite.hframes: _once = ""


func _load_animations():
	if not animations_folder: return
	for file in ResourceLoader.list_directory(animations_folder):
		if file.get_extension() == "png": _animations[file.get_basename()] = load(animations_folder.path_join(file))


func _start(animation: String):
	_animation = animation
	_age = 0.0
	_sprite.texture = _animations[animation]
	_sprite.hframes = _sprite.texture.get_width() / frame_size.x
	_sprite.vframes = _sprite.texture.get_height() / frame_size.y


func _show_frame(frame: int):
	_sprite.frame_coords = Vector2i(frame, mini(_row, _sprite.vframes - 1))


func _draw_shadow():
	if shadow_width <= 0.0: return
	var center := Vector2(0, -2.0 * _shadow.position.y + 8.0)
	_shadow.draw_set_transform(center, 0.0, Vector2(1.0, 0.5))
	_shadow.draw_circle(Vector2.ZERO, shadow_width / 2, SHADOW_COLOR)
