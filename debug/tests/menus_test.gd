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
	for i in 3: await _press_in_menu(&"move_down")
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
