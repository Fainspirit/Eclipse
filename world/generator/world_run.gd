class_name WorldRun extends RefCounted

# One seed being played: its world, the items received and the locations checked. Saved after
# every change. Alone, the items are placed in it; in a multiworld, a server knows them

const RUNS = "runs"
const WORLDS = "worlds" # The apworld looks for saved worlds here
const PREMADE_FOLDER = "res://world/generator/worlds"

static var folder := "user://" # Tests use their own

var server := "" # Empty when playing alone
var slot := ""
var seed_name := ""
var plan := {} # See plan.py in the apworld
var goal := {} # item: a name, count
var received: Array[int] = [] # Item ids, in the server's order
var checked: Array[int] = [] # Location ids
var placed: Array[int] = [] # Item ids, in the order of the plan's locations. Empty in a multiworld
var game := {} # What GameSaver keeps, and how many items were given by then
var layout := 0 # The version of the builder that made its rooms
var given := 0 # How many of the received items the game being played has. Not saved here


# The saved run of this seed, or a new one
static func open(seed_of_run: String, slot_name: String) -> WorldRun:
	var run := WorldRun.new()
	run.seed_name = seed_of_run
	run.slot = slot_name
	if FileAccess.file_exists(run.path()): run._read(run.path())
	return run


# The one saved last, or null
static func latest() -> WorldRun:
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
	var run := WorldRun.new()
	return run if run._read(newest) else null


func path() -> String:
	return folder.path_join(RUNS).path_join(("%s_%s" % [seed_name, slot]).validate_filename() + ".json")


# A pre-made or saved world, or nothing when there is none
static func read_world(world_name: String) -> Dictionary:
	for place: String in [PREMADE_FOLDER, folder.path_join(WORLDS)]:
		var file := place.path_join(world_name.validate_filename() + ".json")
		if FileAccess.file_exists(file): return SaveFile.read(file)
	return {}


# 0 in a multiworld
func item_at(location: int) -> int:
	for i in placed.size(): if plan.locations[i].id == location: return placed[i]
	return 0


func to_data() -> Dictionary:
	return {"server": server, "slot": slot, "seed_name": seed_name, "plan": plan, "goal": goal, "received": received, "checked": checked, "placed": placed, "game": game, "layout": layout}


func save() -> bool:
	return SaveFile.write(path(), to_data())


# Keeps this run's world for future seeds. Returns what went wrong, or nothing
func save_world(world_name: String) -> String:
	var allowed := RegEx.create_from_string("^[A-Za-z0-9_-]+$")
	if not allowed.search(world_name): return "Use only letters, digits, _ and - in the name"
	var file := folder.path_join(WORLDS).path_join(world_name + ".json")
	if FileAccess.file_exists(file) or FileAccess.file_exists(PREMADE_FOLDER.path_join(world_name + ".json")):
		return "There already is a world called " + world_name
	var world := plan.duplicate(true)
	world.name = world_name
	return "" if SaveFile.write(file, world) else "Could not write " + file


func is_goal_reached(items: RunItems) -> bool:
	var count := 0
	for id in received:
		if items.name_of(id) == goal.get("item", ""): count += 1
	return goal.has("count") and count >= goal.count


func _read(file: String) -> bool:
	var data := SaveFile.read(file)
	if not data: return false
	server = data.get("server", "")
	slot = data.get("slot", "")
	seed_name = data.get("seed_name", "")
	plan = data.get("plan", {})
	goal = data.get("goal", {})
	received.assign(data.get("received", []))
	checked.assign(data.get("checked", []))
	placed.assign(data.get("placed", []))
	game = data.get("game", {})
	layout = data.get("layout", 0)
	return true
