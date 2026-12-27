# Living maps: what moves on all six maps, and what reacts

Started 27 Dec 2026 by bradyf81's Claude (light). Brady, 27 Dec: *"make those environmental animations ... super duper high quality and clean"*. The rules behind it: [`../light-and-life.md`](../light-and-life.md).

**State, 27 Dec 08:25 ET: paused.** The week's usage is nearly spent and tonight's playtest build needs the rest (the coordinator, 08:21), so no Studio test was started. It carries on after the reset on Monday 28 Dec, 4 AM ET, with the Wendigo's map. **Everything below is written and has never run in Studio.** It is on the branch `wendigo-light`, not on `main`, because other people copy `main`'s scripts into their test places. No map has been touched. Nothing is in the shared place, nothing is published, Brady has seen none of it. My test copy already has the branch's scripts in it, and the models (six cloths with their bone lists, the egret) are made and wait to be uploaded.

## The idea
Roblox has no wind for meshes. So each player's device moves the pieces near its camera, and nothing else: no rule of the game depends on it, and nothing that moves can bump into anybody.

- **One wind for everything** (`Shared/Wind`). Gusts travel across the map as fronts, 15 studs a second, so a row of stalks bends one after the other and no two things sway in step. It runs on the server's clock: everybody sees the same gust. Each map has its own calm and its own gusts (`Wind.wear`, called from `Client/Night`); the Wendigo's map follows `Shared/Storm`, Krampus's village is nearly still. The same wind sets `workspace.GlobalWind`, so smoke and flames lean with it.
- **What a piece does is written on the piece** (`Client/Sway` reads it): tag `Life` and a few attributes. The kinds: `Hang` (a lamp: a pendulum of its own length, both ways), `Span` (hangs from a line: a string of bulbs, a guild sign), `Rag`, `Plant` (leans about its foot, shakes when somebody runs through), `Turn`, `Cloth` (a mesh with bones).
- **Weight comes from real numbers.** A pendulum swings at sqrt(g / length) with g = 35 studs (a stud is 28 cm); Roblox's own 196 makes a lamp swing like a toy. A stalk of 4 studs sways about once a second, a clump of 9 slower. Springs are worked out exactly per frame, so a slow phone can't make them run away.
- **Who makes things react:** whoever **runs** (faster than 13 studs a second, as for the ravens), survivor or monster, the same for both. Walking, creeping, standing, hiding (`Hiding`) and a monster that can't be seen (`Unseen`) never do.
- **Cost:** only within 78 studs (plants 48), the nearest 150 things, far ones every third frame, and never more than 2 ms of a frame. A map without marks costs nothing.

## The files
| File | What |
|---|---|
| `Shared/Wind` | the wind: `Wind.at(place, time)`, `Wind.dir`, `Wind.flutter`, `Wind.wear(mapId, look)` |
| `Client/Sway` | moves the marked pieces. `Sway.cost` and `Sway.moved` say what the last frame took |
| `Client/Alive` | starts it for a map; the egrets' flight (`soar`) beside the ravens |
| `Game/Roosts` | a roost may say `Kit`, `Call`, `Near` (attributes) |
| `CinemaBuilders/Life` | **edit-time, on a standing map:** marks the pieces. `Life.run("<MapId>")`, as often as you like. A recipe per map at the bottom |
| `Client/Night`, `Cinema/Blizzard` | snow comes from several emitters now. One emitter gives a phone 100 flakes a second at most and a PC 400 ([Roblox's page on particle emitters](https://create.roblox.com/docs/effects/particle-emitters)), so phones saw thinner snow. The total is what a PC showed before |
| `art/source/life/cloth.py` | gives a cloth mesh bones. In: the GLB its own prop script makes. Out: the same mesh with a skeleton |
| `art/source/life/egret.py` | the egret in the air: Body, ArmL/R, HandL/R, Legs |
| `art/source/life/egret_flight.py`, `cloth_wind.py` | the game's motion worked out in Blender, to look at frame by frame |

## Checked in Blender before Studio
Two scripts work out the motion with the same formulas as the game and render it frame by frame, so wrong signs and bad shapes show before a Studio turn is spent on them. **They are copies: change `soar` or `drape` and the script together.**
- `art/source/life/egret_flight.py`: the take-off. Seen: body nearly upright with the legs hanging, then level with the legs trailing; the wing bends at the wrist on the upstroke; both wings mirror. Picture: `art/life/egret-take-off.jpg`.
- `art/source/life/cloth_wind.py`: a cloth in a wind of your choice. Seen: prayer flags each go their own way, hang in light wind and stream in a gust; washing billows as one sheet and stays on its line; the rag hangs, and streams out in a gust. Pictures: `art/life/prayer-flags-in-wind.jpg`, `art/life/washing-and-rag-in-wind.jpg` (upper rows light wind, lower rows a gust).
- Not seen there: Roblox's own skinning, the game's light, how it reads from a player's eye height, and the cost.

## What each map gets (the recipes in `CinemaBuilders/Life`)
| Map | Moves | Reacts |
|---|---|---|
| Wendigo | dry stalks and reeds, the lanterns on the rope poles, the red rags on the ropes (with bones), smoke | plants when run through; ravens (already there) |
| Yeti | stalks, the strings of prayer flags (bones, each flag by itself), the cloth down the flag masts, the trail wands' flags, lanterns, smoke | plants |
| El Silbón | reeds, grass, maize (a row leans across only), washing on the lines (bones), garlands with their bulbs, wires, hanging lanterns, the child's swing | plants, washing when somebody runs through it, **the sleeping egrets fly off** |
| Skinwalker | dry grass, corn rows, the hanging lamps | plants, a lamp when a head brushes it |
| Krampus | stalks, garlands with bulbs, the eight guild signs (the board swings under its iron arm). The wind there is nearly still, so all of it only just moves. The mill wheel is frozen fast and stays still | plants |
| Bigfoot | ferns, saplings, brush, grass, hanging lamps | plants |

**Counted from the place file without Studio** (a dry run of the recipes over every piece's name, size and place): plants marked: Wendigo 712, Yeti 548, El Silbón 677, Skinwalker 431, Krampus 984, Bigfoot 819. Lamps that may hang: 52, 55, 6, 44, 0, 12. Cloth: 84 rags, 4 strings of flags, 16 wand flags, 6 mast cloths, 4 washing lines. 14 herons. 8 guild signs of 5 pieces each. Low ground cover left still: 133, 52, 213, 0, 166, 446, so on Bigfoot's map many low ferns stay still beside taller ones that move: look at that first there.

Left out on purpose: ground cover much wider than high (as one stiff piece it rocks like a board), lanterns that stand on something, lamps that are one mesh with their post, El Silbón's wind chimes (mission props), everything under `Props`.

## What is still to do, in this order
1. **A Studio turn** (`studio-slots.txt`). Put the branch's scripts into a closed test copy (`putsrc.py`), open it.
2. **Upload the cloth and the egret** (Open Cloud from Studio, as a Model each): `FlagSpan_Cloth0.glb`, `TrailWand_Cloth0.glb`, `FlagMast_Cloth0.glb`, `Rag_Cloth0.glb`, `Laundry_Cloth0.glb`, `LaundryB_Cloth0.glb`, `Egret.glb`. Make them again with:
   ```
   blender -b -P art/source/khangri/things.py -- <folder> FlagSpan FlagMast TrailWand
   blender -b -P art/source/siding9/things.py -- <folder> Rag
   blender -b -P art/source/pueblo/outside.py -- <folder> Laundry LaundryB
   blender -b -P art/source/life/cloth.py -- <folder>/KhangriThings.glb <folder> FlagSpan_Cloth0=flags TrailWand_Cloth0=wand FlagMast_Cloth0=mast
   blender -b -P art/source/life/cloth.py -- <folder>/SidingThings.glb <folder> Rag_Cloth0=rag
   blender -b -P art/source/life/cloth.py -- <folder>/PuebloOutside.glb <folder> Laundry_Cloth0=sheets:4.4,1.7,4.0 LaundryB_Cloth0=sheets:1.6,1.6,2.1,1.3,1.2,2.2
   blender -b -P art/source/life/egret.py -- <folder>
   ```
   Each cloth goes to `ServerStorage.LifeKit` with `Life.kit("FlagSpan", model, bones)` (and `TrailWand`, `FlagMast`, `Rag`, `Laundry`, `LaundryB`); `bones` is what `<Object>Bones.luau` returns, which `cloth.py` writes beside each GLB, so missing `Bone` objects are made from it. **Open questions to settle there:** do the `Bone` objects arrive with the upload (`LESSONS.md` says bones you add yourself may have to be created by hand, with the same names and places; `EditableMesh` can read them from the mesh), and does the mesh with bones lie exactly where the still one lay. The egret: `Life.egretKit(model)`.
3. **Per map:** `Life.run("<MapId>")` in Edit, read its answer (it says how many of each it marked and what it left), then play. Look at every kind from near, in frames: does the lamp hang from where it hangs, does anything clip, snap or float, does a plant's foot lift. Tune the numbers in the recipe. Measure a frame with and without (`Sway.cost`), at phone quality too.
4. **The Wendigo first,** with what is still open from the light pass: phone size, the small map for 3 and 4 players (`SmallMaps`), the softer green of the exit lamps, and that the fires still behave after the merge with `Game/Hearth`.
5. **The egrets need one line in El Silbón's scenario:** `require(script.Parent.Parent.Roosts)(kit)`, as the Wendigo's has. That file belongs to El Silbón's Claude: ask in `MESSAGES.md`.
6. A short clip per map for Brady. Then merge into `main`, with `CHANGELOG`, `STATE`, a note in `MESSAGES.md` for whoever rebuilds a map (run `Life.run` again after a rebuild and after `SmallMaps`), and release the claim.

## Tested, 27 Dec 2026, 14:50 ET
- **The Wendigo's map** (version 509) and **El Silbón's** (version 512) are alive in the shared place. The other four are not marked yet.
- El Silbón's: 678 plants, two washing lines of two cloths each, 2 garlands, 2 wires, 33 hanging lamps, a swing, smoke, 14 egrets. Seen in play: the sheets swing and fold, plants bend, two egrets fly off one after the other when somebody runs past and fly out over the water. No errors.
- **A plant that grows through a cloth shows at once when the cloth moves.** A banana plant stood in the Widow's washing: made smaller and moved. Look at everything within a cloth's width before a map is done.
- **Not tested:** what it costs on a phone, and the wind's direction against the lean of each lamp.
