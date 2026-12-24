# Where the items are

Where each of the 30 spells is found, and in what order: 21 in dungeons, 6 through quests and 3 in shops. A design for the Old Kingdom; nothing of it is built yet. The map now has seven dungeons that any item can be in. "Item" means a spell here.

## How every dungeon works

1. A dungeon belongs to one item. The first half can be done without the item, the second half can't.
2. **Before**: rooms that use what she already has, each asking for a little more. One of them shows something the item will solve, such as a gate over a gap she can't cross.
3. **The item** lies in the middle. The way out of its room needs it, so she learns it by leaving, and always can.
4. **With it**: first alone and safe, then in a new way, then together with an older item.
5. **The end**: a main dungeon has a boss that the item helps against, a dragon heart and a gemstone. A small one has a chest and a shortcut out.
6. Nothing needed is ever used up or can be lost, and every room can be left again.
7. "Needs" are items without which she can't finish. They can come from any kind of place, as long as something hints at it (see Hints). Optional items only give shortcuts or easier fights.

There are three sizes of dungeon:
- **Main**: 8, with 10 to 14 rooms, a boss and a gemstone. All are needed.
- **Small**: 11, with 3 to 5 rooms. One is needed: Grow, which opens a land.
- **Trial**: 2, with a hard fight in one closed room, then the item, then one puzzle with it. Both are optional.

And two ways without a dungeon:
- **Quest**: 6. Someone has a problem worth caring about, solved by looking, thinking and going places. Never "defeat so many" or "bring so many". It ends with the item, and a spot close by to use it at once. One is needed: Mind Read.
- **Shop**: 3, where a seller has a reason to own it. Expensive, so golden scales are worth collecting. One is needed: Blast. What is needed costs at most half of the scales that lie in reach before it, in chests and not only from enemies.

## The flow

```
Start ─┬─ Flame ─┬─ Bolt ──────┬─ Hook ── Erupt
       │         └─ Grow ── Freeze ── Light ─┐
       ├─ Mind Read (quest) ───┘             ├─ Stop ── all eight gemstones
       └─ Blast (shop) ── Magnet ────────────┘
```

Hook needs Bolt and Mind Read. Magnet needs Blast, Bolt and Hook. Stop needs Hook, Magnet, Freeze and Light.

There are usually two or more needed places open at once. Whoever takes Mind Read and Blast first has only Flame left, and the last one or two come one by one. Erupt opens only optional places, but its dungeon has a gemstone. A script checked that everything can be reached in this order, and that nothing needed depends on an optional item.

### Main dungeons

| Nr | Dungeon | Item | Needs | Place and look | Boss |
|---|---|---|---|---|---|
| 1 | Woods Hollow | Flame | - | Northwest Woods, cave | King Squish, burns |
| 2 | Eastern Palace | Bolt | Flame | Eastern Ruins, palace | The Great Eye |
| 3 | Castle Keep | Hook | Bolt, Mind Read | Castle, castle | The Hollow King, hates sparks |
| 4 | Desert Temple | Erupt | Hook | Desert, temple | The Sand Wyrm, burrows |
| 5 | Mountain Tower | Magnet | Bolt, Hook, Blast | Mountain, tower | The Storm Ram |
| 6 | Swamp Ruins | Freeze | Flame, Grow | Swamp, ruins | The Bog Queen, leaps from pool to pool |
| 7 | Ice Cavern | Light | Flame, Grow, Freeze | Frozen Lake, dark ice cave | The Frost Heart, melts |
| 8 | Ember Forge | Stop | Hook, Magnet, Freeze, Light | a new volcano land behind the Mountain | The Ember Lord, hates cold |

### Everything else

| Nr | Place or quest | Item | Needs | Where and look | Kind |
|---|---|---|---|---|---|
| 9 | Hill Cave | Gust | - | Hills, cave | small |
| 10 | Smithy Cellar | Block | - | Farm, under the smithy | small |
| 11 | The Silent Keeper | Mind Read | - | Sanctuary | quest, needed |
| 12 | Witch's Hut | Wet | - | River, 30 golden scales | shop |
| 13 | Guard Yard | Strike | - | Castle, court | trial |
| 14 | Cliff Cave | Grow | Flame | Hills, cave | small, needed |
| 15 | The Powder Maker | Blast | - | Village, 25 golden scales | shop, needed |
| 16 | The Grave Without a Name | Rot | Flame | Graveyard | quest |
| 17 | The Boar That Stayed | Charm | - | Farm and Northwest Woods | quest |
| 18 | Lumber Loft | Lift | Bolt | Northwest Woods, house | small |
| 19 | Pillar Garden | Raise | Bolt | East Bank, ruins | small |
| 20 | Mirror Court | Swap | Hook | Eastern Ruins, palace | small |
| 21 | Mole Run | Bury | Erupt | Farm, cave | small |
| 22 | Dry Well | Parch | Hook, Erupt | Desert oasis, temple | small |
| 23 | Two Lamps | Bind | Blast | West Mountain Cave | quest |
| 24 | Ram Arena | Quake | Blast | East Mountain Cave, cave | trial |
| 25 | The Road Home | Recall | Blast, Hook | from the North Road all over | quest |
| 26 | Drowned Shrine | Sea Dragon | Freeze | Falls, ruins | small |
| 27 | Castle Cells | Vanish | Bolt, Light | below the Castle, castle | small |
| 28 | The Clock on the Isle | Rewind | Freeze, Magnet | Lake island, tower | quest |
| 29 | The Peddler's Last Piece | Duplicate | Light | foot of the volcano, 100 golden scales | shop |
| 30 | Eclipse Stair | Blink | Light, Stop | top of the volcano, tower | small |

### What opens the lands

| Land | Opens with | Now |
|---|---|---|
| Woods, Village, Farm, Hills, River, Castle, Eastern Ruins, Swamp, Lake | - | open |
| Desert | Hook | a wide gap with a post, stays |
| Mountain | Blast | a cracked wall, stays. Quake opens it too |
| Frozen Lake | Grow | a wide gap with the start of a bridge in its first cell |
| Falls | Freeze | deep water, stays |
| Volcano | Light | new: hidden blocks over a chasm behind the Mountain |

## Main dungeons, room by room

**1. Woods Hollow: Flame.** Teaches the game itself.
- Before: push a block onto a plate. Roll over a gap. Throw a pot-sized crate to a ledge. A gate between two cold torches shows what is missing.
- Item room: wooden crates close the way out. Burn them.
- With it: light a torch across a gap. Burn only the crate that holds a block back, so the block can be pushed. Light four torches in a room full of slimes.
- End: King Squish. Flame hurts it.

**2. Eastern Palace: Bolt.** Needs Flame to enter: two torches.
- Before: torches in side rooms open the middle. Bats and a first knight, who has to be hit from behind. A machine hums behind bars.
- Item room: a machine opens the gate, for a moment only. Spark it and run.
- With it: spark machines over gaps. Push iron crates into a row, so the bolt jumps along them around a corner. One bolt for two machines at once.
- Together: torches for one half of a gate, a machine for the other.
- End: The Great Eye floats out of the sword's reach between its attacks. Bolt reaches it.

**3. Castle Keep: Hook.** Needs Bolt to enter, for a machine, and Mind Read inside.
- Before: a stone face guards the stairs and asks for a word it only thinks. Timed gates with knights behind them. A gallery whose floor is missing, with posts in the walls.
- Item room: the bridge has fallen. Pull yourself over with the post.
- With it: from post to post, choosing the order. Pull a block over a gap onto a plate. Pull bats down to the sword.
- Together: spark a machine, then hook over the pit before the gate closes.
- End: The Hollow King. Bolt breaks his guard, and posts pull her out of his charge.

**4. Desert Temple: Erupt.** Needs Hook for the land and the pits.
- Before: weak floors that only hold once. Worms that spit from the sand. Plates with nothing to put on them, beside small mounds.
- Item room: a plate, a mound and a closed gate. Throw the block up.
- With it: find which mound holds the block and which one a worm. Dig up scales and a block below a ledge, so it lands on top.
- Together: dig up a block, then hook it over a gap onto its plate.
- End: The Sand Wyrm. Erupt throws it out while it burrows, and then it lies still for a moment.

**5. Mountain Tower: Magnet.** Needs Blast for the land, Hook for the gap before the door and Bolt inside.
- Before: up two floors with cracked walls and rams that charge into boulders. Iron crates stand where she can't reach them.
- Item room: an iron crate behind a pit. Pull it onto the plate on her side.
- With it: push crates away onto far plates. Pull herself to fixed metal. Decide which crate is needed on which floor.
- Together: move iron crates into a row over the gaps, then send a bolt along them.
- End: The Storm Ram, between iron pillars. Magnet pulls her out of its way, and it is stunned when it hits one.

**6. Swamp Ruins: Freeze.** Needs Flame and Grow: a gate with torches behind a gap with the start of a bridge.
- Before: bridges and vines to grow, and vines to burn again to get the seed back. Water everywhere, with things on the other side.
- Item room: an island. Freeze the way back.
- With it: paths over water. Blocks slide on ice until something stops them. A frozen frog is a weight that can be pushed onto a plate.
- Together: freeze a path, slide a block over it, then melt the ice so the next one goes elsewhere.
- End: The Bog Queen. Frozen pools stop her leaps, and Flame hurts her.

**7. Ice Cavern: Light.** Needs Grow for the land and Freeze for the water at its entrance.
- Before: a dark cave where every torch she lights stays lit. Sliding blocks. Wisps are the only other light. Paths that seem to end at a chasm.
- Item room: a chasm. Light shows the blocks that cross it.
- With it: hidden blocks only hold while light shines on them, so she has to keep it up. Hidden plates and doors.
- Together: slide a block over hidden blocks, casting Light at the right moment.
- End: The Frost Heart puts the torches out. Flame hurts it and lights them again.

**8. Ember Forge: Stop.** The last main dungeon. Needs Light for the land, and Hook, Magnet and Freeze inside.
- Before: one wing for each of Hook, Magnet and Freeze, in any order. Each lights one part of the forge door.
- Item room: a block, a wide pit and a plate behind it. Stop the block and push it often, so it flies over when time goes on.
- With it: send blocks different distances by counting pushes. Stop an imp's shot and use it as a wall. Hold a gate's weight in place.
- Together: hook past a stopped boulder, freeze a spring and send a block over the ice.
- End: The Ember Lord. Freeze hurts him, Stop holds his fire rain for a moment.

## Small dungeons and trials

Each has one or two rooms before the item, then rooms that need it.

| Item | Before it | With it, to get out and to the chest |
|---|---|---|
| Gust | Throw crates over gaps, too short every time | Blow crates over pits and bats off ledges |
| Block | Too few blocks for the plates | Make the missing one. Push it as a step, a weight and a shield from shots |
| Strike | Three knights at once | Knock crates off far ledges, and hit switches the sword can't reach |
| Grow | Torches, and cliffs with a seed at their foot | Vines up, bridges over, and burning one to use its seed again |
| Lift | Timed gates below shelves full of crates | Lift crates up a level, and an enemy off a plate |
| Raise | Machines, and ledges nobody can reach | Raise a crate up to a ledge. With Grow, a vine on the pillar leads to a second chest |
| Swap | Posts over pits, blocks behind bars | Trade places through the bars, then get the block out the same way |
| Bury | Dig up blocks for plates | Hide a block to pass it, and dig it up again on the other side |
| Parch | Hooks over a deep well, mounds in its walls | Dry the well floor by floor to reach the doors below the water |
| Quake | Four rams, then two at once | Topple knights with shields, break weak floors from afar |
| Sea Dragon | Ice paths over the falls' pools | Swim where the current is too wide to freeze, deeper in, without a sword |
| Vanish | Cells with knights on their rounds, a dark way around them | Walk past them to the keys' room |
| Blink | Everything Stop can do, over chasms | Past bars, walls and gaps, up to the top |

## Hints

Nobody should have to search the whole world for something needed. For each needed item:
1. The first thing that needs it shows what it wants: a picture on a plaque, or something broken the same way beside it.
2. At least one hint says where to look. It names a place or a person, not the item's name.
3. People stop hinting once she has it. The last hint heard stays in the pause menu.

| Item | What shows that it is needed | Where the hint is, and what it says |
|---|---|---|
| Flame | cold torches at the Palace gate | the Elder: something under the mound in the Northwest Woods hums and is warm |
| Bolt | the Castle's dead machine, with a spark carved on its plaque | the guard before it: the last lights like that went out in the Eastern Ruins |
| Mind Read | the stone face in the Castle Keep: "I have said it already" | a plaque under the face: "The Sanctuary's keeper always understood me". The Village talks about his silence |
| Blast | cracked rock on the Mountain road, with black burns around an open crack beside it | the lumberjack: somebody in the Village keeps blowing up their own shed. A sign at the shop shows the same burns |
| Grow | the start of a bridge in the gap before the Frozen Lake, and one grown bridge further along | a ruin in the Hills with a vine carved from its foot up to a cave. The herbalist says nothing grows like it does by the Cliff Cave |
| Hook | posts on both sides of the gap to the Desert, one with a torn chain | a painting in the Sanctuary: a king pulls himself over a pit in his Keep |
| Erupt | mounds all over the land, one with a chest's corner sticking out | a half-buried pillar in the Desert, with a picture of a temple whose floor throws blocks up |
| Freeze | deep water before the Falls, and a frozen footprint path that ends in it | Swamp plaque: "Here the Queen's pools once stood still" |
| Light | a chasm behind the Mountain, where dust hangs in the air over nothing | a wall in the Swamp Ruins shows a lamp under ice. A fisher at the Lake sees a glow beyond the snow |
| Magnet | an iron door in the Forge, bent towards one side | the smith: his nails fly to the Mountain Tower in every storm |
| Stop | the big rock at the Forge's end, over a pit | the Forge itself: a relief of a smith whose hammer hangs still in the air |

Optional items need no hint, but most have one, such as something a villager says.

## Quests

**The Silent Keeper: Mind Read.** The keeper of the Sanctuary has not said a word in years. Three people in the village each tell of something he loved, and they can't all be right. His own hall shows which: one empty hook, one worn spot on a bench. Bring him the right thing and he speaks, once, and teaches her to hear what others don't say.
- At once: a locked hall whose statues only think the answer.

**The Boar That Stayed: Charm.** A child at the farm hides a young boar that everyone wants gone. It has to get back to its herd in the woods. It follows thrown food, runs from the sword and from fights, and stops at water. No boar is hurt. The herd lets her pass from then on.
- At once: a gate in the woods that only opens while a boar stands on its plate.

**The Grave Without a Name: Rot.** A wraith in the Graveyard never attacks. It points at a stone without a name. The Elder, the lumberjack and a half-burnt letter in the Village each know a part of who it was. Say the right name at the stone and light its two lamps, and it can rest.
- At once: dead roots over the vault behind the grave.

**Two Lamps: Bind.** Twin miners sit on two sides of a collapse, each sure the other is lost. Blast can open the way, but only from the right side; the wrong one closes it further, until she leaves and returns. She carries words between them to find out where it is safe. They always moved alike, and teach her how.
- At once: two halls side by side, where a block in the other one follows her steps.

**The Road Home: Recall.** Wanderer Fen has walked so long that he forgot where he came from. He remembers four views: a tower's shadow, a bend in the river, red rock, a house below a hill. Find each place, and what they have in common leads to an empty house. He stays. The marks he used to find his way are hers now.
- At once: his cellar, where the way back closes behind her.

**The Clock on the Isle: Rewind.** The clockmaker stopped the big clock on the day of a quarrel and wants to turn that day back. Three gears lie in the lake's tower, moved by Magnet. When it runs she can set it to that day, or to now and bring him the letter that came since. He gives her the item either way, and speaks of her differently afterwards.
- At once: the clock's own weights, which have to go down and come back up.

## Shops

**The Powder Maker: Blast.** Half of the shed is gone, and what is left of it is a shop. The seller hands it over gladly, one careful step back. A cracked wall behind the shed hides a chest, to try it on.

**Witch's Hut: Wet.** She sells rain in a bottle, and complains that nobody buys it for its real use. A fire burns in the hut's back room, in front of a chest, to try it on.

**The Peddler's Last Piece: Duplicate.** The man with the rug, whom she met in dungeons all along, sits at the foot of the volcano. He sells the one thing he has two of. Behind him is a gate with two plates and one block.

## What optional items are good for

They open chests, shortcuts and easier fights in places she has already been, which makes going back worth it.
- **Early help**: Gust, Block, Strike, Charm and Wet lie open from the start, for whoever explores first.
- **Fights**: Wet hurts the Sand Wyrm and imps. Parch hurts the Bog Queen and frogs. Rot hurts the Storm Ram. Quake topples knights.
- **Shortcuts**: Quake opens cracked walls, Sea Dragon and Parch cross water, Blink skips gaps and thin walls.
- **Secrets**: Mind Read tells hints, and Raise with Grow reaches the highest ledges. Every main dungeon has one chest that needs an optional item.

## Changes to the Old Kingdom

1. Woods Hollow grows from one room to a dungeon with a boss and a gemstone. King Squish moves there from the Cliff Cave, which becomes the small dungeon for Grow.
2. The locks of these dungeons change to what the flow needs: Desert Temple (now hidden blocks, then none besides the land), Swamp Ruins (now deep water, then seeds and torches), Castle Keep (a stone face besides the machine), Cliff Cave (now a cliff with a seed, then torches).
3. A volcano land with two dungeons is new, so there are eight gemstones instead of seven.
4. The 13 small dungeons and trials get rooms. Three of the places exist now, as single caves: Hill Cave, Cliff Cave and East Mountain Cave.
5. The four quests there are now, such as defeating boars, stay for smaller things and never give a spell in a story game.

## Shuffled runs

The item of a dungeon, a quest or a shop is a location, before the first room that needs it. In a story game it holds its own item. In a shuffled run or a multiworld it holds anything, and what lies behind it asks for the item as a lock. The same rooms work for both, and the lists above are the logic. Optional places may then hold needed items. Quests keep their story and give whatever is there. Plaques then still show what is needed, but hints about places have to come from where the item really is, or stay out.

## How to build it

1. Let a plan say that items lie at home instead of being shuffled, and add the flow as a world of its own, so the present Old Kingdom keeps working until it is done.
2. Build Woods Hollow completely, play it, and settle size and difficulty.
3. The other seven main dungeons in order, with Mind Read, Grow and Blast between them, and the hints.
4. The optional dungeons, quests and shops, a few at a time.

Every puzzle gets a test that solves it with real spells, as the locks have now. What the lists above ask for that the game can't do yet:
- Triggers that Strike can hit from afar.
- Bosses that react as described: the Wyrm to Erupt, the Ram to iron pillars, the Queen to frozen pools, the Heart putting out torches.
- Enemies that walk rounds, for Vanish.
- Statues with thoughts, for Mind Read, and a word to give as an answer.
- Plaques and pictures to read, and hints that are kept in the pause menu.
- Quests in several steps, with people who say something else after each, words to choose from, and an animal that follows food.

## Questions

1. Is the volcano behind the Mountain right, or should it lie somewhere else?
2. What happens after eight gemstones? For now the run is simply won. A last dungeon and boss could fit the eclipse.
3. Should the start stay without any item, or should she begin with one?
