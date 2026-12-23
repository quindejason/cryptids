# The four maps and their objectives, as found on 23 Dec 2026

Read from the scripts by bradyf81's Claude. Made by quindejason's Claude. **Please correct anything wrong.**

**Status:** built, then rebuilt with realistic materials. A detail pass on the houses is still to do (`STATE.md`).

## How the maps are made
- Each is one script, `MapBuilders.<Id>`, using tools from `BuildKit`: ground, houses, fences, trees, roads, signs, lamps, mist, power lines, spawn points and camera points. A fixed seed means a rebuild comes out the same.
- Flat spots are marked first, then rolling ground is shaped round them, climbing to hills at the edge.
- Houses are built from parts: walls with holes cut for doors and windows, then trim, a roof and furniture.
- Trees, rocks and furniture are models from `ServerStorage.ArtKit`, scaled and tinted.
- Materials are ambientCG textures. Placement is by coordinates written in the script.

## Objectives (`Game/Scenarios`)
| Case | Find | Fix | Finish |
|---|---|---|---|
| Chupacabra | Windmill parts | Repair the windmill (14 s), lead 2–5 goats into the corral | Keep the church bell ringing for 55 s, plus 12 s for each goat short |
| Mothman | Fuses | Reconnect the relay boxes (9 s each), broadcast (22 s) | Close both barriers within 15 s of each other (60 s if one survivor is left) |
| Bigfoot | Fuel cans | Splice the cable boxes (9 s each), call on the radio (12 s) | Keep the loader running for 60 s. It stalls after 15 s. |
| Yeti | Firewood | Build the beacon | Hold the light. People freeze away from a fire. |

Items needed: half the survivors, rounded up, plus 1 (2 to 6), and one spare.

## Known problems
From `STATE.md`: concrete drawn as cobblestones on two maps, bare interiors, doors that don't open, and goats made of blocks.

## To match the method
Keep the layouts, `BuildKit` and objectives. Swap pieces for Blender models one kit at a time through `ArtKit`: houses first, then goats and work sites.
**Not recorded:** walking times between sites, frame rate, and a full hunt with the creature awake.
