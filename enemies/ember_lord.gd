class_name EmberLord extends Boss

# Burns so hot that nothing gets through to him. Cold damps his fire a little each time, and a rain of fire uses it up;
# stopped in the middle of one, it goes out for longer. Then he can be hurt, until it flares up again

const DAMPS = 3 # Times cold has to touch him before his fire is out. Placeholder
const SPENT_SECONDS = 2.6 # Placeholder
const STARTLED_SECONDS = 5.0 # When his rain was stopped. Placeholder

var is_raining := false # Set by its state

var _damps_left := DAMPS
var _spent_left := 0.0


func is_spent() -> bool:
	return _spent_left > 0.0


# His fire is out for a while
func spend(seconds := SPENT_SECONDS):
	_spent_left = maxf(_spent_left, seconds)
	_damps_left = DAMPS
	Sound.play(&"water")


func look() -> StringName:
	return &"spent" if is_spent() else &""


func start_over():
	super()
	_spent_left = 0.0
	_damps_left = DAMPS


func hurt(amount: int):
	if is_spent(): super(amount)


# Nothing holds him while he burns, but time
func add_status(status: StatusData):
	if not is_spent() and not status.stops_time and status.stops_acting: return
	if status.stops_time and is_raining: spend(STARTLED_SECONDS)
	super(status)


func _decide(delta: float):
	super(delta)
	if not is_spent(): return
	_spent_left -= delta
	if not is_spent(): Sound.play(&"fire")


func _on_touched(element: Element.Kind):
	if is_spent() or element not in hurt_by:
		super(element)
		return
	_damps_left -= 1
	Sound.play(&"water")
	if _damps_left <= 0: spend()


# The sword does nothing to his fire
func _blocks(attack: AttackData, away: Vector2, element: Element.Kind) -> bool:
	return element == Element.Kind.NONE and not is_spent() or super(attack, away, element)
