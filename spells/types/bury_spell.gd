class_name BurySpell extends Spell

# Puts something under the ground. Enemies dig themselves out

const ENEMY_SECONDS = 4.0 # Placeholder


func _affect_body(_spell_cast: SpellCast, body: Body):
	if body.weight() == Body.Weight.HEAVY: return
	body.bury(ENEMY_SECONDS if body is Actor else INF)
