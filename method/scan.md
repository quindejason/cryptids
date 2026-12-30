# The scan before every version

Brady, 29 Dec 2026: *"Make sure all the model and prop issues i found are added to the zclipping scanner so it gets better and gets those next time and i stop finding things like that."* So every fault found while playing becomes a check here, and the check has to find that fault in the version from before the fix. A fix without its check isn't finished.

**When:** a map is scanned after every change to it, and all six and the lobby before every version. Only in a test copy, never in the shared place.

## The order (about 15 minutes for a map)
| # | Where | What | How |
|---|---|---|---|
| 1 | Edit | all map steps of the version | `CinemaBuilders/StepTwo` (or the step list of that version). A FAILED stops everything |
| 2 | Edit | loose pieces, air under things, models open from behind, solid against drawn, doors and closets blocked | `DevTools/ZScan`: `.map(workspace.Maps.X)`, `.lobby()` |
| 3 | Edit | things that go through each other and flicker | `MapQA.MapAudit` (Brady's vault) |
| 4 | Edit | can everybody get everywhere and back again | `DevTools/Reach`: `.all("X")` |
| 4b | Edit | solid blocks with nothing drawn where they stand | `DevTools/Unseen`: `.run(workspace.Maps.X)`. Without a Studio, on a saved copy: `art/source/tools/unseen.py` |
| 4c | Edit, last of the map steps | does a climb go through something that is only drawn, does it end where there is no room | `DevTools/VaultRoom`: `.run(workspace.Maps.X)`. `CinemaBuilders/Pipes` closes what it finds, `(map, true)` only looks |
| 4d | Edit | which side of a window can hit somebody who is on the sill | `DevTools/WallCheck`: `.map(workspace.Maps.X, 4)` |
| 4e | Edit | how much of a house's floor do a survivor and the monster get to, without climbing | `DevTools/Rooms`: `.run(workspace.Maps.X)`. `CinemaBuilders/ClearHouses` takes things out, before Pipes |
| 4f | Edit | a gap between two solid things that looks like a way and holds you: 0.7 to 3.4 studs wide at knee, hip or chest height | `DevTools/Gaps`: `.run(workspace.Maps.X)`. `CinemaBuilders/Gaps` moves a loose thing aside or fills the gap with something you see, before Pipes |
| 5 | Play, both bodies | does a real body get caught on something low | `DevTools/Walker`: `.run("Survivor")`, `.run("Cryptid")` |
| 6 | Play, server | what can be used through a wall, what the mission put up in the air | `ZScan.prompts()`, `ZScan.live()` |
| 7 | Play | can the monster get everywhere without a jump | `DevTools/WayCheck` |
| 8 | Play | one bot round in each role, the output without a red line | `DevTools/RoundBench` |
| 9 | Play, as the monster | every sign of a noise belongs to a sound that can be heard | `DevTools/Signs`: `S.report()`, right is 0 silent ones |
| 10 | Play, bot rounds | does somebody get away after the first hit, is he told of the last job, how fast is he really | `DevTools/Watch`: `W.count`, `W.hits`, `W.alarms`, `W.top` |

How each one is called stands at the top of its script.

## What Brady found, and the check that finds it now
| His words, 28 and 29 Dec 2026 | Check |
|---|---|
| "invisible barriers everywhere around the water", "bigfoot got trapped" | Reach TRAP, `DevTools/Unseen` |
| "my friend spawned inside of invisible barriers" | Reach START |
| the big X: "i can still clip thru this" | ZScan `through` (poles, legs, crossed trunks, frames without a body) |
| the gap in the train: "it looks u cant run through this but u can" | ZScan `through`, `CinemaBuilders/TrainGaps` |
| "super low props like edges of stairs" | Walker CAUGHT, ZScan `low` |
| "you shouldnt be able to climb up on this plane" | Reach ON |
| "cant vault fallen tree" | `DevTools/VaultMap` |
| "this thing lets me vault it", "the pipe doesnt have a hitbox" (30 Dec) | `DevTools/VaultRoom` |
| "hits only count if the player is more on the side of the window the swing came from" (30 Dec) | `DevTools/WallCheck` |
| "hella shit crowding tthe inside making moving around harder for both players and monsters" (30 Dec) | `DevTools/Rooms` |
| "i got stuck between a tree and a wall", "if its a gap u cant fit through it should be clearly way too tight" (30 Dec) | `DevTools/Gaps`; `Client/Wedge` frees whoever is caught anyway |
| "i had no way out before he got his second attack back" | Reach HELD |
| "its very hard to get out of a monsters sight and hide cuz the maps r very open" | `CinemaBuilders/SightBreaks(map, { measure = true })`: cut off within 3 s in how many of 100 runs. Over 60 on every map since 29 Dec 2026 |

## Counted on 29 Dec 2026, with all map steps of step two
| Map | Trunks, poles, legs that got a body | Too tall to climb: made smaller / stay | Ways walked: survivor + monster | Shut in |
|---|---|---|---|---|
| Bigfoot | the big X and others | see the log / 40 | 651 + 633 | two pockets on the old version, none now |
| Wendigo | 33 | 8 / 4 | 798 + 782 | none |
| Yeti | 21 | 8 / 3 | 867 + 448 | none |
| Krampus | 37 | 15 / 6 | 438 + 448 | none |
| El Silbón | 125 | none too tall | 324 + 316 | none |
| Skinwalker | 10 | 28 / 13 | 377 + 348 | none |

**Too tall on purpose:** those rocks hide somebody who stands, or are part of a cliff. **Still not climbed:** FlatRock and LogHeap (too deep to get over in one move), SnowFence (too high).

**A fix can break something too.** The step that gives trunks a body put a post into the open door of the Skinwalker's mill. Reach in Edit didn't see it, because it squeezes through narrower gaps than a real path. So after the map steps, ask the game's own pathfinder on the server for a way to every house, and only then hand over.

## The three heights
Nothing stands between them. Under 1.5 studs: everybody walks over it (`Game/Low` gives it a slope or takes its body away). 1.5 to 5.7: a survivor climbs over, the monster goes around. Higher: a wall for both.

## What is right as it is
- **Walker, "nothing near x z":** once or twice at a place is a body turning a corner. Three times or more at one spot: go and look.
- **Reach, monster, "cut off from the others" for every start and nearly the whole map as one TRAP:** its den has a step down and no way back up (El Silbón). It gets out, and it never needs to go back.
- **Reach LOST, exits of the Yeti:** the tunnels are shut until they are blasted open.
- **Walker, `Ward` and `Latrine`:** the guard around a hiding place. It keeps the monster out on purpose.
- **Reach LOST, hiding places on tower tops and under tables:** all 67 were entered and left in the game on 29 Dec 2026.
- **ZScan `through`, edges of root flares and stumps:** the drawn root is wider than its body by less than a foot. Only the trunk counts.
- **Lobby, the monsters on display as `air`, `enter`, `through`:** they stand on a plinth behind solid glass, and the Mothman hangs from the ceiling. The scan doesn't count the glass.
- **Monster on the Skinwalker's map, caught hundreds of times at the church or the school:** the light is on there and keeps it out. That is the game's rule.
- **Wendigo, Krampus, `Ward` 60 long and 26 wide:** the ring of a campfire, solid only while it burns.
- **`GetPartBoundsInBox` says nothing drawn is there:** most drawn parts have CanQuery off, so it never names them. Ask `DevTools/Unseen`.
- A finding that is right as it is gets a line in `FINE` in `ZScan`, with the reason.

- **VaultRoom `top`:** a big rock or a ledge that is lower on three sides. Somebody stands there and gets down again. Only `clip` and `tight` are faults.
- **WallCheck, "a low thing counts as a window":** a rock under a cliff or a roof with walls on both sides. It only matters to somebody behind it.

## Why the stovepipe got through (30 Dec 2026)
Every check before looked for a place where nothing stops a standing body. The stove stopped it: its lower half was solid. But a solid thing up to 5.7 studs offers "Climb over", and the pipe above it was part of the picture of the house, without a body. So a thing isn't done when it stops you at the hip: what stands on it needs a body as well.

## What it can't see
Whether something looks good, animation, sound, light, what two real players do to each other on a bad connection, and everything that only happens in the shared place. It doesn't replace a look at the map from a player's eyes.
