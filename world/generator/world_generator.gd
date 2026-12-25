class_name WorldGenerator extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# Makes a world plan from a seed and options: which regions, locations and obstacles there are, not
# what rooms look like. All content comes from the files in data/, so new biomes, areas, features,
# goals, items and obstacles need no code. plan.py in the apworld does exactly the same for
# Archipelago; change them together, parity_test.py compares them

const WITH = "with_" # Before a spell: an obstacle of pre-made worlds that only it gets past
const FOLDER = "res://world/generator/data"
const FORMAT = 1
const AREA_STEP = 100 # Between the ids of the same location in two areas

var areas: Array = _read("areas")
var biomes: Array = _read("biomes")
var features: Array = _read("features")
var goals: Array = _read("goals")
var items: Array = _read("items")
var obstacles: Dictionary = _read("obstacles")

var _general_options: Array = _read("options")


# Numbers that generated worlds can be given: name, title, description, range, default
func number_options() -> Array:
	return _general_options + (areas + features).filter(func(part: Dictionary) -> bool: return part.has("option")).map(func(part: Dictionary) -> Dictionary: return part.option)


func goal_options() -> Array:
	var options := []
	for goal in goals:
		for key in ["required", "available"]: if goal.has(key): options.append(goal[key])
	return options


# Options are biomes, spells and the number options, by name. Missing ones are at their default
func generate(seed_number: int, options := {}) -> Dictionary:
	var random := GeneratorRandom.new(seed_number)
	var enabled_biomes: Array = options.get("biomes", _names(biomes)).duplicate()
	var spells: Array = options.get("spells", _spell_names().keys()).duplicate()
	enabled_biomes.sort()
	spells.sort()
	var numbers := {}
	for option in number_options(): numbers[option.name] = clampi(options.get(option.name, option.default), option.range[0], option.range[1])
	var ways := ways_past(spells)
	var useful := _spells_in(ways.values())
	var chosen := random.sample(useful, numbers.puzzle_spells)
	var used := {}
	var ways_names := ways.keys()
	ways_names.sort()
	for obstacle in ways_names:
		if ways[obstacle].any(func(way: Array) -> bool: return way.all(chosen.has)): used[obstacle] = ways[obstacle]
	var regions := []
	var names_by_area := {}
	for area in areas: names_by_area[area.name] = _add_areas(area, regions, names_by_area, enabled_biomes, numbers, used.keys(), random)
	var locations := []
	for feature in features: _add_locations(feature, locations, names_by_area[feature.area], numbers, used.keys(), random)
	return {"format": FORMAT, "name": "generated", "seed": seed_number, "spells": spells, "obstacles": used, "regions": regions, "locations": locations}


# What goes into a world's locations. Options are the goal, the goals' numbers, and `items`: at `home` they lie where
# the plan says, else shuffled. Returns goal: item, count. pool: item names, one for each location that isn't locked or a
# home. locked: location ids that hold the goal's item. homes: ids and their items. start: items known from the start, as they didn't fit.
# Or only a problem
func make_pool(plan: Dictionary, seed_number: int, options := {}) -> Dictionary:
	var random := GeneratorRandom.new(seed_number)
	var goal: Dictionary = goals[maxi(0, _names(goals).find(options.get("goal", "")))]
	var count: int = options.get(goal.required.name, goal.required.default)
	var spell_names := _spell_names()
	var needed := needed_spells(plan).map(func(spell: String) -> String: return spell_names[spell])
	needed.sort()
	var pool := needed.duplicate()
	var locked := []
	var homes := []
	if goal.has("locked_at"):
		for location in plan.locations: if location.kind == goal.locked_at: locked.append(location.id)
		if not locked: return {"problem": "This world has no %s, so its goal can't be %s" % [goal.locked_at, goal.name]}
		count = mini(count, locked.size())
	else:
		for i in maxi(count, options.get(goal.available.name, goal.available.default)): pool.append(goal.item)
	if options.get("items", "") == "home":
		for location in plan.locations: if location.has("home") and location.id not in locked: homes.append({"id": location.id, "item": location.home})
	var at_home := homes.map(func(home: Dictionary) -> String: return home.item)
	var known := [] # From the start, so whatever a run puts into a place that can only be left with its item, she gets out
	if options.get("items", "") != "home": known = items.filter(func(item: Dictionary) -> bool: return item.get("starts_shuffled", false)).map(func(item: Dictionary) -> String: return item.name)
	pool = pool.filter(func(item: String) -> bool: return item not in at_home and item not in known)
	var room: int = plan.locations.size() - locked.size() - homes.size()
	if pool.size() > room: return {"problem": "%d needed items don't fit in %d locations" % [pool.size(), room]}
	var others: Array = plan.spells.map(func(spell: String) -> String: return spell_names[spell]).filter(func(spell: String) -> bool: return spell not in needed and spell not in at_home)
	others = others.filter(func(item: String) -> bool: return item not in known)
	others.sort()
	others = random.sample(others, others.size())
	var fitting := room - pool.size()
	pool.append_array(others.slice(0, fitting))
	var treat := "" # More of it where nothing else is left for shops
	for item in items:
		if item.has("in_pool") and not treat: treat = item.name
		for i in mini(item.get("in_pool", 0), room - pool.size()): pool.append(item.name)
	var useful := pool.filter(func(item: String) -> bool: return item not in needed and item != goal.item).size()
	for i in mini(plan.locations.filter(func(location: Dictionary) -> bool: return is_without_filler(location) and not homes.any(func(home: Dictionary) -> bool: return home.id == location.id)).size() - useful, room - pool.size()): pool.append(treat)
	while pool.size() < room: pool.append(_pick_filler(random))
	return {"goal": {"item": goal.item, "count": count}, "pool": pool, "locked": locked, "homes": homes, "start": known + others.slice(fitting)}


# Whether golden scales make no sense there, such as in a shop
func is_without_filler(location: Dictionary) -> bool:
	return features.any(func(feature: Dictionary) -> bool: return feature.kind == location.kind and feature.get("has_no_filler", false))


func filler_names() -> Array:
	return items.filter(func(item: Dictionary) -> bool: return item.get("is_filler", false)).map(func(item: Dictionary) -> String: return item.name)


func _pick_filler(random: GeneratorRandom) -> String:
	var fillers := items.filter(func(item: Dictionary) -> bool: return item.get("is_filler", false))
	var left := random.below(fillers.reduce(func(sum: int, item: Dictionary) -> int: return sum + int(item.share), 0))
	for item in fillers:
		left -= int(item.share)
		if left < 0: return item.name
	return ""


# Pre-made worlds may leave out the spells and obstacles, for all of them
func complete(plan: Dictionary) -> Dictionary:
	if not plan.has("spells"):
		plan.spells = _spell_names().keys()
		plan.spells.sort()
	if not plan.has("obstacles"):
		plan.obstacles = ways_past(plan.spells)
		for spell in plan.spells: plan.obstacles[WITH + spell] = [[spell]]
	return plan


# Of an obstacle, or of a place that simply needs one spell, which pre-made worlds call with_<spell>
func ways_of(obstacle: String) -> Array:
	return [[obstacle.trim_prefix(WITH)]] if obstacle.begins_with(WITH) else obstacles[obstacle]


# The obstacles that can be passed with some of these spells, and how
func ways_past(spells: Array) -> Dictionary:
	var possible := {}
	for obstacle in obstacles:
		var ways: Array = obstacles[obstacle].filter(func(way: Array) -> bool: return way.all(spells.has))
		if ways: possible[obstacle] = ways
	return possible


# Every spell that some obstacle in the world can be passed with
func needed_spells(plan: Dictionary) -> Array:
	var ways := []
	for place in plan.regions + plan.locations:
		for obstacle in place.obstacles: ways.append(plan.obstacles[obstacle])
	return _spells_in(ways)


func can_pass(plan: Dictionary, place: Dictionary, spells: Array) -> bool:
	return place.obstacles.all(func(obstacle: String) -> bool:
		return plan.obstacles[obstacle].any(func(way: Array) -> bool: return way.all(spells.has)))


func _add_areas(area: Dictionary, regions: Array, names_by_area: Dictionary, enabled_biomes: Array, numbers: Dictionary, obstacle_names: Array, random: GeneratorRandom) -> Array:
	var fitting := enabled_biomes.filter(func(biome: String) -> bool: return area.name in biomes[_names(biomes).find(biome)].areas)
	if not fitting: fitting = enabled_biomes
	var looks := []
	if area.has("option"): for i in numbers[area.option.name]: looks.append(random.pick(fitting))
	else: looks = random.sample(fitting, fitting.size()) # One area of each
	var here := []
	for biome in looks:
		var region_name: String = area.region.replace("{area}", str(here.size() + 1))
		var before := ""
		if area.from: before = random.pick(names_by_area[area.from])
		elif here: before = here[0]
		regions.append({"name": region_name, "from": before, "kind": area.name, "biome": biome, "obstacles": _pick_sorted(obstacle_names, area.obstacles, random)})
		here.append(region_name)
	return here


func _add_locations(feature: Dictionary, locations: Array, here: Array, numbers: Dictionary, obstacle_names: Array, random: GeneratorRandom):
	var is_in_each: bool = feature.get("in_each", false)
	var count: int = numbers[feature.option.name] if feature.has("option") else 1
	for area in range(1, here.size() + 1) if is_in_each else [0]:
		@warning_ignore("integer_division")
		var free := random.sample(range(count), (count * feature.free_percent + 50) / 100)
		for i in count:
			var number: int = i + 1 if feature.has("option") else 0 # 0 for features that are there once
			var region: String = here[area - 1] if area else random.pick(here)
			var is_blocked: bool = i not in free and random.below(100) < feature.obstacle_percent
			locations.append({
				"id": feature.first_id + AREA_STEP * area + number,
				"name": feature.location.replace("{area}", str(area)).replace("{n}", str(number)),
				"region": region,
				"kind": feature.kind,
				"obstacles": _pick_sorted(obstacle_names, feature.obstacles, random) if is_blocked else [],
			})


func _pick_sorted(names: Array, count: int, random: GeneratorRandom) -> Array:
	var picked := random.sample(names, count)
	picked.sort()
	return picked


# Sorted, each once
func _spells_in(ways_of_obstacles: Array) -> Array:
	var spells := {}
	for ways in ways_of_obstacles:
		for way in ways:
			for spell in way: spells[spell] = true
	var sorted := spells.keys()
	sorted.sort()
	return sorted


# Item names by spell
func _spell_names() -> Dictionary:
	var names := {}
	for item in items: if item.gives.has("spell"): names[item.gives.spell] = item.name
	return names


func _names(parts: Array) -> Array:
	return parts.map(func(part: Dictionary) -> String: return part.name)


func _read(file: String) -> Variant:
	return SaveFile.whole_numbers(JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(file + ".json"))))
