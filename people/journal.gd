class_name Journal extends RefCounted

# What she has seen and heard: facts that stories hang on, and the last hint. The player carries it

signal changed

var facts: Dictionary[String, bool] = {}
var rumors: Dictionary[String, PackedStringArray] = {} # What hints say in this run instead of their own words, by what they are for
var hint := "" # The last one she got, for the pause menu


func to_data() -> Dictionary:
	return {"facts": facts.keys(), "hint": hint}


func load_data(data: Dictionary):
	facts.clear()
	for fact: String in data.get("facts", []): facts[fact] = true
	hint = data.get("hint", "")
	changed.emit()


# Someone gives a hint for a spell or a location. Returns what they say, as things may not be where they usually are
func hear(topic: String, words: PackedStringArray) -> PackedStringArray:
	var said: PackedStringArray = rumors.get(topic, words)
	hint = " ".join(said)
	return said


func knows(fact: String) -> bool:
	return facts.has(fact)


func learn(new_facts: Array):
	for fact: String in new_facts: facts[fact] = true
	changed.emit()


# Whether all of them are known, or not known for ones that start with "!"
func fits(conditions: Array) -> bool:
	return conditions.all(func(condition: String) -> bool: return not knows(condition.trim_prefix("!")) if condition.begins_with("!") else knows(condition))
