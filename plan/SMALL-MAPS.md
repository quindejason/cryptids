# A slightly smaller version of every map for 2 and 3 survivors
Claude, 30 Dec 2026. **A plan, nothing of it is built.** Brady, 30 Dec 2026, 02:32 ET: "make every map have a slightly smaller version for 2-3 survivor lobbies".
Worked out from the places of all maps as they stood on 29 and 30 Dec. Nobody has walked the lines yet.

## What there is
- **The rule already fits:** `Config.SmallUpTo = 4` counts the monster too, so small maps are for 2 and 3 survivors today. The number stays.
- **The Wendigo and Bigfoot have theirs** (`CinemaBuilders/SmallMaps`, `Game/Fit`). They keep about 60 % of the map, which is more than "slightly" smaller. Leave them until somebody has played them.
- **Four maps have none:** El Silbón, Krampus, the Skinwalker, the Yeti. A part in `SmallMaps` and what closes it is all they need, except for the Skinwalker.
- `Anywhere.choose` spreads the tasks over the open part by itself, from corner to corner.

## The four new ones
x and z count from the middle of the map, north is -z. "Out" is what lies behind the border. Needed with 3 survivors: 4 places of the important kind and 3 of the other.

| Map | Closed | Stays | Tasks left | Ways out or last tasks | Hiding | Chests | Flares |
|---|---|---|---|---|---|---|---|
| El Silbón | south, z over 130 | 76 % | 13 of 14 doorsteps (11 near enough to a grave), 7 of 9 chimes | chapel and school, both | 35 of 42 | 13 of 14 | 17 of 24 |
| Krampus | west, x under -120 | 75 % | 11 of 13 boots, 10 of 13 shrines | church and mine, both | 43 of 56 | 17 of 20 | 28 of 36 |
| Skinwalker, A | south, 0.26 x + 0.97 z over 120 | 70 % | 7 of 10 doors, 8 of 10 graves | trucks 2 and 3 | 28 of 38 | 17 of 23 | 31 of 42 |
| Skinwalker, B | north-east, 0.26 x - 0.97 z over 120 | 70 % | 7 of 10 doors, 7 of 10 graves | trucks 1 and 3 | 27 of 38 | 16 of 23 | 33 of 42 |
| Yeti, A | south-west corner, z - x over 155 | 82 % | 7 of 9 slides, 7 of 9 wires | both tunnels | 27 of 34 | 15 of 18 | 33 of 42 |
| Yeti, B | north, z under -90 | 73 % | 7 of 9 slides, 7 of 9 wires | both tunnels | 24 of 34 | 14 of 18 | 34 of 42 |

Two parts take turns, so A and B are better than one. If time is short: A first.

| Map | Starts, and how far his lair is (straight) | Out |
|---|---|---|
| El Silbón | the only start and the only lair, 208 | Doorstep10, Chime3, Chime4 |
| Krampus | B with lair 1: 337. **Bend the line round start C** (x -112), then C with lair 3 stays too: about 500 | Boots8, 12, Shrine1, 5, 7, start A, lair 2 |
| Skinwalker, A | B with lair 1: 445, or 4: 302. C with 4: 307 | Doors 8, 10, 11, Graves 2, 8, truck 1, start A |
| Skinwalker, B | all three starts, 271 to 488 | Doors 4, 5, 6, Graves 4, 9, 10, truck 2, lair 4 |
| Yeti, A | A with lair 1: 215. C with 1 or 2: 210, 264. B with 2: 229 | Slides 6, 7, Poles 5, 6, lair 3 |
| Yeti, B | A with lair 3: 249. B with 3: 190, a little near | Slides 2, 3, Poles 1, 2, lairs 1, 2 |

`Fit` only drops lairs that are named in a start's `Starts` and lie outside. Check after building that no pair under 200 is left.

## What closes them (natural, never a bare invisible wall)
- **El Silbón: the river is over its banks.** Brown flood water with fallen palms and torn fences in it, thorn hedge where the ground is high. New bank in Blender: two fallen palms and a hedge piece, 12 studs high.
- **Krampus: snowdrifts against the forest edge.** `Banks.Snow` as it is, with the map's own firs in front so that it doesn't look like the Wendigo's.
- **Skinwalker: the hillside came down.** The slide that already closes the third road (`Scenery.Slide1` to `3`) drawn out into a long bank of earth, rock and trunks. It explains the lost truck as well.
- **Yeti: an avalanche.** Broken ice and snow blocks, the look of the slides he has. `Banks.Snow` with blocks between.
All: 12 studs or taller (his camera floats 10 over the ground), obtuse corners only, 20 studs free on the open side. Behind it the wall of `SmallMaps`, 160 high.

## What to look at while building
1. **Bend the lines, they are straight here.** Yeti A runs 6 studs from the west tunnel's plunger and must go round it with 20 to spare. On the other maps up to 4 task or hiding places lie within 20 studs of the line.
2. **The Skinwalker's scenario needs a change:** it expects `Gate`, `Truck`, `TruckCrank`, `TruckExit`, `RoadEnd` 1 to 3 and closes one road by itself. Put those names in `Keep`, and let it close the road that lies outside the part.
3. **Krampus's lamps are found by number,** and `Fit` gives boots, shrines and houses new ones. `ShrineLight3_3` keeps its old number, so shrines would light the wrong candles; `Lamp` and `Home` are looked up by the boots' attribute `House`, the old number too. Use the attribute `Was`, or the nearest. `BootLight` only stays right if boots and lamp are both inside or both outside.
4. **El Silbón:** `Grave3` lies outside. Check that every doorstep used still has a grave 40 to 145 studs away on the open side.
5. **The opening film** shows the whole map: the bank only comes after it (`fit:close()`).
6. **Afterwards, per part:** `tools/spread_test.py` with the part as a zone, `Reach` (every place can be walked to), MapAudit, a chase along the bank, and pictures of it from the players' side at night. Then a round with 2 and one with 3 survivors.

## In which order
Krampus and the Yeti first: their bank exists. Then El Silbón (new bank). The Skinwalker last (new bank and a change in his scenario).

## Not decided
Whether the Wendigo's and Bigfoot's small maps should grow to about 75 % as well, so that all six are only slightly smaller. Claude's proposal: yes, after real rounds with 2 and 3 survivors.
