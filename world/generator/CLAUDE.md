# World generator and runs

Makes worlds from a seed and options, and plays them alone or in a multiworld. Doesn't know Archipelago; `archipelago_multiworld/` builds on this.

- **Plan**: JSON that says which regions, locations, obstacles and spells a world has. Pre-made (`worlds/`), saved by the player (`user://worlds/`) or generated. A location's `node` is a path below `World`; the node needs the signal `collected` and the functions `clear_reward()` and `mark_collected()`, as `RewardHolder` (chests, pedestals) and `Pickup` have. Quests and shops should have them too.
- `world_generator.gd`: seed and options to plan (`generate`), and which items go in (`make_pool`). `item_placer.gd`: hides them so the world can be finished, only when playing alone.
- `world_run.gd`: one seed's progress, saved to `user://runs/` after every change, with the game as `GameSaver` keeps it. `given` counts the items that game already has. `run_items.gd`: what items give.
- `items=home`: every item lies at the location whose `home` it is, as in the story. Otherwise they are shuffled. `run_hints.gd`: what hints (`hint_for` of people and plaques: a spell, or a location's id) say when things lie elsewhere.
- `news_feed.gd`: lines on the left of the screen for a moment; `RunSession.announce` writes there and into the console.
- `run_session.gd`: plays a run in the game, and has the console commands. The game's only call is in `main/main.gd`; without a run nothing changes. `_set_up_game` makes the game match the run whenever the main scene starts, also after dying.

## Random or static
Every script here, in `archipelago_multiworld/` and in `tools/maps/` says at its top which it is for. New ones must, too.
- **RANDOM** (randomizer, multiworlds, generated worlds): `world_generator.gd`, `world_layout.gd`, `world_builder.gd`, `shape_grower.gd`, `item_placer.gd`, `run_hints.gd`, `generator_random.gd`, all of `archipelago_multiworld/`, `debug/try_worlds.gd`, `debug/tests/generator_test.gd`. Data: `areas`, `features`, `terrain`, `locks`, `goals`, `options`.
- **STATIC** (the drawn dungeons, nothing left to chance): `maps/`, `map_builder.gd`, `tools/maps/`, `debug/tests/dungeon_test.gd`. `tools/maps/` only helps to make them and never runs in the game.
- **BOTH**: `room_blueprint.gd`, `built_room.gd`, `land_blender.gd`, `debug/tests/builder_test.gd`, and what plays any run: `run_session.gd`, `news_feed.gd`, `world_run.gd`, `run_items.gd`. Data: `biomes`, `items`, `obstacles`, `symbols`; `worlds/` holds the drawn worlds' plans, which the randomizer shuffles.

## Adding content: only edit `data/`
Each entry shows up in the game's options, the yaml, the ids and the logic by itself.
- `biomes.json`: `areas` it can be (none: only for drawn maps), and what its rooms are made of (see below).
- `areas.json`: kinds of regions, such as dungeons. `region`: their name, `{area}` is the number. `enemies`: ones it has besides the biome's. `peddler_percent`: how often one has someone selling hearts and mana. `has_trees`: walls are trees where the biome has them. `is_inside`: its rooms lie apart, and a gateway in a room of the region before leads to its entry. `from`: the kind it is entered from, listed before it. `obstacles`: how many block the entrance. Without an `option`, there is one for each biome.
- `features.json`: what holds items, such as chests, quests or shops. `kind`, the `area` it is in, `location` (its name; `{area}` and `{n}` are numbers), `first_id`. `has_no_filler`: never holds golden scales of the own world. `has_guardian`: the biome's `boss` seals it. `in_each`: in every region of its area, else spread over them. `free_percent` never have obstacles, `obstacle_percent` of the others do, up to `obstacles` at once.
- `obstacles.json`: the spells that get past each: any one of the lists, all spells in it.
- `goals.json`: `item`, and `required`, how many win. `locked_at` puts the item at every location of that kind, else `available` many are shuffled.
- `items.json`: `is_filler`: fills what is left, by `share`. `starts_shuffled`: known from the start unless items lie at home. `in_pool`: how many there are besides spells. `picture` (in `assets/art/items/`): for what gives nothing a shop could show. A new kind of `gives` needs a line in `run_items.gd`.
- `options.json`: numbers that belong to no entry. These need code that uses them.
- `option`, `required` and `available` all look the same: `name`, `title`, `description`, `range`, `default`. They appear in the console, the yaml and `archipelago_multiworld/README.md` (this one by hand).
- `locks.json`, `terrain.json`, `symbols.json`: see "Rooms of generated worlds".

## Rules
- Never change or reuse an id, and keep the entries of old items (such as 3001 to 3003) for runs that have them. Pre-made worlds' locations stay below 10000; each feature gets its own range (a region's locations are 100 apart).
- `plan.py` in the apworld does the same as `world_generator.gd`. Change both together and run `parity_test.py`.
- Any change to the data or the generator changes what a seed gives. Saved worlds and runs keep their plan.
- Test: `debug/tests/generator_test.gd`. After changing data or worlds, run `python debug/run_tests.py generator builder archipelago`, which also rebuilds the apworld.
- Try hundreds of worlds with random options: `"$G" --headless --path . -s debug/try_worlds.gd -- --count=250 [--first=0] [--world=old_kingdom]` (20 seconds). Only "needed items don't fit" may be refused, when a world is too small for its options.

## In the console
`new_world [seed] [option=value ...]`, `play_world <name> [seed] [option=value ...]` (also in the title screen), `options` lists what both take, `status`, `resume`, `leave_run`, `save_world <name>`, and in test builds `check <location>`. A list takes commas: `biomes=field,cave`. After `--`, `--command="new_world 42"` runs one at the start.

## Drawn maps of pre-made worlds
A plan with `map` gets its rooms from `maps/<name>.json`, made by `map_builder.gd` (`WorldBuilder.for_plan` picks the builder). `worlds/old_kingdom.json` is one. Without `map`, its locations need a `node` in the rooms of `main/main.tscn`, as in `placeholder`. All numbers are cells.
- A location that is on the map but not in the plan becomes a bush. Taking a chest out of the world means only taking it out of the plan, so older runs keep it.
- Map: `version` (raise it when rooms change, so running saves only keep the player), `start`, `rooms`.
- Room: `name`, `at` (corner in the world), `biome`, maybe `area` (enemies come back between areas; the biome without one), `rows` (symbols of `data/symbols.json`; any size; ones smaller than the view, 15 x 12, have black around them), and by cell of the room: `locations` (id to cell), `locks` (`obstacle` and corner, drawn over the rows; `look` of its walls and `floor`), `bodies` (`scene`, `at`, `with` properties). `heights` are rows of digits that lift cells and bridges. `location_details` (location id to properties of what stands there, such as `quest` or `price`), `guardians` (location id to the `scene`, `at` and maybe `with` properties of the boss that seals it). `entrances` (name to `scene`, `at` and `to`, the room and entrance it leads to) stand right south of a wall or cliff; `MapBuilder` raises plain land behind tall doorways to two levels, so all of them shows. `has_trees: false` and `is_dark` are for rooms inside.
- Rooms outside lie side by side, those inside anywhere away from them. A side can be crossed where neither room has a wall, at level 0; both sides must agree on every cell (`builder_test.gd`).
- What lies north of raised ground is hidden behind it, one row per level.
- The plan says what is behind which obstacle, the map only shows it. `builder_test.gd` checks that they agree, that everything can be reached, and that there is a way back from everywhere. `--only=drawn_map --shots=<folder>` takes pictures of every room.

## Rooms of generated worlds
- `world_builder.gd`: plan to rooms, always the same for a plan. `world_layout.gd` places the rooms in a grid; `room_blueprint.gd` holds one room as grids and bodies, and makes a `BuiltRoom` from it. `World.use_rooms` swaps them in before the save is loaded. It keeps the blueprints and makes a room only when she comes near, or something tied to it needs it (`RoomBlueprint.tied_rooms`).
- A room is 3 x 2 plots of 18 x 32 cells: an open area in the south, and north of it maybe a vault with a location behind one lock per obstacle. A region with obstacles is entered through a plot that only leads on north, through its lock.
- `locks.json`: a drawing 10 cells wide for each obstacle, passed from south to north. It must be passable both ways with each of its spells, so nobody gets trapped. `terrain.json`: what is scattered in open areas: a list of drawings (a space leaves the ground alone), or a `symbol` with `width` and `height`, from which `shape_grower.gd` grows an uneven shape (`is_raised`: a hill, with stairs and something to find; `deepest`: cells every part is tall). `symbols.json`: what each symbol in them means.
- `biomes.json`: `tiles` and `trees` (sheets in `assets/art/`), `terrain`, `is_dark`, `enemies`, `tough` (more enemies, but ones that need a spell or water, so no quest asks for them), `boss`, `music`, `prints` (what feet leave: a kind of `Footprints`). `scene` in `features.json`: what stands at a location. What someone sells or asks for is picked by `WorldBuilder`: `_add_shop`, `_find_quest` (from the `is_generic` ones in `people/data/quests.json`).
- Raise `WorldBuilder.VERSION` when plans give other rooms than before, also after changing `locks`, `terrain`, `symbols` or `biomes`; saved runs then keep the player but start in the first room.
- Test: `debug/tests/builder_test.gd` passes every lock with real spells, and walks through whole worlds. A new obstacle needs a way to pass it in its `_pass`.
