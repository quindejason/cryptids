# Gaps that look like a way and hold you

Brady, 30 Dec 2026: "i got stuck between a tree and a wall ... if it looks like u can fit through u should be able to fit throgh, if its a gap u cant fit through it should be clearly way too tight, not that we should even have any gaps like that reealistically besides windows".

## Into a place in a few seconds: the list
The builder looks for a way for each gap, and that takes long (Bigfoot 30 minutes with two other Studios running). So its result is written down, piece by piece, in `CinemaBuilders/Gaps<map>`:

`return require(ServerStorage.CinemaBuilders.GapsList:Clone())(workspace.Maps.ElSilbon)` (while editing, seconds, one map each)

It answers with counts and **names each piece it did not find** (moved or gone since the copy of 30 Dec 15:14; the copies of Bigfoot, Krampus, Yeti and Wendigo are of 03:00 to 03:40, before the emptier houses went live). Those stay where they are. More than a handful not found: run the builder on that map instead. Expected: El Silbón 382 moved, 28 out, 70 bodies gone, 8 plug pieces; Skinwalker 115, 0, 1, 5; Bigfoot 382, 0, 0, 16; Krampus 363, 0, 0, 72; Yeti 133, 0, 0, 8; Wendigo: count the lines of its list. **GapsList itself has not been run in Studio yet.**

A new list from two saved copies: `python method/tools/gaps_moves.py before.rbxlx after.rbxlx Krampus out.json`, then from the repo's folder `python method/tools/gaps_data.py out.json`.

## How to run the builder (while editing, each map on its own ground)
1. `require(ServerStorage.DevTools.Gaps:Clone()).run(workspace.Maps.X)`: a few seconds, text. A gap is 1.2 to 3.0 studs wide at knee, hip or chest height, between two different things.
2. `task.spawn` around `require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.X)`: 1 to 30 minutes. Put the text it returns into an attribute and read that. With `true` as second argument it puts everything back.
   Order: after `SightBreaks` and `ClearHouses`, before `Pipes` (Pipes measures what stands).
3. Compare before and after: `DevTools/Rooms`, `DevTools/WallCheck.map(map, 4)`, then `CinemaBuilders/Pipes(map, true)`: WINDOWS LOST has to be 0.

A map without its terrain gives far too few gaps and 0 % in Rooms: look whether the ground is there first.

## Rules in the builder
- Moves the loose thing up to 5 studs, the shortest way first, no nearer to a task, chest or hiding place than it was, never through a wall. What stands on it goes along. A table with its chairs is one thing.
- Never moves houses, fences, walls, hearths, stoves, vaultables, or what a film plays on (`STAY`, `FilmSpots`).
- Small clutter in a full room goes (`OUT`), kept in `ServerStorage.Backup_2026-12-30_Gaps`. Outdoors it fills a gap with something of that map. No unseen walls.
- Two rocks may lean on each other. Banana leaves have no body any more: 70 bodies as thin as a finger on El Silbón's map held people, and nobody could see them.

## State
| Map | Found | Left | Run |
|---|---|---|---|
| El Silbón | 97 | 39 | in a copy, list written: 17 windows before and after, rooms as before |
| Skinwalker | 94 | 61 | in a copy, list written: 20 windows before and after; the monster gets into the mill now (11 % of its floor before, 38 % after): an unseen post stood in its open door |
| Bigfoot | 175 | 79, 26 of them at the edge | in a copy, list written: 8 windows before and after, rooms as before (67 / 62 %) but the fuel shed, which got tighter: its drums are taken off the list |
| Krampus | 161 | 113 | in a copy, list written: 17 windows before and after, rooms as before (64 / 56 %) |
| Yeti | 56 | 39 | in a copy, list written: 5 windows before and after, rooms as before (62 / 50 %) |
| Wendigo | 129 | 80 | in a copy, list written: 6 windows before and after, rooms as before (67 / 66 %) |

What is left is mostly indoors, beside closets, stoves and beds that don't move, and round the trucks of the landslides.

`Client/Wedge` is the net under it: who pushes one way and the other for 0.9 seconds and doesn't move is put back to where they walked a moment ago. Survivors and players who are the monster. **Not run in Studio yet.**

## Next (paused 30 Dec 17:10 ET for usage, everything is on branch `gaps`)
1. `GapsList` on a fresh copy of the newest place, map by map: read NOT FOUND, count the windows (`#WallCheck.windows(map, 4)`: 17, 20, 8, 17, 5, 6 for El Silbon, Skinwalker, Bigfoot, Krampus, Yeti, Wendigo) and look at pictures. Many not found: run the builder on that map, it needs one to four minutes (Bigfoot longer).
2. Pictures of the final state: only one row of rocks and one well were looked at. Look at each map's outdoor moves, above all the pieces that were put there (`Scenery.GapPlugs`), 72 of them on Krampus's map.
3. `Client/Wedge` in a Play: walk into a corner and push both ways, as a survivor and as the monster. It moves the player, so check that it never fires in a kill, a vault or a hiding place.
4. Then into the next version. Nothing of this is in the shared place, and nobody has walked these maps since.
