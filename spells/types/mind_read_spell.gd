class_name MindReadSpell extends Spell

# Hears what someone or something thinks

const NO_THOUGHT = "..."


func _affect_body(spell_cast: SpellCast, body: Body):
	spell_cast.book.thought_heard.emit(body.thought if body.thought else NO_THOUGHT)
