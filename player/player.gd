class_name Player extends Actor

# The player: an actor with a sword, the Magic White Feather and spells

const FALL_DAMAGE = 1 # From sinking in water or a pit
const RECOVERY_SECONDS = 0.5 # Standing still after sinking. Placeholder
const SWORD_REACH = 22.0 # Pixels

@export var weapon: MeleeWeapon
@export var spellbook: Spellbook
@export var has_feather := true # Until there is a place to find it
@export var jump_speed := 165.0 # Pixels per second; reaches a bit over one level. Placeholder

var is_casting := false

var _safe_place := Vector3.INF # Where it returns to after sinking
var _recovery_left := 0.0


# Also works on things that aren't hurt by it, such as torches
func swing_sword():
	var element := Element.Kind.NONE
	for status in _statuses:
		if status.weapon_element != Element.Kind.NONE: element = status.weapon_element
	weapon.hitbox.element = element
	weapon.swing(facing)
	var area := bounds().expand(global_position + facing * SWORD_REACH)
	for body in space.bodies_in(area, elevation, top(), self):
		if body is not Actor: body.touch(element)
	space.touch_ground(space.cell_at(global_position + facing * SWORD_REACH), element)


# While a hit throws it back
func is_hurt() -> bool:
	return is_pushed() and hurtbox.is_invulnerable()


func jump_with_feather():
	if has_feather: jump(jump_speed)


func can_act() -> bool:
	return super() and _recovery_left <= 0.0


func _decide(delta: float):
	_recovery_left -= delta
	super(delta)
	weapon.hitbox.elevation = elevation
	if stands_on(Space.Ground.FLOOR): _remember_safe_place()


func _floats() -> bool:
	return false


func _on_sank(_cell: Vector2i):
	hurt(FALL_DAMAGE)
	_recovery_left = RECOVERY_SECONDS
	if _safe_place != Vector3.INF: teleport(Vector2(_safe_place.x, _safe_place.y), _safe_place.z)


func _remember_safe_place():
	for cell in space.cells_in(bounds()):
		if space.ground_at(cell) != Space.Ground.FLOOR or space.height_at(cell) != elevation: return
	_safe_place = Vector3(global_position.x, global_position.y, elevation)
