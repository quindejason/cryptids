# Blows that land where the arm goes
Brady, 26 Dec 2026: "if the arm lashes out to a certain distacen, it should actually hur tthem if it hits them". This is how every monster's blow works, and what to do after changing one.

## How it works
- `Shared/Swings` holds the way of the arm for every monster, read from its real animation: `{ time, shoulder, tip }`, seen from the middle of the body. `Game/Combat.reach` moves along it and hits the first person closer than `Swings.touch` (2.1 studs) to the line from shoulder to tip, if nothing stands in between.
- `strike` = seconds from the click until contact, `contact` = when that is in the animation. The animation plays `contact / strike` times as fast.
- Every blow comes with a short leap (`Swings.push`). `Config.Cryptids.X.Reach` says how far the blow gets with the leap.
- **High or low:** if the nearest person in front crouches, or stands more than a stud lower, the back bends (`SwingLow`, made from `Swing.low` in `Shared/Moves`).
- `duck = true` (El Silbón): the high swing goes over whoever is on their knees when it arrives. Somebody who already crouches at the click gets the low one. So crouching works only as an answer, not as a habit.

## After every change to a swing
1. In Edit: `require(game.ServerStorage.DevTools.ArmPath:Clone())(id, { from=, to=, every= })` prints new rows. `tip = "Birch"` for a thing in the hand, `bone = "Sack3", off = Vector3` for a point on a bone. Paste them into `Shared/Swings`.
2. In a playtest `DevTools/SwingBench`: 14 cases, 17 with ducking. All of them have to be right.
3. In Edit `DevTools/PoseAudit`: no limb through another, nothing under the floor. It plays our coded moves for MapAudit.
4. With `DevTools/Hand`: `H.kills(3)` for walls, and slopes by hand. Look at it as the monster, as the one who is hit, and from the side.

## Numbers
| | Wind-up | Reach | Way |
|---|---|---|---|
| Krampus | 0.28 s | 11 | narrow, from above |
| Bigfoot, Wendigo | 0.30 s | see Config | a claw across |
| Yeti | 0.32 s | see Config | a claw across |
| **El Silbón** | **0.56 s**, twice the others | 11.5 | very wide, from his right to his left |

## Learned on the way
- The segment starts at the shoulder. For a tall monster it passes over people right in front of it. El Silbón's shoulder is 0.8 lower in the table than in the animation.
- A test that places people exactly on the level says nothing about the edge of a plaza: 0.8 studs of difference already turned a high swing into a low one.
- A bot keeps running and lights flares. `Hand` picks one without a flare and sends the others away.
