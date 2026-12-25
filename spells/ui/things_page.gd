class_name ThingsPage extends Control

# The other page of the menu: what she carries for others and where she stands with keys and the goal

const ICON = 32.0 # Pixels
const ROW = 40.0
const MARGIN = 16.0
const MOST = 6 # Rows that fit
const KEY_NAMES = {Reward.SMALL_KEY: "Small key", Reward.BIG_KEY: "Big key"}
const NOTHING = "You carry nothing for anyone. What you find for others shows up here, until they have it back."

var player: Player
var goal := "" # Of a run

var _shown: Array[Dictionary] = [] # Kept, as a picture that is let go before the frame is drawn stays white


# Each with a picture (or none), a title and a line about it
func rows() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if goal: found.append({"picture": null, "title": "Goal", "about": goal})
	for item: String in player.journal.things:
		var thing: Dictionary = player.journal.things[item]
		found.append({"picture": load(thing.picture) if ResourceLoader.exists(thing.picture) else null, "title": thing.title, "about": _wanted_by(item)})
	var area := (player.space as Room).area_name() if player.space is Room else ""
	for key: StringName in KEY_NAMES:
		var count := player.keys(area, key)
		if count > 0: found.append({"picture": Reward.KEY_PICTURES[key], "title": KEY_NAMES[key] + (" x %d" % count if count > 1 else ""), "about": "Opens doors in this place"})
	return found


# Someone who hasn't said so yet stays a riddle
func _wanted_by(item: String) -> String:
	for giver: QuestGiver in get_tree().get_nodes_in_group(QuestGiver.GROUP):
		if giver.what == item and giver.has_started: return "%s is waiting for it" % giver.speaker
	return "Somebody must be missing this"


func _draw() -> void:
	if not player: return
	var font := get_theme_default_font()
	_shown = rows()
	if _shown.is_empty(): draw_multiline_string(font, Vector2(MARGIN, 40), NOTHING, HORIZONTAL_ALIGNMENT_LEFT, size.x - MARGIN * 2.0, MenuList.FONT_SIZE, -1, MenuList.DIM)
	for i in mini(_shown.size(), MOST):
		var top := i * ROW
		var picture: Texture2D = _shown[i].picture
		if picture:
			var side := float(picture.get_height())
			var place := Rect2(MARGIN + (ICON - minf(side, ICON)) / 2.0, top + (ICON - minf(side, ICON)) / 2.0, minf(side, ICON), minf(side, ICON))
			draw_texture_rect_region(picture, place, Rect2(0, 0, side, side))
		draw_string(font, Vector2(MARGIN + ICON + 12.0, top + 14.0), _shown[i].title, HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE, MenuList.GOLD)
		draw_string(font, Vector2(MARGIN + ICON + 12.0, top + 30.0), _shown[i].about, HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE, MenuList.PLAIN)
