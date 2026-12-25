# Design

What the game is and how it behaves. Exact numbers are in the scenes and `data/` files; all of them are placeholders so far.

A real-time action game: Zelda-style play with Golden Sun-style visuals, height and overworld spells, and movement as fluid as Minish Cap. No turn-based battles.

Agents may make decisions here when they are logical and make sense. The owner corrects what they dislike later.

## Glossary

- **Area**: rooms that belong together, such as a land or a dungeon.
- **Actor**: a body that walks and gets hit: the player and enemies.
- **Attack**: what a hit does: damage and knockback.
- **Body**: anything with a place and a height: actors, objects and creations.
- **Channel**: a groove in the floor that carries a flow, such as water or energy, through the sides it joins.
- **Creation**: something a spell made and that stays, such as a block or changed ground.
- **Element**: what a spell or weapon carries: fire, water, spark, quake, cold, dryness, growth, decay or blast. Each body decides how it reacts.
- **Facing**: which of the four directions an actor looks and attacks in.
- **Health**: how much damage an actor can take, shown as a bar with one part per point for the player. Dragon hearts add a point for good.
- **Invulnerable**: can't be hit, for a short time after each hit. Shown by blinking.
- **Knockback**: the slide away from whatever hit you. Overrides walking.
- **Mana**: what casting spells uses up. Shown as a smaller bar below health.
- **Level**: one step of ground height, as high as a tile is wide.
- **Roll**: a quick tumble two tiles ahead, across gaps and past attacks.
- **Room**: one screen or more of the world.
- **Seed**: something light that Grow turns into a plant.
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
5. Rooms belong to areas, such as a land, a cave or a dungeon. Enemies that died come back when she goes into another area, not between rooms of the same one.
6. Objects that were destroyed are back where they started once the player leaves the room and returns. Cracked walls and floors stay broken.

### 3. Fighting

1. The sword swings in the facing direction. The player stands still during the swing.
2. One swing hits each enemy once.
3. A hit takes health, knocks back, and makes the target invulnerable for a moment.
4. Touching an enemy hits the player.
5. An enemy without health disappears.
6. Every land has enemies of its own. They warn before they attack, and rest after it. Boars and rams charge, imps and wisps shoot from afar, worms spit and burrow, frogs leap, wraiths fade away and come back elsewhere. A knight's shield stops the sword from the front unless it is attacking.
7. Some elements hurt some enemies, such as water an imp or fire a wisp.
8. A boss guards every gemstone, and its pedestal stays sealed until the boss is defeated. A boss gets faster as it loses health, can't be pushed or charmed, shakes off other spells quickly, and never comes back. It leaves a dragon heart, which stays until she takes it. If she leaves the room, the fight starts over.

### 4. Height

1. Ground has levels. A higher level blocks walking. Only stairs, ladders and vines lead up. Stairs are climbed at half speed, so it looks as fast as walking.
2. Rolling has its own button and works from the start. A roll goes two tiles the way the player walks, or else faces. It crosses gaps, water and pits that wide, and never goes up. Attacks miss during it. Rolls can follow each other without a pause.
3. Walking off an edge means falling, and so does a roll that ends past one. Falling to lower ground doesn't hurt.
4. Whoever falls into water or a pit sinks for a moment, seen going under or down. It costs the player one health and puts them back on the last safe ground they stood on, unless they can swim, where they stand still for a moment. Weak floors, grown bridges and ground that only a spell made aren't safe.
5. Bridges can be walked over and, from one level up, under. Whatever is at most one level tall fits below, such as boxes.
6. Attacks and spells only reach similar heights, never enemies on the ground below. What flies belongs to the ground it flies over. The player can attack while falling.
7. Enemies stay away from edges, water and pits, but can be pushed in.

### 5. Weight and objects

1. Light things float on water, are pushed further, and don't press pressure plates.
2. Heavy things can't be pushed or carried. They fill water and pits, break weak floors, and hurt what they fall on.
3. Other objects that sink return to where they started. Enemies that sink die.
4. Light things can be picked up. With something in her hands the player can only walk; the same button throws it when walking and puts it down on the tile ahead when standing. A hit drops it. What falls from more than half a level hurts who is below it, badly, and snaps to its tile, unless Bind let it go. Left behind in another room, it returns to where it started.
5. Walking against something solid for a moment pushes it one tile, unless it is heavy. Things on ice, and frozen enemies, slide until something stops them.
6. Gates open while all their triggers are on: pressure plates need weight, torches fire, machines a spark.
7. Chests and pedestals hold a reward, such as golden scales, a spell or more health. The pick up button takes it, once; they stay, empty.
8. Channels join some of a cell's four sides: straight, corner, T, cross or end. What flows (water or energy) spreads from a source through pieces whose sides meet, at the same height, and stops at a side that meets nothing. She walks over them. Some ends take only one of the two.
9. A spring or coil gives its flow, or only while its triggers are on. An end is on while something flows into it, so gates and the like can follow it.
10. Pieces turn by a quarter, or slide one place further along a track (back and forth, or round), by the sword, the pick up button, or once each time a trigger such as a lever changes. One lever may move several, also opposite ways. A sliding piece conducts nothing until it arrives.
11. A slab with a piece of channel is pushed or carried onto a hole. It then lies flush and conducts, and the pick up button takes it out again. Loose, it conducts nothing and shows which way it will lead.
12. Cold freezes flowing water and Parch dries it, which stops it there for 8 seconds; fire or water lets it run again sooner. Water puts out fire on its channel. Bolt makes a channel it reaches a source of energy for 4 seconds, but never an end. Numbers are placeholders.
13. Turned, slid and laid pieces stay so, also in saves. A reset stone puts all pieces of its room back.
14. A forge hammer is a wall while it lies still. Running, it hangs above its ground and falls on whatever steps below, or keeps a beat: one health, and she is back where she stood before it. Stopped in time while it hangs, it lets her, spells and things through. A loose solid thing below props it up, with room to pass beside.
15. A pan travels back and forth over lava and carries who stands on it. A weight thrown up by the sword sinks back in a moment. Stop holds both where they are.
16. A hot ingot can't be pushed by hand and melts ice under it. Cold or water makes it a block that presses plates even while it is frozen; back where it started, it is hot again.

### 6. Spells

1. Every spell has exactly one effect. The same spells affect both enemies and objects, except auxiliary spells, which may only help.
2. Every spell costs mana, stronger ones more. Mana comes back slowly by itself; blue drops give some at once, and orbs all of it. Going back is free: returning with Recall, the push after Magnet's pull, and leaving the Sea Dragon form. Without enough mana nothing happens, and the bar flashes.
3. Spells are learned one by one, each from a key area. Until those exist, the player knows all of them.
4. Two spells are ready at once, each on its own button, which never holds anything else. Quick swap and the spell menu change them. A tap on quick swap takes the next spell; holding it pauses the game and shows all spells, each always in the same place, and letting go picks the one under the cursor.
5. The player stops for a moment to cast. Being hit before the spell comes out cancels it.
6. In mid-air, only spells cast on the player work, plus Block.
7. Each spell can have one creation at a time. Casting it again replaces the creation; swapping the spell out or leaving the room removes it.
8. Some spells cross wider gaps than a roll.
9. Bolts fly at the caster's height and stop at higher ground, so Hook and Swap never lead up.

The spells:

- **Elements**
  - Flame: burns and melts.
  - Freeze: turns things and water to ice.
  - Wet: makes the tile ahead and things on it wet, and puts out fires. Something wet dries in fire instead of burning.
  - Parch: dries water and wet things.
  - Bolt: shocks, and jumps on to metal and wet things.
  - Gust: blows light things ahead away, straight on over gaps and edges until something is in the way. Everything else stays.
- **Life**
  - Grow: makes seeds and plants grow, each into its own thing, such as a vine or a bridge. Does nothing without one. What burns or withers is a seed again.
  - Rot: withers living things and wood.
- **Earth**
  - Quake: shakes the ground, toppling enemies and breaking weak things.
  - Raise: slowly raises a pillar two levels high ahead, with what stands there. It is not a way up for the caster. A seed on the tile below it can grow up its side; that vine goes when the pillar sinks. The pillar stays until the spell is cast at it again or raises another.
  - Block: makes a cube on the ground ahead, which can be pushed. Not where someone stands.
  - Bury: puts something under the ground, such as a seed. Enemies dig themselves out, and heavy things stay where they are.
  - Erupt: throws up what is in the ground, at once. Digs out seeds, to plant elsewhere.
- **Force**
  - Strike: one forceful hit that flies four tiles, for what the sword can't reach.
  - Blast: an explosion around the caster. It destroys blocks, boulders, wooden and metal boxes, cracked walls and weak floors, and hurts enemies and throws them back.
  - Lift: floats something one level up.
  - Hook: pulls the caster to walls and heavy things, or lighter things to the caster.
  - Magnet: works on metal only, and switches between pulling and pushing with each cast. Heavy or fixed metal moves the caster instead.
  - Bind: something copies the caster's movement at the same distance until the next cast. It reaches four tiles, and something stuck holds the caster back at five tiles, so nothing bound leaves the view. Getting further away by magic, such as Blink, ends it. It floats over water and pits, rises when the caster climbs, and shoves enemies along, or stops when they can not go further.
- **Time and space**
  - Stop: stops something in time, for four seconds. What pushes it meanwhile is saved up. Each push by hand counts as one tile: when time goes on, it flies as many tiles as there were, all at once and straight over gaps, also slanting when she pushed from two sides.
  - Rewind: puts something back where it was five seconds ago.
  - Swap: trades places with something.
  - Recall: marks a place, then returns there.
  - Retrace: goes back to where the caster came into the area, such as a dungeon's door. Free. Shuffled runs start with it, so a place may shut her in until she uses the item that lies there; in the story the item is always there, and Retrace is found.
  - Blink: skips the caster up to four tiles ahead, so past anything three tiles wide. Late in the game.
  - Duplicate: makes a second one of an object. Late in the game.
- **Body**
  - Sea Dragon: turns the caster blue and gives her fins to swim with, until the next cast on land. While swimming she can cast, but not use the sword, roll or pick things up.
- **Mind and senses**
  - Charm: makes an enemy follow peacefully.
  - Mind Read: hears thoughts, for hints and story.
  - Vanish: hides the caster from enemies.
  - Light: lights the dark and shows what is hidden.

To consider: Burden, which makes something heavy for a while.

### 7. People, quests and shops

1. The pick up button talks to people and buys things.
2. Some people have a quest: defeat some enemies, find something lost, or give them golden scales. An exclamation mark shows who has a new one, a check mark who can be given what they asked for. Each gives one reward. A quest that gives a spell has a story and is never about defeating or bringing a number of something.
3. Lost things can be found before anyone asks for them. Enemies only count once the quest was given.
4. Golden scales buy everything that is for sale. Shops show their goods in the open on a counter, each with its price below, and the keeper stands behind it. Hearts and mana potions can be bought again and again.
5. In some dungeons someone sits by a rug and sells hearts and mana potions.
6. Whatever is needed to go on can be in a dungeon, a quest or a shop, and at least one plaque, ruin or person hints at where.

### 8. Saving

1. The game saves by itself: every few seconds, when leaving a room and when closing. It goes on there the next time it is started.
2. After dying she goes on where she entered the room, or at home where the game began, whichever the player picks. She has all her health and loses nothing.
3. Kept are her health, mana, scales, spells and place, quests, what was taken, bought, opened or broken for good, rooms seen on the map, and lit torches. Enemies and moved objects are back where they started.

4. The game starts with a title screen: go on with what was played last, pick one of the older runs, or start in the Old Kingdom or a random world.
5. The pause menu shows the quests and how far a run's goal is, and has the settings.
6. The map stops the game and shows every room she has been to, as it is now: all the land around when outside, else the building or dungeon. It marks her and the doors, and never shows rooms she hasn't seen.

### 9. Runs and multiworlds

1. A run shuffles spells and other items in a world. It is played alone, or as part of an Archipelago multiworld, which shuffles them between games.
2. The world is either pre-made or generated from a seed and options, such as biomes, spells and the number of dungeons. A generated world can be saved and used again.
3. Spells come from chests in caves and dungeons, quests and shops. A shop in a run shows what it sells; things from other games are wrapped. It never sells her own golden scales, which come one, five or ten at a time from everywhere else. The placeholder world uses the golden scales and dragon hearts that lie around.
4. The goal is either gemstones, one for clearing each dungeon, or enough trinkets hidden anywhere. Both names are placeholders.
5. Spells that don't fit into a world's locations are known from the start.
6. The rooms of a generated world are built from its plan, the same ones every time. What needs a spell lies behind a lock for it, such as a wide gap, a gate with an unlit torch or cracked rock. Every lock can be passed both ways with any of its spells, so nobody gets trapped. Blink may skip locks through thin walls; that is what it is for.
7. Dungeons and houses are inside: a door, gateway or cave mouth outside leads to rooms of their own. Caves also join terraces that no stairs reach. In generated worlds every dungeon is inside, behind a gateway, and its lock is just past the way in.
8. The gate of a lock stays open once it was opened. Dark rooms have lit torches.
9. News of a multiworld, such as who joined and who found what, shows on the left of the screen for a few seconds, at most four lines at once. The console keeps all of it.

## Style Guide

- Pixel art lit from the upper left. Tiles are 32 x 32 pixels, and floor and rock patterns repeat over several tiles so the grid doesn't show.
- What can be walked on is calm and light; walls are darker on top and show a rocky front two tiles high. Every edge someone can fall from has a light rim.
- Ground of different kinds meets in rounded, slightly uneven edges, never in straight tile borders.
- The player is a half-dragon girl: white hair, ivory horns, amber eyes, pointed ears, red wings and a red tail, in a teal tunic with a bell skirt, gold trim and a gold belt. She is small with a big head, never tall. Wings and tail reach past her body and are only looks. Spell icons that show a person show her.
- Fields: soft green meadows, forests of deep green round crowns and lighter layered ones in overlapping rows, with shade and fallen leaves on the ground under them, and brown cliffs with grass hanging over them.
- Caves: gray-brown floors, warm rock, near-black wall tops, and small accents such as crystals and mushrooms.
- Volcano: ash-brown floor, black basalt columns with glowing veins. Pits hold lava; water is a teal hot spring, never lava. Its trees are dead, bare and branchy.
- Winter: pale blue snow, frosted stone with icicles, dark water, blue crevasses.
- Desert: pale sand, layered red rock, turquoise oases.
- Swamp: dull green ground, murky water, trees hung with moss.
- Mountain: ochre ground, brown rock, chasms full of mist.
- Inside: houses with boards and pictures, a blue-gray castle with red banners, a pale green palace with golden eyes, a sandstone temple with carvings, mossy ruins, a brick tower and an ice cave. The tops of their walls are nearly black, so the room stands out.
- Every land also has paths, paving, stone walls and houses in its own colors.
- Trees are sorted by where they stand: someone right north of one shows only above its crown, someone south of it stands in front.
- The view is 4:3, so what matters stays close to the player. Health, mana, scales and spells float in its upper corners, without panels.
- Text uses the game's own pixel fonts, always at size 16 and never scaled, smoothed or turned, or it gets blurry.
  - `text`: everything that is read, such as dialogs, menus, descriptions and numbers. Plain and bold, with pointed tips.
  - `title`: names and headings of one line, such as a menu's title, who speaks, a spell's or boss's name. Brush strokes with claws and bars that curl up like a temple's roof; small letters are small capitals. Never for sentences.
  - `text_outlined` and `title_outlined`: over the world, where no box is behind them.
- Colors of text: pale blue-white (`MenuList.PLAIN`) for most, gold for headings and what the cursor is on, gray-blue (`MenuList.DIM`) for what can't be picked, dark purple on white cloth. Color never is the only sign for something.
- Lines are 16 pixels apart in running text and 20 in lists. Text keeps 14 pixels from the edge of its box, and never lies on the world without a box or an outline.
- Sentences are short and start with a capital; only names have capitals in the middle. Golden scales, not gold or coins. A dialog's page has at most four lines.
- Spell icons are 32 x 32 pixels with a dark outline and show the effect, not a letter.

## Open Questions

- **What is the player's name, and what is her story?** So far she is a half-dragon girl without either.
- **Do her wings and tail do anything?** For now they are only looks.
- **Which enemies and bosses stay?** For now there are twenty enemies and eight bosses, all with names and numbers made up by the agent.
- **What are the first rooms?** For now there are placeholder rooms: a field with hills and a river, a cave, a dark deep cave behind it, and a spell lab for testing.
- **Is the order of dungeons and spells in `DUNGEONS.md` right?** It is a design; its own questions are at its end.
- **Do auxiliary spells use the two spell buttons?** For now they do.

## TODO (Agentic)

Items marked with a question need an answer from Open Questions first.

### Game

- Learn spells one by one from key areas; until then `Spellbook.knows_everything` is on. `DUNGEONS.md` says where each one is.
- Ladders as part of rooms; only stairs and vines lead up now.
- More plants for Grow. So far there is a seed that grows a vine up what is north of it, and the broken start of a bridge in a gap, which grows the rest of it the way it points.
- Final prices, costs of spells, and odds of what enemies leave behind.
- Final texts of people and quests.
- Lava that moves.
- Final sounds and music. The ones so far were calculated by a script and never heard by its maker.
- Real areas with puzzles that need spells, replacing the `placeholder_*` rooms.
- A secret area where the world is scrambled: every tile has a random kind of ground and height, as in the test map of all terrain corners. It must still be possible to cross and leave it. (Where is it hidden, and what is found there?)

### A bigger overworld

Wanted by the owner: the 19 rooms outside twice as wide and high, for more space, with edges that are less straight and square. Belongs together with the blocky terrain above. The owner agreed to these steps:
- The goal: areas that feel labyrinthine and organic, not like a few boxes stacked around. Paths that wind, fork, loop back and cross over and under each other; ledges seen before the way up is found; hidden clearings; no terrace or pond that is a plain rectangle.
- First make rooms load only when needed (see below): this has four times the cells outside, and more than twice in all.
- Don't just stretch each cell to 2 x 2; that makes longer walks through emptier, equally square land. Stretch by script as a start, then redraw land by land: winding forest edges, coves, clearings, cliffs in steps, side paths, bushes. Try one land first, such as Home, and walk through it.
- Locks, stairs, bridges, doors and houses keep their size; gaps must stay 3 cells or more, but not wider than spells reach.
- What dungeons and quests put outside (`adds`, `travel` and `go` steps in their files) moves with it. Ids and access rules stay.
- The land would be 320 x 320 cells and run into rooms inside at y 200 and dungeons at x 300, so those move first.
- On the map it is twice as big as the screen, so the map needs a smaller scale besides moving it.

### Golden scales, chests and bushes

Wanted by the owner:
- Far fewer chests that hold a single golden scale; they stand everywhere now. Take out chests that lead nowhere special instead of only filling them better. Their locations also leave the plans, so rebuild the apworld.
- Chests hold 10, 20, 50, 100 or 200 golden scales. Enemies drop 1, 5 or 10.
- Prices in shops, and what quests ask for, grow to match. What is needed still costs at most half of what lies in chests within reach before it (`DUNGEONS.md`).
- The filler of runs and multiworlds follows (`items.json`, now 1, 5 and 10): new amounts get new ids, old ids are never reused.
- Lush bushes as decoration that can also block the way, as things of their own that the sword cuts, not the bushes drawn at the edge of forests. They can drop health and golden scales.

### Upgrades for the most mana

Wanted by the owner: things to find that raise her most mana (100 now, `Mana.maximum`), as dragon hearts do for health. To decide: how many there are, how much each gives, and where they lie (side dungeons, quests, shops). They need a picture, a new kind of `gives` in `items.json` with a new id, saving, a mana bar that can grow, and a rebuilt apworld. No access rule may count on them.

### Fanfare for new items

Wanted by the owner: a fanfare and a sparkle animation when she gets a new item. Now a chest only opens with the short sound `reward.wav`.
- For what is new and matters: spells, big keys, dragon hearts, goal items. Golden scales, hearts, mana and small keys keep their short sounds, or it gets tiresome.
- She holds the item up with sparkles around it, and the music makes way for the fanfare, then goes on.
- The same wherever it comes from: chests, pedestals, quests, shops, bosses. Items that arrive from other players of a multiworld must not stop her in a fight, so they only get the sound and sparkles.

### Lands that blend into each other

Wanted by the owner: tiles for the change from one land to another, instead of the abrupt switch at the edge of a room. The Old Kingdom has 15 such edges (field meets desert, mountain, swamp and winter), generated worlds have more, between any two.
- A room has one `art` for all cells now. Let a cell have another land's (`GroundVisual`), so a room may start in one land and end in the next. The change then lies a few cells inside, along a winding line that goes on into the neighbor, and not at the straight edge.
- No set of tiles for every pair: all sheets have the same layout, so draw the other land's floor over this one with one ragged mask for each `Shape` (as paths have). Then every pair works, also in generated worlds and with lands to come.
- Between them a strip with some of both: tufts in the sand, patches of snow on grass, single trees of the other land. Trees and walls change along the same line.
- Whoever draws the map says where the line goes with a layer of its own (as `heights`); `WorldBuilder` makes one by itself where two lands meet.
- Music, enemies and `area` still change at the edge of the room. The map (`RoomSketch`) and footprints must ask the cell for its land, not the room.
- Best done before the bigger overworld is drawn, as its edges need it.

### Footprints

Wanted by the owner, who likes the snowy land a lot: she leaves footprints when she walks in snow, sand and mud.
- Which prints a land has is data beside its tiles (`biomes.json` and `Room`): snow, desert sand and swamp mud have some, others none. None on paths, paving, planks, ice, bridges or stairs, or in water.
- Pairs of small prints, left and right in turn, turned the way she goes, that fade after some seconds. Snow is deep and keeps them longest, mud is dark and wet. Her tail may draw a line between them.
- Drawn flat, right over the ground and under everything else, at the height of the ground (level and bridges). One node for a room draws them all, with a limit on how many, so it stays cheap.
- Enemies and animals too, each with prints of its own size; flying ones none. This could make a puzzle later: follow the prints to what hides.
- Only for looks at first: nothing is saved, and they go when she leaves the room.

### An inventory for things she carries

Wanted by the owner: see what she has found for others, such as Perrin's savings and Bram's axe. Now they vanish when picked up, and only their quest knows about them (`QuestGiver.progress`).
- A part of the menu (E) besides the spells, or a page of its own: each thing with its picture and name (`LostItem.title`), and who wants it. It leaves once it is given back.
- Also what else she holds and can't see in one place: keys of the area, gemstones or trinkets of a run's goal, treats.
- Kept in the save. A thing found before its quest was taken must show, too.

### Found while playing

- WASD should work in every menu. The spell menu (E) moves by Godot's own focus, which only knows the arrow keys and the controller; the pause menu, title, questions and quick swap (`MenuList`, `SpellPicker`) already use the keys for walking. Let the spell menu do the same, also with the buttons to pick. Test it in `menus_test.gd` with W, A, S and D themselves.
- When she enters a room, such as in the Desert Temple, buried things show for a moment without their mound. Pictures are only set by the body's own tick (`BodyVisual.show_body`), and mounds by `Mounds._process`, but the room is shown before it runs: for the whole scroll at an edge, for a tick after a door. Let `Room` show every body and mound once before it becomes visible. That also puts things on raised ground at their right height from the first moment. Test it by looking at a buried thing's picture right after `show()`.
- Raise puts its pillar right through things that are fixed, such as hook posts. Rule of the owner: it lifts what stands there, or can't be cast there; a pillar never goes through anything. `RaiseSpell.cast` only looks at the ground and at other pillars, and bodies with `is_fixed` stay down. To do:
	- The ground goes up, so everything on it goes along (decided by the owner): what lies flat, such as pressure plates with whatever holds them down, scorch marks and pieces of channels, and what stands there: hook posts, switches, torches, plaques, also when it is otherwise fixed. It comes down again with the pillar. The owner wants this for puzzles, such as a switch that is lifted to where a shot from a ledge hits it, or out of reach of what would hit it below. A lifted switch keeps its state and what it works.
	- A lifted piece of a channel is cut off from its neighbors, so nothing flows through until it is down again. What is buried there goes up inside the ground.
	- Only what reaches past the cell or belongs to a wall refuses it: doors, gates, entrances, counters, and what stands partly on the cell and can't move aside.
	- Refused, it sounds like `refuse` and costs no mana. Its effect may not hide why.
	- Hooking to a raised post may reach places the plans don't know: play the dungeons that have posts, and correct their rules. Test each kind of thing in `spell_test.gd`, and look at Block, Grow and Duplicate for the same mistake.
- The Desert Temple needs work, first of all outside:
	- Two stairs stand in the open and lead nowhere, left and right of its road (Desert, columns 15 and 22, row 11). `adds` of `04_desert_temple.json` lifts the two hourglasses' platforms to level 1, but the ground there is level 1 already; it needs level 2. Let `builder_test.gd` check that every stair leads up to something.
	- The hourglasses there think "Nothing has run in me since the door shut" (`people/placeholder_dry_glass.tscn`), but the temple stands open. Either give it a door that is shut at first and opens, with its rule in the plan, or change the words.
	- Inside, nobody can tell that the glass in the Sun Hall moves sand to the hall below (seen by the owner, who thought it did nothing). It works when tried by script: the dune sinks, and below, the long pit is filled and a stair leads up. But the dune, the fill and the stair look like the ordinary floor and a ladder, the change happens out of sight, and the dune lies in the east while the pit below is in the west. Make it plain: heaps of loose sand as ground of their own, sand that visibly runs down through a grate, the pit right under the dune, sand trickling from the ceiling below, and a slope of sand instead of the ladder.
- After killing a sand worm, all sand piles flashed and jumped around. `Mounds` hands its sprites to the buried bodies by their place in a list, so when one of them leaves the list, each sprite after it goes to the next pile, and interpolation shows it sliding there. Diving and coming up should do the same. Keep one sprite for each body, and call `reset_physics_interpolation()` when it appears or the body teleports.
- What Stop holds keeps moving in its picture. Most enemies already hold still (`EnemyVisual._animate`), but not while hurt or helpless, and nothing holds other bodies still, such as animals, seeds and torches. Wanted by the owner: its animation pauses too, and goes on from the same frame. `BodyVisual` counts `_age` without looking at `StatusData.stops_time`, and may switch to another animation meanwhile; neither should happen. Only the effect of the spell itself goes on. Also for things that animate in their own code, such as wares, channels and water wheels. Test it in `spell_test.gd`.
- The owner wants to select a spell with the mouse. The code already has parts of it, but nothing on the screen says so, and it wasn't tried by hand: in the spell menu, pointing at a spell and right clicking makes it the first spell, left clicking the second; in the quick swap, pointing picks when the button is let go, and clicks do nothing. First check that it works in the real window. Then make a click pick at once in the quick swap, open it by clicking a spell on the HUD, maybe turn the wheel to go through spells, and show the pictures of both buttons in the spell menu.
- Outside, Retrace goes back much too far: to the last door she came out of, even in town, not to the edge of the forest she is in. It goes to where she came into the `area`, and 14 of the 19 rooms outside share the area `field`, from the Village to the Lake. Wanted by the owner: the edge of the land she is in. So give each land its own `area` (forest, town, farm, lake and so on), or let Retrace use the last edge or door it went through outside. A smaller `area` also brings enemies back more often and moves "Back to the entrance" of the pause menu; decide whether that is wanted, else give Retrace its own place to go back to. Dungeons are fine as they are.
- Elder Moss (quest `boars`, location 140) promises "what I kept in my chest", but there is no chest; he hands the reward over. Wanted by the owner: a chest in his house, seen behind a gate from the start, which he opens once the boars are gone. The chest then holds location 140, with the same id and rule, and he gives nothing himself, so a quest needs a way to open a gate instead of giving (such as a `Trigger` that is on once it is done; `FactTrigger` does it for stories). Look for other quests whose words promise things nobody sees.
- The text box cuts off long words: the burnt letter in the Village has two lines, but the box was only as tall as one. It should grow by itself (`Dialog._lay_out`), so the line count it gets is probably too low at that moment; the cause isn't checked. Wanted by the owner: a taller box that always fits three lines, and the speaker's name above the box instead of in it. Then no text may need more than three lines; let a test check all words of people, plaques, quests and stories, also what `RunHints` makes. Answers to pick from need their own room.
- Between the Farm and the Grove she met an edge she couldn't walk over, and one step further south she crossed and was stuck in a tree. Two causes:
	- The Farm's east side is open ground at rows 102 to 117 of the world, but the Grove starts with trees at all of them but 111 to 114, so an invisible wall stands there. The same at Home > EastBank, Desert > Farm, River > Sanctuary, and a cell or two at Mountain > Sanctuary, Falls > River, River > Falls, Desert > Grove and FrozenLake > EastBank. Where one side is open and the other a wall, trees or rocks must show it on both sides. Let `builder_test.gd` check it for every edge.
	- `World._room_past_edge` only looks at the cell of her middle, so she can cross at 111 with her footprint inside the tree at 110. It must look at her whole footprint, where she arrives (`entry_margin`), and push her to the nearest free place. Right behind the crossing is a wall at NorthwestWoods > NorthRoad (48 and 57, 40) and EastBank > Home (119, 112), so she may get stuck there too.
- In a multiworld, every ware in a shop is a parcel called "Something from another world", also her own items, such as Stop at the Smithy. `RunSession` asks `WorldRun.item_at`, which only knows what a run alone has placed. In a multiworld, take the name and the player from `run.hints.places`, which the server sends for each location: her own items with their name and picture, others as a parcel with "<item>, for <player>". Test it in `multiworld_test.gd`.
- Too many plaques: the big dungeons have about one per room (12 to 16 each, Woods Hollow 6). Take out those that explain what she already knows by then, by the rule in `DUNGEONS.md` under Hints. Keep riddles, and those that hint where an item is (`hint_for`).
- The map has no button on the controller yet, and no names of places on it.
- A thrown box flies much too far.
- Respawning after dying takes about 3 seconds in the Old Kingdom, in which the game seems to hang, whatever killed her (seen with boxes and drowning). `main.gd` reloads the whole scene, which makes all 122 rooms again: about 2 s to make them, 1.4 s to put them into the tree, 0.4 s to free the old ones. Making rooms only when she comes near (or needs them, such as for triggers of other rooms) fixes this and the start of a run together.

### Still to build of `DUNGEONS.md`

How to make one: `world/generator/maps/CLAUDE.md`. Numbers are those of `DUNGEONS.md`, which has a plan of every room.

- The Eclipse Stair (30), on the terrace at the top of the volcano.
- Ember Forge: play it with live enemies and check the feel of the numbers of its hammers, pans and lord (all placeholders).
- Small dungeons: Gust (9), Block (10), Lift (18), Raise (19), Swap (20), Bury (21), Parch (22), Sea Dragon (26), Vanish (27), Blink (30). Trials: Strike (13), Quake (24).
- Quests: The Two Lamps (23), The Road Home (25), The Clock on the Isle (28). Shops: Wet (12), Blast (15), Duplicate (29) with the peddler.
- A place in the story to find Retrace. The idea: someone at the mouth of Woods Hollow waits for a friend who always came back the way he went in, and teaches the trick once she has been to its heart and can tell what sits there. Would be `31_way_back.json`, ids 1360 to 1379.
- Clean up blocky terrain and area designs, for later: rooms that are close to boxes, straight cliffs and square terraces, ponds and pits, inside and outside. The Hills, Cliff Cave, Swamp Ruins and Ice Cavern show it most. `tools/maps/world_pictures.py` shows many rooms side by side.
- Eastern Palace: play its rooms with live enemies. Write down here how the switched current works, and that Bolt reaches floating things. The Elder has no hint for Flame yet.
- Castle Keep has 10 rooms, which is one fewer than planned; add one if it plays short.
- King Squish falls to Flame within 3 to 9 seconds. Make him last longer without making the first dungeon hard.
- Ice Cavern: vary the outlines of its rooms and dress the bare ones, make the Frost Heart last longer (its test beats it in 4 seconds), look at its dark arena, and play the hall where she slides beside water.
- Swamp Ruins: Flame alone beats the Bog Queen in 10 seconds; fire shouldn't reach her in the water, so Freeze matters. A frozen block counts as light and opens a plate only once it thaws. Several rooms are still close to boxes.
- Mountain Tower: the Storm Ram can be beaten without Magnet and the pillars. Its floors could use more decoration.
- The Hollow King (4 seconds), the Bog Queen and the Frost Heart fall too quickly to the spell of their dungeon. Tune them together with King Squish.

### Random worlds

- The land looks wrong (seen by the owner in a snowy world): square terraces with stairs stand alone in an empty field and lead to nothing. They are the `hill` pieces of `terrain.json`, only three drawings, thrown into each plot at random (`WorldBuilder`, up to 5 pieces) with no reason and nothing on top. Better:
	- Hills that belong to the land: grown in uneven shapes from the edges of a room, as ridges and shelves along its walls, not boxes in the middle.
	- What is raised has a reason: a chest, a pickup, a way across, an entrance, enemies that shoot down. Else no stairs lead up.
	- Paths from way in to way out first, then ponds, trees and heights around them, with bushes and small finds between. The same goals as for the bigger overworld: winding, organic, not a few boxes.
	- Change `WorldBuilder.VERSION` with it, and look at pictures of many worlds (`tools/maps/world_pictures.py`).
- Generated worlds don't use the newer parts yet: nine of the enemies (scarab, sentry, warden, gargoyle, magma crab, mire hand, frost shell, thorn beetle, armored wyrm), keys, channels and boxes to carry. The enemies only need lines in `biomes.json`.
- 19 of the 31 spells open nothing in them, as `obstacles.json` and `locks.json` have no lock for them, such as Magnet, Raise, Lift, Swap, Gust and Stop.
- DeathLink for multiworlds.

### Channels in the floor, for water and energy

The parts are built (Mechanics 5, rules 8 to 13); no dungeon uses them yet. Left to decide or build:

- Whether the Eastern Palace's current moves to these parts.
- Ends that fill a basin of ground, turn a mill or wake a machine need a shifter or a new body; so far an end only has its own picture and is a trigger.
- Flows other than water and energy, such as lava or light: a `flow_*.tres` and rows in the channel sheet.
- A slab that goes home when she leaves the room can overlap another one that was laid into its starting hole. Only the reset stone fixes it now.
- One swing can turn two pieces that lie beside each other. Leave a cell between them, or give them only levers.
- `channel_check.gd` knows neither spells nor whether she can reach a piece, so a solution in the dungeon's file still has to prove it.
- Play them by hand: whether a piece shows clearly enough that it turns, slides or comes out.

### Long-term goal: quests and dungeons made by a language model

The player types a wish in the game, and Claude or a smaller self-hosted model (such as Qwen on Ollama) answers with a random quest or dungeon, including its items, chests, enemies and puzzles. Needed for it, in this order:

- A data format for quests and dungeons that is short, easy for a small model to write correctly, and quick to generate. It should name things from fixed lists (rooms, enemies, objects, spells, triggers) instead of giving coordinates for everything.
- A builder that turns such data into rooms. `RoomBlueprint` and the drawings in `world/generator/data/` can serve for it.
- A checker that refuses or repairs bad data: unknown names, places nobody can reach, and puzzles that can't be solved with the spells the player knows.
- One way to ask any model, with Claude and Ollama behind it, a waiting screen, and a hand-made dungeon to fall back on when there is no answer. API keys belong in the player's settings, never in the project.

### Front page for a resume

The owner wants to show this project as a resume example, later. Keep the words of `README.md` as they are, and add around them, after asking:
- At the top one line on what the game is, and two or three screenshots.
- What it shows technically: the world generator, the multiworld client, tests that play whole dungeons, how work with agents was organized.
- How to run it: the version of Godot, and the command.

### Code

- Make changing much ground at once cheaper to draw; 60 cells in one frame take longer than a frame should.
- Make every test run on each commit; they are run by hand now.
- Make decor a tile layer once rooms are final; it is scattered by cell position now.

## TODO (Manual)

- Play the field, cave, deep cave and spell lab. Nobody has played any of this by hand; only tests and screenshots were checked.
- Judge the feel: walking, rolling, pushing, throwing, sword reach, casting pause, scrolling and how the camera follows heights. All numbers are guesses.
- Try a controller; it was never tested with a real one.
- Listen to the music and sounds. Only their loudness and looping were checked.
- Look at the shops, talk to everyone in the Old Kingdom, and judge prices and mana costs.
- Say what to change about the player's looks, the terrain and the spell icons.
- Answer the Open Questions.
