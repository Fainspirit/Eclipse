class_name Flow extends Resource

# What runs through channels, such as water or energy. The file name without `flow_` is its name. Elements that
# stop or feed it arrive over the ground, from any spell that carries them

const FOLDER = "res://objects/data"
const PREFIX = "flow_"

@export var element := Element.Kind.NONE # What bodies on a filled channel are touched with
@export var keeps_touching := false # All the time, and not only when it arrives
@export var stopped_by: Dictionary[Element.Kind, int] = {} # Element to the row of the channel sheet it then shows
@export var stop_seconds := 8.0 # Placeholder
@export var freed_by: Array[Element.Kind] = [] # Lets it run again before that
@export var fed_by: Array[Element.Kind] = [] # Makes a channel a source for a moment
@export var feed_seconds := 4.0 # Placeholder
@export var row := 1 # Of its first frame in the channel sheet
@export var frames := 4
@export var frames_per_second := 6.0

var name := ""

static var _all: Array[Flow] = []


# In the order they claim channels: by file name
static func all() -> Array[Flow]:
	if _all: return _all
	var files := Array(ResourceLoader.list_directory(FOLDER))
	files.sort()
	for file: String in files:
		if not file.begins_with(PREFIX) or file.get_extension() != "tres": continue
		var flow: Flow = load(FOLDER.path_join(file))
		flow.name = file.get_basename().trim_prefix(PREFIX)
		_all.append(flow)
	return _all


static func named(wanted: String) -> Flow:
	for flow in all(): if flow.name == wanted: return flow
	return null
