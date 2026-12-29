# The maps less open (29 Dec 2026)

Brady, 29 Dec 2026, 15:19 ET: *"its very hard to get out of a monsters sight and hide cuz the maps r very open. Maybe not more buildings but more vision blocking obstacles that are large enough u cant vault it, as well as more vaultable obstacles that force the monster to go around and take a slightly slower path."*

**One builder for all six maps:** `CinemaBuilders/SightBreaks`, a step of `StepThree` ("<map> view"), after `RockSeats` and before the pull-downs. It takes its own pieces away first, so it can run again. Always the same result (fixed seed). Everything lies in `Scenery.SightBreaks`.

## The number
Somebody was hit and runs. From every 12 studs of open ground that one can reach on foot, with the monster on each of eight sides: how long until something hides them, if they run for the nearest cover ahead at a sprint, with a sixth more for the way round it. Hidden means that all lines from his eyes to the whole body are cut, also a little to either side: a thin trunk, reeds or scrub is no cover.

`(map, { measure = true })` only measures. In time = 3 seconds or less; "again" = a second cover within 3 seconds more.

NUMBERS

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
