# Blows that land where the arm goes
Brady, 26 Dec 2026: "if the arm lashes out to a certain distacen, it should actually hur tthem if it hits them". This is how every monster's blow works, and what to do after changing one.

## How it works
- `Shared/Swings` holds the way of the arm for every monster, read from its real animation: `{ time, shoulder, tip }`, seen from the middle of the body. `Game/Combat.reach` moves along it and hits the first person closer than `Swings.touch` (2.1 studs) to the line from shoulder to tip, if nothing stands in between.
- `strike` = seconds from the click until contact, `contact` = when that is in the animation. The animation plays `contact / strike` times as fast.
- Every blow comes with a short leap (`Swings.push`). `Config.Cryptids.X.Reach` says how far the blow gets with the leap.
- **High or low:** if the nearest person in front crouches, or stands more than a stud lower, the back bends (`SwingLow`, made from `Swing.low` in `Shared/Moves`).
- `deep = true` (El Silbón): the blow sweeps from above his head down to the ground, so going down on your knees or jumping doesn't help. The answer is to **sprint out of reach while he winds up**. `Config.Cryptids.X.Sack = { Wider, Most }` makes every body in the sack widen the sweep at the same speed (Brady, 29 Dec 2026; until then slower and longer); `Swings.path(id, low, second, sack)` gives the blow with that sack, and `Swings.turn` turns his hips, his sack and his own view by the same angle, so what hits is what is seen. (Until 26 Dec 2026 you could duck under him. Brady: "idk if el Silbon attack should be easily duckable".)

## What a blow can be told (`Shared/Swings`)
| Field | Means | Who has it |
|---|---|---|
| `both` | the other arm does the same on its side | Yeti |
| `wide` | thicker than one arm, in studs | Bigfoot 0.6, Yeti 0.4 |
| `part` | this blow gets only so much of `Reach` | Wendigo's first claw 0.75 |
| `fixed` | he leaps where he looked at the click and can't turn after somebody | Yeti |
| `slide` | seconds he goes on sliding after a miss. Being hit by it on the way counts for nothing | Yeti |
| `again` | the row `<Id>2` follows by itself after a miss. The server says so, the monster's own screen throws it | Wendigo |

`Config.Cryptids.X.Miss = { Cooldown, Slow }` is what a blow into the air costs. Left out, `Config.Kill` counts.

## After every change to a swing
1. In Edit: `require(game.ServerStorage.DevTools.ArmPath:Clone())(id, { from=, to=, every= })` prints new rows. `act = "Swing2"` for a second blow, `left = true` for the other arm, `tip = "Birch"` for a thing in the hand, `bone = "Sack3", off = Vector3` for a point on a bone. Paste them into `Shared/Swings`.
2. In a playtest `DevTools/SwingBench`: 13 cases; for El Silbón also `B.suite(id, sack, "run")` in a new round, who sprints away and who doesn't. All of them have to be right.
3. In Edit `DevTools/PoseAudit`: no limb through another, nothing under the floor. It plays our coded moves for MapAudit.
4. With `DevTools/Hand`: `H.kills(3)` for walls, and slopes by hand. Look at it as the monster, as the one who is hit, and from the side.

## Numbers
| | Wind-up | Reach | Way |
|---|---|---|---|
| Krampus | 0.28 s | 11 | narrow, from above |
| Bigfoot | 0.50 s | 11.5 | both fists together, from above: narrow and heavy. A miss costs him 1.9 s |
| Yeti | 0.40 s | 16 | he throws himself forward, both paws. The direction is fixed at the click, and he slides on for 0.6 s if nobody is there. A miss costs 2.2 s |
| Wendigo, first claw | 0.28 s | 8 | short, from its right to its left |
| Wendigo, second claw | 0.38 s | 11 | comes by itself when the first hit nobody: long, from its left to its right |
| **El Silbón** | **0.95 s**, however full the sack is | 11.5 | very wide: 126 degrees, 10 more for each body in the sack, up to 176, from his right to his left, down to the ground. **0.4 to 0.5 s to start sprinting** (measured with the old numbers) |

## Learned on the way
- The segment starts at the shoulder. For a tall monster it passes over people right in front of it. El Silbón's shoulder is 0.8 lower in the table than in the animation.
- A test that places people exactly on the level says nothing about the edge of a plaza: 0.8 studs of difference already turned a high swing into a low one.
- **"Equally hard to dodge" has to be measured.** By the sums, 0.12 s more wind-up paid for 1 stud more reach. In the bench the full sack left 0.65 s to react and the empty one 0.3. `SwingBench` takes your own cases: `B.suite("ElSilbon", 5, { { "late", { 0, 7, run = 19.5, late = 0.45, chase = true } } })`.
- **A test copy can carry an old body.** The skeleton of the sack was missing and the swing still passed every case, because the server only looks at `Shared/Swings`. Compare the bones with the shared place before you judge a picture.
- A bot keeps running and lights flares. `Hand` picks one without a flare and sends the others away.
