# Drawn maps

`<map>.json` holds the rooms outside and small ones, as `world/generator/CLAUDE.md` says. Each dungeon has a file of its own in the folder `<map>/`, and `01_woods_hollow.json` is the example to follow: one idea that runs through the whole dungeon, floors that hang together, rooms seen early and reached late, loops back, and an item that changes earlier rooms. `DUNGEONS.md` says what each dungeon is about.

## A dungeon file
`name` (its area, for keys), `at` (corner in the world, in cells; keep below 1000), `biome`, `start` (where the test begins), `rooms`, and:
- `plan`: `regions` (the first is entered `from` a region of the world) and `locations` (`id`, `name`, `region`, `kind`: chest, pedestal, reward, quest or shop, `obstacles`, `home`: the item it holds when nothing is shuffled). **These are the access rules of the randomizer.** `obstacles` are names of `data/obstacles.json`, or `with_<spell>` for exactly one spell. Say everything that is needed, and nothing that isn't. `before`: what the way to the dungeon needs. `starts_with`: spells she has in the test.
- `adds`: what it puts into rooms of the world, by the name of the room: `bodies`, `entrances`, `locations` and the like, and `patches` of the ground (`at`, `rows` and `heights`, where spaces leave it as it is). So the door of a dungeon, the land around it, its hints and its quest people are all in its own file. Names of bodies must not be there yet.
- `start_room`: a room of the world that `start` counts from, for quests without a dungeon.
- `areas`: which part leads where, for checking keys. `ways`: next area to what it needs, `holds`: location ids, `"small"`, `"big"` and `"@events"`; one with needs is a list, such as `[1022, "flame"]`. Needs: spells, `"small"`, `"big"`, `"@event"`, or a choice, `"hook|blink"`. The first area is the entry.
- `solution`: steps that take every location, in an order where each one is taken before spells it doesn't need are used.

**Whenever a room, lock or location changes, change `plan`, `areas` and `solution` with it.** Then run `python tools/maps/join_plans.py`, which puts the plans into `worlds/<map>.json`, and rebuild the apworld (`archipelago_multiworld/CLAUDE.md`). Raise `version` of the map.

A script with `tools/maps/draw.py` makes a new file quickly. After that, change the file itself.

## Rooms
- Cells of a dungeon's rooms count from its `at`. Rooms side by side scroll into each other where both have floor at the edge, at level 0. Otherwise use entrances.
- `below` and `below_offset`: falling into a pit (`o`) leads to that room, at the same cell plus the offset, for her and for things. What fell goes back up when she leaves the lower room. Without `below`, a pit hurts.
- Walls north of a floor need 3 rows, or their front is cut. Raised ground hides one row per level north of it. Cut corners and vary shapes, so rooms are no boxes. The view is 15 x 11 cells.
- Moved things return to where they started when she leaves the room, so gates that puzzles open should have `stays_open`. The pause menu can bring her back to the entrance, if she is stuck. Plan so that she never needs it, except after a mistake with a block.
- A place may shut her in until she uses the item she finds there. In shuffled runs, where something else may lie there, she always has Retrace to get out, so access rules need nothing for it.
- She rolls over 2 cells of pit or water, never 3. She pushes blocks by whole cells, can't pull, and can jump off ledges. Crates are light: she can carry and throw them, but they don't press plates.
- A lock in `locks` may bring its own `rows` (a gap that runs another way) and `heights`.

## Bodies
`{"scene", "at", "name", "with": properties, "links": {property: names}}`. Links to another room are `"Room/Name"`, for lists only.
- Gates: `gate` (`triggers`, `stays_open`, `opens_when_off`), `key_door`, `big_door` (both by keys of the area), `bramble` (burn it), `cracked_rock`, `boulder`.
- Several switches for one thing, also across rooms: `turns_off` (rivals that go off once it goes on) and `turns_on` (switches it calls with each hit). Shifters `show` pictures while shifted, such as `weight_top`.
- `is_cold` (room): ice that fire melted freezes again. Cold puts torches out. `ice_wall` (a gate of ice, thawed by torches); `light_eye` (on while a revealing light reaches it, `stays_on`); `emptied` (on once its `holder`, such as `Location1140`, is taken).
- Triggers: `pressure_plate` (`only` for a kind, such as boar), `torch` and `hearth` (`burn_seconds`, `is_on`; add `glow` 96 when lit; `flickers`), `machine` (runs `seconds`, 5; very short ones need one spark for all of them; with `latches`, each spark turns it on or off for good), `switch` (each hit of the sword or Strike; `stays_on`), `stone_face` (`words`, `options`, `right`, `thought`; after a wrong word `other_rights` with `other_thoughts` change what it wants, and `sends_back`; links `forgets`). Not visible: `zone` (`cells`; she was there, or with `only` something of that kind; with `knows` a spell: on while she is there and has it), `ambush` (`foes` by name, `cells`; `is_trap` for gates that shut behind her), `sequence` (`parts` in order), `parity` (`parts`; on while an odd number are on, so any of several levers changes it over; put one in each room that needs it), `people/fact_trigger` (`facts` of stories).
- `pressure_plate` with `is_for_things` ignores her own weight. `toad` (frozen it slides and holds plates; Flame sends it home). `current` (`cells`, `way`, `triggers` turn it): carries what lies on ice over it.
- `shifter` changes ground while its `triggers` are on: `cells`, `only`, `ground`, `level`, `bridge`, `stays`, `while_off`. `revealer` hides what it `shows` until then.
- People of stories: `story_teller` (a person) and `story_thing` (something to look at or take), both `with` `story`, `part`, `look`. Any talker or quest giver takes `aside`: "story/part". A quest's location is a story teller by `"scene": "placeholder_story_teller"` in its `location_details`.
- Animals: `young_boar` follows thrown `turnip`s, flees swings and enemies, stops at water; `settled` triggers and `den`. `grazing_boar` only moves when charmed. `herd_boar` is a gate of flesh. `dead_roots` (a `Crumbler`) only Rot takes down.
- Keys: `key_chest` (`reward`: `{"key": "big"}` for the big one), `small_key`. As many small keys as doors.
- Words: `plaque`, `statue` (`words`, `thought` for Mind Read, `hint_for` a spell).
- Moving things: `block`, `iron_crate`, `crate`, `boulder`. `iron_pillar` (fixed metal that sparks run along and Magnet pulls her to; charges into it stun), `hook_post`, `vine_seed`, `hidden_block`. `bridge_start` (`way`, such as [1, 0]) lies in the first cell of a gap, on the pit or water itself, and Grow finishes the bridge that way, to ground of the same height. It never moves.
- `stairwell` in the floor (comes out one cell south of it), `way_out` in a south wall, `cave_mouth`, `gateway` and `house_door` in a north wall.
- Large flat pictures: `ground_picture.gd`, one for each row. Small ones that only show: `shaft_rail`, `shaft_chain`, `floor_cog`, `scorch`. For stormy land: `lightning_rod` (metal), `nail_rock`.

## Steps of a solution
`# note`, `go x y [level]` (finds the way), `walk x y` (straight there, such as over hidden blocks), `push [name] way [cells]`, `hit name`, `use name [answer]`, `take id`, `touch name`, `carry name`, `put way`, `throw way`, `cast spell [way] [ticks]`, `roll way`, `enter entrance`, `cross [x y] way` (over the edge), `drop [x y] way`, `hold way ticks`, `wait ticks`, `defeat name|all`, `wake name` (enemies stand still otherwise), `face way`, `expect name open|closed|on|off|gone|there|hidden`, `blocked x y` (there must be no way), `barred spell way` (casts it and checks she can't get across with it), `travel Room x y` (is brought there, for ways through the world), `knows fact` (in the journal; `!fact` for not), `at name x y` (something moved to within a cell of there), `learn spell` (one that comes from elsewhere, for an optional chest), `fight name [spell]` (plays against a boss with the buttons, with that spell, until it falls; use it, not `defeat`, so a boss that can't be beaten is noticed), `room name`, `shot name`, `back`. Ways: up, down, left, right.

## Check
- `"$G" --headless --fixed-fps 60 --path . -s debug/tests/dungeon_test.gd -- --dungeon=<part of the file name> --log`
- `python tools/maps/room_pictures.py "$G" <part of the file name> <folder>`: pictures of whole rooms with cell numbers. Always look at them.
