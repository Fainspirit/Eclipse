class_name Bellows extends Switch

# Pumped once, they keep going, also in saves: whole parts of a dungeon run on them


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", is_on)
