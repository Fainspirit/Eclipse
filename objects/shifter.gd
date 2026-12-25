class_name Shifter extends Body

# Changes a piece of ground while all its triggers are on (or off), such as water that drains or a bridge that comes out.
# Triggers may be in other rooms. Can't be seen itself, but it can show pictures while the ground is changed

const KEEP = Space.NO_BRIDGE

@export var triggers: Array[Trigger] = []
@export var cells := Vector2i.ONE # Its size, with its own cell at the top left
@export var only := "" # Changes only this kind of ground, such as WATER. All without one
@export var ground := "" # What it becomes, such as FLOOR. The same without one
@export var level := KEEP
@export var bridge := KEEP # Level of a bridge over it
@export var stays := false # Once it changed
@export var shows: Array[Body] = [] # Only seen while it is shifted, such as a picture of what came
@export var while_off := false # While all of them are off instead

var is_shifted := false

var _before: Dictionary[Vector2i, Array] = {} # Ground, level and bridge of what it changed
var _is_new := true


func to_data() -> Dictionary:
	return {"is_shifted": true} if is_shifted and stays else {}


func load_data(data: Dictionary):
	if data.get("is_shifted", false): _shift()


# Right after loading, so nobody who was saved on changed ground falls through it
func settle():
	_decide(0.0)
	_is_new = true


func _decide(_delta: float):
	appear()
	_is_new = false


# Also before the room is seen, as its triggers may have changed in another one, and she could arrive on this ground
func appear():
	_follow_triggers()
	for body in shows: if is_instance_valid(body): body.visible = is_shifted


func _follow_triggers():
	if not (is_shifted and stays):
		var should_be := triggers.size() > 0 and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on != while_off)
		if should_be != is_shifted:
			if should_be: _shift()
			else: _shift_back()
			if not _is_new: Sound.play(&"quake")


func _shift():
	is_shifted = true
	var first := space.cell_at(global_position)
	for y in cells.y:
		for x in cells.x:
			var cell := first + Vector2i(x, y)
			var now := space.lasting_ground(cell) # Not what a spell made of it for a while
			if only and now != Space.Ground[only]: continue
			var bridge_level := KEEP if space.bridge_height(cell) == -INF else roundi(space.bridge_height(cell) / Space.TILE)
			_before[cell] = [now, space.level_at(cell), bridge_level]
			if ground: space.set_ground(cell, Space.Ground[ground])
			if level != KEEP: space.set_level(cell, level)
			if bridge != KEEP: space.set_bridge(cell, bridge)


func _shift_back():
	is_shifted = false
	for cell in _before:
		space.set_ground(cell, _before[cell][0])
		space.set_level(cell, _before[cell][1])
		if bridge != KEEP: space.set_bridge(cell, _before[cell][2])
	_before.clear()
