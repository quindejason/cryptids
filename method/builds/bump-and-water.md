# Bodies keep apart, and no monster in the water

Brady's two playtest notes of 2026-12-27. Everything is on branch `bump-and-water`, not on `main` and not in the shared place yet.

## What it does
- `Game/Apart`: a ball called Space on every monster keeps people about 3 studs from its middle. Off while the Skinwalker wears a face (`Game/Disguise`).
- `Game/Combat`: whoever stands against the monster and in front of it is hit, however the arm turns.
- `Cinema/Hands`, `Client/Eyes`: up close the monster looks down at the person, the survivor sees it from chest to feet.
- `Game/Shore`: walls only for monsters round all real water. A survivor who stays in water is washed ashore after about 9 seconds with heavy legs. `Client/Hud` shows the warning, `Game/Bots` keeps hunting them.
- `CinemaBuilders/Dry`: raises the ford to the Skinwalker's west gate. It has to be RUN ONCE in the shared place in Edit: `require(game.ServerStorage.CinemaBuilders.Dry:Clone())("Double")`.
- `DevTools/ShoreCheck`: shows what is dry and what is cut off on a map.

## Tested in Studio, one player and bots, 2026-12-27
| Monster | Walks into people | Blows on somebody touching him | Water |
|---|---|---|---|
| Bigfoot | stops | 7 of 7 | 56 runs, never in, 16 of them while striking |
| El Silbon | stops | 6 of 6 | 36 runs, never in |
| Skinwalker | not tried with the W key | 7 of 7 | 36 runs, never in |
| Yeti | stops | 6 of 6 | none on the map |
| Krampus | stops | all; misses only a step further off, diagonally | none on the map |
| Wendigo | stops | 6 of 6 | none on the map |

A bot Bigfoot hunting somebody in the water stayed on the bank and hit them once they were washed ashore.

## Not done
1. Two real players at once (needs about 10 GB free).
2. Bigfoot's ground slam right at the water; the Skinwalker walking into people with the W key.
3. The Luau check over the scripts changed on this branch.
4. Merge to `main`, then CHANGELOG, STATE, MESSAGES (hand-over with the Dry step), release both claims.
5. A newer cut of the video: Bigfoot's view was filmed again with the final camera, captions belong above the picture.
