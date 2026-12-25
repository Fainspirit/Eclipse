extends TestCase

# STATIC generation: takes pictures of the land outside of a drawn world, for world_map.py, which starts it. Never runs
# in the game.
#
# Options after `--`: --world=<name> --shots=<folder>. Each picture is named after its corner in the world, in pixels.
# Without the HUD and the player. Only rooms that hang together with the first one, so nothing inside

const MAIN = "res://main/main.tscn"

var _world_name := "old_kingdom"


func _run():
	WorldRun.folder = "user://test_runs_%d" % OS.get_process_id()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--world="): _world_name = argument.trim_prefix("--world=")
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(WorldRun.folder): return
	for file in _files_in(WorldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(sub_folder))


func test_take_pictures():
	change_scene_to_file(MAIN)
	await _wait(10)
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("play_world %s 3" % _world_name)
	await _wait(15)
	_expect(session.run != null, true, "a run of " + _world_name)
	if not session.run: return
	for room_name in _rooms_outside(): await _take_room(current_scene.world.room_named(room_name))
	paused = false


# Names of the rooms that lie side by side with the first one of the map, directly or over others
func _rooms_outside() -> Array:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/generator/maps/%s.json" % _world_name))
	var places := {}
	for room in map.rooms: places[room.name] = Rect2(room.at[0], room.at[1], room.rows[0].length(), room.rows.size())
	var found := [map.rooms[0].name]
	for room_name in found: # Grows while it runs
		for other in places:
			if other not in found and _touch(places[room_name], places[other]): found.append(other)
	return found


# Whether they share a side, not only a corner
func _touch(one: Rect2, other: Rect2) -> bool:
	var overlap := one.end.min(other.end) - one.position.max(other.position)
	return minf(overlap.x, overlap.y) >= 0.0 and maxf(overlap.x, overlap.y) > 0.0


func _take_room(room: Room):
	var view: Vector2 = current_scene.world.view_size
	var parts := Vector2i((room.size / view).ceil())
	for y in parts.y:
		for x in parts.x:
			await _take(room.bounds().position + (Vector2(x, y) * view).min(room.size - view))


# Paused, so nobody moves or fights while the picture is taken
func _take(corner: Vector2):
	var world: World = current_scene.world
	var middle := corner + world.view_size / 2
	paused = false
	world._put_player(Vector3(middle.x, middle.y, 0.0))
	await _wait(1)
	paused = true
	current_scene.player.hide()
	for layer in root.find_children("*", "CanvasLayer", true, false): layer.hide()
	current_scene.hud.hide()
	world.camera.global_position = corner
	world.camera.reset_physics_interpolation()
	for i in 3: await process_frame
	await _save_shot("%d_%d" % [corner.x, corner.y])
