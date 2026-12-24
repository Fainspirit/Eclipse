class_name NewsFeed extends CanvasLayer

# BOTH: used for random worlds and for drawn ones.
#
# Short lines on the left of the screen that go away by themselves, such as who found what in a multiworld. Belongs to the
# run session, not the HUD, so a line stays while the game restarts. The console keeps all of them

const PLACE = Vector2(8, 92) # Below health, mana, scales and keys
const WIDTH = 300.0
const SECONDS = 6.0 # Placeholder
const FADE_SECONDS = 0.5
const MOST_LINES = 4 # The oldest makes room
const FONT = preload("res://assets/fonts/text_outlined.fnt")

var _lines := VBoxContainer.new()


func _ready() -> void:
	layer = 5 # Over the HUD, under the console
	process_mode = PROCESS_MODE_ALWAYS
	_lines.position = PLACE
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.add_theme_constant_override(&"separation", 0)
	add_child(_lines)


func add(text: String):
	var line := Label.new()
	line.text = text
	line.custom_minimum_size.x = WIDTH
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_font_override(&"font", FONT)
	line.add_theme_font_size_override(&"font_size", MenuList.FONT_SIZE)
	line.add_theme_constant_override(&"line_spacing", 0)
	line.add_theme_color_override(&"font_color", MenuList.PLAIN)
	if _lines.get_child_count() >= MOST_LINES: _remove(_lines.get_child(0))
	_lines.add_child(line)
	var fading := line.create_tween()
	fading.tween_interval(SECONDS)
	fading.tween_property(line, ^"modulate:a", 0.0, FADE_SECONDS)
	fading.tween_callback(_remove.bind(line))


func texts() -> PackedStringArray:
	return PackedStringArray(_lines.get_children().map(func(line: Label) -> String: return line.text))


func _remove(line: Node):
	_lines.remove_child(line)
	line.queue_free()
