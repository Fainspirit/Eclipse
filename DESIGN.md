# Design

What the game is and how it behaves. Exact numbers are in the scenes and `data/` files; all of them are placeholders so far.

A real-time action game: Zelda-style play with Golden Sun-style visuals, height and overworld spells, and movement as fluid as Minish Cap. No turn-based battles.

## Glossary

- **Actor**: anything that walks and gets hit: the player and enemies.
- **Attack**: what a hit does: damage and knockback.
- **Facing**: which of the four directions an actor looks and attacks in.
- **Health**: how much damage an actor can take, shown as one heart per point for the player.
- **Invulnerable**: can't be hit, for a short time after each hit. Shown by blinking.
- **Knockback**: the slide away from whatever hit you. Overrides walking.
- **Room**: one screen or more of the world.
- **Spell**: magic cast in real time that changes objects and enemies.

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

### 4. Height

Not implemented yet.

1. Ground has different heights.
2. Jumping between platforms takes the Magic White Feather.
3. Walking off an edge without jumping means falling.
4. Falling to lower ground doesn't hurt.
5. Falling into water costs health and puts the player back at the edge, unless they can swim.

### 5. Spells

Not implemented yet.

1. The same spells affect both enemies and objects, except auxiliary spells, which may only help (Reveal, Light, Mind Read).
2. Spells are free to cast.
3. Spells are learned one by one, each from a key area.
4. Two spells are ready at once, each on its own button. The sword has its own button too, and so does jumping once learned. The two spell buttons never hold anything else.
5. Spells learned later may cross gaps better than the Magic White Feather.
6. Pressing a spell's button casts it at a target; holding the button casts it on the player. Spells work on the player too, not only on targets.
7. Casting on yourself also works in mid-air.
8. Enemies turned to stone recover after a while.
9. Stone doesn't turn the player to stone. Holding its button conjures a stone that falls down instead.

## Style Guide

Nothing decided yet.

## Open Questions

- **Can the player attack in mid-air?** Leaning towards yes. Nothing jumps yet.
- **Does falling into a pit work like falling into water?** Pits don't exist yet.
- **How does the player become able to swim?** Water doesn't exist yet.
- **Which spells are there, and what does each do to enemies and objects?** None exist yet. The plan is to test many and remove some. Names are only descriptions.
  - Main: Frost, Stone (turns things into heavy stone), Growth, Move (also lifts and pulls metal), Wind (sideways or as a rising column), Flame, Quake, Hook, Swap (leaves a copy to swap with when there is no target), Bubble (can be bounced on), Resize, Time (stops, then rewinds), Spark.
  - Auxiliary: Reveal, Light, Mind Read.
- **Do auxiliary spells use the two spell buttons?** None exist yet.
- **What does holding the button do for each spell?** Only Stone is decided.
- **Can spells be cast at targets in mid-air?** Nothing casts yet.
- **Where does the conjured stone appear, and how long does it stay?** The spell doesn't exist yet.
- **Which area teaches which spell, and in what order?** No areas exist yet.
- **How are the two ready spells changed?** By quick swap, in the inventory menu, or both. Neither exists yet.
- **Does the player stop to cast?** Probably yes. Nothing casts yet.
- **What happens when the player dies?** For now the game restarts.
- **Do killed enemies come back?** For now they stay dead until the game restarts.
- **What are the first enemies?** For now there is a placeholder slime, which wanders and chases the player when close.
- **What are the first rooms?** For now there are two placeholder rooms.

## TODO (Agentic)

## TODO (Manual)
