# Eclipse

Top-down zeldalike on reusable parts. **Godot 4.8, GDScript**, GL Compatibility renderer, 480x360 pixel art with integer scaling, 32 px tiles.

Read `CONVENTIONS.md` before changing anything, `INDEX.md` to find or place files, and `DESIGN.md` for rules, terms and open questions.

Number every list of questions to the owner, so they can answer by number.

When deleting files, always check that only the intended ones go: list exactly what matches first, look inside what you did not make yourself, and list what is left afterwards. No `rm -f` or wildcards on folders that others use too, such as shared scratch folders and `user://runs`. Agents too: put this in their briefs.

Graphics: change only the ones the owner names, by hand at their real size, never in bulk (no scaling or recoloring by script), and leave the rest as they are. "Like the crystals" means those and what is plainly the same, not everything nearby. A hook (`.claude/hooks/ask_before_graphics.py`) asks the owner before a graphic on `main` changes; new ones pass. Agents too.

## Commands (repo root)
`$G` = `C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe` (not on PATH)
- Always run Godot with `--headless` when possible, so no window interrupts the owner's other work. Only screenshots need a window.
- Import after adding assets or `class_name`s: `"$G" --headless --path . --import`
- All tests at the same time (about a minute): `python debug/run_tests.py`; some: `python debug/run_tests.py smoke spell:mana dungeon:swamp --seeds=2,3`. Prints only what failed. `archipelago` rebuilds and installs the apworld and runs all its checks.
- One suite by itself: `"$G" --headless --fixed-fps 60 --path . -s debug/tests/<name>_test.gd`, with `smoke` (plays the game), `height`, `spell`, `enemy`, `people` (quests and shops), `forge` (the parts of the Ember Forge), `menus`, `sound`, `generator`, `builder` (rooms of generated worlds), `channel` (channels in the floor), `bog_queen` (beats that boss by inputs alone), `dungeon` (plays the drawn dungeons from start to end and checks their keys; `--dungeon=<part of the file name>`, several with commas, `--seed=<number>` for other chances) or `save`. Options after `--`: `--only=<text in the test name>`; `--shots=<existing folder>` for screenshots, without `--headless` (`smoke`, `builder`, `people`, `menus`).
- Look at screenshots after changing visuals; the tests barely check them.

## Finishing a large piece of work
Large work, especially with subagents, always has this cleanup as the last steps of its plan, without being asked:
1. Merge what agents made, run every test on the merged state, and look at pictures of what is new.
2. Go through temporary files (scratchpad, worktrees) before they are lost, and move what future work needs into the project: scripts, briefs, checkers, sources of art. No personal paths in them.
3. Bring all documents up to date: `DESIGN.md` with its TODO, `DUNGEONS.md`, `INDEX.md`, `CONVENTIONS.md` and every `CLAUDE.md`. Take out what is done or no longer true.
4. Audit: when documents and project disagree (something is described but not there, or there but not described), first judge whether it needs to exist and serves a good purpose. If so, keep or restore it and correct the document. If not, consider deleting it, and ask the owner when still unsure.
5. Remove merged worktrees and branches; ask before deleting anything unmerged. Commit.

## Controls
Move: arrows, WASD. Sword: left mouse button, Z. Roll: Shift, X, K. Pick up, throw, put down, open chests, talk, buy: F, J. Push: walk against it. Spells: right mouse button, C or L for the first, Space, V or semicolon for the second (the HUD shows pictures of right click and Space, or of Y and the trigger once a controller is used; change them along with the keys). Quick swap: Q, R; a tap takes the next spell, holding shows all to pick one (`SpellPicker`), as does clicking a spell on the HUD; a click picks, the wheel turns. In the menu, right and left click ready a spell as first or second, as do the keys for spells. Menu: E, Tab, Enter; quick swap turns its page. Map: M. Pause: Escape. Controller: X sword, B roll, A pick up, Y and right trigger spells, bumpers quick swap (tap or hold), Start menu, Back pause, press the right stick for the map. The key left of 1 opens a console (`shared/console.gd`); `help` lists its commands.

## Key types
- `Space`: the ground (kind, level, bridge and vines per cell) and the bodies on it. Works without visuals. `Room` extends it: reads tile layers. `GroundVisual` draws it from the room's `art`; every tile sheet (`<land>_tiles.png`: field, cave, volcano, winter, desert, swamp, mountain, and for inside house, castle, palace, temple, ruins, tower, ice_cave) has the layout in its constants, so changing a room's `art` changes the land. `Room.land_at` says which land (`LandLook`) a cell is drawn as: `LandBlender` lets rooms outside reach into each other, so ask the cell, not the room. Decor that could pass for something to use (crystals, pots) must lie flat (`tools/assets/decor.py`). Edges are drawn per quarter of a tile, by `Shape`. `Look` says what people made of a cell: path, paving, masonry or house.
- `Body`: anything with a place and an `elevation`. Moves by its own code, not Godot physics; `global_position` is where it touches the ground, never shifted by height. A space must `admit` it.
- `StatusData`: a timed change to a body; most new effects only need new data. `Element`: what bodies and ground react to in `_on_touched` and `touch_ground`.
- `BodyVisual`: draws a body at its height. Y-sorting uses position plus height, so every parent up to `World` needs `y_sort_enabled`. `is_flat` puts it under whoever stands on it; `_cover_sides` hides wings under higher ground beside them.
- Animations: one PNG each in `assets/art/<thing>/`, named after the animation, frames left to right, one row or three (down, up, right). `BodyVisual.animations_folder` loads them all by name; `play`, `play_at` and `play_once` show them. `PlayerVisual`, `EnemyVisual` and `gate_visual.gd` pick which. Her sea form has its own copies in `player_sea/`, with `swim`; change them along with `player/`. Triggers need `on` and `off`, reward holders `full`, `take` and `taken`, seeds `idle` and `grown`, enemies may have `walk`, `hurt`, `die` and the poses of their attacks (`windup`, `charge`, `cast`, `leap`, `fade`).
- Pictures of rewards and goods (`Reward.picture`, `items/`) are strips of square frames.
- `Actor`: base of `Player` and `Enemy`: a body with `Health`, `Hurtbox` and a `StateMachine`. Hooks: `_act`, `_on_died`.
- `State`: hooks `enter`, `exit`, `tick`, all given the actor. Ends by emitting `finished(next)`.
- `Hitbox` gives hits (`AttackData`); `Hurtbox` reports them. Areas, plus a height check.
- `Spell`: `aim` picks what it reaches, subclasses in `spells/types/` override `_affect_body`, `_affect_cell` or `cast`. Its effects are strips of square frames, played by `Effect`; `StatusData.effect` loops on the body. `Spellbook` holds known and ready spells, creations and marks.
- `Seed` (`objects/seed.gd`): subclasses say what it grows into. `Pillar`: what Raise makes; it is a body, not ground, and lifts what is fixed (`Body.is_lifted`) unless `can_be_lifted` says no (`is_part_of_wall`). `Spell.can_cast` refuses a cast before it costs mana. `Body.bury` and `unearth` put things under the ground, `bind_to` makes one copy another's moves.
- `Trigger` (plates, torches, switches, `Zone`, `Ambush`, `Sequence`, `Riddle`, `FactTrigger`) is on or off; `Gate`, `Shifter` (changes ground) and `Revealer` follow triggers, also of other rooms. `LooseSand` shows what a `Shifter` does with sand; `QuestTrigger` (`people/`) is on once a quest is done. `KeyDoor` takes keys, which `Player` holds per area. `world/generator/maps/CLAUDE.md` lists what they can do.
- `StoryTeller` (`people/`): someone in a quest of several steps, told by `people/data/stories/`. `Journal` (on the player) keeps the facts she learned and the last hint.
- `Bush` (`objects/bush.gd`): blocks until it is cut, and looks like its land (`assets/art/bushes/`). Unlike other fixed things it comes back (`Body.stays_gone`).
- `Animal` (`objects/animal.gd`): flees swings and enemies, goes to a thrown `Treat`, stops at water and ledges.
- `ChannelPiece` (`objects/`): water or energy in the floor; a `Trigger`, on while filled. `ChannelNet` (one per space) spreads each `Flow` (`objects/data/flow_*.tres`); `ChannelSlab` goes into holes. Spells reach them through `Space.touched_ground`.
- `Hammer` (a `Trigger`, on while down), `Ferry` (carries along a track), `Counterweight`, `Ingot` and `Relay` (`objects/`): what the Ember Forge is made of. What saved pushes do to a stopped body is in `Body.save_step`.
- `Room.below`: where pits lead. `World` puts moved things back when she leaves a room. In runs, rooms are only made when something needs them: use `World.room_named` or `find`, never a child by its name, and `all_rooms` for both kinds. `Room.appear` shows everything as it is before the room is seen.
- `Entrance` (doors, cave mouths, gateways, stairwells): leads to another one, in any room. It reports who walks in; `World` fades over to the other side.
- `RewardHolder` (chests, pedestals) and `Pickup` give things. Both can be locations of a run: `collected`, `clear_reward`, `mark_collected`.
- `Body.is_usable` and `be_used`: for what the pick up button does something with, such as `Talker`, `QuestGiver` (quests in `people/data/quests.json`) and `ShopWare`, all in `people/`. `LostItem` is what a quest looks for. `World` tells quest givers what fell or was found (`QuestGiver.note`).
- `Mana` (`spells/`): spent by `Player.cast`; `Spell.cost`, and `cost_now` when a cast can be free. `Spellbook.cast` itself is free, for tests.
- `Dialog` (`hud/`): `await dialog.ask(speaker, words, options)` pauses the game and returns the answer. A page has at most three lines (`Dialog.lines_of`). `MenuList` (`shared/ui/`): the lines with a cursor in it, for any menu.
- Text: `assets/fonts/text.fnt` is the default everywhere, `title.fnt` for names and headings, the `_outlined` ones over the world; always size 16. Drawn by `tools/assets/fonts.py`.
- `TitleScreen` (`menus/`) lies over a main scene that neither loads nor saves; whatever is picked restarts the scene with `TitleScreen.is_wanted` off. `PauseMenu` lists the quests. `MapScreen` shows rooms she has been to (`World.has_seen`), drawn by `RoomSketch`; `Room.map_name` puts rooms on one map that don't lie side by side. `Settings`: volumes of the `Music` and `Sound` buses, full screen.
- `Sound.play(&"name")` and `Music.play_piece("name")` (`shared/`) play files of `assets/sound/` and `assets/music/` from anywhere. `Room.music` and `music` in `biomes.json` name a room's piece; spells and pickups have a `sound`. Start the game with sound when the owner plays; tests and any run by yourself are muted (`--audio-driver Dummy`).
- `Fanfare` (`hud/`): shown by `Player.gained`, for rewards that are `is_grand`; tests turn it off (`Fanfare.is_wanted`). `ThingsPage` (`spells/ui/`): what she carries, from `Journal.things`. `Footprints` (`world/`): one per room, by `Room.prints`.
- `GameSaver` (`main/`) saves by itself to `user://saves/game.json`, or into the run's file. What is worth keeping comes from `to_data` and `load_data` of `Player`, `World`, `Room` and `Body`; `Body.stays_gone` is for things that don't come back. New lasting state needs these hooks. Tests never use the player's save (`GameSaver.file`).
- `Room.area`: enemies come back when she enters a room with another one (`World._change_area`). `Room.land`: where Retrace goes back to the edge of, and its name on the map.
- `World` fills the screen, 480x360 pixels (4:3), with the HUD floating over it, and scrolls between its `Room` children, placed side by side in `main/main.tscn`. `main/main.gd` connects player, world, HUD and menu.

## Rules that shape code
- The game draws in screen pixels, not art pixels, and movement is interpolated between physics ticks, so scrolling is smooth. Whatever jumps somewhere needs `reset_physics_interpolation()` (`Body.teleport` does it). Don't round the camera.
- Physics layers: 3 `player_attacks`, 4 `enemy_attacks`. Hitboxes sit on an attack layer; hurtboxes mask the other side's.
- A hurtbox's `invulnerable_time` must outlast a swing, or one swing hits twice.
- In scene files, a node's `script` line goes before the properties that script defines, or they are silently lost.
- Room edges next to each other must be at level 0 where the player crosses.
- New spell: a file in `spells/data/` with a `cost` and a `sound`, an icon in `assets/art/spells/`, a line in `world/generator/data/items.json`, a `hit_effect` (and a `bolt_effect` when it aims at a target), plus a test `test_<file name>` (checked).
- New enemy: a scene in `enemies/` with `enemy.gd` on its root (copy `placeholder_boar.tscn`), its attacks (`AttackData`, `ShotData`) and drops (`DropTable`) in `enemies/data/`, listed in `biomes.json` or placed in a room. Its attacks are states (`AttackState`: `ChargeState`, `ShootState`, `LeapState`, `BurrowState`, `FadeState`, `RainState`) that `ChaseState` picks from. With `aloft_height` it floats out of the sword's reach between them (Bolt has `reaches_up`). A boss has `boss.gd`, a `prize` (a dragon heart) and is a biome's `boss`. `is_armored` stops the sword until it can't act; `dug_up_status` is what Erupt (`Body.dig_up`) does to it, as to the Desert Temple's `placeholder_armored_wyrm`.
- New room: copy one in `world/rooms/`. Make it several screens large. The Ground, Heights and Bridges layers use `placeholder_tiles.tres`, which is only for editing, and are hidden in the game. Rock walls are at least 3 cells tall, so their front fits. With `trees` set (`<land>_trees.png`, layout in `GroundVisual`), walls are big trees in overlapping rows, each over 2 x 2 cells; what no tree covers becomes bushes. Crowns reach one cell further north than the walls and hide what lies there, so leave that free of things to find.

- Generated worlds and runs: read `world/generator/CLAUDE.md` first. Scripts that make worlds say at their top whether they are for RANDOM or STATIC generation, or BOTH. Dungeons: `world/generator/maps/CLAUDE.md`. Access rules for the randomizer are part of every dungeon, quest and shop; change them along with it. Archipelago: `archipelago_multiworld/CLAUDE.md`.

## Not implemented
- Saved are her place, health, mana, scales, quests, spells, what was taken or broken, what bosses left (`Room.keep`), rooms seen, and torches. Not enemies, moved objects (but channel pieces) or changed ground.
- Learning spells, ladders.
- Final rooms, and final numbers of objects and enemies: everything named `placeholder_*`. Their art is final and has no prefix.
- The full list of pending work is in the TODO sections of `DESIGN.md`.
