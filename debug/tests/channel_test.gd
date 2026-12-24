extends TestCase

# Channels in the floor: flow through pieces, turns, slides and slabs, spells, levers, saving and the checker

const SEARCH = "res://tools/maps/channel_search.gd"


func test_flow_goes_through_sides_that_meet():
	_open_space()
	_put("source", Vector2i(3, 2), {"sides": "e"})
	var turn := _put("channel", Vector2i(4, 2), {"sides": "ew"})
	var corner := _put("channel", Vector2i(5, 2), {"sides": "ws"})
	var end := _put("end", Vector2i(5, 3))
	await _wait(3)
	_expect(end.is_on, true, "the end has water")
	_expect(corner.holds.name, "water", "what the corner holds")
	turn.turns = 1
	turn._changed()
	await _wait(3)
	_expect([turn.is_on, corner.is_on, end.is_on], [false, false, false], "behind a side that meets nothing")


func test_both_flows_and_what_takes_them():
	_open_space()
	_put("source", Vector2i(3, 2), {"sides": "e", "source": "energy"})
	var water_only := _put("end", Vector2i(4, 2), {"sides": "w"})
	_put("source", Vector2i(3, 4), {"sides": "e", "source": "energy"})
	var lamp := _put("end", Vector2i(4, 4), {"sides": "w", "only": "energy"})
	await _wait(3)
	_expect([water_only.is_on, lamp.is_on], [false, true], "each end takes its own")


func test_a_source_follows_its_triggers_and_ends_move_gates():
	_open_space()
	var lever := _lever(Vector2i(2, 6))
	_put("source", Vector2i(3, 2), {"sides": "e"}, {"fed_by": [lever]})
	var end := _put("end", Vector2i(4, 2), {"sides": "w"})
	var gate: Gate = _spawn(load("res://objects/placeholder_gate.tscn"), 400, 80)
	gate.triggers = [end] as Array[Trigger]
	await _wait(3)
	_expect(gate.is_solid(), true, "closed without flow")
	lever.is_on = true
	await _wait(5)
	_expect([end.is_on, gate.is_solid()], [true, false], "the lever opens the spring")


func test_one_lever_turns_several_both_ways():
	_open_space()
	var lever := _lever(Vector2i(2, 6))
	var one := _put("turn", Vector2i(4, 2), {"sides": "ne"}, {"moved_by": [lever]})
	var other := _put("turn", Vector2i(6, 2), {"sides": "ne", "turn_way": -1}, {"moved_by": [lever]})
	await _wait(3)
	lever.is_on = true
	await _wait(3)
	_expect([_sides(one), _sides(other)], ["es", "nw"], "after one hit")
	lever.is_on = false
	await _wait(3)
	_expect([_sides(one), _sides(other)], ["sw", "sw"], "after two hits")


func test_turning_by_sword_and_by_button():
	_open_space()
	var piece := _put("turn", Vector2i(3, 5))
	await _wait(3)
	player.facing = Vector2.RIGHT
	player.swing_sword()
	await _wait(40)
	_expect(_sides(piece), "ew", "after a swing")
	player.use_hands()
	_expect(player.carrying, null, "nothing to carry")
	piece.be_used(player, null)
	_expect(_sides(piece), "ns", "after the button")
	_expect(piece.is_usable(), true, "by hand")


func test_sliding_along_a_track():
	_open_space()
	_put("source", Vector2i(3, 2), {"sides": "e"})
	var slider := _put("slide", Vector2i(4, 3), {"sides": "ew", "track": PackedVector2Array([Vector2(0, -1), Vector2(0, -2)]), "back_and_forth": true})
	var end := _put("end", Vector2i(5, 2), {"sides": "w"})
	await _wait(3)
	_expect(end.is_on, false, "the gap")
	var cells := []
	for i in 4:
		slider.be_used(player, null)
		await _wait(40)
		cells.append(space.cell_at(slider.global_position).y)
		_expect(end.is_on, cells[i] == 2, "flow with the slider in row %d" % cells[i])
	_expect(cells, [2, 1, 2, 3], "back and forth")


func test_slabs_drop_into_holes_and_come_out_again():
	_open_space()
	_put("source", Vector2i(4, 3), {"sides": "e"})
	_put("hole", Vector2i(5, 3))
	var end := _put("end", Vector2i(6, 3), {"sides": "w"})
	var slab: ChannelSlab = _put("slab", Vector2i(5, 5), {"sides": "ew"})
	await _wait(5)
	_expect([slab.is_laid, end.is_on], [false, false], "a loose one conducts nothing")
	slab.nudge(Vector2(0, -Space.TILE))
	await _wait(40)
	slab.nudge(Vector2(0, -Space.TILE))
	await _wait(40)
	_expect([slab.is_laid, slab.is_solid(), end.is_on], [true, false, true], "pushed into the hole")
	_expect(player._find_carriable(), null, "not picked up like that")
	slab.be_used(player, null)
	await _wait(5)
	_expect([player.carrying == slab, slab.is_laid, end.is_on], [true, false, false], "taken out")
	player.global_position = space.center_of(Vector2i(4, 4))
	player.facing = Vector2.RIGHT
	player.let_go()
	await _wait(3)
	_expect(space.cell_at(slab.global_position), Vector2i(5, 5), "back home when let go of")
	player.pick_up(slab)
	player.global_position = space.center_of(Vector2i(4, 3))
	player._put_down()
	await _wait(10)
	_expect([slab.is_laid, end.is_on], [true, true], "carried into the hole")


func test_freezing_drying_and_thawing():
	_open_space()
	_put("source", Vector2i(3, 5), {"sides": "e"})
	var piece := _put("channel", Vector2i(4, 5), {"sides": "ew"})
	var end := _put("end", Vector2i(5, 5), {"sides": "w"})
	await _wait(3)
	space.touch_ground(Vector2i(4, 5), Element.Kind.COLD)
	await _wait(3)
	_expect([end.is_on, piece.shown_row()], [false, 9], "frozen")
	space.touch_ground(Vector2i(4, 5), Element.Kind.FIRE)
	await _wait(3)
	_expect(end.is_on, true, "thawed")
	space.touch_ground(Vector2i(4, 5), Element.Kind.DRYNESS)
	await _wait(3)
	_expect([end.is_on, piece.shown_row()], [false, 0], "dried")
	piece._stopped_left = 0.05
	await _wait(10)
	_expect(end.is_on, true, "water comes back")
	player.spellbook.cast(load("res://spells/data/freeze.tres"), player)
	await _wait(60)
	_expect([end.is_on, piece.is_solid()], [false, false], "the spell freezes the water, not the floor")


func test_bolt_feeds_energy_for_a_moment():
	_open_space()
	_put("channel", Vector2i(4, 5), {"sides": "ew"})
	var lamp := _put("end", Vector2i(5, 5), {"sides": "w", "only": "energy"})
	await _wait(3)
	player.spellbook.cast(load("res://spells/data/bolt.tres"), player)
	await _wait(40)
	_expect(lamp.is_on, true, "fed")
	await _wait(int(Flow.named("energy").feed_seconds * 60) + 10)
	_expect(lamp.is_on, false, "only for a moment")


func test_water_puts_out_fire():
	_open_space()
	var lever := _lever(Vector2i(2, 6))
	_put("source", Vector2i(3, 2), {"sides": "e"}, {"fed_by": [lever]})
	_put("channel", Vector2i(4, 2), {"sides": "ew"})
	var torch: Torch = _spawn(load("res://objects/placeholder_torch.tscn"), 144, 80)
	torch._light(true)
	lever.is_on = true
	await _wait(5)
	_expect(torch.is_on, false, "the torch on the channel")


func test_saving_and_loading():
	for is_loaded in [false, true]:
		_open_space()
		_put("source", Vector2i(3, 3), {"sides": "e"})
		var turn := _put("turn", Vector2i(4, 3), {"sides": "ns"})
		_put("hole", Vector2i(5, 3))
		var slab: ChannelSlab = _put("slab", Vector2i(5, 5), {"sides": "ew"})
		var end := _put("end", Vector2i(6, 3), {"sides": "w"})
		if not is_loaded:
			await _wait(3)
			turn.act()
			slab.lay(slab.free_hole(Vector2i(5, 3)))
			await _wait(3)
			_saved = {"turn": turn.to_data(), "slab": slab.to_data()}
			_expect(end.is_on, true, "solved")
			continue
		turn.load_data(_saved.turn)
		slab.load_data(_saved.slab)
		turn.settle()
		_expect([_sides(turn), slab.is_laid, end.is_on], ["ew", true, true], "as it was saved, at once")


func test_the_reset_stone_puts_everything_back():
	_open_space()
	var turn := _put("turn", Vector2i(4, 3))
	_put("hole", Vector2i(5, 3))
	var slab: ChannelSlab = _put("slab", Vector2i(5, 5))
	var stone: ChannelReset = _spawn(load("res://objects/placeholder_channel_reset.tscn"), 304, 240)
	await _wait(3)
	turn.act()
	slab.lay(slab.free_hole(Vector2i(5, 3)))
	stone.be_used(player, null)
	await _wait(3)
	_expect([_sides(turn), slab.is_laid, space.cell_at(slab.global_position)], ["ns", false, Vector2i(5, 5)], "as at the start")


func test_dungeon_files_can_link_the_pieces():
	var blueprint := RoomBlueprint.new(Vector2i(8, 4))
	blueprint.name = "Test"
	blueprint.add_body("placeholder_switch", Vector2i(1, 1), {}, "Lever")
	blueprint.add_body("placeholder_channel_slide", Vector2i(3, 1), {"track": [[1, 0]], "sides": "ew"}, "Sled").links = {"moved_by": ["Lever"]}
	var room := blueprint.to_room()
	var sled := room.get_node("Sled") as ChannelPiece
	_expect([sled.moved_by.size(), sled.track, sled.sides], [1, PackedVector2Array([Vector2(1, 0)]), "ew"], "read from data")
	room.free()


func test_the_checker_finds_solutions_and_counts_moves():
	_open_space()
	_put("source", Vector2i(3, 3), {"sides": "e"})
	_put("turn", Vector2i(4, 3), {"sides": "ns"})
	_put("hole", Vector2i(5, 3))
	_put("slab", Vector2i(5, 5), {"sides": "ew"})
	_put("end", Vector2i(6, 3), {"sides": "w"})
	await _wait(3)
	var search = load(SEARCH).new(ChannelNet.of(space))
	search.search()
	_expect([search.states.size(), search.solved.size(), search.shortest().size()], [4, 1, 2], "states, solutions, moves")
	_expect([search.count_stuck(), search.count_without_way_to([0])], [0, 0], "nothing that can't be left")


var _saved := {}


func _put(kind: String, cell: Vector2i, properties := {}, links := {}) -> ChannelPiece:
	var piece: ChannelPiece = load("res://objects/placeholder_channel%s.tscn" % ("" if kind == "channel" else "_" + kind)).instantiate()
	for property: String in properties: piece.set(property, properties[property])
	for property: String in links: for other: Trigger in links[property]: piece.get(property).append(other)
	piece.position = space.center_of(cell)
	space.admit(piece, 0.0)
	piece.set_home()
	return piece


func _lever(cell: Vector2i) -> Switch:
	var at := space.center_of(cell)
	return _spawn(load("res://objects/placeholder_switch.tscn"), at.x, at.y)


func _sides(piece: ChannelPiece) -> String:
	var joined := ""
	for i in 4: if piece.mask() & (1 << i): joined += ChannelPiece.SIDES[i]
	return joined


func _spawn(scene: PackedScene, x: float, y: float) -> Body:
	var body: Body = scene.instantiate()
	body.position = Vector2(x, y)
	space.admit(body, 0.0)
	body.set_home()
	return body
