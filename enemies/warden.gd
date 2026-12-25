class_name Warden extends Enemy

# Can't be defeated. Walks its route, and whoever it sees ahead is caught. Draws what it sees on the ground

signal caught(player: Player)
signal sent_back # She is to go back to where she came into the room. The World does that

const CONE_COLOR = Color(1.0, 0.878, 0.4, 0.16) # Placeholder
const CONE_RAYS = 16

@export var patrol: PatrolState # Says how far and wide it sees
@export var is_sending_back := true # Off when something else handles `caught`
@export var light_distance := 0.0 # Pixels it sees who carries a light, such as in the dark. Nothing when it sees further anyway
@export var mercy_seconds := 1.5 # Before it can catch again, placeholder

var _mercy_left := 0.0
var _cone := Node2D.new()


func _ready() -> void:
	super()
	update_harm()
	_cone.draw.connect(_draw_cone)
	add_child(_cone)


func notice(target: Body):
	if target is not Player or _mercy_left > 0.0: return
	_mercy_left = mercy_seconds
	Sound.play(&"clang")
	caught.emit(target)
	if is_sending_back: sent_back.emit()


func sees(body: Body, distance: float, half_angle: float) -> bool:
	return super(body, _reach_to(body, distance), half_angle)


func hurt(_amount: int):
	pass


func is_harmless() -> bool:
	return true


func _decide(delta: float):
	_mercy_left -= delta
	super(delta)
	_cone.z_index = -1 if layer() == 0.0 else 0 # Over the flat ground, which lies below everything
	_cone.visible = can_act()
	_cone.queue_redraw()


func _blocks(_attack: AttackData, _away: Vector2, _element: Element.Kind) -> bool:
	return true


# It climbs out again
func _on_sank(_cell: Vector2i):
	go_home()


func _reach_to(body: Body, distance: float) -> float:
	return maxf(distance, light_distance) if body and body.light_radius() > 0.0 else distance


func _draw_cone():
	var reach := _reach_to(find_target(), patrol.sight_distance)
	var points := PackedVector2Array([Vector2(0, -elevation)])
	var half := deg_to_rad(patrol.sight_angle)
	for i in CONE_RAYS + 1:
		var way := facing.rotated(lerpf(-half, half, float(i) / CONE_RAYS))
		points.append(way * maxf(sight_length(way, reach), SIGHT_STEP) - Vector2(0, elevation))
	_cone.draw_colored_polygon(points, CONE_COLOR)
