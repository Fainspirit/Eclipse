# Playing Eclipse in a multiworld

For private hosting. Needs Archipelago 0.6.6 or newer, on Windows in `C:\ProgramData\Archipelago`.

## Once, and after each change to the game's items or worlds
Run `python archipelago_multiworld/build_apworld.py --install` in the project's folder. It writes `build/eclipse.apworld` and copies it to Archipelago's `custom_worlds`. Whoever generates the multiworld needs this file; players only need the game.

## A multiworld
1. Every player makes a yaml. Archipelago's launcher writes one with all options and their descriptions with "Generate Template Options". This is enough:
   ```yaml
   name: Dragon
   game: Eclipse
   Eclipse:
     world_type: premade
     premade_world: old_kingdom
     items: shuffled
     goal: gemstones
     gemstones_required: 7
   ```
2. Put all yamls into Archipelago's `Players` folder and start `ArchipelagoGenerate.exe`. The multiworld is a zip in `output`.
3. Host it with `ArchipelagoServer.exe <zip>`. Others reach it at the host's address and port, 38281 unless told otherwise.
4. In the game, open the console with the key left of 1 and enter `connect <host:port> <name> [password]`.

Who joins, who finds what and other news show on the left of the screen for a moment. The console keeps all of it.

The run is saved by itself. `resume`, or the title screen, goes on with it and joins the server again; what was found without a connection is sent then.

## Options
- `world_type`: `premade` shuffles the world named in `premade_world`: `old_kingdom`, `placeholder` (a small one for tests), or one saved with `save_world` on the computer that generates. `generated` makes up a new one.
- `items` (premade): `home` leaves spells where the story has them, `shuffled` puts them anywhere, also into other games.
- `goal`: `gemstones` (with `gemstones_required`) or `trinkets` (with `trinkets_required` and `trinkets_available`).
- Only for generated worlds: `biomes`, `spells`, `puzzle_spells`, `dungeon_count`, `dungeon_chests`, `overworld_chests`, `quests`, `shop_items`.
- Those that every game of Archipelago has, such as `start_inventory_from_pool`.

"needed items don't fit in ... locations" means too many trinkets or spells for so small a world: ask for fewer, or add chests.

## In the console
- `connect`, `disconnect`, `say <text>` (chat, or server commands such as `!hint Flame`)
- `status`, `resume`, `leave_run`, `save_world <name>`
- Without a server: `new_world [seed] [option=value ...]`, `play_world <name> [seed] [option=value ...]`, and `options` for what they take
- `help` for all of them
