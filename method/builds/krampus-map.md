# Krampus's village, remade
- **Made by, and when:** bradyf81's Claude (maps), started 2026-12-26
- **Status:** the village stands in a test copy, being walked through and checked. Not in the shared place yet. `workspace.Maps.Krampus` is still the old village, made by `archive/scripts/Krampus-first-map.luau`.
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
| He gets in (gates 7 x 12.5 or more) | Only people (doors 5.4 x 7.5, windows, gaps) |
|---|---|
| Workshop, Inn (coach passage and hall), the barn half of both farms, church, hay barns (gates 10 wide), main tunnel of the mine, covered bridge | Bakery, all cabins, both painted houses, the living half of the farms, hut, mill, forester's house, side gallery of the mine |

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

## Building it again
1. Models: `art/source/tirol/houses.py`, `things.py`, `trees.py` through `tools/forge.py` (six minutes for the houses). Boxes to bump into, lamps, hiding places and furniture are not in the model file but in the notes it writes, `<Kit>Notes.luau`.
2. In Studio each upload is sorted into `ServerStorage.ForgeKit` with `Forge.sort`, then `require(CinemaBuilders.Krampus)(centre, "Krampus")` builds everything in 8 seconds: about 10,800 objects, 57 hiding places, 21 things to search, 40 items, 14 things to push over, 246 lights.

| Kit | Upload |
|---|---|
| TirolHouses, then TirolHousesB (the bakery again) into the same kit | 80515844878044, 98509410147935 |
| TirolThings, then TirolThingsB, then TirolThingsC (the gates) into the same kit | 126932511729602, 78688983881383, 80672046485616 |
| TirolTrees | 118043126866067 |
| Pictures of snow (SurfTirol2) | 135858385888693 |

## The edge of the map
The three roads out (west behind the bus, east past the mill, north past the pasture) end at a mountain gate that the snow has shut, `art/source/tirol/gates.py`. They are only scenery. For one hour they were ways out with `Exit` and `Bar` parts, then Brady said that this map needs no escape, only an ending (26 Dec 2026).

## Lessons
- **When a house changes, look at what stands beside it.** Doors that moved by a stud ended behind wood stacks. `tools/Doors.luau` looks at every way in.
- **A door's leaf needs its place too.** The bakery's wider door swung in front of the counter and shut half the shop off. `left=True` hangs it on the other post.
- **A door for people has to be 5.4 wide, not 4.5.** As soon as a house stands crooked, routes with a radius of 1.4 no longer went through 4.5. For real avatars it was tight as well.
- **Walk with characters, not only with boxes.** `tools/Rooms.luau` (a round body pushed through every room) said yes where real walkers got stuck: a trough in front of a wardrobe, a bed 1 stud from a wall. `tools/Walk.luau` finds that.
- **Two windows one over the other in one wall** made an invisible wall in the door below (church tower, painted houses). `stand()` in `pueblo/clay.py` now cuts such a wall in columns.
- **Roblox makes a precise shape out of a whole house if you let it,** and that shape can close a door. Houses carry the attribute `Model`, `Solids` leaves the mesh of that name alone.
- **Snow:** a photo with dark cracks looks like marble under a lamp. The cracks are cut out, the bumps are flatter, lamps are weaker than on dark maps. Banks and drifts along a run belong into the ground, not into models.
- **A tunnel shows the material of the ground above it** if there are fewer than nine studs of rock between them. The mountain is 55 to 59 high for that reason.

## Checked
Pictures of all nine buildings, all props and trees in Blender. **Not checked:** everything else.
