# Krampus's village, remade
- **Made by, and when:** bradyf81's Claude (maps), started 2026-12-26
- **Status:** **newer on `main` since 28 Dec 2026, see `krampus-polish.md` for what changed and how to build it.** In the shared place since version 440 (26 Dec 2026, 14:36 ET), live from 492 to 556, out of the draw since. The old village is in `ServerStorage.Backup_2026-12-26_KrampusMap`, its builder also in `archive/scripts/Krampus-first-map.luau`.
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
- **(Gone since the evening of 26 Dec)** A second objective for the monsters thread: hand bells `Bell1..4` at the mill (230, 20), the east mouth of the mine (168, -212), the inn's yard (104, 126) and the high pasture (-184, -204), each a part with the models `Rope` and `Shell`. None is near the church.
- **Costumes:** three kinds stand along the lanes. Four of them, and two in the workshop, are hiding places, the others are only there to make you look twice.
- **Terrain slots 32 to 38** belong to this map (a place has slots up to 63).

## Who gets in where
**Since 28 Dec 2026 (Brady: "every entrance big enough" for the monster) he gets into every house.** Each entrance and each way between two rooms is 8.4 wide and 12.9 high. Windows stay for people: they vault, he goes round. The only place he can't follow is the low side gallery of the mine. Furniture stands clear of doors, windows and hiding places, 27 small pieces are gone.

Every house has at least two ways out. A house with a sign keeps its front door shut, because the boots stand there. The Moon house is turned by 90 degrees since that day, its boots stand on the west side.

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
| TirolHouses (28 Dec 2026, big entrances) | 100320539197393 |
| TirolHousesChurch, sorted over it into the same kit | 122984859244001 |
| (TirolHouses until then) | 83889893046546 |
| TirolThings, then B, C (gates), D, E into the same kit | 126932511729602, 78688983881383, 80672046485616, 101612526435541, 126683045295688 |
| TirolTrees (snow with holes) | 128387579572897 |
| Snow on the boughs, three pictures (`Forge.RIME`) | 122243313863921, 118807723484392, 114497520987534 |
| Pictures of snow (SurfTirol2) | 135858385888693 |
| Scripts and notes, all in one | 81526906860234 |

## New on 26 Dec, evening, for the new mission
- **Uploads to sort into `ForgeKit.TirolThings`, in this order:** 121801389742140 (`NickShrine`, `MineBelfry`, `HandApple`, `HandGinger`), 136896921486741 (`SaintFigure`), 140116823951111 (`Boots`, now empty, and `BootsGiven`, what lies in them). Their notes are in `CinemaBuilders/TirolThings`. Pictures of the markers: 92076174493204 (`art/ui/icons3.png`, already in `Shared/Art`).
- **The builder also makes** `WorkKit.HandApple`, `WorkKit.HandGinger` and `Cinema.SaintNicholas`. So build the map once after loading.
- **Gone:** `Bell1..4`, the hand bells. **Moved:** boots stand one pair a house, further from the steps. **New:** 13 shrines where ways meet, the belfry beside the mine's mouth.
- **Source:** `art/source/tirol/saint.py`.

## 28 Dec, for the playtest rules
- **He gets into every house,** by a door or a big gate of his size. Doors of people: 4.6 x 7, he does not use them. Windows to vault in most houses. Furniture: fewer and larger pieces, none in front of a door, a closet or a window.
- **56 hiding places, all of them let you out onto free ground.** `Forge:free` moves a bad spot while the map is built, `art/source/tools/Outs.luau` checks them all with a real body.
- **Lamps are weak on purpose.** Snow and white plaster take every lamp twice. At one door nine of them came together. The builder halves windows, bulbs, door and room lamps at the very end: change `0.5` there to make the whole village lighter or darker.
- **Scans:** `Outs` 0 bad, `DevTools/InTheWay` over 63 ways (nothing to move), `DevTools/Blocked` (only bounding boxes).
- Numbers of the newest build: 9,230 parts, 290 lights, 20 chests, 38 items, 36 flares, 222 trees, 13 pairs of boots.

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

- **A sheet of snow on a bough looks like cut paper from close up,** however well it is rounded. Now it is a card with a picture (`trees.py`, `rime.py`): the needles show through at the edge, there are holes, and the card is bent so that it is thick in the middle. Seen from above only, no shadow of its own.
- **Weeds are not walls.** `Solids` made 483 dry stalks solid, because one could walk through them. Its list of soft names now has "Stalk". Read the list "made solid" for plants after every build.
- **Two surfaces in one plane flicker.** `tools/flicker.py` finds them in the model files before the upload, `MapQA/MapAudit` in the place.
- **`Lighting` in the shared place has an effect of its own** (`ColorCorrection`). Test pictures with a second one on top came out far too dark.

## Checked (26 Dec 2026, in a test copy with the same scripts and models)
- `Doors`: every way in is clear. `Walk`: normal characters reached 72 of 74 hiding places, boxes and items in and round the 20 buildings. The other two are items on a table by a window, which are taken from the table's front edge.
- A body 2.2, 2.6 and 3 studs wide gets from all three dens to every mouth, every start place and all four bells. A person gets from all three start places to all 18 pairs of boots and all four bells. `Rooms`: he gets into no house that is only for people.
- Of 319 places on foot, five are 62 to 67 studs away from the nearest thing to use, all others nearer.
- Seen by day and at night.
**Not checked:** a round with the mission, bots, the film, a phone, real people. 24 spots smaller than 1.3 square studs still share a plane.
