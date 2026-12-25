extends TestCase

# Checks who and what is used with the pick up button: people, their quests and shops

const MAIN = "res://main/main.tscn"
const PEOPLE = "res://people/placeholder_%s.tscn"


# Runs of its own, never the player's
func _run():
	WorldRun.folder = "user://test_people_%d" % OS.get_process_id()
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(WorldRun.folder): return
	for file in _files_in(WorldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(sub_folder))


func test_quests_are_complete():
	var quests := QuestGiver.all()
	for quest in quests.values():
		for key in ["speaker", "task", "ask", "wait", "done", "after"]: _expect(quest.has(key), true, "%s has %s" % [quest.name, key])
		_expect(quest.kind in ["defeat", "fetch", "pay"], true, "kind of " + quest.name)
		if quest.get("is_generic", false): _expect(quest.has("look"), true, quest.name + " has a look")
		elif quest.kind == "defeat": _expect(ResourceLoader.exists("res://enemies/placeholder_%s.tscn" % quest.what), true, "the enemy of " + quest.name)
		elif quest.kind == "fetch": _expect(ResourceLoader.exists(PEOPLE % quest.what), true, "the lost thing of " + quest.name)


# Nobody waits for something that is never said or done, so no story can get stuck, and every box fits
func test_stories_hold_together():
	var taught := {}
	var waited := {}
	var stories := StoryTeller.all()
	for story: String in stories:
		for part: String in stories[story].people:
			for line: Dictionary in stories[story].people[part].lines:
				var said: Array = line.get("say", [])
				var answers: Array = line.get("ask", {}).get("options", [])
				for told: Dictionary in [line] + answers:
					for fact: String in told.get("learn", []): taught[fact] = true
					for fact: String in told.get("if", []): waited[fact.trim_prefix("!")] = story
					said = said + told.get("say", [])
				for page: String in said: _expect(page.length() <= 100, true, "a short box in %s: %s" % [story, page])
	for map in DirAccess.get_directories_at(MapBuilder.MAPS):
		for file in MapBuilder.dungeon_files(map):
			var dungeon := MapBuilder.read_dungeon(file)
			for room: Dictionary in dungeon.rooms + dungeon.get("adds", {}).values():
				for body: Dictionary in room.get("bodies", []):
					for fact: String in body.get("with", {}).get("teaches", []): taught[fact] = true
					for fact: String in body.get("with", {}).get("facts", []): waited[fact] = file
	for fact: String in waited: _expect(taught.has(fact), true, "something teaches %s, which %s waits for" % [fact, waited[fact]])


func test_a_hunt():
	var giver: QuestGiver = await _meet("quest_giver", {"quest": "boars"})
	await _talk()
	_expect(giver.has_started, true, "the quest started")
	var world: World = current_scene.world
	for i in giver.count:
		_expect(giver.is_complete(), false, "done after %d" % i)
		var boar: Enemy = load("res://enemies/placeholder_boar.tscn").instantiate()
		boar.position = Vector2(200, 200)
		world.current_room.admit(boar)
		await _wait(2)
		boar.hurt(99)
		await _wait(2)
	_expect(giver.task(), "Defeat 4 boars for Elder Moss: 4 of 4", "what the list says")
	var data := giver.to_data()
	await _talk()
	_expect(giver.is_taken, true, "rewarded")
	giver.load_data(data)
	_expect(giver.is_complete() and not giver.is_taken, true, "saved progress")


func test_a_lost_thing():
	var giver: QuestGiver = await _meet("quest_giver", {"quest": "axe"})
	var axe: LostItem = load(PEOPLE % "axe").instantiate()
	axe.position = player.position
	(giver.get_parent() as Room).admit(axe)
	await _wait(3)
	_expect(is_instance_valid(axe), false, "the axe is taken")
	await _talk() # Found it before being asked
	_expect(giver.is_taken, true, "rewarded")


func test_a_paid_quest():
	var giver: QuestGiver = await _meet("quest_giver", {"quest": "bridge_fund"})
	player.scales = giver.count - 1
	await _talk()
	_expect(giver.is_taken, false, "rewarded without enough scales")
	player.scales = giver.count + 2
	await _talk()
	_expect(giver.is_taken, true, "rewarded")
	_expect(player.scales, 2, "scales left")


func test_buying():
	var ware: ShopWare = await _meet("shop_ware", {"price": 7})
	var health := player.health.maximum
	player.scales = 6
	await _talk()
	_expect(ware.is_taken, false, "sold for too little")
	player.scales = 9
	await _talk()
	_expect(ware.is_taken, true, "sold")
	_expect(player.scales, 2, "scales left")
	_expect(player.health.maximum, health + 1, "what she got")
	await _talk()
	_expect(player.scales, 2, "scales after trying again")


func test_buying_hearts():
	var ware: ShopWare = await _meet("heart_ware", {})
	player.scales = 25
	await _talk()
	_expect(player.scales, 25, "scales with full health")
	player.health.damage(2)
	await _talk()
	await _talk()
	_expect(player.scales, 25 - 2 * ware.price, "scales after two hearts")
	_expect(player.health.current, player.health.maximum, "health after two hearts")
	_expect(ware.is_taken, false, "sold out")


func test_peddlers_in_dungeons():
	var generator := WorldGenerator.new()
	var found := 0
	for seed_number in 10:
		var plan := generator.generate(seed_number, {"dungeon_count": 4})
		var builder := WorldBuilder.for_plan(plan)
		if not builder.build(plan): continue
		for room in builder.rooms:
			var peddlers := room.bodies.filter(func(body: RoomBlueprint.BodyPlan) -> bool: return body.scene == "placeholder_peddler").size()
			found += peddlers
			if peddlers: _expect(room.area.begins_with("Dungeon"), true, "a peddler in " + room.area)
	_expect(found > 5 and found < 30, true, "%d peddlers in 40 dungeons" % found)


# Looks at every place where people are, once in a run
func test_a_wrong_word_costs_something():
	var face: Riddle = load(PEOPLE % "stone_face").instantiate()
	face.thought = "One."
	face.right = 0
	face.other_rights = [1]
	face.other_thoughts = ["Two."]
	face.sends_back = true
	var sent := [0]
	face.sent_back.connect(func(): sent[0] += 1)
	face.hear(2)
	_expect([face.is_on, face.wanted(), face.thought, sent[0]], [false, 1, "Two.", 1], "after a wrong word")
	face.hear(0)
	_expect([face.is_on, face.wanted(), face.thought, sent[0]], [false, 0, "One.", 2], "after the old word")
	face.hear(0)
	_expect(face.is_on, true, "on after the right word")
	face.free()


func test_the_elders_chest():
	change_scene_to_file(MAIN)
	await _wait(5)
	root.get_node("RunSession").console.execute("play_world old_kingdom 3")
	await _wait(5)
	player = current_scene.player
	var room: Room = current_scene.world.find("ElderHouse")
	current_scene.world._put_player(Vector3(room.position.x + 14.5 * 32, room.position.y + 6.5 * 32, 0))
	await _wait(5)
	var gate: Gate = room.get_node(^"ChestGate")
	var elder: QuestGiver = room.get_node(^"Elder")
	_expect([gate.is_solid(), room.get_node(^"Location140") is RewardHolder], [true, true], "a chest behind a gate")
	elder.has_started = true
	elder.progress = elder.count
	player.teleport(elder.global_position + Vector2(0, 34), 0.0)
	player.facing = Vector2.UP
	await _wait(3)
	await _talk()
	await _wait(30)
	_expect([elder.is_taken, gate.is_solid()], [true, false], "the gate after the boars are gone")
	_expect(room.get_node(^"Location140").is_taken, false, "the reward waits in the chest")


func test_pictures():
	if not _shots_folder: return
	change_scene_to_file(MAIN)
	await _wait(5)
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("play_world old_kingdom 3")
	await _wait(5)
	player = current_scene.player
	for place in ["Smithy", "WitchHut", "VillageHouse", "ElderHouse", "Lumberjack"]:
		var room: Room = current_scene.world.find(place)
		current_scene.world._put_player(Vector3(room.position.x + 6.5 * 32, room.position.y + 8.5 * 32, 0))
		await _wait(20)
		await _save_shot("people_" + place)
	current_scene.world._put_player(Vector3(10.5 * 32, 87 * 32, 0))
	await _wait(20)
	await _save_shot("people_village")
	session.console.execute("new_world 5 shop_items=8 quests=8")
	await _wait(5)
	player = current_scene.player
	for room in _all_rooms(current_scene.world):
		if not room.has_node(^"Peddler1"): continue
		var peddler: Node2D = room.get_node(^"Peddler1")
		current_scene.world._put_player(Vector3(peddler.global_position.x, peddler.global_position.y + 80, 0))
		await _wait(5)
		await _save_shot("peddler")
	for location in session.run.plan.locations.filter(func(location: Dictionary) -> bool: return location.kind in ["shop", "quest"]):
		var thing: Node2D = session._thing_at(location)
		current_scene.world._put_player(Vector3(thing.global_position.x, thing.global_position.y + 40, 0))
		await _wait(5)
		await _save_shot("run_%s_%d" % [location.kind, location.id])


func test_pictures_of_goods_are_square_strips():
	var items := RunItems.new()
	var pictures: Array[Texture2D] = [Reward.GOLDEN_SCALE, Reward.DRAGON_HEART, Reward.HEART]
	for id in items._items: pictures.append(items.picture_of(id))
	for picture in pictures:
		if picture: _expect(picture.get_width() % picture.get_height(), 0, "leftover pixels in " + picture.resource_path)


# --- Helpers ---


# The game, with someone or something right ahead of the player
func _meet(scene: String, properties: Dictionary) -> Body:
	paused = false
	change_scene_to_file(MAIN)
	await _wait(5)
	player = current_scene.player
	player.health.raise_maximum(20)
	var room: Room = current_scene.world.current_room
	var body: Body = load(PEOPLE % scene).instantiate()
	for property in properties: body.set(property, properties[property])
	body.position = player.position - room.position + Vector2(0, -34)
	room.admit(body)
	player.facing = Vector2.UP
	await _wait(3)
	return body


# Uses what is ahead, and agrees to everything
func _talk():
	await _hold([&"grab"], 2)
	for i in 12:
		if not paused: break
		await _press_in_menu(&"grab")
	_expect(paused, false, "the dialog is over")
	paused = false
	await _wait(2)


func test_runs_from_before_keep_their_prices():
	var session: RunSession = current_scene._session
	var ware := ShopWare.new()
	ware.price = 80
	session._make_cheap(ware)
	_expect(ware.price, 8, "a price in an old run")
	ware.free()
	var giver: QuestGiver = await _meet("quest_giver", {"quest": "bridge_fund"})
	current_scene._session._make_cheap(giver)
	_expect(giver.count, 6, "what a quest asks for in an old run")
	var run := WorldRun.new()
	_expect(run.to_data().is_cheap, false, "new runs")
