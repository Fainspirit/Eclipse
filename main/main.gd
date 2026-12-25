extends Node2D

# Connects the player, world, HUD and menus. Starts with the title screen, unless a game is being played

@export var player: Player
@export var world: World
@export var hud: Hud
@export var spell_menu: SpellMenu
@export var spell_picker: SpellPicker
@export var dialog: Dialog
@export var saver: GameSaver
@export var title_screen: TitleScreen
@export var pause_menu: PauseMenu
@export var map_screen: MapScreen

var _session: RunSession
var _fanfare := Fanfare.new()


func _ready() -> void:
	Settings.load_and_apply()
	Sound.hush()
	player.health.changed.connect(hud.show_health)
	player.mana.changed.connect(hud.show_mana)
	player.mana.lacked.connect(hud.show_lack_of_mana)
	player.scales_changed.connect(hud.show_scales)
	player.death_shown.connect(_on_death_shown)
	player.spellbook.slots_changed.connect(hud.show_spells)
	player.spellbook.thought_heard.connect(hud.show_message)
	world.leaving_room.connect(player.spellbook.clear_all_creations)
	player.reward_taken.connect(func(reward: Reward): hud.show_message("You got " + reward.describe()))
	spell_menu.add_sibling(_fanfare)
	player.gained.connect(func(picture: Texture2D, title: String, is_here: bool): _fanfare.start(player, picture, title, is_here))
	spell_menu.things.player = player
	player.used.connect(func(body: Body): body.be_used(player, dialog))
	player.noticed.connect(hud.show_message)
	player.keys_changed.connect(_show_keys)
	world.area_entered.connect(func(_room: Room): _show_keys())
	world.leaving_room.connect(player.let_go)
	world.found.connect(hud.show_message)
	world.boss_met.connect(_on_boss_met)
	spell_menu.spell_chosen.connect(player.spellbook.equip)
	spell_picker.spell_chosen.connect(player.spellbook.equip)
	hud.spell_clicked.connect(spell_picker.open_for)
	spell_picker.next_wanted.connect(player.spellbook.equip_next)
	player.spellbook.slots_changed.connect(spell_picker.show_slots)
	_session = RunSession.attach(player, world, hud, spell_menu)
	_session.run_left.connect(func(): TitleScreen.is_wanted = true)
	Multiworld.attach(_session)
	world.leaving_room.connect(hud.hide_boss)
	if TitleScreen.is_wanted and not _session.run:
		_show_title()
		return
	TitleScreen.is_wanted = false
	pause_menu.title_wanted.connect(_go_to_title)
	pause_menu.quit_wanted.connect(_quit)
	_session.items_changed.connect(_show_goal)
	_show_goal.call_deferred()
	world.area_entered.connect(func(_room: Room): _play_music())
	world.leaving_room.connect(_play_music)
	world.boss_fell.connect(_play_music)
	saver.begin(_session)
	_play_music()
	hud.show_health(player.health.current, player.health.maximum)
	hud.show_mana(player.mana.current, player.mana.maximum)
	hud.show_scales(player.scales)
	_show_keys()
	pause_menu.journal = player.journal
	map_screen.world = world
	pause_menu.entrance_wanted.connect(world.return_to_entrance)
	hud.show_spells(player.spellbook.slots)
	spell_menu.show_spells(player.spellbook.known)
	spell_picker.show_slots(player.spellbook.slots)
	spell_picker.show_known(player.spellbook.known)
	player.spellbook.known_changed.connect(spell_menu.show_spells)
	player.spellbook.known_changed.connect(spell_picker.show_known)


# Nothing is loaded or saved behind it
func _show_title():
	hud.hide()
	get_tree().paused = true
	pause_menu.process_mode = PROCESS_MODE_DISABLED
	title_screen.picked.connect(_on_title_picked)
	Music.play_piece("title")
	title_screen.run_picked.connect(_on_run_picked)
	var runs := WorldRun.files().size()
	var has_normal_game := FileAccess.file_exists(GameSaver.file)
	title_screen.open(runs > 0 or has_normal_game, runs + int(has_normal_game) > 1 and runs > 0)


func _on_title_picked(choice: TitleScreen.Choice):
	if choice == TitleScreen.Choice.QUIT:
		get_tree().quit()
		return
	TitleScreen.is_wanted = false
	match choice:
		TitleScreen.Choice.CONTINUE: _continue()
		TitleScreen.Choice.OLD_KINGDOM: _session.console.execute("play_world old_kingdom items=home")
		TitleScreen.Choice.SHUFFLED_KINGDOM: _session.console.execute("play_world old_kingdom")
		TitleScreen.Choice.RANDOM_WORLD: _session.console.execute("new_world")
		TitleScreen.Choice.TEST_ROOMS: _session.restart()
	TitleScreen.is_wanted = _session.run == null and choice in [TitleScreen.Choice.OLD_KINGDOM, TitleScreen.Choice.SHUFFLED_KINGDOM, TitleScreen.Choice.RANDOM_WORLD]


func _on_run_picked(run: WorldRun):
	TitleScreen.is_wanted = false
	_session.start(run)


# Whatever was played last
func _continue():
	var run := WorldRun.latest()
	var saved := FileAccess.get_modified_time(GameSaver.file) if FileAccess.file_exists(GameSaver.file) else 0
	if run and FileAccess.get_modified_time(run.path()) >= saved: _session.start(run)
	else: _session.restart()


func _go_to_title():
	saver.save()
	if _session.run:
		_session.leave()
		return
	TitleScreen.is_wanted = true
	_session.restart()


func _quit():
	saver.save()
	get_tree().quit()


# Of the room she is in
func _play_music():
	Music.play_piece(world.current_room.music)


func _show_keys():
	var area := world.current_room.area_name()
	hud.show_keys(player.keys(area, Reward.SMALL_KEY), player.keys(area, Reward.BIG_KEY) > 0)


func _show_goal():
	pause_menu.goal = _session.goal_text()
	spell_menu.things.goal = pause_menu.goal


func _on_boss_met(boss: Boss):
	Music.play_piece("boss")
	hud.show_boss(boss.title, boss.health.current, boss.health.maximum)
	boss.health.changed.connect(func(current: int, maximum: int): hud.show_boss(boss.title, current, maximum))


# Deferred, because the player is still in the middle of its tick
func _on_death_shown():
	saver.save_after_death() # In case the game is closed now
	var answer := await dialog.ask("", "Everything goes dark...", ["Try again from the entrance", "Go home"])
	if answer == 1: saver.save_after_death(true)
	get_tree().reload_current_scene.call_deferred()
