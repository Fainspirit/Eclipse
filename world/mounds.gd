class_name Mounds extends Node2D

# Shows loose earth over every body under the ground of a space

const TEXTURE = preload("res://assets/art/mound.png")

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
	sprite.texture = TEXTURE
	add_child(sprite)
	_sprites.append(sprite)


# Sorted like something flat
func _show_over(sprite: Sprite2D, body: Body):
	sprite.global_position = body.global_position + Vector2(0, body.elevation + 0.5 - BodyVisual.FLAT_SORTING)
	sprite.offset.y = BodyVisual.FLAT_SORTING - 2.0 * body.elevation - 0.5
