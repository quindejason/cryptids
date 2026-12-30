# The maps less open (29 Dec 2026)

Brady, 29 Dec 2026, 15:19 ET: *"its very hard to get out of a monsters sight and hide cuz the maps r very open. Maybe not more buildings but more vision blocking obstacles that are large enough u cant vault it, as well as more vaultable obstacles that force the monster to go around and take a slightly slower path."*

**One builder for all six maps:** `CinemaBuilders/SightBreaks`, a step of `StepThree` ("<map> view"), after `RockSeats` and before the pull-downs. It takes its own pieces away first, so it can run again. Always the same result (fixed seed). Everything lies in `Scenery.SightBreaks`.

## The number
Somebody was hit and runs. From every 12 studs of open ground that one can reach on foot, with the monster on each of eight sides: how long until something hides them, if they run for the nearest cover ahead at a sprint, with a sixth more for the way round it. Hidden means that all lines from his eyes to the whole body are cut, also a little to either side: a thin trunk, reeds or scrub is no cover.

`(map, { measure = true })` only measures. In time = 3 seconds or less; "again" = a second cover within 3 seconds more.

| Map | in time before | after | again before | after | seconds to cover before | after | longer than 4.5 s before | after | large | rows | parts |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Skinwalker | 26 | 62 | 18 | 57 | 4.2 | 2.8 | 47 | 17 | 54 | 30 | 598 |
| El Silbon | 45 | 69 | 38 | 63 | 3.5 | 2.6 | 32 | 12 | 20 | 15 | 302 |
| Wendigo | 50 | 63 | 41 | 58 | 3.2 | 2.7 | 16 | 8 | 21 | 9 | 491 |
| Bigfoot | 50 | 72 | 41 | 67 | 3.2 | 2.5 | 16 | 5 | 44 | 23 | 299 |
| Krampus | 66 | 78 | 61 | 76 | 2.7 | 2.3 | 6 | 3 | 25 | 10 | 172 |
| Yeti | 67 | 81 | 63 | 79 | 2.7 | 2.3 | 7 | 2 | 15 | 9 | 96 |

All columns up to "longer" are out of 100 runs, except the two with seconds.

It is a number about the map, not about players: it says that cover is there, not that somebody gets away.

## What it places
1. **Large, can't be climbed:** pairs of rocks, log decks, stacked boards, roots of a fallen giant, maize and corn in blocks, ice towers, the foot of a cliff. Always at the spot where the most of those runs find nothing, the long side across the way they run. Only pieces of kits the map already has, in the colours the map gave them. No uploads.
2. **A row to climb over in front of it** (fence, wall, one long log, wood pile): somebody goes over and is behind the large thing, he has to go round. Never longer than 26 studs, because from its end he reaches both sides: nobody can stay there and hop over it for ever.
3. Then it measures again, twice, and fills what is still bare.

## What stays free
Work, exits, starts, hiding places, chests, item places, doors, roads and paths, ice and water, the places of the films and closings (`CinemaBuilders/FilmSpots`, written by `tools/film_spots.py`; run it again after a film moves), the edges of the small maps, the railway, the rope bridges. Around every piece 5.4 studs are free, so that a monster 5 wide gets by.

## Limits, on purpose
- Main squares, wide roads and the ground round the tasks stay open: the monster needs something too. That is why no map comes to 100.
- The new things are cover, not hiding places: nobody can press a key there.

## Trying it
In a test copy, in Edit: `StepThree`, then `DevTools/CoverCheck`: it walks the map with `DevTools/Reach` with the pieces and without them and names only what is new (nothing may be LOST, TRAP or HELD). In Play: `DevTools/Walker`, paths between 60 pairs of places with the folder and without it (as many found, not longer), whole bot rounds.

**What was tried, 29 Dec 2026:** CoverCheck on all six full maps, nothing new LOST or TRAP. On Bigfoot's the pocket at -309, 76 became narrow, so it is in `NEVER` now. The few new HELD lines on the Yeti's and the Skinwalker's map lie 30 studs and more from any new piece. Paths on the Skinwalker's map 50 of 60 with and without, on the Wendigo's 59 of 60 with and without, 0.2 to 0.4 % longer. One whole round of bots on each of these two, no script errors, one survivor away each time. Bigfoot's small map: one bush near the bank, nothing solid.
**Not tried:** real players, a real phone's frame rate, the Wendigo's small map (the copy had no SidingBank kit), rounds on the other four maps by this thread.

## 30 Dec 2026: El Silbón's map worked out piece by piece, and cover tall enough for his camera
Brady, 01:44 ET, after playing 759: "maps are still to oopen ... its so hard to lose him once hes on u", also on the way to the last task.
- **Why nobody lost him:** (1) A monster is seen from 15 studs behind and, for him, 9.8 studs up (12 looking down a little). Over a log deck 5.6 tall he goes on seeing whoever ran behind it. (2) The flooded north, the islands and the east had almost no cover: the search never builds in water. (3) One corner is not enough: 2.5 s unseen at his 16.7 needs a second piece behind the first.
- **Rule for every map: cover reaches 9 studs and more over the ground.** Check it with a bright block 5 studs tall behind the piece, seen from 11 studs up.
- **How:** `CinemaBuilders/SightList` names every piece (kind, x, z, degrees), found with `tools/chase`. `SightBreaks` lays a list as it is and names what had no room; maps without a list are searched as before. Kinds: `NAMED` in `SightBreaks` (log jams, reeds in two tiers that one wades through, maize, washing).
- **Simulated chases** (35 studs ahead, full sprint, he always knows the way; not real players): a random way loses him 32 > 44 %, caught 52 > 42 %, some way out exists 90 > 99 %; near the last tasks 36 > 50 % and 56 > 44 %.
- **Numbers of his that were tried in the same way** (still at eye level, so only as a comparison): his speed 16.7 > 15.5 gave 4 points, a longer sprint nothing, `Config.Chase.Lose` 2.5 > 2.0 gave 6. Nothing changed, Brady decides.
- **Rooms:** `CinemaBuilders/ClearSilbon`: 41 things out, 6 to the wall. No passage under 3.4 studs is left in his houses (measured from the parts). Hiding places, chests and tasks untouched. What went is in `ServerStorage.Backup_2026-12-30_Rooms`.
- **Order:** `ClearSilbon`, `SightBreaks`, then `Pipes` if it is there. `SightBreaks` takes its old pieces away itself.
