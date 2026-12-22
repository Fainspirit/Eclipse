# Starlight

Top-down zeldalike on a reusable framework. **Godot 4.8, GDScript**, GL Compatibility renderer, 320x180 pixel art with integer scaling, 16 px tiles.

**Follow [`CONVENTIONS.md`](CONVENTIONS.md) strictly** for structure, code style, and workflow. Read it before writing code or adding files. Where existing code differs, `CONVENTIONS.md` is right.

Status: playable slice (walk, sword, slime, two rooms, hearts). Art in `game/art/` is placeholder.

## Commands (repo root)
`$G` = `C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe` (not on PATH)
- Import after adding assets or `class_name`s: `"$G" --headless --path . --import`
- Test: `"$G" --headless --fixed-fps 60 --path . -s debug/tests/smoke_test.gd` (a few seconds). Screenshots: drop `--headless`, add `-- --shots=<existing folder>`.

## Architecture
- `framework/` never refers to `game/` (tested). Game content goes in `game/`, one folder per thing.
- Entities are scenes made of small component nodes, wired through exported node references. No entity base class or type enum.
- Attacks are `AttackData` resources; new kinds of content should be `Resource` files too.

| `framework/` | Role |
|---|---|
| `combat/` | `Health`; `Hitbox` (gives hits) and `Hurtbox` (takes them, then invulnerable for a while); `MeleeWeapon`; `AttackData` |
| `movement/` | `Mover` (walking, facing, knockback), `ActorSprite` (facing frames, blinking) |
| `states/` | `StateMachine` runs one child `State`; `WanderState`, `ChaseState` for enemies |
| `world/` | `World` scrolls between its `Room` children; only the current room runs |

- Main scene: `game/main.tscn`. World view is 320x160 below a 20 px HUD.
- Rooms: `game/rooms/*.tscn`, a `Room` with a `TileMapLayer` and its enemies, placed side by side in `main.tscn`. `Room.size` may exceed one screen; the camera then follows.
- Physics layers: 1 `world`, 2 `room_edge` (stops enemies, not the player), 3 `player_attacks`, 4 `enemy_attacks`. Hitboxes sit on an attack layer; hurtboxes mask the other side's.
- Put `StateMachine` above `Mover` in a scene, so decisions take effect the same tick.
- Killed enemies stay dead until the game restarts; dying restarts it. No saving yet.

### Adding an enemy
Copy `game/slime/`, change the sprite, `Health.maximum`, `Mover.speed`, states and touch `AttackData`, then place it in a room scene.
