class_name Boss extends Enemy

# A strong enemy that guards something. Notices the player from afar, can't be thrown around, gets faster when
# hurt, and never comes back once it is defeated

signal woke(boss: Boss)

const STATUS_SECONDS = 1.5 # It shakes off everything after that. Placeholder
const FASTEST = 0.55 # Of its pauses and warnings, when it is nearly defeated. Placeholder
const WEAKNESS_PAUSE = 150 # Ticks until its weakness hurts it again, so one spell alone takes long. Placeholder
const SCATTER = 90.0 # Pixels per second its drops fly apart

@export var title := ""
@export var drop_count := 8
@export var prize: PackedScene # Always left behind, and kept until it is taken

var is_awake := false

var _weak_again := 0 # Physics frame


func stays_gone() -> bool:
	return true


func wake():
	if is_awake: return
	is_awake = true
	woke.emit(self)
	Sound.play(&"roar")


# Back home, with all its health
func sleep():
	if not is_awake or health.is_empty(): return
	is_awake = false
	start_over()
	state_machine.start_over()


func haste() -> float:
	return lerpf(FASTEST, 1.0, float(health.current) / health.maximum)


func push(_velocity: Vector2, _strength := Weight.NORMAL, _is_blowing := false):
	pass


func add_status(status: StatusData):
	if status.mood != StatusData.Mood.NONE: return
	super(status)
	if has_status(status) and status != slip_status: _statuses[status] = minf(_statuses[status], STATUS_SECONDS) # Its own fall lasts


# Fire dies in the water it stands in. What bursts out of it does so every time
func _on_touched(element: Element.Kind):
	if element not in hurt_by or element == Element.Kind.FIRE and stands_on(Space.Ground.WATER): return
	if Engine.get_physics_frames() < _weak_again:
		if flare_reach > 0.0: burst(element, flare_reach)
		return
	_weak_again = Engine.get_physics_frames() + WEAKNESS_PAUSE
	super(element)


func _death_sound() -> StringName:
	return &"boss_defeat"


func _on_died():
	for i in drop_count:
		var pickup := _leave(drops.pick(randf())) if drops else null
		if pickup: pickup.push(Vector2.from_angle(TAU * i / drop_count) * SCATTER, Weight.HEAVY)
	drops = null
	_leave_prize()
	super()


# Where it stood at first when it fell over water or a pit, so the prize can't be lost
func _leave_prize():
	var cell := space.cell_at(global_position)
	if space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT] or space.ground_at(cell) == Space.Ground.ICE and not space.is_safe(cell, elevation): go_home()
	var pickup := _leave(prize)
	if pickup and space is Room: (space as Room).keep(pickup)
