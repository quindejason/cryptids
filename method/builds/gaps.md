# Gaps that look like a way and hold you

Brady, 30 Dec 2026: "i got stuck between a tree and a wall ... if it looks like u can fit through u should be able to fit throgh, if its a gap u cant fit through it should be clearly way too tight, not that we should even have any gaps like that reealistically besides windows".

## How to run it (while editing, each map on its own ground)
1. `require(ServerStorage.DevTools.Gaps:Clone()).run(workspace.Maps.X)`: a few seconds, text. A gap is 1.2 to 3.0 studs wide at knee, hip or chest height, between two different things.
2. `task.spawn` around `require(ServerStorage.CinemaBuilders.Gaps:Clone())(workspace.Maps.X)`: 30 to 100 seconds. Put the text it returns into an attribute and read that. With `true` as second argument it puts everything back.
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
| El Silbón | 97 | 43 | in a copy: 17 windows before and after, rooms as before |
| Skinwalker | 94 | 62 | in a copy: 20 windows before and after; the monster gets into the mill now (11 % of its floor before, 38 % after): an unseen post stood in its open door |
| Bigfoot, Krampus, Yeti, Wendigo | not counted with ground | | not run |

What is left is mostly indoors, beside closets, stoves and beds that don't move, and round the trucks of the landslides.

`Client/Wedge` is the net under it: who pushes one way and the other for 0.9 seconds and doesn't move is put back to where they walked a moment ago. Survivors and players who are the monster. **Not run in Studio yet.**

## Next
Trees with branches could not move until 15:42 ET (`FIXED` had "Limbs" in it): run El Silbón and the Skinwalker once more with that, then the other four, look at pictures, try Wedge in a Play, then hand over to whoever puts the next version together. Nothing of this is in the shared place.
