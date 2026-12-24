extends SceneTree

# RANDOM generation: tries out many random worlds.
#
# Makes worlds with random options, hides their items and builds their rooms, and prints which seeds and options fail.
# Use it after changing the generator or its data, for more than the tests cover:
# godot --headless --path . -s debug/try_worlds.gd -- [--count=200] [--first=0] [--world=old_kingdom]
# With --world it shuffles that pre-made world instead. What the generator refuses with a reason is counted, not a failure

var _generator := WorldGenerator.new()
var _placer := ItemPlacer.new(_generator)


func _initialize() -> void:
	var wanted := {"count": "200", "first": "0", "world": ""}
	for argument in OS.get_cmdline_user_args(): wanted[argument.get_slice("=", 0).trim_prefix("--")] = argument.get_slice("=", 1)
	var premade := WorldRun.read_world(wanted.world) if wanted.world else {}
	if wanted.world and not premade:
		print("There is no world called ", wanted.world)
		quit(1)
		return
	var failures := 0
	var refusals: Dictionary[String, int] = {}
	var most_rooms := 0
	var start := Time.get_ticks_msec()
	for seed_number in range(wanted.first.to_int(), wanted.first.to_int() + wanted.count.to_int()):
		var options := _random_options(seed_number)
		var plan := _generator.complete(premade.duplicate(true)) if premade else _generator.generate(seed_number, options)
		var contents := _generator.make_pool(plan, seed_number, options)
		if contents.has("problem"):
			var reason := RegEx.create_from_string("\\d+").sub(contents.problem, "#", true)
			refusals[reason] = refusals.get(reason, 0) + 1
			continue
		var problem := ""
		var placed := _placer.place(plan, contents, seed_number)
		if not placed: problem = "no way to place the items"
		elif not _placer.can_finish(plan, contents, placed): problem = "can't be finished"
		elif not premade or seed_number == wanted.first.to_int(): # A pre-made world always has the same rooms
			var builder := WorldBuilder.for_plan(plan)
			if not builder.build(plan): problem = "the rooms can't be built"
			most_rooms = maxi(most_rooms, builder.rooms.size())
		if not problem: continue
		failures += 1
		print("FAILED: seed %d: %s, with %s" % [seed_number, problem, options])
	print("%s worlds, %d failures, refused: %s, at most %d rooms, %.1f s" % [wanted.count, failures, refusals, most_rooms, (Time.get_ticks_msec() - start) / 1000.0])
	quit(1 if failures else 0)


func _random_options(seed_number: int) -> Dictionary:
	var random := RandomNumberGenerator.new()
	random.seed = seed_number
	var options := {}
	for option in _generator.number_options() + _generator.goal_options(): options[option.name] = random.randi_range(option.range[0], option.range[1])
	options.goal = _generator.goals[random.randi() % _generator.goals.size()].name
	options.items = ["shuffled", "home"][random.randi() % 2]
	var spells := _generator.items.filter(func(item: Dictionary) -> bool: return item.gives.has("spell")).map(func(item: Dictionary) -> String: return item.gives.spell)
	options.biomes = _some(_generator.biomes.map(func(biome: Dictionary) -> String: return biome.name), random)
	options.spells = _some(spells, random)
	return options


# At least one of them
func _some(names: Array, random: RandomNumberGenerator) -> Array:
	var left := names.duplicate()
	while left.size() > 1 and random.randf() < 0.8: left.remove_at(random.randi() % left.size())
	return left
