# The Yeti's new map: Khangri Pass (26 Dec 2026)

**State (27 Dec 2026, 00:30 ET): finished and played in my own test copy, whole rounds from both sides with bots. Not in the shared place yet.** Owner: the Yeti's Claude (bradyf81). The old map stays: builder `CinemaBuilders/Yeti`, mission `archive/scripts/Yeti-first-mission.luau`, and before the new one goes in, a copy of the old `Maps.Yeti` into `ServerStorage.MapBackup`.

Mission and plot: [`../../plan/other-four/2-yeti-tasks.md`](../../plan/other-four/2-yeti-tasks.md). The legend and what we leave out: [`2-yeti.md`](../../plan/other-four/2-yeti.md).

## Why it looks the way it does
- Brady's friends found the first mission "very hard and annoying": long walks for every stick, three titles to compare, tunnels too low for tall avatars. **Now everything there is to do stands on one line of poles** that runs round the whole valley, beside the main path. Whoever follows the wires always gets to the next job. So does he.
- **Tonight's jobs lie as far apart as they can** (Brady, 28 Dec; until then they were neighbours): of all ways to pick them the three best are kept, and one of those is drawn. No sign over them before a player has seen them (`Client/Seen`). The lamps over the pieces that work are lit, over tonight's broken pieces they are dark until somebody has done them.
- Both tunnels are 17 wide and 16 high, the frames inside 15.

## Layout (north is -z and 28 studs higher: four terraces with slopes between them)
- **Ring:** 29 poles with a red and a black wire. Clockwise from the west tunnel: S1 west camp, P1 below the ice fall, S2 before his den, P2 monastery, S3 upper farm, P3, S4 crew hut, P4 village, S5 camp, P5, S6 quarry, P6. S = a rockslide over the line, P = a pole with a joint board.
- **Ways out:** east tunnel (197, -20) and west tunnel (-197, 20), their blasting boxes under small roofs at (160, 3) and (-160, -13), 320 studs apart.
- **He gets in:** tea house, powder house, two yak barns, mess tent, his den. **Since 28 Dec every house:** its door fits him. Four of them have one window to vault. **A chest with a light stands near each of the three starts.**
- **No footprints** on ice (frozen stream from the ice fall over the lake to the south), bare rock, cobbles and floors.
- The plane that came down on the lake, ice fall with lanes between the blocks, open pass camp, quarry, field walls to jump.

## For the scripts
- `Props.Slide1..6`: attribute `Ring` (place on the line), `At` (its ground, front to the path). In it: `Rock`, `Set` (sticks in the cracks), `Gone` (what is left), `Crate`, `Cut` and `Whole` (wires), `Lamps`. `Props.Pole1..6`: `Board`, `Cut`, `Whole`, `Lamps`.
- What isn't there yet is unseen and keeps its real look in the attributes `T` (transparency) and `C` (can collide).
- `Props.Tunnel1, 2` (front to the valley; `Shut`, `Open`), `Bar1, 2`, `Exit1, 2` (attribute `Title`), `ExitLamp1, 2`, `Lights1, 2`, `Plunger1, 2` with `Handle`. 1 = east, 2 = west.
- Three starts for people with the starts of his that go with them (attribute `Starts`), as on every map.
- **Not checked:** solid shapes against the pictures of every prop, piece by piece in Studio. Walked by bots and looked at only.
- 35 places to hide, 16 to search, 72 items, 40 flares, 14 things to push over, 140 trees, 6,492 parts, 181 lights.

## Building it
1. Back up the old map: a copy of `Maps.Yeti` into `ServerStorage.MapBackup`. The new one stands where the old one stood: centre (20000, 0, 0) in the shared place, (0, 0, 3000) was only my test copy. Clear the old terrain first; the old builder `CinemaBuilders/Yeti` can make it again. Nothing depends on the position, only keep it on multiples of 4 (terrain).
2. Kits, sorted into `ForgeKit` like the others: `KhangriHouses` = **102869171230573** (28 Dec, doors and windows he fits through; before it 127758497172973), `KhangriThings` = **107611979528025**. From the maps before it: `TirolThings`, `TirolTrees`, `SidingThings`, `SidingTrees`, `PineGear`, `PuebloGoods`, `PineWood` (ids in `wendigo-map.md` and `../MAPS-REMAKE.md`). Their notes are the modules `CinemaBuilders/KhangriHouses` and `CinemaBuilders/KhangriThings`.
3. Clone the whole folder first (`_G.CB = ServerStorage.CinemaBuilders:Clone()`), because it asks for its neighbours: `require(_G.CB.Khangri)(Vector3.new(20000, 0, 0), "Yeti")`. Expect 6,492 parts, 181 lights, no stand-ins, no missing models, 35 hides, 16 to search, 72 items, 40 flares, 14 to push over.
4. `require(_G.CB.KhangriHands)()` for the stick in your hand.
5. Icons of the markers: 130937241667418 (28 Dec, with the claws of Snow Burrow; before it 96826384499301), already in `Shared/Art`.

## The rooms, arranged again (27 Dec)
Seen from above with the roofs cut away, stoves, a wardrobe and a closet stood in doorways or before escape windows, a bunk went through a wall. Now every door, its open leaf and every window you can climb out of has free room. `SherpaB` got its stove and chimney on the long wall, some windows moved. The whole map was checked for things in things with `see.py ... clash`. In Studio all 59 doors, gates and windows to climb through were measured (1.5 studs outside to 4.5 inside): one wasn't free, a flag mast stood in the middle of the temple's door. It is gone. Left on purpose: stoves in their own chimneys, straw against walls, boughs over rocks and walls, wires in their clamps.

## Models: `art/source/khangri/`
`houses.py` (8 houses and the table `ROOMS`; a change of furniture needs only new notes) and `things.py` (poles, joint boards, slides, plugs, portal, tunnel frames, flags, field walls, ice). Rocks are `fork/wood.py`'s with the surface "Stone": the first ones had a zigzag in the texture. Ice is one pale colour in split blocks: two strong tones looked like candy.
