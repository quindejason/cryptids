# The Wendigo's new map: Siding Nine (26 Dec 2026)

**State: in the shared place since version 458 (26 Dec 2026), live since 492.** Rounds played on it from both sides with bots, and the opening film watched to its end. Not yet with real people or on a phone. The map before it: `ServerStorage.Backup_2026-12-26_WendigoMap3`, or version 455. Owner: the maps' Claude.

Story and mission: `plan/our-four/1-wendigo.md`, old build log `wendigo.md`. Northern Ontario, November 1913. A supply train stands in the snow at Siding Nine, people from the camps are lost in the blizzard. You see 40 to 60 studs.
Left out on purpose: real nations and people, ceremonies, burial-ground stories, feathers, beads, masks, drums, totems, dreamcatchers, alcohol.

## What Brady asked for
- "it should be easier for the wendigo to go around to the other side of the train" (26 Dec 2026).
- He gets into some buildings and not into others, never into the train. One can see which. Quality bar: El Silbón's village ("Way better").

## Layout (map centre 12000, x east, z south, the train along x at z = 0)
- **The cars you walk into stand where they always stood:** cook car x 36, box car x -5, store car x 91, caboose x 125. **New: engine and tender are uncoupled and stand 16 studs further west**, they were to ram the drift. That makes two gaps (x -44 to -22 and x 56 to 73) and two free ends (x -100 and x 145).
- **His way from one side to the other**, measured with the route finder: cook car 95 studs, box car 49, engine 56, caboose 57.
- **Open to him** (attribute `Monster`, his ways in are `Points.Mouths`): company store, camp shanty, stable, saw mill, ice house, and the tunnel.
- **People only:** station, section house, cookery, trapper's cabin, two bunkhouses, water tank, all cars, the wrecked cars, the low passage out of the tunnel.
- **Edges:** loggers' camp in the north, trapper's cabin north west, wrecked cars north east, frozen pond with an ice harvest south west, log landing south, tunnel through blasted rock south east.
- **Ropes** with red rags lead from the train to each place. One is cut and ends nowhere. Signposts at the forks read from both sides.
- **Kept for the film:** the strip x -35 to 30, z -135 to -8 with the rope "Camp" and `Lost11`, the cook car unchanged.

## Changed for the new mission (26 Dec 2026, evening)
`CinemaBuilders/WendigoTasks` does all of it, called at the end of `CinemaBuilders/Wendigo`, or alone on the standing map. Why it stands where it stands: `method/map-strategy-check.md`.
- **Seven signal fires** `Props.Signal1..7` (attribute `Rope`), a tepee of split logs as high as a person with a gap for the kindling, 10 studs and more from every piece of rope. Model `SignalFire`: `art/source/siding9/signal.py`, asset 109023233676071, kit `ForgeKit.SidingSignal`, notes `SidingSignal`. **The four burning baskets `Fire1..4` are gone.**
- **The handcar stands at x 232** as `Props.Cart` (it was at 163). The line goes on through a cutting in the eastern hill to x 297.
- `Props.CoalPlace`, `CartPlace`, `ExitTrain`, `ExitCart`, `StepLamp`, `Points.Shelters.<House>` (where the lost wait).
- `ReplicatedStorage.WorkKit.HandLog`: the mesh of `ServerStorage.ArtKit.ItemFirewood`, 1.35 times as big, middle at the grip.
- The torch: `art/source/timber/charms.py`, asset 138457205448708, put away by `CinemaBuilders/CharmKit`.

## The two halves for small lobbies (26 Dec 2026, night)
With 3 or 4 players only the north or the south of the map is open, they take turns (`Game/Fit`, `method/map-strategy-check.md`, "A smaller map for a small lobby"). The line with the engine and the handcar is in both. The rest lies behind a snowdrift 19 studs high: `SnowBank1`, `SnowBank2`, 46 wide, about 2,760 triangles each, 17 pieces per half, one stands every 32 studs so that each covers its neighbour's ends. `art/source/siding9/bank.py`, asset **75589496392398**, kit `ForgeKit.SidingBank`, notes `SidingBank`. Then `require(CinemaBuilders:Clone().SmallMaps)("Wendigo")`.
| Open | North | South | Whole map |
|---|---|---|---|
| Signal fires | 4 | 4 | 7 |
| Hiding places | 22 | 17 | 33 |
| Places to search | 7 | 5 | 10 |
| Birches to push over | 7 | 11 | 16 |
| Starts of the survivors, his | 2, with 2 of his | 2, with 1 of his | 3 and 3 |

## For the scripts
- Unchanged: `Props.Lost1..16` (Kind, Muffle, Mound, Dug), `Props.Safe`, `Props.Fire1..4`, `Props.Whistle`, `Points.Ropes.<Name>`, `Hide`, `Box`, `Topple` with the attributes every map has.
- **Moved with the engine:** `Whistle`, `Boiler`, `Pump`, `Brake1..3`, `Crew1..3`.
- **New:** `Points.Wood` (11 places far apart beside cut wood), `SurvivorSpawnsB`, `SurvivorSpawnsC`, `CryptidSpawn2`, `CryptidSpawn3`, each group with the attribute `Starts` (which starts of his go with it, 196 to 480 studs apart).
- **Gone:** the pieces `StoreDoor` and `BrakeWheel`. No script asks for them.
- 33 places to hide, 10 to search, 70 items, 46 flares, 16 dead birches to push over, 152 lights, 12,450 parts.

## Building it
1. Scripts from `scripts/ServerStorage/CinemaBuilders/`: `Wendigo`, `Forge`, `Solids`, `MapKit` and the notes `SidingHouses`, `SidingThings`, `SidingTrain`, `SidingTrees`. (The notes of the kits below that other maps brought are in the same folder.) All of them in one upload: **81462272725755**.
2. Models into `ServerStorage.ForgeKit` with `Forge.sort(model, kit)`, in this order. Each needs `game:GetObjects("rbxassetid://<id>")[1]` first:

| Kit | Uploads |
|---|---|
| SidingHouses (12 pieces) | 119926870331094, 116396869421871, 83680830367963, 139911888968840 |
| SidingTrain (11) | 86139159224426 |
| SidingThings (67) | 125757876789854, 87017365891407, 90535644467199 |
| SidingTrees (22) | 135770175337618 |
| Already there from the other maps | TirolThings, TirolTrees, PuebloOutside, PuebloGoods, PineGear, PineWood |

3. Copy `Maps.Wendigo` into `ServerStorage` as a backup: the builder throws the old one away.
4. `require(CinemaBuilders.Wendigo)(Vector3.new(12000, 0, 0))`, about 4 seconds plus the ground. It answers with the counts above and "Missing models: ." when nothing is missing.
5. The look at night is the row that is already in `Client/Night`.

## How it is made
`art/source/siding9/`, finished with `tools/forge.py`:
- `cars.py`: how a railway car is built, and the helpers for snow quilts and icicles (`quilt`, `lie`, `icicles`). `train.py`: cars, engine, tender, ramp, track, hand car, wreck.
- `frost.py`: houses in deep snow. Walls of boards or round logs with clay between them, gable and hipped roofs under snow. `houses.py`: the 12 houses and the table `ROOMS` with their furniture. A change of furniture needs no upload, only new notes.
- `things.py`: 67 pieces, from stoves and bunks to rope posts, sleighs, the tunnel's frames, log and board heaps.
- `birches.py`: 13 kinds of bare birches and dead trees with boughs like antlers, black spruce, jack pine, alder, reeds.

## Checked (26 Dec 2026, in the test copy)
- `Doors`: one remark, a tree 6 studs in front of a window of the section house. `Rooms`: he fits into the five buildings that are his.
- `Walk`: people reached every place to hide and search and every item in and round the 12 buildings, except one item in the store in the last run: that walker got stuck at a fallen birch on his way. Three others then jumped the same trunk without trouble, and the item was reached in the run before. One of his size reached every mouth and middle. After that only the fallen trunks were laid along the slope, nobody has walked the map since.
- `Routes`: 169 places, one without an exact way (an item in the fisher's hut, reachable 1.5 studs beside it).
- `MapAudit` over the whole map: 174 places that could flicker. The big ones are fixed. On the seven groups of buildings that had them 18 are left, the largest 1.9 square studs. Not fixed: spruces of one kind have 0.6 square studs of bough in bough.
- Looked at by night: cook car, camp, shanty, store, trapper's cabin, stable, section house, tunnel, water tank, pond, signs.
**Not checked:** a phone, real people.

## Lessons
- **The route finder wants about 3.5 studs more height than `AgentHeight` says.** His doors are 12.9 to 14.2 high: an agent 13.1 high stays outside all of them, one of 8.5 gets into all. **The game is fine:** his `Hull` there is 6.4 high, so `Game/Bots` asks for 8.3. The 13.1 came from the body in my test copy.
- **A film can ask for models by name.** His looked for models called Birch4 and Spruce, and here trees are loose meshes; it also showed the invisible block in `Lost11.Mound`. The monsters' Claude fixed the film. Before a map is handed over, read `Cinema/Films/<Name>.luau` for every name it uses.
- **It also thinks in steps of 4 studs.** The stable's gate, 9 wide with its middle on a multiple of 4, was shut for a radius of 2.45. Moved by 2 studs it was open. So put the middle of a wide gate at 4 times something plus 2, and don't turn a house by 45 degrees: its roof then shuts everything below.
- **A second wall inside a log wall flickers** between the logs. Log walls carry only an invisible block now.
- **Two windows one over the other in one wall** filled each other in (section house). `carpentry.wall` cuts such a wall in columns now, as `pueblo/clay.py` already did.
- **Two kits with a piece of the same name:** the notes of the first one counted, so the signposts had no words. `Forge` looks for "Kit/Piece" first now.
- **Long things on a slope** lie with one end in the air. `lying()` in the builder tilts trunks with the ground.

## Changed after Brady's playtest (28 Dec 2026)
- **The train is shut.** Nobody gets into a car, except where the way out needs it. Everybody starts beside the train, away from every task (`CinemaBuilders/SidingStart`, takes `workspace.Maps.Wendigo`).
- **Tasks at the edges:** the ones found answer a call from the right direction, but nothing on the map is marked before you have seen it. Numbers in `Game/Anywhere` and the Wendigo's `Scenario`: 1.35 lost people and 0.83 signal fires for each survivor, at most 8 and 6, one spare of each.
- **Found people walk to the nearest house** and its windows light up. Before they walked to the train.
- **He gets in everywhere now.** Every door at least 7.4 high and 4 wide lets him in: he bends down under it (`Config.Stoop = 6.8`, `Game/Actors` `stoops`, `Client/Motion` `Motion:roof`). The old list of "people only" houses is no longer true.
- Bunk beds, closets, the chest and the trapper's door were blocked by other furniture and are free. `DevTools/Blocked` finds such places on every map.
- **The film:** 60.6 s, was 67.8. The conductor lifts his lantern and says nothing (none of his lines are left in the game), the walk home along the rope is out, because the ones you find don't do that any more.
- Seen in play: starts, calls, houses, both endings, Hunger and the howl from his eyes, the pine torch. Not seen: two or seven real people, a phone.
