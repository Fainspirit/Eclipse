# Design

What the game is and how it behaves. Exact numbers are in the scenes and `data/` files; all of them are placeholders so far.

A real-time action game: Zelda-style play with Golden Sun-style visuals, height and overworld spells, and movement as fluid as Minish Cap. No turn-based battles.

Agents may make decisions here when they are logical and make sense. The owner corrects what they dislike later.

## Glossary

- **Actor**: a body that walks and gets hit: the player and enemies.
- **Attack**: what a hit does: damage and knockback.
- **Body**: anything with a place and a height: actors, objects and creations.
- **Creation**: something a spell made and that stays, such as a stone or changed ground.
- **Element**: what a spell or weapon carries: fire, water, spark, quake or reveal. Each body decides how it reacts.
- **Facing**: which of the four directions an actor looks and attacks in.
- **Health**: how much damage an actor can take, shown as one heart per point for the player.
- **Invulnerable**: can't be hit, for a short time after each hit. Shown by blinking.
- **Knockback**: the slide away from whatever hit you. Overrides walking.
- **Level**: one step of ground height, as high as a tile is wide.
- **Roll**: a quick tumble two tiles ahead, across gaps and past attacks.
- **Room**: one screen or more of the world.
- **Spell**: magic with one effect, cast in real time.
- **Status**: something that changes a body for a while, such as being frozen.
- **Weight**: light, normal or heavy.

## Mechanics

### 1. Walking

1. The player walks in eight directions, equally fast in each.
2. Facing changes only when the player stops walking that way.
3. Walls stop everyone.

### 2. Rooms

1. Rooms are large areas, usually several screens wide and tall, with winding paths, heights and more than one way around. The view follows the player, also up heights, but not while they are in the air.
2. Reaching a room's edge scrolls the view to the next room, before any of the player leaves the view. Everything stands still meanwhile.
3. Only the room the player is in runs.
4. Enemies can't leave their room.

### 3. Fighting

1. The sword swings in the facing direction. The player stands still during the swing.
2. One swing hits each enemy once.
3. A hit takes health, knocks back, and makes the target invulnerable for a moment.
4. Touching an enemy hits the player.
5. An enemy without health disappears.

### 4. Height

1. Ground has levels. A higher level blocks walking. Only stairs, ladders and vines lead up.
2. Rolling has its own button and works from the start. A roll goes two tiles the way the player walks, or else faces. It crosses gaps, water and pits that wide, and never goes up. Attacks miss during it, and there is a short pause between rolls.
3. Walking off an edge means falling, and so does a roll that ends past one. Falling to lower ground doesn't hurt.
4. Sinking in water or a pit costs one health and puts the player back at the edge, unless they can swim. They stand still for a moment first.
5. Bridges can be walked over and, from two levels up, under.
6. Attacks only hit at similar heights. The player can attack while falling.
7. Enemies stay away from edges, water and pits, but can be pushed in.

### 5. Weight and objects

1. Light things float on water, are pushed further, and don't press pressure plates.
2. Heavy things can't be pushed or carried. They fill water and pits, break weak floors, and hurt what they fall on.
3. Other objects that sink return to where they started. Enemies that sink die.
4. Light things can be picked up. With something in her hands the player can only walk; the same button throws it when walking and puts it down when standing. A hit drops it. Left behind in another room, it returns to where it started.
5. Walking against something solid for a moment pushes it one tile, unless it is heavy. Things on ice, and frozen enemies, slide until something stops them.
6. Gates open while all their triggers are on: pressure plates need weight, torches fire, machines a spark.

### 6. Spells

1. Every spell has exactly one effect. The same spells affect both enemies and objects, except auxiliary spells, which may only help.
2. Spells are free to cast.
3. Spells are learned one by one, each from a key area. Until those exist, the player knows all of them.
4. Two spells are ready at once, each on its own button, which never holds anything else. Quick swap and the spell menu change them.
5. The player stops for a moment to cast. Being hit before the spell comes out cancels it.
6. In mid-air, only spells cast on the player work, plus Stone.
7. Each spell can have one creation at a time. Casting it again replaces the creation; swapping the spell out or leaving the room removes it.
8. Some spells cross wider gaps than a roll.
9. Bolts fly at the caster's height and stop at higher ground, so Hook and Swap never lead up.

These 29 spells are decided. The game still has the older set in `spells/data/`; the TODO section covers the change.

- **Elements**
  - Flame: burns and melts. Was Fireball.
  - Freeze: turns things and water to ice. Takes over Ice Path, Ice Pillar and Frost Step.
  - Wet: makes things and ground wet, and puts out fires. Was Rain.
  - Parch: dries water and wet things. Was Dry.
  - Bolt: shocks, and jumps on to metal and wet things. Was Spark.
  - Gust: blows everything ahead away.
- **Life**
  - Grow: makes seeds and plants grow, each into its own thing, such as a vine or a bridge. Does nothing without one. Takes over Vine Bridge, Vine Ladder and Root.
  - Rot: withers living things and wood. New.
- **Earth**
  - Quake: shakes the ground, toppling enemies and breaking weak things.
  - Raise: slowly raises a pillar two levels high ahead, with what stands there. It is not a way up for the caster. A seed on the tile below it can grow up its side; that vine goes when the pillar sinks.
  - Block: makes a cube. Was Stone.
  - Bury: puts something under the ground, such as a seed. Enemies dig themselves out. New.
  - Erupt: throws up what is in the ground, at once. Digs out seeds, to plant elsewhere. New.
- **Force**
  - Strike: one forceful hit. Was Shove, now with damage.
  - Blast: an explosion. Was Repel, now with damage.
  - Lift: floats something one level up. Was Levitate.
  - Hook: pulls the caster to walls and heavy things, or lighter things to the caster. Takes over Pull.
  - Magnet: works on metal only, and switches between pulling and pushing with each cast. Heavy or fixed metal moves the caster instead.
  - Bind: something copies the caster's movement at the same distance until the next cast. It floats over water and pits, and rises when the caster climbs. Was Tie.
- **Time and space**
  - Stop: stops something in time. Was Halt.
  - Rewind: puts something back where it was three seconds ago.
  - Swap: trades places with something.
  - Recall: marks a place, then returns there.
  - Blink: skips the caster three tiles ahead. Late in the game.
  - Duplicate: makes a second one of an object. Late in the game.
- **Mind and senses**
  - Charm: makes an enemy follow peacefully.
  - Mind Read: hears thoughts, for hints and story.
  - Vanish: hides the caster from enemies.
  - Light: lights the dark and shows what is hidden. Takes over Reveal.

To consider: Burden, which makes something heavy for a while.

## Style Guide

- Pixel art lit from the upper left. Tiles are 32 x 32 pixels, and floor and rock patterns repeat over several tiles so the grid doesn't show.
- What can be walked on is calm and light; walls are darker on top and show a rocky front two tiles high. Every edge someone can fall from has a light rim.
- Ground of different kinds meets in rounded, slightly uneven edges, never in straight tile borders.
- The player is a half-dragon girl: white hair, ivory horns, amber eyes, pointed ears, red wings and a red tail, in a teal tunic with a bell skirt, gold trim and a gold belt. She is small with a big head, never tall. Wings and tail reach past her body and are only looks. Spell icons that show a person show her.
- Fields: soft green meadows, forests of round crowns over dark trunks, and brown cliffs with grass hanging over them.
- Caves: gray-brown floors, warm rock, near-black wall tops, and small accents such as crystals and mushrooms.
- Spell icons are 32 x 32 pixels with a dark outline and show the effect, not a letter.

## Open Questions

- **What happens when the player dies?** For now the game restarts.
- **Do killed enemies come back?** For now they stay dead until the game restarts.
- **What is the player's name, and what is her story?** So far she is a half-dragon girl without either.
- **Do her wings and tail do anything?** For now they are only looks.
- **What are the first enemies?** For now there are a placeholder slime and a flying placeholder bat, which wander and chase the player when close.
- **What are the first rooms?** For now there are placeholder rooms: a field with hills and a river, a cave, a dark deep cave behind it, and a spell lab for testing.
- **Which area teaches which spell, and in what order?** No areas exist yet.
- **How does the player become able to swim?** They can't yet.
- **Do auxiliary spells use the two spell buttons?** For now they do.
- **Does quick swap go through every spell, or only favorites?** For now every spell.

## TODO (Agentic)

Nothing here has been started. Items marked with a question need an answer from Open Questions first.

### Art

- Redraw everything in real 32 px detail: terrain, enemies, objects, the sword and spell icons. For now they are 16 px art shown at double size.
- Give walls side pieces, rounded or edged. Their fronts now end in a straight cut at the left and right, and where a front meets a wall that reaches further south.
- Replace the placeholder sprites of all objects: block, boulder, crate, iron crate, cracked rock, hook post and hidden block.
- Replace the placeholder sprites of all creations that have no animation yet: stone and ice pillar.
- Give spells their own effects; all of them share one flash and one bolt.
- Give the darkness a round, soft edge instead of 16-pixel steps.
- Let bridges and stairs have finished ends where they meet the ground.

### Game

- Save and load: position, health, known spells, opened gates. Tests then need their own `user://` folder.
- Learn spells one by one from key areas; until then `Spellbook.knows_everything` is on. (Which area teaches which?)
- Change the spells to the list in Mechanics: remove and rename first, then change, then add. Nothing of this is done yet, except that Carry became a basic action.
- Ladders as part of rooms; only stairs and the Vine Ladder spell lead up now.
- Seeds and other plants that Grow works on.
- Swimming. (How is it gained?)
- Health pickups; nothing restores health yet.
- A title screen, a pause menu with settings, and what happens on death. (What should happen?)
- Sounds and music; there are none.
- Talking to people; only Mind Read shows any text.
- Real areas with puzzles that need spells, replacing the `placeholder_*` rooms.

### Long-term goal: quests and dungeons made by a language model

The player types a wish in the game, and Claude or a smaller self-hosted model (such as Qwen on Ollama) answers with a random quest or dungeon, including its items, chests, enemies and puzzles. Needed for it, in this order:

- A data format for quests and dungeons that is short, easy for a small model to write correctly, and quick to generate. It should name things from fixed lists (rooms, enemies, objects, spells, triggers) instead of giving coordinates for everything.
- A builder that turns such data into rooms, and works with hand-written data first. Rooms already come from plain grids of ground, levels and bridges, so it can fill those in.
- A checker that refuses or repairs bad data: unknown names, places nobody can reach, and puzzles that can't be solved with the spells the player knows.
- Chests, items and quests themselves; none exist yet.
- One way to ask any model, with Claude and Ollama behind it, a waiting screen, and a hand-made dungeon to fall back on when there is no answer. API keys belong in the player's settings, never in the project.

### Code

- Make the camera smooth; the owner sees it move choppily. Not looked into yet. Possible causes: it moves only on physics ticks, and it is rounded to whole pixels while the player isn't (`world/world.gd`).
- Make changing much ground at once cheaper to draw; 60 cells in one frame take longer than a frame should.
- Make every test run on each commit; they are run by hand now.
- Make decor a tile layer once rooms are final; it is scattered by cell position now.

## TODO (Manual)

- Play the field, cave, deep cave and spell lab. Nobody has played any of this by hand; only tests and screenshots were checked.
- Judge the feel: walking, rolling, pushing, throwing, sword reach, casting pause, scrolling and how the camera follows heights. All numbers are guesses.
- Try a controller; it was never tested with a real one.
- Say what to change about the player's looks, the terrain and the spell icons.
- Answer the Open Questions.
