# Starlight

Top-down zeldalike on reusable parts. **Godot 4.8, GDScript**, GL Compatibility renderer, 320x180 pixel art with integer scaling, 16 px tiles.

Read `CONVENTIONS.md` before changing anything, `INDEX.md` to find or place files, and `DESIGN.md` for rules, terms and open questions.

Number every list of questions to the owner, so they can answer by number.

## Commands (repo root)
`$G` = `C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe` (not on PATH)
- Import after adding assets or `class_name`s: `"$G" --headless --path . --import`
- Test: `"$G" --headless --fixed-fps 60 --path . -s debug/tests/smoke_test.gd` (a few seconds). Screenshots: drop `--headless`, add `-- --shots=<existing folder>`.

## Key types
- `Actor`: base of the player and `Enemy`. Each tick it runs its `StateMachine`, moves, then updates its `ActorSprite`. It connects its own `Hurtbox` and `Health`. Hook: `_on_died`.
- `State`: hooks `enter`, `exit`, `tick`, all given the actor. Ends by emitting `finished(next)`.
- `Hitbox` gives hits (`AttackData`); `Hurtbox` reports them. Victims are pushed away from the hitbox's position.
- `World` scrolls between its `Room` children, placed side by side in `main/main.tscn`. A `Room.size` over one screen makes the camera follow.
- `main/main.gd` connects player, world and HUD.

## Rules that shape code
- Physics layers: 1 `world`, 2 `room_edge` (stops enemies, not the player), 3 `player_attacks`, 4 `enemy_attacks`. Hitboxes sit on an attack layer; hurtboxes mask the other side's.
- A hurtbox's `invulnerable_time` must outlast a swing, or one swing hits twice.
- New enemy: a scene in `enemies/` with `enemy.gd` on its root (copy `placeholder_slime.tscn`), its attack in `enemies/data/`, placed in a room scene.

## Not implemented
- Height and spells (`DESIGN.md`, Mechanics 4 and 5).
- Saving. Once it exists, tests need their own temporary `user://` folder.
- Final art and rooms: everything named `placeholder_*`.
