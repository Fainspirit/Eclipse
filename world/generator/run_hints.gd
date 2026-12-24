class_name RunHints extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# What people and plaques say in a run instead of their own words, wherever an item doesn't lie where they think. For spells
# they say where one is, for locations what is there. Alone, the run knows it; in a multiworld, the server sent it

var _run: WorldRun
var _items: RunItems


func _init(run: WorldRun, items: RunItems) -> void:
	_run = run
	_items = items


# By spell, or by location id
func rumors() -> Dictionary[String, PackedStringArray]:
	var hints: Dictionary = _run.hints if _run.hints else _from_placed()
	var homes := {}
	for location: Dictionary in _run.plan.locations: homes[int(location.id)] = location.get("home", "")
	var words: Dictionary[String, PackedStringArray] = {}
	for spell: String in hints.spells:
		var hint: Dictionary = hints.spells[spell]
		if not hint.player and homes.get(int(hint.location), "") == hint.item: continue
		if not hint.place: words[spell] = ["%s? You have that already." % hint.item]
		elif hint.player: words[spell] = ["%s is not in this world anymore." % hint.item, "%s would find it at %s." % [hint.player, hint.place]]
		else: words[spell] = ["%s has been moved, they say." % hint.item, "Look at this place: %s." % hint.place]
	for id: String in hints.places:
		var hint: Dictionary = hints.places[id]
		if hint.player: words[id] = ["Something from another world lies there: %s, for %s." % [hint.item, hint.player]]
		elif homes.get(int(id), "") != hint.item: words[id] = ["Something else lies there now: %s." % hint.item]
	return words


func _from_placed() -> Dictionary:
	var hints := {"spells": {}, "places": {}}
	var spells := {}
	for item: Dictionary in _items.all(): if item.gives.has("spell"): spells[int(item.id)] = item.gives.spell
	for id in _run.received: if spells.has(id): hints.spells[spells[id]] = {"item": _items.name_of(id), "location": 0, "place": "", "player": ""}
	for i in _run.placed.size():
		var location: Dictionary = _run.plan.locations[i]
		var item := _items.name_of(_run.placed[i])
		hints.places[str(int(location.id))] = {"item": item, "player": ""}
		if spells.has(_run.placed[i]): hints.spells[spells[_run.placed[i]]] = {"item": item, "location": location.id, "place": location.name, "player": ""}
	return hints
