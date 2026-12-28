# Bodies keep apart, and no monster in the water

> **The water half is replaced** (Brady, 28 Dec 2026): monsters may wade, with the same small slowdown as survivors, and no water is deeper than a survivor's waist. [Rules](../../plan/PLAYTEST-RULES-2026-12-28.md)

Brady's two playtest notes of 2026-12-27. On `main` since 27 Dec, 10:06 ET, not in the shared place yet.

## What it does
- `Game/Apart`: a ball called Space on every monster keeps people about 3 studs from its middle. Off while the Skinwalker wears a face (`Game/Disguise`).
- `Game/Combat`: whoever stands against the monster and in front of it is hit, however the arm turns.
- `Cinema/Hands`, `Client/Eyes`: up close the monster looks down at the person, the survivor sees it from chest to feet.
- `Game/Shore`: walls only for monsters round all real water. A survivor who stays in water is washed ashore after about 9 seconds with heavy legs. `Client/Hud` shows the warning, `Game/Bots` keeps hunting them.
- `CinemaBuilders/Dry`: raises the ford to the Skinwalker's west gate. It has to be RUN ONCE in the shared place in Edit: `require(game.ServerStorage.CinemaBuilders:Clone().Dry)("Double")`.
- `DevTools/ShoreCheck`: shows what is dry and what is cut off on a map.

## Tested in Studio, one player and bots, 2026-12-27
| Monster | Walks into people | Blows on somebody touching him | Water |
|---|---|---|---|
| Bigfoot | stops | 7 of 7 | 56 runs, never in, 16 of them while striking |
| El Silbon | stops | 6 of 6 | 36 runs, never in |
| Skinwalker | stops at 3.6; with a borrowed face at 1.4, like a player | 13 of 13 | 42 runs, never in |
| Yeti | stops | 6 of 6 | none on the map |
| Krampus | stops | all; misses only a step further off, diagonally | none on the map |
| Wendigo | stops | 6 of 6 | none on the map |

A bot Bigfoot hunting somebody in the water stayed on the bank and hit them once they were washed ashore.

Bigfoot's ground slam right at the water: he stays on the bank, and it slowed all five bots within 18 studs. On the merged state a bot Bigfoot hunted for 3.5 minutes, killed three of six, and was in the water in 0 of 395 looks.

Turning back from a borrowed face while touching somebody: they are moved 1.1 studs and lifted 0.5 at most.

## Not done
1. Two real players at once (needs about 10 GB free, or a real playtest). Watch for jerking when the monster stands against somebody.
2. The lines about the water at phone size.
