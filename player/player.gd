class_name Player extends Actor

# The player: an actor with a sword, a roll, two hands and spells

signal scales_changed(count: int)
signal reward_taken(reward: Reward) # From a chest or a pedestal
signal gained(picture: Texture2D, title: String, is_here: bool) # Something grand. It isn't here when it came from elsewhere
signal used(body: Body) # Something that talks, sells or the like
signal keys_changed
signal noticed(words: String) # Something worth telling
signal death_shown # Some time after she died
const FALL_DAMAGE = 1 # From sinking in water or a pit
const RECOVERY_SECONDS = 0.5 # Standing still after sinking. Placeholder
const ROLL_SPEED = 300.0 # Pixels per second. With the time, crosses two tiles but never three
const ROLL_SECONDS = 0.245 # 15 ticks
const ROLL_GRACE = 10.0 # Pixels a roll goes on for when it would just miss the ground
const DEATH_SECONDS = 2.2 # The animation and a moment on the ground. Placeholder
const GRAB_REACH = 16.0 # Pixels
const PUT_DOWN_DISTANCE = 28.0 # Pixels. It then snaps to that tile, or else to the next
const THROW_SPEED = 240.0 # Pixels per second, placeholder
const THROW_RISE = 120.0 # Pixels per second, placeholder
const LEAN_SECONDS = 0.3 # Walking against something before it moves. Placeholder
const LEAN_WIDTH = 12.0 # Pixels it may be off to the side
const SLIDE_PUSH_SPEED = 240.0 # Pixels per second, for things that slide. Placeholder

@export var weapon: MeleeWeapon
@export var spellbook: Spellbook
@export var mana: Mana

var is_casting := false
var is_holding_up := false # Something she just got
var scales := 0 # Golden ones she has collected
var journal := Journal.new()

var _keys: Dictionary[String, int] = {} # By area and kind
var _safe_place := Vector3.INF # Where it returns to after sinking
var _recovery_left := 0.0
var _roll_direction := Vector2.ZERO
var _roll_left := 0.0 # Seconds
var _has_rolled_off := false # Falling after a roll, which goes straight down
var _death_left := DEATH_SECONDS
var _leaned := 0.0 # Seconds
var _is_leaning := false


func to_data() -> Dictionary:
	return {"scales": scales, "health": health.to_data(), "mana": mana.to_data(), "spellbook": spellbook.to_data(), "keys": _keys, "journal": journal.to_data()}


func load_data(data: Dictionary):
	scales = data.get("scales", 0)
	health.load_data(data.get("health", {}))
	mana.load_data(data.get("mana", {}))
	for lock: String in data.get("keys", {}): _keys[lock] = int(data.keys[lock])
	journal.load_data(data.get("journal", {}))
	keys_changed.emit()
	if data.has("spellbook"): spellbook.load_data(data.spellbook)


# The last safe ground she stood on: x, y, height. INF before there was any
func safe_place() -> Vector3:
	return _safe_place


func add_key(area: String, key: StringName):
	_keys[area + "/" + key] = keys(area, key) + 1
	keys_changed.emit()


func keys(area: String, key: StringName) -> int:
	return _keys.get(area + "/" + key, 0)


# A big key is kept for all big doors. False without one
func use_key(area: String, key: StringName) -> bool:
	if keys(area, key) < 1: return false
	if key != Reward.BIG_KEY: _keys[area + "/" + key] -= 1
	keys_changed.emit()
	return true


func add_scales(count: int):
	scales += count
	scales_changed.emit(scales)


# Shows that it isn't enough when it isn't
func can_pay_for(spell: Spell) -> bool:
	var is_enough := spell.cost_now(spellbook, self) <= mana.current
	if not is_enough:
		mana.lacked.emit()
		Sound.play(&"refuse")
	return is_enough


func cast(spell: Spell):
	if not spell.can_cast(SpellCast.new(self, spellbook)):
		Sound.play(&"refuse")
		return
	if not mana.spend(spell.cost_now(spellbook, self)): return
	Sound.play(spell.sound)
	spellbook.cast(spell, self)


func swing_sword():
	weapon.swing(facing)


# While a hit throws it back
func is_hurt() -> bool:
	return is_pushed() and hurtbox.is_invulnerable()


func is_rolling() -> bool:
	return _roll_left > 0.0


# From 0 to 1
func roll_progress() -> float:
	return 1.0 - _roll_left / ROLL_SECONDS


# Whether she walks against something she can push
func is_leaning() -> bool:
	return _is_leaning


func can_roll() -> bool:
	return is_grounded and not is_rolling() and not is_pushed()


# Where she is walking, or else ahead
func roll():
	_roll_direction = direction.normalized() if direction != Vector2.ZERO else facing
	_roll_left = ROLL_SECONDS
	Sound.play(&"roll")


# Opens or picks up what is ahead. With something in her hands, throws it when walking and puts it
# down when standing
func use_hands():
	if not is_instance_valid(carrying):
		var usable := _find_usable()
		if usable:
			used.emit(usable)
			return
		var holder := _find_holder()
		var body := _find_carriable()
		if holder: _take_from(holder)
		elif body:
			pick_up(body)
			Sound.play(&"pick_up")
	elif direction != Vector2.ZERO: _throw_ahead()
	else: _put_down()


func _throw_ahead():
	throw(facing * THROW_SPEED, THROW_RISE)
	Sound.play(&"throw")


# What she carries can't leave its room, so it goes back to where it started
func let_go():
	if not is_instance_valid(carrying): return
	var body := carrying
	throw(Vector2.ZERO, 0.0)
	body.go_home()


func can_act() -> bool:
	return super() and _recovery_left <= 0.0 and not is_dead()


# Then she can swim
func is_sea_dragon() -> bool:
	return _has_status(&"can_swim")


func is_dead() -> bool:
	return health.is_empty()


# Enemies leave her alone once she is dead
func is_unseen() -> bool:
	return super() or is_dead()


func _on_died():
	Sound.play(&"death")
	if is_instance_valid(carrying): throw(Vector2.ZERO, 0.0)
	for status in statuses():
		if status.can_swim: remove_status(status)


func _tick_death(delta: float):
	var was_shown := _death_left <= 0.0
	_death_left -= delta
	if _death_left <= 0.0 and not was_shown: death_shown.emit()


func _decide(delta: float):
	if is_dead(): _tick_death(delta)
	_recovery_left -= delta
	_tick_roll(delta)
	if not _is_leaning: _leaned = 0.0
	_is_leaning = false
	super(delta)
	hurtbox.is_dodging = is_rolling() or is_dead()
	if is_dead(): visual.blink(false)
	if is_hurt() and is_instance_valid(carrying): throw(Vector2.ZERO, 0.0)
	weapon.hitbox.elevation = elevation
	if is_grounded: _remember_safe_place()
	if not is_dead(): _collect()


func _walk_velocity(delta: float) -> Vector2:
	var walking := super(delta)
	if is_rolling():
		_has_rolled_off = not is_grounded
		return _roll_direction * ROLL_SPEED
	if is_grounded: _has_rolled_off = false
	return Vector2.ZERO if _has_rolled_off else walking


func _on_walk_blocked(walking: Vector2, delta: float):
	if is_rolling(): return
	super(walking, delta)
	if is_grounded and not is_instance_valid(carrying): _lean(delta)


func _is_held_up() -> bool:
	return is_rolling() or super()


func _floats() -> bool:
	return is_sea_dragon()


func _on_sank(cell: Vector2i):
	if space is Room and space.is_drop(cell):
		(space as Room).dropped.emit(self, cell)
		return
	hurt(FALL_DAMAGE)
	_recovery_left = RECOVERY_SECONDS
	if _safe_place != Vector3.INF: teleport(Vector2(_safe_place.x, _safe_place.y), _safe_place.z)


func _collect():
	for body in space.bodies_in(bounds(), elevation - Space.STEP, top(), self):
		var pickup := body as Pickup
		if not pickup or pickup.reward and not pickup.reward.is_useful_to(self): continue
		pickup.queue_free()
		if pickup is LostItem: journal.keep(pickup)
		if pickup.reward and pickup.reward.is_grand(): receive(pickup.reward)
		else:
			if pickup.reward: pickup.reward.give_to(self)
			Sound.play(pickup.sound)
		pickup.collected.emit()


func _remember_safe_place():
	for cell in space.cells_in(bounds()):
		if not space.is_safe(cell, elevation): return
	_safe_place = Vector3(global_position.x, global_position.y, elevation)


func _tick_roll(delta: float):
	var was_rolling := is_rolling()
	_roll_left -= delta
	if was_rolling and not is_rolling() and _is_almost_across(): _roll_left = delta / 2


func _is_almost_across() -> bool:
	if not _is_over_hole(global_position): return false
	return not _is_over_hole(global_position + _roll_direction * ROLL_GRACE)


func _is_over_hole(point: Vector2) -> bool:
	return space.ground_at(space.cell_at(point)) in [Space.Ground.WATER, Space.Ground.PIT]


func _take_from(holder: RewardHolder):
	if holder.is_sealed():
		noticed.emit("It won't open while its guardian stands")
		Sound.play(&"refuse")
	var reward := holder.take()
	if reward: receive(reward)


func receive(reward: Reward):
	reward.give_to(self)
	if reward.is_grand(): gained.emit(reward.picture(), reward.describe().capitalize(), true)
	else: Sound.play(&"reward")
	reward_taken.emit(reward)


# As the game stops right after it, the picture has to change now
func hold_up():
	facing = Vector2.DOWN
	is_holding_up = true
	appear()
	is_holding_up = false


# Null when there is nobody ahead
func _find_usable() -> Body:
	var ahead := global_position + facing * GRAB_REACH
	var found: Body = null
	for body in _bodies_in_reach(): # The nearest to where she reaches, as some lie flat beside each other
		if body.is_usable() and (not found or body.global_position.distance_squared_to(ahead) < found.global_position.distance_squared_to(ahead)): found = body
	return found


# Null when there is nothing left to take ahead
func _find_holder() -> RewardHolder:
	for body in _bodies_in_reach():
		var holder := body as RewardHolder
		if holder and not holder.is_taken: return holder
	return null


# Null when there is nothing. Only light things, and nobody alive
func _find_carriable() -> Body:
	for body in _bodies_in_reach():
		if body is not Actor and body is not Pickup and not body.is_fixed and body.weight() == Weight.LIGHT: return body
	return null


func _bodies_in_reach() -> Array[Body]:
	var area := bounds()
	area.position += facing * GRAB_REACH
	return space.bodies_in(area.merge(bounds()), elevation, top(), self)


# Keeps it when there is no place
func _put_down():
	var body := carrying
	for distance: float in [PUT_DOWN_DISTANCE, PUT_DOWN_DISTANCE + Space.TILE]:
		var place := space.center_of(space.cell_at(global_position + facing * distance))
		if space.is_blocked(body, Rect2(place - body.footprint / 2, body.footprint), elevation): continue
		throw(Vector2.ZERO, 0.0)
		body.teleport(place, elevation)
		return


# Pushes what is in the way one tile further, after a moment
func _lean(delta: float):
	if direction.normalized().dot(facing) < 0.9: return
	for body in _solid_bodies_ahead(4.0):
		var offset := body.global_position - global_position
		if absf(offset.dot(facing.orthogonal())) > LEAN_WIDTH or body.is_fixed or body.weight() == Weight.HEAVY: continue
		_is_leaning = true
		if not body.can_be_nudged() and not body.is_stopped(): return
		_leaned += delta
		if _leaned < LEAN_SECONDS: return
		_leaned = 0.0
		Sound.play(&"push")
		if body.is_stopped(): body.save_step(facing)
		elif body.is_sliding(): body.push(facing * SLIDE_PUSH_SPEED)
		else: body.nudge(facing * Space.TILE)
		return


func _solid_bodies_ahead(distance: float) -> Array[Body]:
	var area := bounds()
	area.position += facing * distance
	return space.bodies_in(area, elevation + Space.STEP, top(), self).filter(func(body: Body) -> bool: return body.is_solid())
