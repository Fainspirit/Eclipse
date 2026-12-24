class_name ItemPlacer extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# Hides a world's items so that it can be finished, for playing without Archipelago, which
# otherwise does this

const TRIES = 50

var _generator: WorldGenerator
var _spells_by_item := {}


func _init(generator: WorldGenerator) -> void:
	_generator = generator
	for item in generator.items: if item.gives.has("spell"): _spells_by_item[item.name] = item.gives.spell


# Item names by location id. Empty when it found no way
func place(plan: Dictionary, contents: Dictionary, seed_number: int) -> Dictionary:
	var random := GeneratorRandom.new(seed_number)
	for i in TRIES:
		var placed := _try(plan, contents, random)
		if placed and can_finish(plan, contents, placed): return placed
	return {}


# Whether every location can be reached, collecting items on the way
func can_finish(plan: Dictionary, contents: Dictionary, placed: Dictionary) -> bool:
	return _reachable(plan, placed, contents.start).size() == plan.locations.size()


# Each needed spell goes where one gets without it, while having all that aren't placed yet
func _try(plan: Dictionary, contents: Dictionary, random: GeneratorRandom) -> Dictionary:
	var placed := {}
	for id in contents.locked: placed[id] = contents.goal.item
	for home in contents.homes: placed[home.id] = home.item
	var needed := _generator.needed_spells(plan)
	var pool: Array = random.sample(contents.pool, contents.pool.size())
	var is_needed := func(item: String) -> bool: return _spells_by_item.get(item) in needed
	var waiting := pool.filter(is_needed)
	while waiting:
		var item: String = waiting.pop_back()
		var free := _reachable(plan, placed, waiting + contents.start).filter(func(id: int) -> bool: return not placed.has(id))
		if not free: return {}
		placed[random.pick(free)] = item
	var rest := pool.filter(func(item: String) -> bool: return not is_needed.call(item))
	var filler := _generator.filler_names()
	for location in plan.locations.filter(_generator.is_without_filler):
		if placed.has(location.id): continue
		var at := rest.rfind_custom(func(item: String) -> bool: return item not in filler)
		if at == -1: return {}
		placed[location.id] = rest.pop_at(at)
	for location in plan.locations: if not placed.has(location.id): placed[location.id] = rest.pop_back()
	return placed


# Location ids, when starting with some items and taking all that can be reached
func _reachable(plan: Dictionary, placed: Dictionary, items: Array) -> Array:
	var spells := items.filter(func(item: String) -> bool: return _spells_by_item.has(item)).map(func(item: String) -> String: return _spells_by_item[item])
	var found := {}
	var has_changed := true
	while has_changed:
		has_changed = false
		var regions := {"": true}
		for region in plan.regions: # Each comes after the one it is reached from
			if regions.has(region.from) and _generator.can_pass(plan, region, spells): regions[region.name] = true
		for location in plan.locations:
			if found.has(location.id) or not regions.has(location.region) or not _generator.can_pass(plan, location, spells): continue
			found[location.id] = true
			has_changed = true
			if _spells_by_item.has(placed.get(location.id)): spells.append(_spells_by_item[placed[location.id]])
	return found.keys()
