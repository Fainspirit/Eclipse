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
	await _press_in_menu(&"map")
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
	for room_name in ["Village", "Castle", "Farm", "Desert", "Mountain", "River", "HollowMouth", "GreatStump", "RootCellar"]: world._seen[StringName(room_name)] = true
	world.current_room = world.find(^"Home")
	await _press_in_menu(&"map")
	_expect(map.shown_rooms().size(), 7, "seen rooms outside, with home")
	await _save_shot("map_outside")
	await _press_in_menu(&"map")
	await _wait(4)
	world.current_room = world.find(^"HollowMouth")
	await _press_in_menu(&"map")
	_expect(map.title(), "Woods Hollow", "the title in a dungeon")
	_expect(map.shown_rooms().size(), 3, "seen rooms of the dungeon")
	await _save_shot("map_dungeon")
	await _press_in_menu(&"pause")
	await _wait(4)
	_expect(map.visible or paused, false, "still open")
	session.run = null
	for file in DirAccess.get_files_at(WorldRun.folder.path_join("runs")): DirAccess.remove_absolute(WorldRun.folder.path_join("runs").path_join(file))
	for folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(folder))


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
