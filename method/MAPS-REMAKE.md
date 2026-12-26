# Remaking the maps: what we aim for and how they are built

Brady, 26 Dec 2026: *"Most maps look kinda bad and are kinda broken in some places, do a map redesign and make it high ass quality."*
Order: Bigfoot first and completely, then El Silbón, Krampus, Wendigo, Yeti, Mothman, Chupacabra. Loch Ness is shelved. The lobby stays as it is.

## What we take from other games
Brady named two to look at: **Forsaken** for how a map plays, **Dead by Daylight** for how it looks and flows. We take principles, never layouts, characters or models.

**How it looks (Dead by Daylight)**
- Dark shapes in front of a lighter, foggy, coloured sky. That is why a place can be dark and still readable.
- One colour mood per map. Warm light is rare, so it means something: a lamp at a door says "here is something".
- Buildings sag, miss boards and have holes, so light and looks fall through them. Grass and brush stand against the walls. The path to the door is lighter than the rest.
- Inside it is dark, with one warm lamp and cold light through the gaps.

**How it plays (both)**
- 8 to 11 places per map, each with its own outline and its own light. Bare open ground between them is never wider than about 45 studs.
- Something to jump or go round every 40 to 60 studs. Strong hiding and running spots never stand next to each other, and a strong one never works twice in a row for free.
- Every building a survivor can run into has two ways out, one of them a window.
- Objectives lie in all parts of the map, out to the edges. From each one you can see the light or outline of the next place. Signposts stand where paths fork.
- Crossing the map takes the monster about 20 seconds at a run.

**Buildings a monster can get into** (Brady: some, not all): about half. An entrance for him is a wide torn hole or a big door, 7 wide and 12.5 high or more, and it looks torn or open from far away. The survivor's way out is on another side: a normal door, a window, a crawl hole. No dead-end rooms in these.

## Sizes
| What | Studs |
|---|---|
| Survivor | 5.4 high, 2 x 1.4 wide, 3.8 crouched |
| Door for people | 4.5 wide, 7.5 high |
| Crawl hole, porch to hide under | 3.9 to 4.2 high inside |
| Step | at most 1 high |
| Window or wall to jump | sill 1.4 to 4.1 high (best 2.4 to 3), opening 3 to 4 wide and 3.8 to 4.2 high, its top under 7, wall at most 2.6 thick, 4 free studs in front and a free spot behind |
| Monster's entrance | 7 wide, 12.5 high, and 12.5 of free height inside near it |

## The real place behind Bigfoot's map
Bluff Creek, northern California, 27 August 1958: a bulldozer driver finds 16-inch footprints around his machine. Before that, something had thrown a 700-pound spare tyre into a gully. A newspaper printed the driver with his plaster cast, and the name Bigfoot was born. Logging camps then had a cookhouse, bunkhouses, a filing shed for the saws, a powder house, and a landing with a spar tree, a yarder and a loader. All of that is on the map.

## How the new models are made
Programs in `art/source`, run in Blender without a window.
1. **`tools/forge.py`** finishes everything. A model is made of faces that each belong to a **surface** (`Rough` wood, `Bark`, `Tin`, `Rust`, `Paint`, `Stone`, `Rock`, `Mud`, `Green`) and have their own colour. It splits long faces, works out how open the sky is over every point, and paints that into the vertices: board by board a slightly other colour, dark corners, dirt at the foot, moss on top.
2. **In Roblox** each mesh wears a repeating material (a MaterialVariant), times the vertex colours. So a wall 60 studs long is as sharp as a chair. There is no picture per model any more.
3. **Grain follows a mesh's own X axis.** So a mesh whose boards stand up is turned on its side in the file (the digit at the end of its name: 0, 1 or 2) and turned back in Studio.
4. **Vertex colours: Roblox takes the numbers as they are.** Blender wants light values, so the export writes them differently from the pictures. Otherwise everything is far too dark.
5. **`tools/carpentry.py`** builds houses from single boards: walls with studs, holes, windows, torn openings, roofs of shakes or sheets that sag, floors, stairs, rails. It also writes down where everything else goes: the solid parts, panes, lamps, furniture, hiding places. `fork/houses.py` has the houses of Bigfoot's map.
6. **`fork/wood.py`** has the forest. Leaves near the ground are real shapes, not pictures with holes. Those flickered and smeared.
7. **`tools/surfcase.py`** brings many surfaces to Roblox in one upload: a file with one small plate each. Load the model and read the ids off its SurfaceAppearances.

## Bringing a model into Roblox
1. Export a GLB, upload it as a Model, `game:GetObjects("rbxassetid://<id>")` in Studio, then `Forge.sort(model, "PineHouses")`. Long scripts and the notes go the same way with `tools/scriptpack.py`.
2. `local f = Forge.on(b, packs, notes)`, then `f:raise("Barn", cf)` for a thing with walls and furniture, `f:lay("Fern1", cf)` for a thing that is only looked at.
3. **Water:** a ray hits it at the level you write, not 2 studs higher like the ground. It only shows where it is more than a stud deep and where its chunk has at least one cell of pure water (no ground in it). `K:terrain` empties the cells it has to.
4. **The ground:** `Forge.ground{...}` fills terrain slots 40 and up with our own surfaces. Terrain only takes base materials it knows itself: Pebble and Fabric are refused. Terrain is drawn 2 studs higher than the level you fill.
5. **Uploads (Creative Commons surfaces, our models):** Houses 101160472224401, 109473501751734, 123397112581871. Wood 119019039428443. Gear 131842012002104, 139970742156021, 136310784618463, 76243775529992, 110336743474578 (sort them in this order). The ids of the surfaces are in `Forge.luau`.

## Where the surfaces come from
Brady said yes on 26 Dec 2026 to free ones from polyhaven.com and ambientcg.com. All 19 in use are from **Poly Haven, CC0** (free for any use, no credit needed). `tools/photo.py` turns them into ours: grain along one way, their own colour partly taken out so we can dye them.

rough_wood, metasequoia_bark, pine_bark, rusty_metal_sheet, rusty_metal_04, green_metal_rust, brown_mud_rocks_01, brown_mud_03, mud_forest, dry_decay_leaves, forest_leaves_02, forrest_ground_01, wood_chips, burned_ground_01, mossy_rock, rock_face_03, river_small_rocks, gray_rocks, forest_ground_04 (each at `polyhaven.com/a/<name>`)

## Sources for the notes above
Dead by Daylight: artstation.com/artwork/ZGq8wX, the 9.3.0 patch notes. Forsaken: forsaken.wiki, forsakenhub.com/forsaken-maps. 1958: nps.gov (redwood history), mentalfloss.com and cryptomundo.com on Bluff Creek. Finding your way in the dark: "Navigation and Wayfinding in a Dark Game", gamedeveloper.com.
