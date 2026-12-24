class_name RunList extends MenuList

# The saved runs as lines of a menu, a few at a time, the latest first. Only reports which one was picked

signal run_picked(run: WorldRun)

const PER_PAGE = 4
const MONTHS: Array[String] = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var _files: PackedStringArray
var _shown: Array[WorldRun] = [] # Null for one that can't be read
var _page := 0
var _items := RunItems.new()


func _ready() -> void:
	super()
	chosen.connect(_on_chosen)


func open():
	_files = WorldRun.files()
	_show_page(0)
	show()
	is_listening = true


func _show_page(page: int):
	_page = posmod(page, _page_count())
	_shown.clear()
	var lines: PackedStringArray
	var broken: Array[int] = []
	for file in _files.slice(_page * PER_PAGE, (_page + 1) * PER_PAGE):
		var time := FileAccess.get_modified_time(file) # Before it is read, since a broken one is put aside
		var run := WorldRun.read_file(file)
		if not run: broken.append(lines.size())
		_shown.append(run)
		lines.append(_describe(run, time) if run else "A run that can't be read")
	if _page_count() > 1: lines.append("More (%d of %d)" % [_page + 1, _page_count()])
	lines.append("Back")
	show_lines(lines, 0, broken)


func _page_count() -> int:
	return maxi(1, ceili(float(_files.size()) / PER_PAGE))


func _describe(run: WorldRun, time: int) -> String:
	var zone: int = Time.get_time_zone_from_system().bias * 60
	var date := Time.get_datetime_dict_from_unix_time(time + zone)
	var world := "Random world" if run.plan.get("name") == "generated" else String(run.plan.get("name", "")).capitalize()
	if run.server: world += " as " + run.slot
	return "%s,  %d of %d,  %s %d, %02d:%02d" % [world, run.goal_items(_items), run.goal.get("count", 0), MONTHS[date.month], date.day, date.hour, date.minute]


func _on_chosen(index: int):
	if index < _shown.size(): run_picked.emit(_shown[index])
	elif _page_count() > 1 and index == _shown.size(): _show_page(_page + 1)
	else: cancelled.emit()
