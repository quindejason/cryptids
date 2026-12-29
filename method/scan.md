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
| 5 | Play, both bodies | does a real body get caught on something low | `DevTools/Walker`: `.run("Survivor")`, `.run("Cryptid")` |
| 6 | Play, server | what can be used through a wall, what the mission put up in the air | `ZScan.prompts()`, `ZScan.live()` |
| 7 | Play | can the monster get everywhere without a jump | `DevTools/WayCheck` |
| 8 | Play | one bot round in each role, the output without a red line | `DevTools/RoundBench` |

How each one is called stands at the top of its script.

## What Brady found, and the check that finds it now
| His words, 28 and 29 Dec 2026 | Check |
|---|---|
| "invisible barriers everywhere around the water", "bigfoot got trapped" | Reach TRAP |
| "my friend spawned inside of invisible barriers" | Reach START |
| the big X: "i can still clip thru this" | ZScan `through` (poles, legs, crossed trunks, frames without a body) |
| the gap in the train: "it looks u cant run through this but u can" | ZScan `through`, `CinemaBuilders/TrainGaps` |
| "super low props like edges of stairs" | Walker CAUGHT, ZScan `low` |
| "you shouldnt be able to climb up on this plane" | Reach ON |
| "cant vault fallen tree" | `DevTools/VaultMap` |
| "i had no way out before he got his second attack back" | Reach HELD |

## The three heights
Nothing stands between them. Under 1.5 studs: everybody walks over it (`Game/Low` gives it a slope or takes its body away). 1.5 to 5.7: a survivor climbs over, the monster goes around. Higher: a wall for both.

## What is right as it is
- **Walker, "nothing, a wall":** a start point of the walk that is itself inside a small room or in the air. Look only at names.
- **Walker, `Ward` and `Latrine`:** the guard around a hiding place. It keeps the monster out on purpose.
- **Reach LOST, hiding places on tower tops and under tables:** all 67 were entered and left in the game on 29 Dec 2026.
- **ZScan `through`, edges of root flares and stumps:** the drawn root is wider than its body by less than a foot. Only the trunk counts.
- A finding that is right as it is gets a line in `FINE` in `ZScan`, with the reason.

## What it can't see
Whether something looks good, animation, sound, light, what two real players do to each other on a bad connection, and everything that only happens in the shared place. It doesn't replace a look at the map from a player's eyes.
