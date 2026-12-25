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
7. Main roads stay clear. Optional puzzles, shops and the like lie off to the side, as extra areas to explore.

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
   Something new that matters (a spell, a big key, more health, goal items) gets a fanfare: the game stands still while she holds it up among sparkles, and a button ends it early. What arrives from other players only sparkles.
   Bushes with berries stand in the way until the sword, fire or anything that hurts cuts them. They may hold a heart, mana or golden scales, and grow again when she comes back. A bush stands where a chest was taken out of the Old Kingdom.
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
   Mana hearts raise the most she can have by 20; there are three in a run (placeholder). Nothing may ever need them.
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
  - Raise: slowly raises a pillar two levels high ahead. The ground goes up, so all on it or in it goes along and comes down again, also what never moves otherwise: hook posts, switches, torches, plaques, pressure plates with what holds them, buried things. A lifted switch still works; a lifted piece of a channel is cut off. What belongs to a wall or reaches past the cell (doors, gates, entrances, counters) refuses it: a sound, and no mana spent. It is not a way up for the caster. A seed on the tile below it can grow up its side; that vine goes when the pillar sinks. The pillar stays until the spell is cast at it again or raises another.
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
  - Stop: stops something in time, for four seconds, also its picture. What pushes it meanwhile is saved up. Each push by hand counts as one tile: when time goes on, it flies as many tiles as there were, all at once and straight over gaps, also slanting when she pushed from two sides.
  - Rewind: puts something back where it was five seconds ago.
  - Swap: trades places with something.
  - Recall: marks a place, then returns there.
  - Retrace: goes back to where the caster came into the land she is in, such as the forest's edge or a dungeon's door. Free. Shuffled runs start with it, so a place may shut her in until she uses the item that lies there; in the story the item is always there, and Retrace is found.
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
   What she found for someone shows on the second page of the menu (Q or R turns the page), with who wants it once they have said so, until it is given back. The keys of the area and the goal of a run show there too.
3. Lost things can be found before anyone asks for them. Enemies only count once the quest was given.
4. Golden scales buy everything that is for sale. Shops show their goods in the open on a counter, each with its price below, and the keeper stands behind it. Hearts and mana potions can be bought again and again.
   Chests give 10, 20, 50, 100 or 200, enemies 1, 5 or 10. Prices go by tens (hearts and mana 10, other wares 40 to 120). Runs from before this keep their old prices, a tenth of it.
5. In some dungeons someone sits by a rug and sells hearts and mana potions.
6. Whatever is needed to go on can be in a dungeon, a quest or a shop, and at least one plaque, ruin or person hints at where.

### 8. Saving

1. The game saves by itself: every few seconds, when leaving a room and when closing. It goes on there the next time it is started.
2. After dying she goes on where she entered the room, or at home where the game began, whichever the player picks. She has all her health and loses nothing.
3. Kept are her health, mana, scales, spells and place, quests, what was taken, bought, opened or broken for good, rooms seen on the map, and lit torches. Enemies and moved objects are back where they started.

4. The game starts with a title screen: go on with what was played last, pick one of the older runs, or start in the Old Kingdom or a random world.
5. The pause menu shows the quests and how far a run's goal is, and has the settings.
6. The map stops the game and shows every room she has been to, as it is now: all the land around when outside, else the building or dungeon. It marks her and the doors, names the lands outside, and never shows rooms she hasn't seen.

### 9. Runs and multiworlds

1. A run shuffles spells and other items in a world. It is played alone, or as part of an Archipelago multiworld, which shuffles them between games.
2. The world is either pre-made or generated from a seed and options, such as biomes, spells and the number of dungeons. A generated world can be saved and used again.
3. Spells come from chests in caves and dungeons, quests and shops. A shop in a run shows what it sells; things from other games are wrapped. It never sells her own golden scales, which come from everywhere else, 10 to 200 at a time. The placeholder world uses the golden scales and dragon hearts that lie around.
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
- Whoever walks in snow, sand or mud leaves prints that fade. None on what people built, ice or bridges, and none from what flies. They are only for looks.
- Text uses the game's own pixel fonts, always at size 16 and never scaled, smoothed or turned, or it gets blurry.
  - `text`: everything that is read, such as dialogs, menus, descriptions and numbers. Plain and bold, with pointed tips.
  - `title`: names and headings of one line, such as a menu's title, who speaks, a spell's or boss's name. Brush strokes with claws and bars that curl up like a temple's roof; small letters are small capitals. Never for sentences.
  - `text_outlined` and `title_outlined`: over the world, where no box is behind them.
- Colors of text: pale blue-white (`MenuList.PLAIN`) for most, gold for headings and what the cursor is on, gray-blue (`MenuList.DIM`) for what can't be picked, dark purple on white cloth. Color never is the only sign for something.
- Lines are 16 pixels apart in running text and 20 in lists. Text keeps 14 pixels from the edge of its box, and never lies on the world without a box or an outline.
- Sentences are short and start with a capital; only names have capitals in the middle. Golden scales, not gold or coins. A dialog's page has at most three lines.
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
- Fast travel, wanted by the owner: special objects in the world that she uses once to unlock traveling to that point. Proposed places are in "A bigger overworld".

### A bigger overworld

The plan for the whole land outside, settled with the owner on 2026-12-25. Nothing of it is built yet. `python tools/maps/world_sketch.py <picture.png>` draws it: lands, ways, dungeons and towns; places and borders there are rough.

The land becomes 480 x 600 cells instead of 160 x 200. The goal: areas that feel labyrinthine and organic, not like a few boxes stacked around. Paths that wind, fork, loop back and cross over and under each other; ledges seen before the way up is found; hidden clearings; no terrace or pond that is a plain rectangle.

#### Rules for every land

1. Every area has a purpose or is decorated. No empty, barren fields.
2. Place puzzles, locations and paths sensibly first, then the decorations around them. Main roads stay clear (Mechanics 2, rule 7).
3. Each kind of entrance has surroundings that fit it. No stone entrance that leads into trees.
4. Buildings make sense: no random walls around a chest, no door into a building 1 or 2 tiles thick.
5. Lands make sense and reach into each other a little. No abrupt cutoffs.
6. Prefer winding paths, treelines and edges to straight lines.
7. Different kinds of buildings and surroundings look the part, above all dungeons and buildings. Make new parts and tiles where they are needed.
8. A doorway is never too tall for the structure it is in, and always shows in front of the terrain behind it.
9. Every area is of one piece, not thrown together. If it has ruins, a variety of them is scattered sensibly.
10. Enemies guard a path, an area or a treasure, and don't just stand anywhere.
11. Every area has several ways through it, some of which may need certain spells. The exception is the way to a dungeon's entrance: it may require one specific spell, as the logical requirement to get in.
12. What locks a way lies in the land it belongs to, and looks like a part of it. The lava before the Ashwood lies in the Ashwood, not in the green woods; the wall of ice lies in the snow of the Frozen Lake, not at the Falls.
13. Locks, stairs, bridges, doors and houses keep their size. Gaps stay 3 cells or wider, but not wider than spells reach.

#### Lands

Sizes are of the largest part of a land, in cells. Numbers are those of `DUNGEONS.md`; what is there now moves along with its land.

| Land | About | Look | Dungeons, quests and shops |
|---|---|---|---|
| Northwest Woods | 150 x 143, and 52 x 95 north of it | dense forest | Woods Hollow (1), Lumber Loft (18), Stray Boar (17), Way Back (31) |
| Ashwood (new, the agent's proposal) | 86 x 95 | burnt forest, between green woods and Volcano | - |
| Mountain | 242 x 116, and a ridge of 34 x 122 | rock on several heights | Mountain Tower (5), Two Lamps (23), Ram Arena (24) |
| Volcano | 220 x 122 | dark rock, lava | Ember Forge (8), Peddler (29), Eclipse Stair (30) |
| Frozen Lake (moves to the northeast) | 88 x 112 | snow and ice; its water feeds the Falls | Ice Cavern (7) |
| Falls | 88 x 126 | green, a lake and the start of the river | Drowned Shrine (26) |
| North Road | 170 x 62 | fields | Road Home (25) |
| Sanctuary | 132 x 62 | fields, graveyard | Silent Keeper (11), Nameless Grave (16) |
| River | 178 x 62 | fields along the river | Witch's Hut (12) |
| Village | 165 x 116 | town among fields | Powder Maker (15) |
| Castle | 133 x 116 | castle with a moat, fields | Castle Keep (3), Guard Yard (13), Castle Cells (27) |
| River Road | 68 x 116 | fields along the river | - |
| Eastern Ruins (no longer desert) | 114 x 116 | overgrown ruins, humid | Eastern Palace (2), Mirror Court (20) |
| Farm | 122 x 62 | fields | Smithy Cellar (10), Stray Boar (17), Mole Run (21) |
| Grove | 80 x 62 | dense forest | - |
| Home | 148 x 62 | fields | where she starts |
| East Bank | 130 x 58 | wetland | Pillar Garden (19) |
| Desert | 128 x 122 | sand | Desert Temple (4), Dry Well (22) |
| Hills | 72 x 122 | green terraces | Hill Cave (9), Cliff Cave (14) |
| Swamp | 102 x 122 | swamp | Swamp Ruins (6) |
| Lake | 88 x 104 | wetland, a lake with an isle | Clock on the Isle (28) |
| Coast (new) | 90 x 126 | green down to a beach | a harbor town, the second one besides the Village |

- From the Eastern Ruins over East Bank and the Lake to the Swamp, all is humid: overgrown or swampy.
- The sea runs off the map's east and south edges in a slanting shore, without a cutoff. The lake flows out into it.
- The Mountain is an elaborate network of caves and tunnels that connect its different heights. Use the space for more entrances and deliberately designed areas, not cramped entrances and canyons outside.
- The final dungeon lies past the far edge of the Volcano (see `DUNGEONS.md`). It isn't part of this plan yet.

#### Ways between lands

Most lands are joined to their neighbors in a few places, so the randomizer has different routes. Not every pair needs a way. The Mountain connects the lands that are awkward to get to, and no way into it is open from the start.

Open ways, each one place unless a number says otherwise: Northwest Woods to North Road (2); North Road to Village; Sanctuary to Castle; River to River Road and Eastern Ruins; Eastern Ruins to East Bank; Village to Castle and Farm; Castle to Home and River Road; Farm to Grove; Grove to Home and Hills; Hills to Swamp; Home to Swamp, Lake and East Bank; Swamp to Lake; East Bank to Coast; Mountain to Falls and Frozen Lake; Ashwood to Volcano.

The owner took out ways between North Road and Sanctuary, Sanctuary and River, River Road and Eastern Ruins, and a second one between the Northwest Woods and the Ashwood. Don't add them again.

Ways that need a spell, chosen by the agent; any spell in the row opens it. In the order of the story every land and every needed spell can be reached, which `world_sketch.py` checks. Those marked "new" have no entry in `obstacles.json` yet:

| Way | Spell | What is in the way |
|---|---|---|
| Northwest Woods to Mountain | Grow | a cliff with a seed |
| Sanctuary to Mountain | Blast, Quake | a cracked wall, as now |
| River to Mountain | Hook, Blink | a wide gap with a post |
| Falls to River | Freeze, Parch, Sea Dragon | deep water, as now |
| Falls to Frozen Lake | Flame | a wall of ice (new) |
| Farm to Desert | Hook, Blink | a wide gap with a post, as now |
| Hills to Desert | Bolt | a gate with a machine |
| Mountain to Volcano, west | Light | hidden blocks, as now |
| Mountain to Volcano, east | Magnet | a chasm with fixed metal beyond it (new) |
| Northwest Woods to Ashwood | Freeze | a stream of lava (new) |
| Village to Grove | Flame | a hedge of thorns (new) |
| Lake to East Bank | Raise | a ledge two levels high (new) |
| Lake to Coast | Sea Dragon, Freeze, Parch | the deep outlet of the lake |

#### Fast travel

Special objects unlock traveling to them once she uses them. Proposed places, one each: Home, Village, Northwest Woods, Castle, Eastern Ruins, the harbor town, Swamp, Desert, Mountain, Frozen Lake, Volcano. As she has to walk to each one first, they don't change what the randomizer counts as reachable.

#### Order of work

1. Groundwork, before any land is drawn:
   - Lands with several ways in. A region of a plan now has one `from` and one list of obstacles; it needs alternatives, in the game's generator and in the apworld alike.
   - The new obstacles above, each with a lock and a test.
   - Fast travel.
   - Room for the land: rooms inside at y 200 and dungeons at x 300 move away first.
   - The map screen: a smaller scale, and moving it.
   - Lines between lands that a map can draw itself (see "Lands that blend into each other").
   - Tiles and trees for the burnt forest, the overgrown ruins, the wetland and the coast. New ones only; what is there stays as it is.
2. Home first, as a trial, and the owner walks through it. Then the lands that are open from the start, then the Mountain, then what lies behind it, and the Desert.
3. For each land: plan it (roads, places, puzzles, what guards what, what decorates it) and show the owner that plan without giving puzzles away. Then draw it, look at pictures of all of it, and walk through it.
   - Don't just stretch each cell to 3 x 3; that makes longer walks through emptier, equally square land. A stretched copy can be a start where a land stays in place.
   - What dungeons and quests put outside (`adds`, and the `travel` and `go` steps in their files) moves with it. Ids stay; access rules change only with the ways above.
4. The present land stays playable until all of the new one is done. Then raise the map's `version`, run every test, and bring `DUNGEONS.md` ("What opens the lands") up to date.

#### Examples

Examples the owner gave, as the places were on 2026-12-25 (room, and cell in it):
- Bad: the doorway of the dry well (Desert, 13, 30). It is layered wrongly, and its building is impossibly thin.
- Bad: the statue standing in the pool and the stray pillar of rock west of it (Falls, around 11, 6 and 2, 9).
- Bad: the Mountain. Most of it is plain and barren, with no interesting ways through it, such as puzzles or connected caves.
- Bad: the southwest of the Volcano, where she comes in (Volcano, around 12, 32). The shopkeeper and the block puzzle (both from `29_last_piece.json`) clutter the main road, and the area feels disjointed. They belong off to the side, as extra areas to explore.
- Good: the entrance of the shrine (Falls, 9, 4).
- Good: the outside of the Desert Temple (Desert, 19, 9), though its main path leads nowhere.
- Fairly good: the outside of the Ice Cavern (FrozenLake), but too cramped and busy: a chest and a stone right at the edge, and grass right beside the frozen dungeon.

### Lands that blend into each other

Built (`LandBlender`): one land reaches a few cells into the next, along a winding line. Still open:
- Let whoever draws a map say where the line goes, with a layer of its own (as `heights`), once the bigger overworld needs it. Now it is always made up.
- Single trees and tufts of the other land beyond the line; only patches of floor lie there now.

### Still to build of `DUNGEONS.md`

How to make one: `world/generator/maps/CLAUDE.md`. Numbers are those of `DUNGEONS.md`, which has a plan of every room.

- A final dungeon after eight gemstones: she goes past the edge of the mountain, and it lies out there. Design it with the owner first.
- The trials: Guard Yard for Strike (13, ids 1260 to 1279) and Ram Arena for Quake (24, ids 1480 to 1499).
- Play the small dungeons and quests of 2026-12-25 (9, 10, 12, 15, 18 to 23, 25 to 31) by hand: their tests play with enemies that stand still, and set off talking and buying directly. Some chests that show off a new spell can also be reached with another one, while the rules name only the intended one.
- Ember Forge: play it with live enemies and check the feel of the numbers of its hammers, pans and lord (all placeholders).
- Clean up blocky terrain and area designs, for later: rooms that are close to boxes, straight cliffs and square terraces, ponds and pits, inside and outside. The Hills, Cliff Cave, Swamp Ruins and Ice Cavern show it most. `tools/maps/world_pictures.py` shows many rooms side by side.
- Eastern Palace: play its rooms with live enemies. Write down here how the switched current works, and that Bolt reaches floating things. The Elder has no hint for Flame yet.
- Castle Keep has 10 rooms, which is one fewer than planned; add one if it plays short.
- Ice Cavern: vary the outlines of its rooms and dress the bare ones, look at its dark arena, and play the hall where she slides beside water.
- Swamp Ruins: A frozen block counts as light and opens a plate only once it thaws. Several rooms are still close to boxes.
- Mountain Tower: the Storm Ram can be beaten without Magnet and the pillars. Its floors could use more decoration.

### Random worlds

- The ground of an open area is grown now (`ShapeGrower`): hills lean on walls, and have stairs and something to find. Still to do: winding paths from way in to way out first, with the rest around them, and areas that aren't boxes.
- Generated worlds don't use keys, channels, boxes to carry, the warden and the armored wyrm yet.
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
