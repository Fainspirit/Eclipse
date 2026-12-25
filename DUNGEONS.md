# Where the items are

Where each of the spells is found, and in what order: 21 in dungeons, 7 through quests and 3 in shops. A design for the Old Kingdom. All of it is built but the trials 13 and 24, each part in a file of its number in `world/generator/maps/old_kingdom/`, which is what counts where it differs from here. What is left is in the TODO of `DESIGN.md`. "Item" means a spell here.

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
- **Quest**: 7. Someone has a problem worth caring about, solved by looking, thinking and going places. Never "defeat so many" or "bring so many". It ends with the item, and a spot close by to use it at once. One is needed: Mind Read.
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
| 8 | Ember Forge | Stop | Hook, Magnet, Freeze, Light | the volcano land behind the Mountain | The Ember Lord, hates cold |

### Everything else

| Nr | Place or quest | Item | Needs | Where and look | Kind |
|---|---|---|---|---|---|
| 9 | Hill Cave | Gust | - | Hills, cave | small |
| 10 | Smithy Cellar | Block | - | Farm, under the smithy | small |
| 11 | The Silent Keeper | Mind Read | - | Sanctuary | quest, needed |
| 12 | Witch's Hut | Wet | - | River, 300 golden scales | shop |
| 13 | Guard Yard | Strike | - | Castle, court | trial |
| 14 | Cliff Cave | Grow | Flame | Hills, cave | small, needed |
| 15 | The Powder Maker | Blast | - | Village, 250 golden scales | shop, needed |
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
| 29 | The Peddler's Last Piece | Duplicate | Light | foot of the volcano, 1000 golden scales | shop |
| 30 | Eclipse Stair | Blink | Light, Stop | top of the volcano, tower | small |
| 31 | A Way Back | Retrace | Flame | outside Woods Hollow | quest |

### What opens the lands

| Land | Opens with | Now |
|---|---|---|
| Woods, Village, Farm, Hills, River, Castle, Eastern Ruins, Swamp, Lake | - | open |
| Desert | Hook | a wide gap with a post, stays |
| Mountain | Blast | a cracked wall, stays. Quake opens it too |
| Frozen Lake | Grow | a wide gap with the start of a bridge in its first cell |
| Falls | Freeze | deep water, stays |
| Volcano | Light | hidden blocks over a chasm behind the Mountain. The flat ground at its foot is kept for the Peddler (29), the wide terrace at its top for the Eclipse Stair (30) |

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
- Before: the forge is cold, and its hammers lie still. One wing for each of Hook, Magnet and Freeze, in any order, each with its own spell alone. At the end of each are bellows that light one fire. All three open the forge door and set the hammers and pans going, which opens more ways and closes none.
- Item room: a block, a wide pit and a plate behind it. Stop the block and push it often, so it flies over when time goes on. The plate opens the ways to both halls behind.
- With it: walk below hammers that are held, hook past one, prop one up with a block sent over the lava. Send a cooled ingot slanting into its mould. Hold a gate's weight in the air. Back in the first rooms: a hammer over the way to a chest, and the great hammer over the stairs to the cellar.
- Together: Hook past a held hammer, Magnet below one, Freeze for the ingot, Light in the cellar.
- End: The Ember Lord burns until cold has touched him three times, or he has let fire rain. Stopped in the middle of his rain, he stays out longer. The sword alone can win, slowly.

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

### Room by room

Plans to build from. Only 14 is built; its file counts. Each has one idea that no other place uses. `[K]` is a small key and its door. Every place has its item, one chest that needs it and one chest off the way. Rooms are a screen or two large, and the last one opens a shortcut to the entrance.

**9. Hill Cave: Gust.** Needs nothing. *Idea: what flies goes on until something stops it.*
1. **Draughty Mouth**: a crate, a pit one tile wider than a throw, and a plate beyond it whose gate hides a chest. She sees the end first. A second plate over a narrow pit teaches throwing and opens the way on.
2. **Bat Ledges**: three ledges down, bats on their rims. Crates thrown down land on plates; one ledge is a drop with no way back up.
3. **Still Chamber**: where that drop ends. The pedestal, one crate, and a plate behind a pit too wide to throw over. *Out:* blow the crate across.
4. **Long Gallery**: three lanes over one chasm. Crates fly past a plate unless a rock stands behind it. One lane has the rock; in the second she pushes a block there first; the third ends in bats to blow off, with a chest behind them.
- *End:* back at the mouth from above. Blow the first crate over: the chest, and the gate stays open as the shortcut.
- *Outside:* grass bent one way, a scarf caught on a dead tree, a villager whose hats end up in the Hills.

**10. Smithy Cellar: Block.** Needs nothing. *Idea: there is always one weight too few, and the made one leaves when the next is made.*
1. **Coal Stairs**: two plates, one block. The first gate opens a side with a second block, so the order matters.
2. **Scale Room**: three plates, two blocks and herself. The gate shuts as she steps off. She sees through the bars what a third weight would open. The way on is a side door behind two of the plates.
3. **Quench Pit**: she drops down to the pedestal. One plate, a gate, nothing to push. *Out:* make a cube.
4. **Bellows Hall**: a stone face shoots along a corridor; push the cube ahead as a shield. Then two plates far apart and one real block behind the first gate: the cube opens the gate, the real block takes its place, and the cube is made again at the second.
- *End:* Scale Room with the cube: the third plate, the chest, and a hatch into the smithy.
- *Outside:* the cellar door behind the smithy, anvils as weights beside it. The smith complains that his grandfather built scales that never balance.

**13. Guard Yard: Strike.** Needs nothing, a trial. *Idea: a duel, then reach.*
1. **Yard**: gates shut behind her. Three knights, one after another when she keeps her distance, all at once when she rushes in. Pillars to put between them.
2. **Armory**: the pedestal opens after the fight. A switch behind bars, three tiles away. *Out:* strike it.
3. **Range**: crates on far ledges above plates, and switches over a moat. Strike them down in the order the banners show (a sequence); a wrong one resets it. The chest, and a door back to the court.
- *Outside:* straw dummies and a rack in the castle court, a guard who bets nobody gets past his three.

**14. Cliff Cave: Grow.** Needs Flame. Needed, so it is also the clearest one. *Idea: one seed, several cliffs: a plant can be burned to get its seed back.*
1. **Carved Mouth**: two cold torches open the gate. A relief shows a vine from foot to top.
2. **Bare Cliffs**: seeds at the foot of three cliffs, chests on top. Nothing to do with them yet. Torches in a row lead down a one-way ledge.
3. **Green Pool**: light from above, the pedestal, a cliff with a seed at its foot. *Out:* grow the vine.
4. **Broken Span**: the start of a bridge in the first cell of a gap; grow it. A second stub points at a wall and does nothing useful, so she learns to look where it leads.
5. **Two Cliffs**: one seed, a cliff on each side. Climb the first, step on the plate above that opens the second side, come down, burn the vine, carry the seed over and grow it there.
- *End:* back in Bare Cliffs with the seeds known: one chest on each cliff that can be reached, and the last leads out above the entrance.
- *Outside:* a ruin with a vine carved up to the cave, the only green cliff in the Hills. This is the hint for Grow.

**18. Lumber Loft: Lift.** Needs Bolt. *Idea: a sawmill where the same crate is wanted on another floor.*
1. **Saw Hall**: a machine runs the gates for a moment. Spark it, run, and pull a crate out of the way before it shuts.
2. **Shelves**: crates stand a level up on shelves, plates too. She can only push down what is up, never the other way. Pushing the wrong one down blocks the way until she comes back in.
3. **Sorting Pit**: she drops in with the pedestal. A crate, and a plate one level up. *Out:* lift the crate and push it onto the ledge while it floats.
4. **Overseer's Floor**: a knight stands on a plate that keeps the gate shut and does not leave it. Lift him, and spark the machine before he lands.
- *End:* Shelves again: a crate up to the top shelf opens the loft door, with the chest and a ladder-like stair to the yard.
- *Outside:* a mill house in the Northwest Woods with log piles stacked on two levels. The lumberjack says the crates were on the wrong floor every morning.

**19. Pillar Garden: Raise.** Needs Bolt. *Idea: the floor is a shelf, and only one pillar stands at a time.*
1. **Fallen Colonnade**: broken pillars, two machines to spark. A block two levels below a ledge with a plate; no spell of hers gets it up.
2. **Terraces**: ledges at three heights, seen from below, each with a carved pillar that points at a spot on the ground.
3. **Root Court**: the pedestal, a block on a marked tile at the foot of a ledge, a plate on the ledge and a stair for her, which no block goes up. *Out:* raise the block, take the stair and push it over onto the plate.
4. **Three Marks**: three blocks, three ledges, one pillar. It sinks when the next one rises, so each block has to be off it first. A pillar also blocks a shooting face, for the chest at the side.
- *End:* the block of the first room. With Grow, a seed on the tile below the pillar brings a vine up its side to a second chest (needs `with_grow`).
- *Outside:* pillars of every height in the grass of the East Bank, all snapped at the same level but one.

**20. Mirror Court: Swap.** Needs Hook. *Idea: every room is two halves that mirror each other, and she belongs where something else stands.*
1. **Glass Hall**: left and right are the same but for one thing. A plaque asks what is wrong; hook over the pit on the side where the post is missing its twin.
2. **Twin Cells**: a block stands behind bars, in the place where she would have to stand, and the other way around. A lever inside the cell is in view.
3. **Still Mirror**: the pedestal, reached by a hook over a pit whose post breaks off behind her. On the other side of the bars a block on the exit's side. *Out:* swap with it.
4. **Checkered Court**: four cells, three blocks, one gate per plate. Each swap moves her and leaves a block where she stood, so she plans where to stand before casting. A knight can be swapped into a cell, too.
- *End:* Twin Cells: swap in, pull the lever, swap out with the block that now stands outside; the chest and the shortcut.
- *Outside:* a pool in the Eastern Ruins with the same arch on both sides, and a statue that faces its twin.

**21. Mole Run: Bury.** Needs Erupt. *Idea: narrow tunnels in which the thing she pushes is also in her way.*
1. **Molehills**: tunnels one tile wide under the field. Throw up the right mounds for blocks; some hold a mole's stolen turnips, one a worm.
2. **Dead End**: a block fills the tunnel. It can be pushed into the last corner, and then the way is shut; leaving the room puts it back. The other tunnel leads on.
3. **Den**: she slides down to the pedestal. A block in the only tunnel, a wall behind it. *Out:* bury it and walk over it.
4. **The Loop**: a ring of tunnels with one block and two plates inside it. Push, bury, walk around, dig it up from the other side, push back the way she came.
- *End:* Dead End: bury the block, pass, throw it up behind her onto the plate it covers; the chest and a hole up into the Farm.
- *Outside:* mounds in rows across the Farm, one crop row missing. The farmer blames the boar.

**22. Dry Well: Parch.** Needs Hook and Erupt. *Idea: one shaft, and the water stands lower each time she comes back.*
1. **Rim**: the well from above, water at the top. Hook around its walls from post to post to a dry door.
2. **Ring Walk**: a ledge around the shaft. Mounds in the wall niches: one holds the block for the plate that opens the pedestal's room.
3. **Silt Chamber**: the door floods behind her. The pedestal, and water between her and the way out. *Out:* dry it.
4. **The Shaft**: three floors under water, one above the other. Each has a stone plug; drying a floor shows a door, a mound or a plate, and dropping through leads to the next. The middle floor is the way to a chest only while the one above still holds water, on which a crate floats across. So she thinks before drying it. The water is back when she comes in again.
- *End:* the bottom: an old lift chain, the chest, and a stair to the oasis, whose pool is now a dry way in.
- *Outside:* an oasis with a well that has no rope, water marks far above the water.

**24. Ram Arena: Quake.** Needs Blast, a trial. *Idea: let the arena do the work.*
1. **Pit**: cracked rock to blast, then the gates shut. Four rams, one at a time, then two at once. Rams that hit a boulder are stunned; the boulders break, so there are fewer each time.
2. **Trophy Room**: the pedestal, on an island of weak floor. Knights with shields behind a barred gate that opens as she takes it. *Out:* topple them and hit them while they lie, and shake the weak wall down.
3. **Gallery Above**: weak floor under crates that stand over plates in the pit below. Shake from a safe spot; what falls lands on the plates. The chest, and an exit above the cave.
- *Outside:* a ring of stones before the East Mountain Cave, broken horns, a miner who takes bets on rams.

**26. Drowned Shrine: Sea Dragon.** Needs Freeze. *Idea: the shrine is the same above and in the water, and she chooses how to cross.*
1. **Falls' Foot**: ice paths over calm pools behind the waterfall.
2. **Warm Steps**: springs in which ice melts at once, so the wide middle can't be crossed. Around it, ice from islet to islet, with a block that slides onto a plate.
3. **Shell Hall**: the pedestal on an islet; the ice she came on breaks away in the warm water. *Out:* swim.
4. **Sunken Nave**: swimming without a sword, among crabs and jellies to steer around. Switches on islets need her on land, ledges need her in the water: two gates, one opened from each side.
5. **Heart Pool**: freeze the cold half from the water to stop a fish that guards the last passage.
- *End:* Warm Steps, straight over the middle: the chest, and a stream that leads out through the falls.
- *Outside:* a dragon statue behind the Falls, half in the water, blue below the line and grey above.

**27. Castle Cells: Vanish.** Needs Bolt and Light. *Idea: nobody is fought; being seen brings her back to the stairs.*
1. **Guard Stair**: two guards on their rounds. Watch, wait, go. Niches to stand in.
2. **Dark Row**: cells without light. Her Light shows hidden floor over a chasm, but guards see it too, so she casts it in the gaps between rounds.
3. **Solitary**: a hole in the floor drops her into a cell with the pedestal. Its door opens every time a guard looks in. *Out:* vanish and walk past him.
4. **Keys' Room**: three guards whose rounds leave no gap. [K] hangs in the middle, and mana for two casts, so she picks the order of the niches. A machine to spark opens the far gate for a moment and makes every guard turn to it.
- *End:* the locked cell in Dark Row: its prisoner left a chest and a tunnel out to the moat.
- *Outside:* a barred drain below the Castle, light passing behind it at even times.

**30. Eclipse Stair: Blink.** Needs Light and Stop. The last of the small ones. *Idea: a tower that seems finished and isn't: every floor shows the next one through something she can't pass.*
1. **First Landing**: hidden blocks over a chasm and a boulder to stop in time. The stair up is behind bars.
2. **Hanging Weights**: stop a falling block at the right height to hold a gate open. Through a slit: the top.
3. **Corona**: the pedestal in a ring of walls three tiles thick that shut when she takes it. *Out:* through them.
4. **Broken Flights**: up through bars, over gaps of three tiles and past walls. She always lands on the furthest free tile, so what stands four tiles ahead decides; a crate put there makes her land short, on a ledge between.
5. **Totality**: light, stop and blink together: show the floor, stop the shot that would break it, cross before the light goes.
- *End:* the top under the eclipse: the chest, a view over the volcano, and a jump down to the entrance.
- *Outside:* a black tower on the rim that throws no shadow, with a stair that ends in the air.

**Parts still missing for these.** Everything else exists, such as `Warden`, a guard who walks rounds and sends her back (27); look in `world/generator/maps/CLAUDE.md` first.
- Springs that melt ice at once (26), and sea creatures there.
- A rack of banners or carved signs that show an order (13).

**Try out before drawing the rooms**, as the plans lean on it:
- Whether a lifted crate can be pushed onto a ledge (18), a block off a pillar too (19), and that no block goes up a stair.
- Whether Swap and Vanish work through bars and past guards as meant (20, 27).
- What Bury does to a block that lies on a plate, and Erupt when she stands beside it (21).
- Whether crates float once the water under them is dried on one floor only (22).
- That Freeze and Hook can't skip the middle of 26. Blink, Duplicate and other optional spells may skip things; that is their reward.

## Hints

Nobody should have to search the whole world for something needed. For each needed item:
1. The first thing that needs it shows what it wants: a picture on a plaque, or something broken the same way beside it.
2. At least one hint says where to look. It names a place or a person, not the item's name.
3. People stop hinting once she has it. The last hint heard stays in the pause menu.
4. Not every puzzle gets a plaque. What she can work out from what she has already learned stays without one: two torches may puzzle her at first, but once she has fire and has seen it light a torch, they explain themselves. Keep plaques for a new rule, a riddle, or what nothing in sight tells.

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
| Magnet | the iron pillar behind the lava in the Forge | the smith: his nails fly to the Mountain Tower in every storm |
| Stop | the great hammer in the Forge's hall | the Forge itself: a relief of a smith whose hammer hangs still in the air |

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

**A Way Back: Retrace.** Someone outside Woods Hollow waits for a friend who always came back the way he went in, and teaches the trick once she can tell what sits at its heart.
- At once: a drop in the north of the woods, behind a gate for those who know the way back.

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
4. The 13 small dungeons and trials get rooms. Hill Cave and East Mountain Cave are still single caves.
5. The four quests there are now, such as defeating boars, stay for smaller things and never give a spell in a story game.

## Shuffled runs

The item of a dungeon, a quest or a shop is a location, before the first room that needs it. In a story game it holds its own item. In a shuffled run or a multiworld it holds anything, and what lies behind it asks for the item as a lock. The same rooms work for both, and the lists above are the logic. Optional places may then hold needed items. Quests keep their story and give whatever is there. Plaques then still show what is needed, but hints about places have to come from where the item really is, or stay out.

## How to build it

`world/generator/maps/CLAUDE.md` says how a dungeon is made, `tools/maps/agent_brief.md` what an agent needs to know to make one. Every dungeon has a solution that a test plays with real spells. What the lists above ask for that the game can't do yet:
- Triggers that Strike can hit from afar.
- Bosses that react as described: the Ram to iron pillars, the Queen to frozen pools, the Heart putting out torches.

## Questions

1. Is the volcano behind the Mountain right, or should it lie somewhere else?
2. What happens after eight gemstones? For now the run is simply won. A last dungeon and boss could fit the eclipse.
3. Should the start stay without any item, or should she begin with one?
