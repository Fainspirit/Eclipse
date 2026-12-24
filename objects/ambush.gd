class_name Ambush extends Zone

# On once all its foes are defeated. One that traps is on until the player walks into it, too, so gates that
# hang on it shut behind her until the fight is over

@export var foes: PackedStringArray = [] # Names of enemies in its room. They may be other ones after coming back
@export var is_trap := false

var _is_beaten := false
var _has_begun := false


func to_data() -> Dictionary:
	return {"is_beaten": true} if _is_beaten else {}


func load_data(data: Dictionary):
	_is_beaten = data.get("is_beaten", false)


func _decide(_delta: float):
	if not _is_beaten:
		_has_begun = _has_begun or _is_player_inside()
		_is_beaten = not Array(foes).any(_stands)
	is_on = _is_beaten or is_trap and not _has_begun


func _stands(foe: String) -> bool:
	var enemy := space.get_node_or_null(NodePath(foe))
	return enemy != null and not enemy.is_queued_for_deletion()
