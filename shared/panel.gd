extends Control

# The frame behind menus and messages. The picture's corners keep their size, the rest stretches

@export var texture: Texture2D
@export var corner := 16 # Pixels

var _box := StyleBoxTexture.new()


func _ready() -> void:
	_box.texture = texture
	_box.set_texture_margin_all(corner)


func _draw() -> void:
	draw_style_box(_box, Rect2(Vector2.ZERO, size))
