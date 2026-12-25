extends TestCase

# Checks the title screen, the pause menu and the settings

const MAIN = "res://main/main.tscn"


func test_title_to_a_run_and_back():
	WorldRun.folder = "user://test_menus_%d" % OS.get_process_id()
	TitleScreen.is_wanted = true
	await _start()
	_expect(_title().visible, true, "the title screen")
	_expect(paused, true, "the game waits")
	_expect(_title()._choices.has(TitleScreen.Choice.CONTINUE), false, "nothing to go on with")
	await _save_shot("title")
	await _press_in_menu(&"ui_accept") # The Old Kingdom
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	_expect(session.run != null and session.run.plan.name == "old_kingdom", true, "a run of the Old Kingdom")
	_expect(_title().visible or paused, false, "the title is gone")
	current_scene.player.add_scales(4)
	await _press_in_menu(&"pause")
	_expect(_pause().visible and paused, true, "paused")
	await _save_shot("pause")
	for i in 4: await _press_in_menu(&"move_down")
	await _press_in_menu(&"ui_accept")
	await _settle()
	_expect(_title().visible, true, "the title again")
	_expect(session.run, null, "run")
	_expect(_title()._choices[0], TitleScreen.Choice.CONTINUE, "first choice")
	await _press_in_menu(&"ui_accept")
	await _settle()
	_expect(session.run != null, true, "the run goes on")
	_expect(current_scene.player.scales, 4, "scales")
	session.run = null
	for file in DirAccess.get_files_at(WorldRun.folder.path_join("runs")): DirAccess.remove_absolute(WorldRun.folder.path_join("runs").path_join(file))
	DirAccess.remove_absolute(WorldRun.folder.path_join("runs"))
	DirAccess.remove_absolute(WorldRun.folder)


func test_older_runs_can_be_played():
	WorldRun.folder = "user://test_runs_%d" % OS.get_process_id()
	for i in 6:
		var run := WorldRun.open("run_%d" % i, "alone")
		run.plan = WorldGenerator.new().complete(WorldRun.read_world("old_kingdom"))
		run.goal = {"item": "Gemstone", "count": 7}
		for j in i: run.received.append(1001)
		run.save()
	OS.delay_msec(1100) # Files only know the second they were saved in
	TitleScreen.is_wanted = true
	await _start()
	_expect(_title()._choices.has(TitleScreen.Choice.OLDER_RUNS), true, "older runs to pick from")
	await _save_shot("title_older")
	await _press_in_menu(&"move_down")
	await _press_in_menu(&"ui_accept")
	var list := _title()._runs
	_expect(list.visible and list._shown.size() == RunList.PER_PAGE, true, "a page of runs")
	await _save_shot("title_runs")
	await _press_in_menu(&"ui_cancel")
	_expect(_title()._list.is_listening, true, "back at the first list")
	await _press_in_menu(&"ui_accept") # Still at the older runs
	for i in RunList.PER_PAGE: await _press_in_menu(&"move_down")
	await _press_in_menu(&"ui_accept")
	_expect(list._shown.size(), 2, "runs on the second page")
	var wanted := list._shown[0].seed_name
	await _press_in_menu(&"ui_accept")
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	_expect(session.run.seed_name if session.run else "", wanted, "run being played")
	_expect(WorldRun.latest().seed_name if WorldRun.latest() else "", wanted, "the last one played")
	session.run = null
	for file in WorldRun.files(): DirAccess.remove_absolute(file)
	DirAccess.remove_absolute(WorldRun.folder.path_join("runs"))
	DirAccess.remove_absolute(WorldRun.folder)


func test_fonts_have_every_letter():
	var used := {}
	for folder in ["enemies", "hud", "main", "menus", "objects", "people", "shared", "spells", "world"]:
		for file in _files_in("res://" + folder):
			if file.get_extension() not in ["gd", "json", "tscn", "tres"]: continue
			for letter in FileAccess.get_file_as_string(file): used[letter] = true
	for font_name: String in ["text", "text_outlined", "title", "title_outlined"]:
		var font: Font = load("res://assets/fonts/%s.fnt" % font_name)
		for letter: String in used: if letter > " ": _expect(font.has_char(letter.unicode_at(0)), true, "%s in %s" % [letter, font_name])


func test_pausing():
	await _start()
	var giver: QuestGiver = load("res://people/placeholder_quest_giver.tscn").instantiate()
	giver.quest = "boars"
	current_scene.world.current_room.admit(giver)
	giver.has_started = true
	giver.progress = 1
	await _press_in_menu(&"pause")
	await _press_in_menu(&"move_down")
	await _press_in_menu(&"ui_accept")
	_expect(_pause()._text.text, "- Defeat 4 boars for Elder Moss: 1 of 4", "the quest list")
	await _save_shot("pause_quests")
	await _press_in_menu(&"ui_cancel")
	_expect(_pause()._list.is_listening, true, "back at the list")
	await _press_in_menu(&"pause")
	await _wait(4)
	_expect(_pause().visible or paused, false, "still paused")


func test_map():
	await _start()
	var map: MapScreen = current_scene.map_screen
	var world: World = current_scene.world
	await _press_in_menu(&"map")
	_expect(map.visible and paused, true, "the map, which stops the game")
	_expect(map.shown_rooms(), [world.find(^"Field")] as Array[Object], "only the room she has seen")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_RIGHT_STICK
	button.pressed = true
	map._input(button)
	await _wait(4)
	_expect(map.visible or paused, false, "still open")
	world._put_player(Vector3(-900, 600, 0))
	_expect(map.shown_rooms().size(), 2, "rooms after going to the next one")
	var kept := world.to_data()
	await _start()
	current_scene.world.load_data(kept)
	_expect(current_scene.map_screen.shown_rooms().size(), 2, "rooms after loading")


func test_map_of_a_world():
	WorldRun.folder = "user://test_menus_%d" % OS.get_process_id()
	await _start()
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("play_world old_kingdom 3")
	await _settle()
	var world: World = current_scene.world
	var map: MapScreen = current_scene.map_screen
	for room_name in ["Village", "Castle", "Farm", "Desert", "Mountain", "River", "Falls", "RiverRoad", "EasternRuins", "FrozenLake", "HollowMouth", "GreatStump", "RootCellar"]: world._seen[StringName(room_name)] = true
	world.current_room = world.find(^"Home")
	await _press_in_menu(&"map")
	_expect(map.shown_rooms().size(), 11, "seen rooms outside, with home")
	_expect(map.name_of(world.find(^"FrozenLake")), "Frozen Lake", "the name on a land")
	await _save_shot("map_outside")
	await _press_in_menu(&"map")
	await _wait(4)
	world.current_room = world.find(^"HollowMouth")
	await _press_in_menu(&"map")
	_expect(map.title(), "Woods Hollow", "the title in a dungeon")
	_expect(map.shown_rooms().size(), 3, "seen rooms of the dungeon")
	_expect(map.name_of(world.find(^"RootCellar")), "", "the name on a room of a dungeon")
	await _save_shot("map_dungeon")
	await _press_in_menu(&"pause")
	await _wait(4)
	_expect(map.visible or paused, false, "still open")
	session.run = null
	for file in DirAccess.get_files_at(WorldRun.folder.path_join("runs")): DirAccess.remove_absolute(WorldRun.folder.path_join("runs").path_join(file))
	for folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(folder))


func test_spell_menu_with_keys():
	await _start()
	var menu: SpellMenu = current_scene.spell_menu
	await _press_in_menu(&"menu")
	_expect(menu.visible and paused, true, "the spell menu")
	await _press_key(KEY_D)
	_expect(_focused(menu), 1, "spell after D")
	await _press_key(KEY_S)
	_expect(_focused(menu), 9, "spell after S")
	await _press_key(KEY_A)
	await _press_key(KEY_W)
	_expect(_focused(menu), 0, "spell after A and W")
	await _press_key(KEY_RIGHT)
	_expect(_focused(menu), 1, "one step for an arrow key")
	var spell := (menu.grid.get_child(1) as SpellIcon).spell
	await _press_key(KEY_F)
	_expect(current_scene.player.spellbook.slots[0], spell, "the first spell after F")
	await _save_shot("spell_menu")
	await _press_key(KEY_ESCAPE)
	await _wait(4)
	_expect(menu.visible or paused, false, "still open")


func test_spells_by_mouse():
	await _start()
	var menu: SpellMenu = current_scene.spell_menu
	var picker: SpellPicker = current_scene.spell_picker
	var book: Spellbook = current_scene.player.spellbook
	await _press_in_menu(&"menu")
	var icons := menu.grid.get_children()
	await _click(icons[5], MOUSE_BUTTON_RIGHT)
	_expect(book.slots[0], (icons[5] as SpellIcon).spell, "first spell after a right click")
	await _click(icons[6], MOUSE_BUTTON_LEFT)
	_expect(book.slots[1], (icons[6] as SpellIcon).spell, "second spell after a left click")
	await _press_in_menu(&"menu")
	await _wait(4)
	await _click(current_scene.hud.spell_icons[0], MOUSE_BUTTON_LEFT)
	_expect(picker.visible and paused, true, "the picker after a click on the HUD")
	await _save_shot("picker_by_mouse")
	await _click(picker._icons[3], MOUSE_BUTTON_LEFT)
	await _wait(4)
	_expect(picker.visible or paused, false, "still open")
	_expect(book.slots[0], picker._icons[3].spell, "first spell after the click")
	_expect(current_scene.player.weapon.is_swinging(), false, "a click in the picker swings the sword")
	await _click(current_scene.hud.spell_icons[1], MOUSE_BUTTON_LEFT)
	var before := picker._cursor
	await _click(picker._icons[before], MOUSE_BUTTON_WHEEL_DOWN)
	_expect(picker._cursor, before + 1, "the next spell after turning the wheel")
	await _press_key(KEY_ESCAPE)
	await _wait(4)
	_expect(picker.visible or paused, false, "still open after Escape")


# Also what runs say about where things lie
func test_words_fit_the_dialog():
	await _start()
	var dialog: Dialog = current_scene.dialog
	var words := {}
	for quest: Dictionary in QuestGiver.all().values(): for part in ["ask", "wait", "done", "after", "task"]: _collect(quest.get(part, ""), "quest " + quest.name, words)
	for story: String in StoryTeller.all(): _collect(StoryTeller.all()[story], "story " + story, words)
	var map := MapBuilder.read_map("old_kingdom")
	for room: Dictionary in map.rooms: for body: Dictionary in room.get("bodies", []): _collect(body.get("with", {}), "%s in %s" % [body.get("name", body.scene), room.name], words)
	for room: Dictionary in map.rooms: _collect(room.get("location_details", {}), room.name, words)
	for file in _files_in("res://people"):
		if file.get_extension() != "tscn": continue
		var person := (load(file) as PackedScene).instantiate()
		if person is Talker:
			_collect(person.words, file, words)
			_collect(person.thought, file, words)
		person.free()
	var run := WorldRun.new()
	run.plan = WorldGenerator.new().complete(WorldRun.read_world("old_kingdom"))
	var items := RunItems.new()
	for i in run.plan.locations.size(): run.placed.append(items.all()[i % items.all().size()].id)
	_collect(RunHints.new(run, items).rumors().values(), "hints of a run", words)
	for text: String in words: _expect(dialog.lines_of(text) <= Dialog.LINES, true, "%s: %s" % [words[text], text])
	_expect(words.size() > 300, true, "%d texts" % words.size())


func test_dialog_has_room():
	await _start()
	var dialog: Dialog = current_scene.dialog
	dialog.ask("Elder Moss", "One line.")
	var small := dialog._frame()
	await _press_in_menu(&"grab")
	await _save_shot("dialog_short")
	await _press_in_menu(&"grab")
	await _wait(4)
	dialog.ask("Elder Moss", "One line, and then another that goes on until there is no more room in the first, nor in the second one, which is where it ends.", ["Yes", "No"])
	_expect(dialog._frame().size.y > small.size.y, true, "answers have room of their own")
	_expect(dialog._speaker.position.y + dialog._speaker.size.y <= dialog._frame().position.y + 4.0, true, "the name is above the box")
	await _press_in_menu(&"grab")
	await _save_shot("dialog_answers")
	await _press_in_menu(&"grab")
	await _wait(4)
	_expect(dialog._words.get_line_count() * dialog._words.get_line_height() <= dialog._words.size.y, true, "all lines are seen")


func test_settings():
	await _start()
	var before := Settings.music
	await _press_in_menu(&"pause")
	for i in 2: await _press_in_menu(&"move_down")
	await _press_in_menu(&"ui_accept")
	await _press_in_menu(&"move_left")
	_expect(Settings.music, before - 1, "music volume")
	await _save_shot("pause_settings")
	for i in Settings.HIGHEST: await _press_in_menu(&"move_left")
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), true, "silent music")
	Settings.music = before
	Settings.apply()
	await _press_in_menu(&"ui_cancel")
	await _press_in_menu(&"ui_cancel")
	await _wait(4)
	_expect(paused, false, "still paused")


# --- Helpers ---


# Texts of the keys that hold what is shown in the dialog, wherever they are
func _collect(data: Variant, place: String, words: Dictionary):
	if data is String: if data: words[data] = place
	if data is Array or data is PackedStringArray: for part: Variant in data: _collect(part, place, words)
	if data is Dictionary:
		for key: String in data:
			if key in ["if", "learn", "options", "hint_for", "look", "looks", "story", "part", "aside", "quest", "what", "reward", "scene", "speaker", "only", "kind", "name"]: continue
			if data[key] is String and key not in ["words", "thought", "say", "text"]: continue
			_collect(data[key], place, words)


func _focused(menu: SpellMenu) -> int:
	return root.gui_get_focus_owner().get_index() if menu.visible else -1


func _press_key(key: Key):
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = is_pressed
		Input.parse_input_event(event)
		for i in 2: await process_frame


func _click(icon: Control, button: MouseButton):
	var place := root.get_final_transform() * icon.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = place
	motion.global_position = place
	motion.relative = Vector2.ONE
	Input.parse_input_event(motion)
	await process_frame
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = place
		event.global_position = place
		event.button_index = button
		event.pressed = is_pressed
		Input.parse_input_event(event)
		for i in 2: await process_frame


func _start():
	paused = false
	change_scene_to_file(MAIN)
	await _settle()


func _settle():
	for i in 6: await process_frame


func _title() -> TitleScreen:
	return current_scene.title_screen


func _pause() -> PauseMenu:
	return current_scene.pause_menu


func test_things_she_carries():
	await _start()
	var menu: SpellMenu = current_scene.spell_menu
	var journal: Journal = current_scene.player.journal
	var savings: LostItem = load("res://people/placeholder_savings.tscn").instantiate()
	savings.position = current_scene.player.position
	current_scene.world.current_room.admit(savings)
	await _wait(3)
	_expect(journal.things.keys(), ["savings"], "what she carries")
	current_scene.player.add_key(current_scene.world.current_room.area_name(), Reward.SMALL_KEY)
	await _press_in_menu(&"menu")
	await _press_in_menu(&"next_spell_1")
	_expect(menu.page == 1 and menu.things.visible and not menu.grid.visible, true, "the page of things")
	_expect(menu.things.rows().map(func(row: Dictionary) -> String: return row.title), ["Perrin's savings", "Small key"], "what it lists")
	await _save_shot("things")
	await _press_in_menu(&"ui_cancel")
	await _wait(4)
	_expect(menu.visible or paused, false, "still open")
	var kept := journal.to_data()
	journal.give_back("savings")
	_expect(journal.things.is_empty(), true, "given back")
	journal.load_data(JSON.parse_string(JSON.stringify(kept)))
	_expect(journal.things.savings.title, "Perrin's savings", "after loading")


func test_fanfare():
	await _start()
	var me: Player = current_scene.player
	Fanfare.is_wanted = true
	me.receive(_reward("more_health", 1))
	await _wait(20)
	_expect(paused, true, "the game stands still")
	await _save_shot("fanfare")
	await _wait(150)
	_expect(paused, false, "still standing")
	me.receive(_reward("scales", 5))
	await _wait(2)
	_expect(paused, false, "a pause for golden scales")
	me.gained.emit(null, "From elsewhere", false)
	await _wait(10)
	_expect(paused, false, "a pause for what comes from elsewhere")
	me.receive(_reward("more_health", 1))
	for i in 45: await process_frame
	await _press_in_menu(&"grab")
	await _wait(6)
	_expect(paused, false, "a button ends it")
	Fanfare.is_wanted = false


func _reward(part: String, value: Variant) -> Reward:
	var reward := Reward.new()
	reward.set(part, value)
	return reward
