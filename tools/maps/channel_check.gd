extends SceneTree

# STATIC generation: checks the channel puzzle of one room of a drawn dungeon. Never runs in the game.
#
# Usage: godot --headless --path . -s tools/maps/channel_check.gd -- --dungeon=<part of the file name> --room=<name>
#   [--goal=Lamp,!Other] (pieces that must have flow or none; all ends without it)
# Prints which states solve it, the fewest moves to one, and states that can't be left. See channel_search.gd

const SEARCH = preload("channel_search.gd")
const SHOWN = 8 # Solutions printed

var _wanted := ""
var _room := ""
var _goal: Array = []


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--dungeon="): _wanted = argument.trim_prefix("--dungeon=")
		if argument.begins_with("--room="): _room = argument.trim_prefix("--room=")
		if argument.begins_with("--goal="): _goal = Array(argument.trim_prefix("--goal=").split(",", false))
	AudioServer.set_bus_mute(0, true)
	_run.call_deferred()


func _run():
	var file := ""
	for folder in DirAccess.get_directories_at(MapBuilder.MAPS):
		for name in DirAccess.get_files_at(MapBuilder.MAPS.path_join(folder)):
			if _wanted and name.contains(_wanted) and name.ends_with(".json"): file = MapBuilder.MAPS.path_join(folder).path_join(name)
	if not file: return _fail("no dungeon file with %s in its name" % _wanted)
	var builder := MapBuilder.new()
	builder.build_dungeon(MapBuilder.read_dungeon(file))
	var holder := Node2D.new()
	root.add_child(holder)
	var rooms: Array[Room] = []
	for blueprint in builder.rooms:
		var room := blueprint.to_room()
		holder.add_child(room)
		rooms.append(room)
	for room in rooms: (room as BuiltRoom).link_to(holder)
	var room := holder.get_node_or_null(NodePath(_room)) as Room
	if not room: return _fail("no room %s. There are %s" % [_room, rooms.map(func(other: Room) -> String: return other.name)])
	var search := SEARCH.new(ChannelNet.of(room))
	search.search(_goal)
	print("%d states%s, %d solve it" % [search.states.size(), "" if search.is_complete else " (gave up, there are more)", search.solved.size()])
	for index in search.solved.slice(0, SHOWN): print("  ", search.describe(index))
	var path := search.shortest()
	if path == [null]: print("NO SOLUTION")
	else: print("fewest moves: %d %s" % [path.size(), path])
	print("states with no move: %d" % search.count_stuck())
	print("states that can't get back to the start without a reset: %d" % search.count_without_way_to([0]))
	if search.solved: print("states that can't get to a solution without a reset: %d" % search.count_without_way_to(search.solved))
	quit(0)


func _fail(problem: String):
	printerr(problem)
	quit(1)
