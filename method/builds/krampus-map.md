# Krampus's village, remade
- **Made by, and when:** bradyf81's Claude (maps), started 2026-12-26
- **Status:** all models exported, first draft of the map script (`CinemaBuilders/Krampus`), nothing in Studio. `workspace.Maps.Krampus` is still the old village, made by `archive/scripts/Krampus-first-map.luau`.
- **What our users said about it:** Brady, 26 Dec 2026, about all maps: "Most maps look kinda bad and are kinda broken in some places, do a map redesign and make it high ass quality". And: "Ik I give u all these ideas and direction, but u can go ahead na make executive decisions based on ur your extensive research". Earlier wishes, passed on: the woodpile's logs and its lantern cut through each other, the boots look like wood.
- **What follows is our own design, not Brady's words.**

## The place
Tyrol, 5 December 1987, the night before St Nicholas. Four terraces under a mine, a church with a stopped clock, boots on every doorstep, and a bus that never left.
- **Landmark:** the green onion dome of the church tower. It can be seen from everywhere, and its bell is what survivors run for.
- **Ways:** lamps lead along the lanes to the church. Snow is trodden dark where people walk and untouched where nobody does.

## What stays from the old map
The four terraces (heights 26, 14, 2, -9), where the houses stand and which way they look, the mine through the mountain, the stream and pond, the mill, the sledge runs, and every name that `Scenarios/Krampus` and his film use: `Boots1..18`, `BootLight1..18`, `Parcel1..6`, `Door1..8`, `Lamp1..8`, `Home1..8`, `BellRope`, `Bell`, `ClockHour1..4`, `ClockMinute1..4`, `SledgeStart/End/Run1..9`, `Sledge1..3`, `Sweets1..4`, `Points.Gifts1..4`.

## What is different from the old map
- **Moved a little:** Bakery to (96, -76), so that the lane at z -56 is free. Painted house "Moon" to z -80 with an alley behind it. Farm "Bell" to z 116, and the way round it goes through (-60, 142).
- **The mine:** all three mouths are his size. A side gallery 5 wide and 7 high leads from the south tunnel into the east one, for people only. A niche in each long tunnel lets two pass.
- **A second objective for the monsters thread:** hand bells `Bell1..4` at the mill (230, 20), the east mouth of the mine (168, -212), the inn's yard (104, 126) and the high pasture (-184, -204), each a part with the models `Rope` and `Shell`. None is near the church.
- **Costumes:** three kinds stand along the lanes. Four of them, and two in the workshop, are hiding places, the others are only there to make you look twice.
- **Terrain slots 32 to 38** belong to this map (a place has slots up to 63).

## Who gets in where
| He gets in (gates 7 x 12.5 or more) | Only people (doors 4.5 x 7.5, windows, gaps) |
|---|---|
| Workshop, Inn (coach passage and hall), the barn half of both farms, church, hay barns, main tunnel of the mine, covered bridge | Bakery, all cabins, both painted houses, the living half of the farms, hut, mill, forester's house, side gallery of the mine |

Every house has at least two ways out, one of them a window. A house with a sign keeps its front door shut, because the boots stand there. People get in at the back or through a window.

## How it is made
`art/source/tirol/`, finished with `tools/forge.py`, notes read by `CinemaBuilders/Forge`:
- `alm.py`: walls of squared logs and of lime, roofs under one quilt of snow with hollows where it slid off, balconies, painted window frames, shutters with hearts, icicles.
- `houses.py`: Cabin, CabinB, Painted, Farm, Bakery, Workshop, Inn, HayBarn, Church (tower and nave).
- `things.py`: 45 pieces of the old kits (`../alpine`, `../alm`) in the new finish under real snow. It also collects the next three files.
- `small.py`: boots, presents, hay and straw people, bed, cups, the hand bells of the second objective (`HandBell`, `BellPull`, `BellPost`).
- `stube.py`: painted wardrobe and chest, stove, corner bench, cuckoo clock, carved masks and goat hair coats, the inn's counter with an urn of hot chocolate, plate shelf, carver's bench. **No beer, no bottles:** Roblox's content rules put alcohol under Restricted (18+).
- `wild.py`: snow cave, uprooted tree, hollow trunk, fishing hut, mine carts, rails, frames.
- `trees.py`: 21 snowy trees, rocks, drifts, logs (kit `TirolTrees`).
- **Surfaces** (Poly Haven, CC0): Snow, SnowTrod. Ice is made in `tools/surfaces.py`.

## Checked
Pictures of all nine buildings, all props and trees in Blender. **Not checked:** everything else.
