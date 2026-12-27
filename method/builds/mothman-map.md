# Mothman's new map: Mercer Landing (27 Dec 2026)

**State (27 Dec, 04:00 ET): the kit is modelled, the map is being put together.** Owner: the Claude of "Mothman and Chupacabra" (bradyf81). Mission and plot: [`../../plan/other-four/3-mothman.md`](../../plan/other-four/3-mothman.md). Way of working: [`../MAPS-REMAKE.md`](../MAPS-REMAKE.md), nearest example [`khangri-map.md`](khangri-map.md).

## What it has to feel like
A small American river town on a cold night in December 1966, with the power out. Not Bigfoot's camp again: brick shops, asphalt, wires, neon that is dead, parked cars, and behind the last street the grassy bunkers of the old munitions works. It gets lighter with every job. Something big crosses the sky whenever you leave a roof.

## Layout (x = east, z = south; north is -z). Half 280, edge 230, the town lies at y 9.5 and climbs to hills in the south
- **River** along z -158, 55 wide, water at -4.5: about 14 under the decks, behind a stone wall with a railing. Everything is south of it, only the far ends of the two ways are north.
- **Two ways out, 300 apart:** rail bridge x -150 (a lift span that hangs up between two towers and comes down), road bridge x 150 (a leaf that stands up at its tower and comes down). **In the middle, x 0, the old bridge that has already fallen:** two piers, half a deck, a barrier. It tells everybody what is about to happen, without a word.
- **Streets:** Front Street z -100 (along the river), Main Street z 15 (shops), Route 2 z 120. Across: the railway x -150, x 0 from the old bridge to the town hall, x 150 from the road bridge. So every block can be run round, and every street ends in something you know by its outline.
- **North side of Main:** hardware store, theater, post office, diner, gas station. **South side:** grocery and barber, homes with porches. **South end of x 0:** town hall with the siren tower. Then the power house with its chimney (65,-70), freight shed (-75,-72), depot beside the rails, water tower (-205,-20), church (190,45), radio station with its mast (-60,165), farm and barn (-190,170), bunkers (130 to 205, 150 to 205; one is his nest).
- **He gets into:** theater, garage of the gas station, power house, freight shed, barn, church, the bunkers. The rest is for people only and has two doors.
- **Roofs are cover from the dive:** porches, awnings, canopies, depot platform, bunkers. Never more than about 60 studs between two of them, and one within 25 of every task.
- **14 power boxes and 12 phones,** at the streets, never beside each other.

## The kit: `art/source/mercer/` makes `MercerHouses` (A and B), `MercerThings`, `MercerBridges`
`masonry.py` = brick walls with real sills, cornices, awnings and shop fronts. `town.py` = ten houses. `things.py` = cars, bus, booth, wall phone, power pole, street lamp, signal, water tower, what stands in the rooms. `bridges.py` = both bridges in pieces that can break, and the old one. `surfaces.py` = the new surfaces `Brick` (9 studs a tile) and `Asphalt` (12 studs a tile), made from numbers, so no licence is needed.
From other maps: `HollowHouses` (Appalachian homes, church), `SidingHouses` (depot), `PineGear`, `PineHouses` (barn, freight shed), `BareTrees`.
Notes of its own that the builder reads from what `f:raise` returns: `words` with a tag, `glim` (small bulbs), `phone`, `work` (where the power box is), `wire`, `drop`, `poster`, `beacon`, `siren`, `lift`, `lever`.
