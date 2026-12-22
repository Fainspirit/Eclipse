class_name DuplicateSpell extends Spell

# Makes a second one of an object, next to it


func _affect_body(spell_cast: SpellCast, body: Body):
	if body is Actor or body.is_fixed or not body.scene_file_path: return
	for way: Vector2 in [spell_cast.direction.orthogonal(), -spell_cast.direction.orthogonal(), spell_cast.direction]:
		var offset := way * (body.footprint.x + 1.0)
		var area := body.bounds()
		area.position += offset
		if spell_cast.space.is_blocked(body, area, body.elevation): continue
		var twin: Body = load(body.scene_file_path).instantiate()
		twin.position = body.position + offset
		spell_cast.space.admit(twin, body.elevation)
		spell_cast.book.set_creation(self, func(): if is_instance_valid(twin): twin.queue_free())
		return
