# Design

What the game is and how it behaves. Exact numbers are in the scenes and `data/` files; all of them are placeholders so far.

## Glossary

- **Actor**: anything that walks and gets hit: the player and enemies.
- **Attack**: what a hit does: damage and knockback.
- **Facing**: which of the four directions an actor looks and attacks in.
- **Health**: how much damage an actor can take, shown as one heart per point for the player.
- **Invulnerable**: can't be hit, for a short time after each hit. Shown by blinking.
- **Knockback**: the slide away from whatever hit you. Overrides walking.
- **Room**: one screen or more of the world.

## Mechanics

### 1. Walking

1. The player walks in eight directions, equally fast in each.
2. Facing changes only when the player stops walking that way.
3. Walls stop everyone.

### 2. Rooms

1. Crossing a room's edge into another scrolls the view there. Everything stands still meanwhile.
2. Only the room the player is in runs.
3. Enemies can't leave their room.

### 3. Fighting

1. The sword swings in the facing direction. The player stands still during the swing.
2. One swing hits each enemy once.
3. A hit takes health, knocks back, and makes the target invulnerable for a moment.
4. Touching an enemy hits the player.
5. An enemy without health disappears.

## Style Guide

Nothing decided yet.

## Open Questions

- **What happens when the player dies?** For now the game restarts.
- **Do killed enemies come back?** For now they stay dead until the game restarts.
- **What are the first enemies?** For now there is a placeholder slime, which wanders and chases the player when close.
- **What are the first rooms?** For now there are two placeholder rooms.

## TODO (Agentic)

## TODO (Manual)
