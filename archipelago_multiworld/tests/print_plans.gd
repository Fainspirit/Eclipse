extends SceneTree

# RANDOM generation: a test of it.
#
# For parity_test.py: makes the worlds listed in the file after --cases= and writes them to --out=


func _initialize() -> void:
	var files := {}
	for argument in OS.get_cmdline_user_args(): files[argument.get_slice("=", 0)] = argument.substr(argument.find("=") + 1)
	var generator := WorldGenerator.new()
	var made := []
	for case in SaveFile.whole_numbers(JSON.parse_string(FileAccess.get_file_as_string(files["--cases"]))):
		var plan := generator.generate(case.seed, case.options)
		made.append({"plan": plan, "pool": generator.make_pool(plan, case.seed, case.options)})
	for world: String in ["placeholder", "old_kingdom"]:
		for items: String in ["shuffled", "home"]:
			var plan := generator.complete(WorldRun.read_world(world))
			made.append({"plan": plan, "pool": generator.make_pool(plan, 1, {"items": items})})
	FileAccess.open(files["--out"], FileAccess.WRITE).store_string(JSON.stringify(made))
	quit()
