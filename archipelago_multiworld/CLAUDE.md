# Archipelago multiworld

Lets Archipelago (0.6.6) shuffle Darklight's items with other games, for private hosting. Everything about it is in this folder. The game's only call is `Multiworld.attach(...)` in `main/main.gd`; without a run it changes nothing.

## Two kinds of world, one format
A **plan** is JSON that says which regions, locations, obstacles and spells a world has. `apworld/darklight/plan.py` defines and checks it. The game gets its run's plan from the server.
- `world_type: premade`: a file in `worlds/`, or a world saved with `save_world`.
- `world_type: generated`: `plan.generate` makes one up from the yaml's options.

A place's `obstacles` are names from `data/obstacles.json`, which lists the spells that get past each (any one of the lists, all spells in it). All must be passed. That is the only logic, for both kinds.

## Files
- `multiworld.gd`: commands, and making the game match the run. `archipelago_client.gd`: the network protocol. `run.gd`: one seed's progress, saved to `user://multiworld/runs/`, and saved worlds in `user://multiworld/worlds/`. `items.gd`: what items give. `console.gd`: the text box.
- `data/`: items and obstacles, shared by the game and the apworld. `worlds/`: pre-made worlds.
- `apworld/`: the Python side, hidden from Godot. `build_apworld.py` packs it with the data.

## Rules
- Never change or reuse an id in `data/items.json` or `worlds/`. New ones get new numbers; locations of pre-made worlds stay below 10000.
- A new spell needs a line in `items.json` (checked).
- A location's `node` is a path below `World`. The node needs the signal `collected` and the function `clear_reward()`, as `Pickup` has. Chests, quests and shops should have both.
- After changing `data/`, `worlds/` or `apworld/`: rebuild, reinstall and generate again. Seeds and saved worlds need no new apworld.
- A client can't change the game while it isn't running: `_set_up_game` rebuilds everything from the run whenever the main scene starts, also after dying.

## Commands (repo root)
- Build and install: `python archipelago_multiworld/build_apworld.py --install`
- Test plans (build first): `python archipelago_multiworld/tests/plan_test.py`
- Test the game's side: `"$G" --headless --fixed-fps 60 --path . -s archipelago_multiworld/tests/multiworld_test.gd`
- Test both against a real server: `python archipelago_multiworld/tests/live_test.py "$G"`
- In the game: the key left of 1 opens the console, `help` lists its commands. From the command line: `-- --command="connect localhost:38281 Name"`

## Not implemented
- Rooms for generated worlds. The plan arrives and can be played with `check <location>`, but nothing builds it yet. It needs chests, quests, shops, dungeons and a room builder first.
- Saving the player's place and spent scales; the multiworld only keeps items and locations.
- Compressed connections, which Godot's WebSocket lacks. The 0.6.6 server warns that it may require them in the future.
- DeathLink.
