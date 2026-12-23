class_name Mounds extends Node2D

# Shows loose earth over every body under the ground of a space, or around what lies flat on top of it

const TEXTURE = preload("res://assets/art/mound.png")
const TEXTURE_AROUND = preload("res://assets/art/mound_around.png")

var _space: Space
var _sprites: Array[Sprite2D] = []


func _init(space: Space) -> void:
	_space = space
	y_sort_enabled = true


func _process(_delta: float) -> void:
	var buried := _space.bodies.filter(func(body: Body) -> bool: return body.is_buried)
	while _sprites.size() < buried.size(): _add_sprite()
	for i in _sprites.size():
		_sprites[i].visible = i < buried.size()
		if _sprites[i].visible: _show_over(_sprites[i], buried[i])


func _add_sprite():
	var sprite := Sprite2D.new()
	add_child(sprite)
	_sprites.append(sprite)


# Sorted like something flat
func _show_over(sprite: Sprite2D, body: Body):
	sprite.texture = TEXTURE_AROUND if _is_covered(body) else TEXTURE
	sprite.global_position = body.global_position + Vector2(0, body.elevation + 0.5 - BodyVisual.FLAT_SORTING)
	sprite.offset.y = BodyVisual.FLAT_SORTING - 2.0 * body.elevation - 0.5


# By something flat, such as a pressure plate
func _is_covered(body: Body) -> bool:
	var cell := _space.cell_at(body.global_position)
	return _space.bodies.any(func(other: Body) -> bool: return not other.is_buried and other.visual and other.visual.is_flat and _space.cell_at(other.global_position) == cell)
