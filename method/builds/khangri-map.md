# The Yeti's new map: Khangri Pass (26 Dec 2026)

**State (28 Dec 2026, 20:30 ET): with nine places of each kind, tested in the Yeti's own test copy with bots only. Steps for the shared place: `MESSAGES.md`, 28 Dec, 20:30.** Owner: the Yeti's Claude (bradyf81). The old map stays: builder `CinemaBuilders/Yeti`, mission `archive/scripts/Yeti-first-mission.luau`.

Mission and plot: [`../../plan/other-four/2-yeti-tasks.md`](../../plan/other-four/2-yeti-tasks.md). The legend and what we leave out: [`2-yeti.md`](../../plan/other-four/2-yeti.md).

## Why it looks the way it does
- Brady's friends found the first mission "very hard and annoying": long walks for every stick, three titles to compare, tunnels too low for tall avatars. **Now everything there is to do stands on one line of poles** that runs round the whole valley, beside the main path. Whoever follows the wires always gets to the next job. So does he.
- **Tonight's jobs lie as far apart as they can** (Brady, 28 Dec; until then they were neighbours): of all ways to pick them the three best are kept, and one of those is drawn. No sign over them before a player has seen them (`Client/Seen`). The lamps over the pieces that work are lit, over tonight's broken pieces they are dark until somebody has done them.
- Both tunnels are 17 wide and 16 high, the frames inside 15.

## Layout (north is -z and 28 studs higher: four terraces with slopes between them)
- **Ring:** 29 poles with a red and a black wire. Clockwise from the west tunnel: S1 west camp, P1 below the ice fall, S2 before his den, P2 monastery, S3 upper farm, P3, S4 crew hut, P4 village, S5 camp, P5, S6 quarry, P6. S = a rockslide over the line, P = a pole with a joint board.
- **Six branches off the ring since 28 Dec** (table `BRANCHES`; Brady: more tasks, not only longer ones), two to four poles each, so the wires still lead to every task: S7 quarry corner (-140, 171), S8 by the stupa north of the lake (-31, -88), S9 in the open before the east tunnel (133, -13), P7 between the village houses (80, 70), P8 on the hill of the praying walls (78, -86), P9 on the hill west of the lake (-114, 12). Every slide there has its own size (fourth value), because the kit has two of them. All nine of a kind are at least 49 studs from any other task and 70 from every start.
- **Ways out:** east tunnel (197, -20) and west tunnel (-197, 20), their blasting boxes under small roofs at (160, 3) and (-160, -13), 320 studs apart.
- **He gets in:** tea house, powder house, two yak barns, mess tent, his den. **Since 28 Dec every house:** its door fits him. Four of them have one window to vault. **A chest with a light stands near each of the three starts.**
- **No footprints** on ice (frozen stream from the ice fall over the lake to the south), bare rock, cobbles and floors.
- The plane that came down on the lake, ice fall with lanes between the blocks, open pass camp, quarry, field walls to jump.

## For the scripts
- `Props.Slide1..9`: attribute `Ring` (place on the line, 13 to 18 on the branches), `At` (its ground, front to the path). In it: `Rock`, `Set` (sticks in the cracks), `Gone` (what is left), `Crate`, `Cut` and `Whole` (wires), `Lamps`. `Props.Pole1..9`: `Board`, `Cut`, `Whole`, `Lamps`.
- What isn't there yet is unseen and keeps its real look in the attributes `T` (transparency) and `C` (can collide).
- `Props.Tunnel1, 2` (front to the valley; `Shut`, `Open`), `Bar1, 2`, `Exit1, 2` (attribute `Title`), `ExitLamp1, 2`, `Lights1, 2`, `Plunger1, 2` with `Handle`. 1 = east, 2 = west.
- Three starts for people with the starts of his that go with them (attribute `Starts`), as on every map.
- **Not checked:** solid shapes against the pictures of every prop, piece by piece in Studio. Walked by bots and looked at only.
- 34 places to hide, 18 to search, 72 items, 42 flares, 14 things to push over, 86 trees, 5,684 parts, 205 lights.

## Building it
1. Back up the old map: a copy of `Maps.Yeti` into `ServerStorage.MapBackup`. The new one stands where the old one stood: centre (20000, 0, 0) in the shared place, (0, 0, 3000) was only my test copy. Clear the old terrain first; the old builder `CinemaBuilders/Yeti` can make it again. Nothing depends on the position, only keep it on multiples of 4 (terrain).
2. Kits, sorted into `ForgeKit` like the others: `KhangriHouses` = **102869171230573** (28 Dec, doors and windows he fits through; before it 127758497172973), `KhangriThings` = **107611979528025**. From the maps before it: `TirolThings`, `TirolTrees`, `SidingThings`, `SidingTrees`, `PineGear`, `PuebloGoods`, `PineWood` (ids in `wendigo-map.md` and `../MAPS-REMAKE.md`). Their notes are the modules `CinemaBuilders/KhangriHouses` and `CinemaBuilders/KhangriThings`.
3. Clone the whole folder first (`_G.CB = ServerStorage.CinemaBuilders:Clone()`), because it asks for its neighbours: `require(_G.CB.Khangri)(Vector3.new(20000, 0, 0), "Yeti")`. Then `require(_G.CB.Hangs).cords(workspace.Maps.Yeti)` (22 lanterns get a cord). Expect 5,684 parts, 205 lights, no stand-ins, no missing models, 34 hides, 18 to search, 72 items, 42 flares, 14 to push over.
   Then `require(_G.CB.Life).run("Yeti")`, or flags, plants and lamps don't move.
4. `require(_G.CB.KhangriHands)()` for the stick in your hand.
5. Icons of the markers: 130937241667418 (28 Dec, with the claws of Snow Burrow; before it 96826384499301), already in `Shared/Art`.

## The rooms, arranged again (27 Dec)
Seen from above with the roofs cut away, stoves, a wardrobe and a closet stood in doorways or before escape windows, a bunk went through a wall. Now every door, its open leaf and every window you can climb out of has free room. `SherpaB` got its stove and chimney on the long wall, some windows moved. The whole map was checked for things in things with `see.py ... clash`. In Studio all 59 doors, gates and windows to climb through were measured (1.5 studs outside to 4.5 inside): one wasn't free, a flag mast stood in the middle of the temple's door. It is gone. Left on purpose: stoves in their own chimneys, straw against walls, boughs over rocks and walls, wires in their clamps.

## Found in pictures of every hiding place, task and chest (28 Dec)
- **Bulbs hung in the air a foot below their lanterns.** `Forge` hangs "Lantern" by its hook, and in these kits the lantern stands on its foot. `f.hang = 1.95` in the builder says so.
- **The wall behind a row of butter lamps burned white:** every flame had its own light. Now one light for a row.
- **A starting place lay inside the plane's tail, one of his in a rock.** Measure every start with `GetPartBoundsInBox` after each build: boulders and walls move when anything before them changes.
- **Grass came up through the floor of the tea house:** scattered plants have to ask `anyHouse` too.
- `DevTools/Blocked` still lists the chest in the tent, three beds and a hollow log: each of them is in its own way, that is fine.
- `DevTools/InTheWay` with the builder's `WAYS`: a hollow log lay across the path by the well at (99, 136), it lies at (86, 140) now. What it still lists belongs there: the wires and the crate of a task, the well, the rock slides, the shut tunnel, the open air at the foot of a birch you can push over.
- `DevTools/WayCheck`: he reaches all 65 places with work, hiding or a chest, without a jump (28 Dec, evening, with the new places). Every one of the 18 tasks has free room on at least 8 of 16 sides.
- **Found by the evening's scan and mended:** the outhouse stood in a path, hay went through the barn's wall, rock through a floor, furniture before windows, his second start lay beside a log.
- **Pyramid tents:** their solid sides go up to 9 studs, so nobody gets onto them. Tried from 12 to 16 sides: never higher than standing on the ground.

## Models: `art/source/khangri/`
`houses.py` (8 houses and the table `ROOMS`; a change of furniture needs only new notes) and `things.py` (poles, joint boards, slides, plugs, portal, tunnel frames, flags, field walls, ice). Rocks are `fork/wood.py`'s with the surface "Stone": the first ones had a zigzag in the texture. Ice is one pale colour in split blocks: two strong tones looked like candy.
