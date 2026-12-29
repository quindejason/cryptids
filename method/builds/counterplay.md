# Things to pull down, the second pocket, the string of cans

Asked for and chosen by Brady, 29 Dec 2026 (why, numbers, what was left out: `plan/COUNTERPLAY.md`). Built by the counterplay Claude on `claude/project-thread-mvucl6`.
**State 29 Dec, 10:35 ET: played in copies of all six maps with everybody else's work of tonight joined in. Not in the shared place yet.** Results: "Tests".

## What is where
| Part | Server | Client | Numbers and words |
|---|---|---|---|
| Pull down, fall, smash (trees too) | `Game/Topples` | `Client/Topples` | `Config.Topples` |
| Second pocket (R, L1, thumb button): bandage, cans | `Game/Helpers` | `Client/Helpers` | `Config.Helpers` |
| Where a string can hang (the same answer for both sides) | `Shared/Span` | `Shared/Span` | top of the file |
| The line for everything you hold, old things too | | `Client/Held` | `Tip` in `Config.Stun`, `Config.Charms`, `Config.Helpers`; `Config.Carries` |
| Sliders in F2 > Balance: all of it on or off, how many helpers | | | `Shared/Balance` ("Helpers", "HelpersExtra") |

**A new thing to carry needs a line in `Config.Carries`, a new item a `Tip`.** Without one it says "Bring it to where it belongs".

## Models
- `art/source/helpers/pulldowns.py` (workshop `forge.py`): `PullShelf`, `PullCart`, `PullBoards`, `PullCrates`, `PullSledge`, `PullSnow`. The rope with the red rag is on every one: it is the sign "this comes down". Uploaded as **119167627605937**.
- `art/source/helpers/hands.py` (workshop `propkit.py`): bandage, bundle of cans, one can, three splinters. Uploaded as **104197188084739**.
- Both render without a graphics card with `CYCLES=16 python3 X.py -- OUT look`.

## Into a place, in Edit
After the scripts and **after `StepTwo`** one call does it all, a minute a map: both kits from the group's assets, then the pull-downs for every map that is there.
```lua
_G.S = {} task.spawn(function() require(game.ServerStorage.CinemaBuilders.StepThree:Clone())(_G.S) end)
return table.concat(_G.S, "\n") -- again until the last line is ALL DONE
```
Right is 12 of 12 (El Silbón's farm has few walls, 10 or more is fine there) and "Missing models: none". It takes its own pieces away first. **Again after every change to a map's houses.** `require(CinemaBuilders.PullDowns:Clone())(map, { dry = true })` only says where.

`PullDowns` finds the places by itself. It keeps out of windows, doors, snow drifts and whatever else is drawn there (it reads the models through `DevTools/PlayAudit`, because many can't be hit by a ray), and puts no shelf to a fence.

## How it keeps to the rules
- **The trap is found by looking, not by a sign:** cord and cans take the colour of the ground they hang over, no outline for him. If he stands or creeps within 15 studs the wind stirs them, very quietly.
- **One stun at a time:** falling things and flares share the 7 seconds in `Config.Stun.Immunity`.
- **Nothing gets pushed through the ground:** what fell becomes solid only when nobody is in it.
- **Nobody locked in:** whatever lies there he can smash, and survivors climb it (2.05 to 2.3 high).

## Tests
- `lune run tools/counterplay_test.luau`: the real modules in a small stand-in world, 48 of 48.
- `DevTools/CounterBench`: every piece on a real map, in a test copy. How is at the top of the file. Copies: `art/source/tools/counter_copies.sh`, on a branch that has everybody's work.

**29 Dec, 09:20 to 10:35 ET, four survivors, no script errors on any map:**

| Map | Pulled down, hit him, smashed | Strings that rang | Bandage, 6 cases |
|---|---|---|---|
| Bigfoot | 41 of 41 | 6 of 6 | 6 |
| El Silbón | 23 of 23 | 6 of 6 | 6 |
| Krampus | 26 of 26 | 6 of 6 | 6 |
| Yeti | 26 of 26 | 5 of 5 (the sixth place lies outside the map) | 6 |
| Skinwalker | 36 of 36 | 6 of 6 | 6 (once 0.7 s slow, a hitch) |
| Wendigo | 28 of 28 | 5 of 5 (the sixth is behind a rope fence) | 6 |

- **The string through his eyes:** from 18 studs a thin thread on the ground, no can to be seen; from 8 studs standing the cans are there. As Brady wanted it.
- **By hand, with real keys on the Wendigo's map:** tie, heal, pull. Changed after that: one tap pulls (it had to be held 0.2 s), the bandage is half as big in the hand (it covered the view), no other prompt while the hands are busy.
- **Phone size (iPhone 7):** button, line, highlight and prompt readable. No real phone, no controller yet.
- **Where a piece stands was looked at** in 18 of 72 places. The rules above were made from what was wrong there.

**Only people can judge:** whether the trap is fun, whether R is found in a panic, whether healing feels too strong.

**Whole rounds (29 Dec, Wendigo's map, 4 survivors, bots only):** without the new things 0 and 3 of 4 got away (335 and 360 s), with them 2 and 1 of 4 (308 and 323 s). Three of eight each time, so nothing points to the monster getting too weak. Four rounds are too few to prove it, and bots don't use everything a person would.
