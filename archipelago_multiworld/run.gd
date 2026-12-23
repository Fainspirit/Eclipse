class_name MultiworldRun extends RefCounted

# One seed being played: its world, the items received and the locations checked. Saved after
# every change, so it can go on without the server and catch up later

const RUNS = "runs"
const WORLDS = "worlds" # The apworld looks for saved worlds here
const PREMADE_FOLDER = "res://archipelago_multiworld/worlds"

static var folder := "user://multiworld" # Tests use their own

var server := ""
var slot := ""
var seed_name := ""
var plan := {} # See plan.py in the apworld
var goal := {} # item: a name, count
var received: Array[int] = [] # Item ids, in the server's order
var checked: Array[int] = [] # Location ids


# The saved run of this seed, or a new one
static func open(seed_of_run: String, slot_name: String) -> MultiworldRun:
	var run := MultiworldRun.new()
	run.seed_name = seed_of_run
	run.slot = slot_name
	if FileAccess.file_exists(run.path()): run._read(run.path())
	return run


# The one saved last, or null
static func latest() -> MultiworldRun:
	var newest := ""
	var newest_time := -1
	var runs := folder.path_join(RUNS)
	if not DirAccess.dir_exists_absolute(runs): return null
	for file in DirAccess.get_files_at(runs):
		var time := FileAccess.get_modified_time(runs.path_join(file))
		if file.get_extension() != "json" or time <= newest_time: continue
		newest = runs.path_join(file)
		newest_time = time
	if not newest: return null
	var run := MultiworldRun.new()
	return run if run._read(newest) else null


func path() -> String:
	return folder.path_join(RUNS).path_join(("%s_%s" % [seed_name, slot]).validate_filename() + ".json")


func to_data() -> Dictionary:
	return {"server": server, "slot": slot, "seed_name": seed_name, "plan": plan, "goal": goal, "received": received, "checked": checked}


func save() -> bool:
	return _write(path(), to_data())


# Keeps this run's world for future seeds. Returns what went wrong, or nothing
func save_world(world_name: String) -> String:
	var allowed := RegEx.create_from_string("^[A-Za-z0-9_-]+$")
	if not allowed.search(world_name): return "Use only letters, digits, _ and - in the name"
	var file := folder.path_join(WORLDS).path_join(world_name + ".json")
	if FileAccess.file_exists(file) or FileAccess.file_exists(PREMADE_FOLDER.path_join(world_name + ".json")):
		return "There already is a world called " + world_name
	var world := plan.duplicate(true)
	world.name = world_name
	return "" if _write(file, world) else "Could not write " + file


func is_goal_reached(items: MultiworldItems) -> bool:
	var count := 0
	for id in received:
		if items.name_of(id) == goal.get("item", ""): count += 1
	return goal.has("count") and count >= goal.count


# JSON only has decimal numbers; ids have to stay whole
static func whole_numbers(value: Variant) -> Variant:
	if value is float and value == floorf(value): return int(value)
	if value is Array: return value.map(whole_numbers)
	if value is Dictionary:
		var result := {}
		for key in value: result[key] = whole_numbers(value[key])
		return result
	return value


func _read(file: String) -> bool:
	var data: Variant = whole_numbers(JSON.parse_string(FileAccess.get_file_as_string(file)))
	if data is not Dictionary: return false
	server = data.get("server", "")
	slot = data.get("slot", "")
	seed_name = data.get("seed_name", "")
	plan = data.get("plan", {})
	goal = data.get("goal", {})
	received.assign(data.get("received", []))
	checked.assign(data.get("checked", []))
	return true


# Through a second file, so a crash can't leave half a save
func _write(file: String, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	var writer := FileAccess.open(file + ".new", FileAccess.WRITE)
	if not writer: return false
	writer.store_string(JSON.stringify(data, "\t"))
	writer.close()
	return DirAccess.rename_absolute(file + ".new", file) == OK
