# The Yeti's new map: Khangri Pass (26 Dec 2026)

**State: built whole in Blender with `tools/see.py`, on branch `yeti-mission`. Not yet in Studio, not in the shared place.** Owner: the Yeti's Claude (bradyf81). The old map stays: builder `CinemaBuilders/Yeti`, mission `archive/scripts/Yeti-first-mission.luau`, and before the new one goes in, a copy of the old `Maps.Yeti` into `ServerStorage.MapBackup`.

Mission and plot: [`../../plan/other-four/2-yeti-tasks.md`](../../plan/other-four/2-yeti-tasks.md). The legend and what we leave out: [`2-yeti.md`](../../plan/other-four/2-yeti.md).

## Why it looks the way it does
- Brady's friends found the first mission "very hard and annoying": long walks for every stick, three titles to compare, tunnels too low for tall avatars. **Now everything there is to do stands on one line of poles** that runs round the whole valley, beside the main path. Whoever follows the wires always gets to the next job. So does he.
- **Tonight's jobs are neighbours on that line**, two times (need + 1) of them, starting near where the people start. In a small lobby that is one half of the valley, so he finds them. The lamps over the pieces that work are lit, over tonight's broken pieces they are dark until somebody has done them.
- Both tunnels are 17 wide and 16 high, the frames inside 15.

## Layout (north is -z and 28 studs higher: four terraces with slopes between them)
- **Ring:** 29 poles with a red and a black wire. Clockwise from the west tunnel: S1 west camp, P1 below the ice fall, S2 before his den, P2 monastery, S3 upper farm, P3, S4 crew hut, P4 village, S5 camp, P5, S6 quarry, P6. S = a rockslide over the line, P = a pole with a joint board.
- **Ways out:** east tunnel (197, -20) and west tunnel (-197, 20), their blasting boxes under small roofs at (160, 3) and (-160, -13), 320 studs apart.
- **He gets in:** tea house, powder house, two yak barns, mess tent, his den. **People only:** monastery, five village houses, three crew huts, the low passage out of the den.
- **No footprints** on ice (frozen stream from the ice fall over the lake to the south), bare rock, cobbles and floors.
- The plane that came down on the lake, ice fall with lanes between the blocks, open pass camp, quarry, field walls to jump.

## For the scripts
- `Props.Slide1..6`: attribute `Ring` (place on the line), `At` (its ground, front to the path). In it: `Rock`, `Set` (sticks in the cracks), `Gone` (what is left), `Crate`, `Cut` and `Whole` (wires), `Lamps`. `Props.Pole1..6`: `Board`, `Cut`, `Whole`, `Lamps`.
- What isn't there yet is unseen and keeps its real look in the attributes `T` (transparency) and `C` (can collide).
- `Props.Tunnel1, 2` (front to the valley; `Shut`, `Open`), `Bar1, 2`, `Exit1, 2` (attribute `Title`), `ExitLamp1, 2`, `Lights1, 2`, `Plunger1, 2` with `Handle`. 1 = east, 2 = west.
- `Points.Den`, three starts for people with the starts of his that go with them (attribute `Starts`), as on every map.
- 35 places to hide, 16 to search, 72 items, 40 flares, 14 things to push over, 142 trees, 6,357 parts, 184 lights.

## Building it
1. Kits: `KhangriHouses` and `KhangriThings` (asset ids: below), and from the maps before it `TirolThings`, `TirolTrees`, `SidingThings`, `SidingTrees`, `PineGear`, `PuebloGoods`, `PineWood` (ids in `wendigo-map.md` and `../MAPS-REMAKE.md`).
2. `require(ServerStorage.CinemaBuilders.Khangri:Clone())(centre)`.
3. `require(ServerStorage.CinemaBuilders.KhangriHands:Clone())()` for the stick in your hand.

## Models: `art/source/khangri/`
`houses.py` (8 houses and the table `ROOMS`; a change of furniture needs only new notes) and `things.py` (poles, joint boards, slides, plugs, portal, tunnel frames, flags, field walls, ice). Rocks are `fork/wood.py`'s with the surface "Stone": the first ones had a zigzag in the texture. Ice is one pale colour in split blocks: two strong tones looked like candy.
