@abstract class_name Spell extends Resource

# Base for every spell. A spell has one effect; subclasses say what it does to a body or to
# the ground, and `aim` says which ones it reaches. Spells are shared, so anything to remember
# goes in the Spellbook

enum Aim { TARGET, AHEAD, AROUND, SELF }

const AHEAD_WIDTH = 40.0 # Pixels

@export var title := ""
@export var description := ""
@export var icon: Texture2D # 32 x 32 pixels
@export var tint := Color.WHITE # Of its flashes and bolts
@export var aim := Aim.TARGET
@export var reach := 192.0 # Pixels, placeholder
@export var element := Element.Kind.NONE
@export var is_grounded_only := false # Skips what is in the air
@export var works_in_air := false
@export var is_auxiliary := false # Helps instead of affecting enemies and objects


func cast(spell_cast: SpellCast):
	match aim:
		Aim.TARGET: spell_cast.space.add_child(SpellBolt.new(self, spell_cast))
		Aim.AHEAD: _cast_ahead(spell_cast)
		Aim.AROUND: _cast_around(spell_cast)
		Aim.SELF: reach_body(spell_cast, spell_cast.caster)


func reach_body(spell_cast: SpellCast, body: Body):
	if is_grounded_only and not body.is_grounded: return
	body.touch(element)
	_affect_body(spell_cast, body)
	SpellFlash.show_at(spell_cast.space, body.global_position, body.elevation, tint)


func reach_cell(spell_cast: SpellCast, cell: Vector2i):
	if not spell_cast.space.has_cell(cell): return
	spell_cast.space.touch_ground(cell, element)
	_affect_cell(spell_cast, cell)


# Hook
func _affect_body(_spell_cast: SpellCast, _body: Body):
	pass


# Hook
func _affect_cell(_spell_cast: SpellCast, _cell: Vector2i):
	pass


func _cast_ahead(spell_cast: SpellCast):
	var caster := spell_cast.caster
	var middle := caster.global_position + spell_cast.direction * reach / 2
	var area := Rect2(middle, Vector2.ZERO).grow(AHEAD_WIDTH / 2)
	area = area.expand(middle + spell_cast.direction * reach / 2).expand(middle - spell_cast.direction * reach / 2)
	for body in spell_cast.space.bodies_in(area, caster.elevation - 1.0, caster.top(), caster):
		if body.can_be_targeted: reach_body(spell_cast, body)
	for i in ceili(reach / Space.TILE): reach_cell(spell_cast, spell_cast.cell_ahead(i + 1))


func _cast_around(spell_cast: SpellCast):
	var center := spell_cast.caster.global_position
	var area := Rect2(center, Vector2.ZERO).grow(reach)
	SpellFlash.show_at(spell_cast.space, center, spell_cast.caster.elevation, tint, reach)
	for body in spell_cast.space.bodies_in(area, -INF, INF, spell_cast.caster):
		if body.can_be_targeted and body.global_position.distance_to(center) <= reach: reach_body(spell_cast, body)
	for cell in spell_cast.space.cells_in(area):
		if spell_cast.space.center_of(cell).distance_to(center) <= reach: reach_cell(spell_cast, cell)
