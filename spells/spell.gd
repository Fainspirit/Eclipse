@abstract class_name Spell extends Resource

# Base for every spell. A spell has one effect; subclasses say what it does to a body or to
# the ground, and `aim` says which ones it reaches. Spells are shared, so anything to remember
# goes in the Spellbook

enum Aim { TARGET, AHEAD, AROUND, SELF }

const AHEAD_WIDTH = 40.0 # Pixels
const SPREAD_SPEED = 480.0 # Pixels per second its effects spread over the ground, placeholder
const HIT_HEIGHT = 8.0 # Pixels above the feet

@export var title := ""
@export var description := ""
@export var sound := &"magic" # File in assets/sound
@export var cost := 15 # Mana, placeholder
@export var icon: Texture2D # 32 x 32 pixels
@export var tint := Color.WHITE # Of its ring
@export var aim := Aim.TARGET
@export var reach := 192.0 # Pixels, placeholder
@export var reaches_up := 0.0 # Pixels higher than others it still hits what floats there
@export var element := Element.Kind.NONE
@export var is_grounded_only := false # Skips what is in the air
@export var works_in_air := false
@export var is_auxiliary := false # Helps instead of affecting enemies and objects

@export_group("Effects") # Animations: square frames from left to right
@export var hit_effect: Texture2D # On everything it reaches
@export var bolt_effect: Texture2D # What flies, facing right
@export var has_rope := false # From the caster to what flies
@export var ground_effect: Texture2D # On every tile it reaches
@export var turns_ground_effect := false # With the direction of the cast, from facing right
@export var center_effect: Texture2D # Around the caster, instead of a ring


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
	show_hit(spell_cast.space, body.global_position, body.elevation)


func reach_cell(spell_cast: SpellCast, cell: Vector2i):
	if not spell_cast.space.has_cell(cell): return
	spell_cast.space.touch_ground(cell, element)
	_affect_cell(spell_cast, cell)
	_show_on_ground(spell_cast, cell)


func show_hit(space: Space, point: Vector2, elevation: float):
	Effect.play(space, hit_effect, point, elevation + HIT_HEIGHT)


# Undoes a creation, which may be gone already
func _remove(node: Variant):
	if is_instance_valid(node): node.queue_free()


# Hook: for spells whose second half is free
func cost_now(_book: Spellbook, _caster: Actor) -> int:
	return cost


# Hook: whether it would do something here. If not, it costs nothing
func can_cast(_spell_cast: SpellCast) -> bool:
	return true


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
		if body.can_be_targeted and not body.is_below(caster.elevation): reach_body(spell_cast, body)
	for i in ceili(reach / Space.TILE): reach_cell(spell_cast, spell_cast.cell_ahead(i + 1))


func _cast_around(spell_cast: SpellCast):
	var caster := spell_cast.caster
	var center := caster.global_position
	var area := Rect2(center, Vector2.ZERO).grow(reach)
	if center_effect: Effect.play(spell_cast.space, center_effect, center, spell_cast.caster.elevation + HIT_HEIGHT)
	else: SpellRing.show_at(spell_cast.space, center, spell_cast.caster.elevation, tint, reach)
	for body in spell_cast.space.bodies_in(area, -INF, caster.top(), caster):
		if body.can_be_targeted and not body.is_below(caster.elevation) and body.global_position.distance_to(center) <= reach: reach_body(spell_cast, body)
	for cell in spell_cast.space.cells_in(area):
		if absf(spell_cast.space.height_at(cell) - caster.elevation) > Body.LAYER_REACH: continue
		if spell_cast.space.center_of(cell).distance_to(center) <= reach: reach_cell(spell_cast, cell)


# Later further away from the caster. Around it, some tiles are left out and some mirrored, so
# the grid doesn't show
func _show_on_ground(spell_cast: SpellCast, cell: Vector2i):
	var space := spell_cast.space
	if not ground_effect or space.ground_at(cell) == Space.Ground.WALL: return
	var direction := spell_cast.direction if turns_ground_effect else Vector2.RIGHT
	if aim == Aim.AROUND:
		var pick := absi(hash(cell))
		if pick % 5 < 2: return
		direction = Vector2.LEFT if pick % 2 == 0 else Vector2.RIGHT
	var delay := space.center_of(cell).distance_to(spell_cast.caster.global_position) / SPREAD_SPEED
	Effect.play_on_ground(space, ground_effect, cell, delay, direction)
