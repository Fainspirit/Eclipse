extends TestCase

# Checks that the game is saved and goes on where it was, in a folder of its own

const MAIN = "res://main/main.tscn"
const FOLDER = "user://test_saves_%d"


func _run():
	GameSaver.file = (FOLDER % OS.get_process_id()).path_join("game.json")
	WorldRun.folder = FOLDER % OS.get_process_id()
	await super()


func _finalize() -> void:
	_forget()
	for folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(folder))


func test_the_game_goes_on():
	_forget()
	await _restart()
	var fresh_health := _player().health.maximum
	_saver().save()
	await _restart()
	_expect(_player().health.maximum, fresh_health, "health when nothing happened")
	_expect(_player().spellbook.known.size(), Spellbook.load_all().size(), "known spells")
	_player().add_scales(3)
	_player().health.raise_maximum(2)
	_player().health.damage(4)
	var spell := _player().spellbook.known[12]
	_player().spellbook.equip(1, spell)
	_room("Field").get_node("Chest1").take()
	_room("Field").get_node("GoldenScale3").queue_free()
	_room("Cave").get_node("CrackedRock").touch(Element.Kind.BLAST)
	_room("Cave").get_node("Torch").touch(Element.Kind.FIRE)
	_player().teleport(Vector2(1480, 224), 96.0)
	await _wait(10)
	_saver().save()
	await _restart()
	_expect(_player().scales, 3, "golden scales")
	_expect(_player().health.maximum, fresh_health + 2, "most health")
	_expect(_player().health.current, fresh_health - 2, "health")
	_expect(_player().spellbook.slots[1].title, spell.title, "ready spell")
	_expect(_player().global_position, Vector2(1480, 224), "place")
	_expect(_player().elevation, 96.0, "height")
	_expect(_room("Field").get_node("Chest1").is_taken, true, "opened chest")
	_expect(_room("Field").get_node("Chest2").is_taken, false, "other chest")
	_expect(_room("Field").has_node("GoldenScale3"), false, "a golden scale taken before")
	_expect(_room("Cave").has_node("CrackedRock"), false, "a cracked rock broken before")
	_expect(_room("Cave").get_node("Torch").is_on, true, "a torch lit before")
	_expect(_room("Field").has_node("Slime"), true, "enemies come back")


func test_rooms_are_made_when_needed():
	_forget()
	await _restart()
	_session().console.execute("play_world old_kingdom 3")
	await _restart()
	_expect(_world().is_waiting(^"Farm") and _world().is_waiting(^"RootMill"), true, "far rooms wait")
	_expect(_world().get_child_count() < 10, true, "few rooms at the start")
	var giver := _giver("boars")
	giver.has_started = true
	var room := String(giver.get_parent().name)
	_saver().save()
	await _restart()
	_expect(_world().is_waiting(NodePath(room)), false, "whoever waits for something is there")
	_expect(_giver("boars").has_started, true, "the quest after loading")
	_expect(_world().is_waiting(^"Farm"), true, "others wait")
	_world().room_named(&"RootMill")
	_expect(_world().is_waiting(^"RootMill"), false, "a room something needs")
	for tied: StringName in _world()._tied.get(&"RootMill", []): _expect(_world().is_waiting(NodePath(tied)), false, "%s, which is tied to it" % tied)
	# Found before the one who asks for it was ever made
	var place := ""
	var item := ""
	for blueprint in _world()._waiting.values():
		for body: RoomBlueprint.BodyPlan in blueprint.bodies:
			if not body.properties.has("quest") or QuestGiver.all()[body.properties.quest].kind != "fetch": continue
			place = "%s/%s" % [blueprint.name, body.name]
			item = body.properties.get("what", QuestGiver.all()[body.properties.quest].get("what", ""))
	_expect(place != "", true, "someone waits for a thing")
	var found := LostItem.new()
	found.item = item
	_world()._on_item_found(found)
	found.free()
	_saver().save()
	await _restart()
	_expect(_world().is_waiting(NodePath(place)), true, "nobody needed them so far")
	_expect((_world().find(NodePath(place)) as QuestGiver).progress, 1, "what was found before")
	_session().run = null
	await _restart()


func _giver(quest: String) -> QuestGiver:
	for blueprint in _session()._builder.rooms:
		for body in blueprint.bodies: if body.properties.get("quest", "") == quest: return _world().find(NodePath("%s/%s" % [blueprint.name, body.name]))
	return null


func test_what_a_boss_leaves_is_kept():
	_forget()
	await _restart()
	var most := _player().health.maximum
	var boss: Boss = load("res://enemies/placeholder_slime_king.tscn").instantiate()
	boss.position = _player().position + Vector2(96, 0)
	_room("Field").admit(boss)
	await _wait(2)
	boss.hurt(999)
	await _wait(60)
	_expect(_hearts().size(), 1, "dragon hearts it left")
	var heart: Body = _hearts()[0]
	var place := heart.global_position
	_room("Field").set_ground(_room("Field").cell_at(place + Vector2(0, 64)), Space.Ground.PIT)
	heart.teleport(place + Vector2(0, 64), heart.elevation)
	await _wait(120)
	_expect(is_instance_valid(heart) and heart.global_position.distance_to(place) < 4.0, true, "back out of a pit")
	_saver().save()
	await _restart()
	_expect(_hearts().size(), 1, "dragon hearts after loading")
	_expect(_player().health.maximum, most, "most health before taking it")
	_player().teleport(_hearts()[0].global_position, _hearts()[0].elevation)
	await _wait(10)
	_expect(_player().health.maximum, most + 1, "most health")
	_expect(_player().health.current, most + 1, "health")
	_saver().save()
	await _restart()
	_expect(_hearts().size(), 0, "dragon hearts once it is taken")
	_expect(_player().health.maximum, most + 1, "most health after loading")


func test_the_room_is_kept():
	_forget()
	await _restart()
	_player().teleport(Vector2(24, 656), 0.0)
	await _hold([&"move_left"], 25)
	await _wait(60)
	_expect(_world().current_room.name, &"Cave", "room before saving")
	_saver().save()
	var place := _player().global_position
	await _restart()
	_expect(_world().current_room.name, &"Cave", "room")
	_expect(_player().global_position.distance_to(place) < 8.0, true, "near the place before")
	_expect(_room("Cave").can_process(), true, "the room runs")
	_expect(_room("Field").can_process(), false, "the first room runs")


func test_dying_goes_back_to_the_entrance():
	for goes_home: bool in [false, true]: await _die(goes_home)


func _die(goes_home: bool):
	_forget()
	await _restart()
	var home := _player().global_position
	_player().teleport(Vector2(24, 656), 0.0)
	await _hold([&"move_left"], 25)
	await _wait(60)
	var entrance := home if goes_home else Vector2(_world()._entry.x, _world()._entry.y)
	_player().add_scales(2)
	_player().health.damage(99)
	await _wait(150)
	await _answer(int(goes_home))
	await _wait(10)
	_expect(_player().is_dead(), false, "alive again")
	_expect(_player().health.current, _player().health.maximum, "health")
	_expect(_player().global_position.distance_to(entrance) < 4.0, true, "back where she came in")
	_expect(_player().scales, 2, "golden scales")


func test_broken_saves_are_put_aside():
	_forget()
	SaveFile.write(GameSaver.file, {})
	FileAccess.open(GameSaver.file, FileAccess.WRITE).store_string("{nonsense")
	await _restart()
	_expect(_player().scales, 0, "a fresh game")
	_expect(FileAccess.file_exists(GameSaver.file + ".broken"), true, "the broken save is kept")


func test_runs_keep_their_own_game():
	_forget()
	await _restart()
	_player().add_scales(7)
	_session().console.execute("play_world placeholder 5")
	await _wait(5)
	_expect(_player().scales, 0, "golden scales at the start of a run")
	var known := _player().spellbook.known.size()
	_session().receive([3001, 2001] as Array[int])
	var health := _player().health.maximum
	_player().add_scales(-1) # Spent
	_player().teleport(Vector2(1480, 224), 96.0)
	await _wait(10)
	_session().console.execute("leave_run")
	await _wait(5)
	TitleScreen.is_wanted = false
	paused = false
	_expect(current_scene.title_screen.visible, true, "the title screen after leaving")
	TitleScreen.is_wanted = false
	_session().restart()
	await _wait(5)
	_expect(_player().scales, 7, "golden scales back in the normal game")
	_expect(_player().spellbook.known.size(), Spellbook.load_all().size(), "known spells there")
	_session().console.execute("resume")
	await _wait(5)
	_expect(_player().scales, 0, "what was spent stays spent")
	_expect(_player().health.maximum, health, "health is given once")
	_expect(_player().spellbook.known.size(), known, "known spells")
	_expect(_player().global_position, Vector2(1480, 224), "place")
	var run := _session().run
	run.received.append(3001) # Arrived just before a crash
	run.save()
	_session().leaving_game.disconnect(_saver().save)
	_session().console.execute("resume")
	await _wait(5)
	_expect(_player().scales, 1, "an item the saved game doesn't have yet")
	_session().console.execute("leave_run")
	await _wait(5)
	TitleScreen.is_wanted = false
	paused = false


func test_starting_over():
	_forget()
	await _restart()
	_player().add_scales(4)
	_saver().save()
	_session().console.execute("new_game")
	await _wait(5)
	_expect(_player().scales, 0, "golden scales")
	_expect(SaveFile.read(GameSaver.file + ".old").player.scales, 4, "in the old save")


# --- Helpers ---


# Those that weren't in the field at the start
func _hearts() -> Array:
	return _room("Field")._kept.filter(func(body: Variant) -> bool: return is_instance_valid(body) and not body.is_queued_for_deletion())


# Without a scene that would save again
func _forget():
	if current_scene and current_scene.has_node("Saver"): _saver().set_physics_process(false)
	for file in _files_in(WorldRun.folder) if DirAccess.dir_exists_absolute(WorldRun.folder) else PackedStringArray(): DirAccess.remove_absolute(file)


func _restart():
	change_scene_to_file(MAIN)
	await process_frame
	await _wait(5)


func _saver() -> GameSaver:
	return current_scene.saver


func _player() -> Player:
	return current_scene.player


func _world() -> World:
	return current_scene.world


func _room(room_name: String) -> Room:
	return _world().find(room_name)


func _session() -> RunSession:
	return root.get_node("RunSession")
