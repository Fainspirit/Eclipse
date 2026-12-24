# Archipelago multiworld

Lets Archipelago (0.6.6) shuffle Eclipse's items with other games, for private hosting. Everything about Archipelago is in this folder. The game's only call is `Multiworld.attach(...)` in `main/main.gd`. World plans, items and runs come from `world/generator/`; read its `CLAUDE.md` first.

## Files
- `multiworld.gd`: connects runs to the server, and adds console commands. `archipelago_client.gd`: the network protocol. `web_socket.gd`: the connection, with the compression that Godot's own lacks.
- `apworld/`: the Python side, hidden from Godot. `plan.py` does the same as the game's `world_generator.gd`, `options.py` makes the yaml's options from the data. `build_apworld.py` packs them with the generator's data.

The yaml's `world_type` is `premade` (`premade_world` names a file in `world/generator/worlds/` or one from the game's `save_world`) or `generated`. The server sends the plan to the game.

`items`: `home` leaves the spells where the plan's `home` says. The server also sends `hints`: where needed spells are, and what is at each location. `RunHints` turns them into what people and plaques say.

**Access rules** come from the plans. Drawn dungeons have theirs in their own files; `plan_test.py` fails when `tools/maps/join_plans.py` wasn't run after a change, and `dungeon_test.gd` plays them to check them.

After changing `apworld/` or the generator's `data/` or `worlds/`: rebuild, reinstall and generate again. New seeds and saved worlds need no new apworld.

## Commands (repo root)
- Build and install: `python archipelago_multiworld/build_apworld.py --install`. Do this before the tests.
- Test plans: `python archipelago_multiworld/tests/plan_test.py`
- Test that game and apworld make the same worlds: `python archipelago_multiworld/tests/parity_test.py "$G"`
- Test the game's side: `"$G" --headless --fixed-fps 60 --path . -s archipelago_multiworld/tests/multiworld_test.gd`
- Test the connection itself: `"$G" --headless --path . -s archipelago_multiworld/tests/web_socket_test.gd`. One printed error about unpacking is expected.
- Test against a real server: `python archipelago_multiworld/tests/live_test.py "$G"`
- In the game: `connect localhost:38281 Name` in the console, or `-- --command="connect localhost:38281 Name"` on the command line

## Not implemented
- DeathLink.
