class_name SpellBolt extends Node2D

# Flies straight ahead at the caster's height until it reaches a body, a wall or its range

const SPEED = 520.0 # Pixels per second, placeholder
const SIZE = Vector2(12, 12)
const STEP = 8.0 # Pixels between checks
const FLIGHT_HEIGHT = 0.0 # Pixels above the middle of the body, where the hands are
const TALLNESS = 20.0 # Pixels, of what it can reach
const FRAMES_PER_SECOND = 14.0 # Placeholder
const ROPE_WIDTH = 2.0 # Pixels

var _spell: Spell
var _cast: SpellCast
var _point: Vector2 # On the ground, in global coordinates
var _elevation: float
var _distance_left: float
var _sprite := Sprite2D.new()
var _age := 0.0


func _init(spell: Spell, spell_cast: SpellCast) -> void:
	_spell = spell
	_cast = spell_cast
	_point = spell_cast.caster.global_position
	_elevation = spell_cast.caster.elevation
	_distance_left = spell.reach


func _ready() -> void:
	_sprite.texture = _spell.bolt_effect
	_sprite.hframes = Effect.frames_of(_spell.bolt_effect)
	Effect.turn_sprite(_sprite, _cast.direction)
	add_child(_sprite)
	_place()


func _physics_process(delta: float) -> void:
	var distance := SPEED * delta
	while distance > 0.0 and not is_queued_for_deletion():
		_advance(minf(STEP, distance))
		distance -= STEP
	_place()
	_age += delta
	_sprite.frame = int(_age * FRAMES_PER_SECOND) % _sprite.hframes
	if _spell.has_rope: queue_redraw()


func _draw() -> void:
	if not _spell.has_rope or not is_instance_valid(_cast.caster): return
	draw_line(_cast.caster.global_position - _point + _sprite.position, _sprite.position, _spell.tint, ROPE_WIDTH)


func _advance(distance: float):
	var next := _point + _cast.direction * distance
	var cell := _cast.space.cell_at(next)
	var is_wall := _cast.space.ground_at(cell) == Space.Ground.WALL or _cast.space.height_at(cell) > _elevation + Space.STEP
	if is_wall or not _cast.space.has_cell(cell):
		_cast.hit_wall = true
		_finish(cell)
		return
	_point = next
	var area := Rect2(_point - SIZE / 2, SIZE)
	for body in _cast.space.bodies_in(area, _elevation, _elevation + TALLNESS + _spell.reaches_up, _cast.caster):
		if not body.can_be_targeted or body.is_below(_elevation): continue
		_spell.reach_body(_cast, body)
		queue_free()
		return
	_cast.space.touch_ground(cell, _spell.element)
	_distance_left -= distance
	if _distance_left <= 0.0: _finish(cell)


func _finish(cell: Vector2i):
	_spell.reach_cell(_cast, cell)
	_spell.show_hit(_cast.space, _point, _elevation)
	queue_free()


func _place():
	global_position = _point + Vector2(0, _elevation + 1.0)
	_sprite.position.y = -2.0 * _elevation - FLIGHT_HEIGHT
