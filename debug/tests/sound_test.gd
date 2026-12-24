extends TestCase

# Checks that every sound and piece of music that is asked for exists

const SOUNDS = "res://assets/sound"
const PIECES = "res://assets/music"


func test_every_sound_that_is_named_exists():
	var pattern := RegEx.create_from_string("(?:Sound\\.play\\([^\\n]*|sound = |return )&\"(\\w+)\"(?:[^\\n]*else &\"(\\w+)\")?")
	var found := 0
	for folder in ["enemies", "hud", "main", "menus", "objects", "people", "player", "shared", "spells", "world"]:
		for file in _files_in("res://" + folder):
			if file.get_extension() not in ["gd", "tscn", "tres"]: continue
			var text := FileAccess.get_file_as_string(file)
			for hit in pattern.search_all(text):
				# Something returned is a sound only where the function says so
				if hit.get_string().begins_with("return") and not text.substr(0, hit.get_start()).get_slice("func ", text.count("func ", 0, hit.get_start())).get_slice("\n", 0).contains("sound"): continue
				for i in [1, 2]:
					if not hit.get_string(i): continue
					found += 1
					_expect(ResourceLoader.exists(SOUNDS.path_join(hit.get_string(i) + ".wav")), true, "%s of %s" % [hit.get_string(i), file])
	_expect(found > 40, true, "%d sounds asked for" % found)


func test_every_land_has_music():
	for biome in JSON.parse_string(FileAccess.get_file_as_string("res://world/generator/data/biomes.json")):
		_expect(ResourceLoader.exists(PIECES.path_join(biome.get("music", "") + ".ogg")), true, "music of " + biome.name)


# All at once, each on a bus of its own, across the end of the piece. Nothing is heard: the main bus is muted
func test_every_piece_plays_and_loops():
	_expect(AudioServer.is_bus_mute(0), true, "muted")
	var players: Array[AudioStreamPlayer] = []
	for file in _files_in(PIECES):
		if file.get_extension() != "ogg": continue
		var bus := StringName(file.get_file().get_basename())
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		Music.current = ""
		Music._player = null # So nothing fades out
		Music.play_piece(bus)
		var player: Music = Music._player
		player.bus = bus
		await _wait(2)
		player.seek(player.stream.get_length() - 0.5)
		players.append(player)
	var loudest := {}
	var until := Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < until:
		for player in players:
			if not is_instance_valid(player) or player.get_playback_position() > 5.0: continue # Until it started over
			var bus := AudioServer.get_bus_index(player.bus)
			loudest[player.bus] = maxf(loudest.get(player.bus, -99.0), AudioServer.get_bus_peak_volume_left_db(bus, 0))
		await process_frame
	_expect(players.size() >= 10, true, "%d pieces" % players.size())
	for player in players:
		_expect(player.playing and player.get_playback_position() < 5.0, true, "%s starts over" % player.bus)
		_expect(loudest.get(player.bus, -99.0) > -40.0, true, "%s is heard after its end (%.0f dB)" % [player.bus, loudest.get(player.bus, -99.0)])
		print("  %s: %.0f s, %.0f dB" % [player.bus, player.stream.get_length(), loudest.get(player.bus, -99.0)])
		player.queue_free()
	while AudioServer.bus_count > 3: AudioServer.remove_bus(AudioServer.bus_count - 1)
	Music.current = ""


func test_music_changes_with_the_place():
	change_scene_to_file("res://main/main.tscn")
	await _wait(5)
	_expect(Music.current, "field", "music in the field")
	var world: World = current_scene.world
	world._put_player(Vector3(-1000, 500, 0))
	current_scene._play_music()
	_expect(Music.current, "cave", "music in the cave")
	await _wait(3)
	_expect(_players(), 2, "one fades into the other")
	await _wait(80)
	_expect(_players(), 1, "pieces at once afterwards")


func test_the_same_sound_is_not_doubled():
	Sound._hushed_until = 0
	Sound._last.clear()
	var before := root.get_child_count()
	Sound.play(&"hit")
	Sound.play(&"hit")
	Sound.play(&"scale")
	_expect(root.get_child_count() - before, 2, "sounds started")


func _players() -> int:
	return root.get_children().filter(func(child: Node) -> bool: return child is Music).size()
