extends Node2D

# Connects the player, world, HUD, spell menu and spell picker

@export var player: Player
@export var world: World
@export var hud: Hud
@export var spell_menu: SpellMenu
@export var spell_picker: SpellPicker
@export var dialog: Dialog
@export var saver: GameSaver


func _ready() -> void:
	player.health.changed.connect(hud.show_health)
	player.mana.changed.connect(hud.show_mana)
	player.mana.lacked.connect(hud.show_lack_of_mana)
	player.scales_changed.connect(hud.show_scales)
	player.death_shown.connect(_on_death_shown)
	player.spellbook.slots_changed.connect(hud.show_spells)
	player.spellbook.thought_heard.connect(hud.show_message)
	world.leaving_room.connect(player.spellbook.clear_all_creations)
	player.reward_taken.connect(func(reward: Reward): hud.show_message("You got " + reward.describe()))
	player.used.connect(func(body: Body): body.be_used(player, dialog))
	player.noticed.connect(hud.show_message)
	world.leaving_room.connect(player.let_go)
	world.found.connect(hud.show_message)
	world.boss_met.connect(_on_boss_met)
	spell_menu.spell_chosen.connect(player.spellbook.equip)
	spell_picker.spell_chosen.connect(player.spellbook.equip)
	spell_picker.next_wanted.connect(player.spellbook.equip_next)
	player.spellbook.slots_changed.connect(spell_picker.show_slots)
	var session := RunSession.attach(player, world, hud, spell_menu)
	Multiworld.attach(session)
	world.leaving_room.connect(hud.hide_boss)
	saver.begin(session)
	hud.show_health(player.health.current, player.health.maximum)
	hud.show_mana(player.mana.current, player.mana.maximum)
	hud.show_scales(player.scales)
	hud.show_spells(player.spellbook.slots)
	spell_menu.show_spells(player.spellbook.known)
	spell_picker.show_slots(player.spellbook.slots)
	spell_picker.show_known(player.spellbook.known)
	player.spellbook.known_changed.connect(spell_menu.show_spells)
	player.spellbook.known_changed.connect(spell_picker.show_known)


func _on_boss_met(boss: Boss):
	hud.show_boss(boss.title, boss.health.current, boss.health.maximum)
	boss.health.changed.connect(func(current: int, maximum: int): hud.show_boss(boss.title, current, maximum))


# Deferred, because the player is still in the middle of its tick
func _on_death_shown():
	saver.save_after_death() # In case the game is closed now
	var answer := await dialog.ask("", "Everything goes dark...", ["Try again from the entrance", "Go home"])
	if answer == 1: saver.save_after_death(true)
	get_tree().reload_current_scene.call_deferred()
