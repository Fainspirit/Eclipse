# World generator and runs

Makes worlds from a seed and options, and plays them alone or in a multiworld. Doesn't know Archipelago; `archipelago_multiworld/` builds on this.

- **Plan**: JSON that says which regions, locations, obstacles and spells a world has. Pre-made (`worlds/`), saved by the player (`user://worlds/`) or generated. A location's `node` is a path below `World`; the node needs the signal `collected` and the functions `clear_reward()` and `mark_collected()`, as `RewardHolder` (chests, pedestals) and `Pickup` have. Quests and shops should have them too.
- `world_generator.gd`: seed and options to plan (`generate`), and which items go in (`make_pool`). `item_placer.gd`: hides them so the world can be finished, only when playing alone.
- `world_run.gd`: one seed's progress, saved to `user://runs/` after every change, with the game as `GameSaver` keeps it. `given` counts the items that game already has. `run_items.gd`: what items give.
- `run_session.gd`: plays a run in the game, and has the console commands. The game's only call is in `main/main.gd`; without a run nothing changes. `_set_up_game` makes the game match the run whenever the main scene starts, also after dying.

## Adding content: only edit `data/`
Each entry shows up in the game's options, the yaml, the ids and the logic by itself.
- `biomes.json`: which areas can look like it.
- `areas.json`: kinds of regions, such as dungeons. `from`: the kind it is entered from, listed before it. `obstacles`: how many block the entrance. Without an `option`, there is one for each biome.
- `features.json`: what holds items, such as chests, quests or shops. `in_each`: in every region of its area, else spread over them. `free_percent` never have obstacles, `obstacle_percent` of the others do, up to `obstacles` at once.
- `obstacles.json`: the spells that get past each: any one of the lists, all spells in it.
- `goals.json`: `locked_at` puts the item at every location of that kind, else `available` many are shuffled.
- `items.json`: `in_pool`: how many there are besides spells. A new kind of `gives` needs a line in `run_items.gd`.
- `options.json`: numbers that belong to no entry. These need code that uses them.

## Rules
- Never change or reuse an id. Pre-made worlds' locations stay below 10000; each feature gets its own range (a region's locations are 100 apart).
- `plan.py` in the apworld does the same as `world_generator.gd`. Change both together and run `parity_test.py`.
- Any change to the data or the generator changes what a seed gives. Saved worlds and runs keep their plan.
- Test: `debug/tests/generator_test.gd`. After changing data, also rebuild the apworld.

Rooms are not built from generated plans yet. Until then, `check <location>` in the console stands in for going there.
