# The Wendigo's new map: Siding Nine (26 Dec 2026)

**State: being modelled. Not in the shared place yet.** The old map stays until this one is tested. Owner: the maps' Claude (row in `CLAIMS.md`).

Story and mission: `plan/our-four/1-wendigo.md`, old build log `wendigo.md`. Northern Ontario, November 1913. A supply train stands in the snow at Siding Nine, people from the camps are lost in the blizzard. You see 40 to 60 studs.
Left out on purpose: real nations and people, ceremonies, burial-ground stories, feathers, beads, masks, drums, totems, dreamcatchers, alcohol.

## What Brady asked for
- "it should be easier for the wendigo to go around to the other side of the train" (26 Dec 2026).
- He gets into some buildings and not into others, never into the train. One can see which. Quality bar: El Silbón's village.

## Layout (map centre 12000, x east, z south, the train along x at z = 0)
- **The train doesn't move:** cook car x 36, box car x -5, store car x 91, caboose x 125. **New: the crew uncoupled the engine to ram the drift**, so engine and tender stand 16 studs further west. That leaves two gaps he can walk through (x -40 to -22 and x 56 to 73) and two free ends (about x -95 and 137). He is never more than about 45 studs from a way round.
- **People only:** station "Siding Nine", section house, trapper's cabin, two bunkhouses, water tank, all cars.
- **Open to him too:** company store (loading door), camp shanty, stable, saw mill, ice house, tunnel.
- **Edges:** loggers' camp in the north, trapper's cabin north west, wrecked cars north east, frozen pond with an ice harvest south west, log landing south, tunnel through blasted rock south east.
- **Ropes** with red rags lead from the train to each place, as before. One rope is cut and ends nowhere.
- **Film:** the strip x -35 to 30, z -135 to -8 with the rope "Camp" and `Lost11` stays open and as it was.

## Rules it is built to
Spots of one job 70+ studs apart, something to jump through, pull down or hide in every 60 to 70 studs, three start places a side with the attribute `Starts`, 14+ hides, 8+ places for firewood.

## Files
- `art/source/siding9/cars.py`: how a railway car is built. `train.py`: the cars, engine, ramp, track, wreck. More kits follow.
