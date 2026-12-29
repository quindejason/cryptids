# Things to pull down, the second pocket, the string of cans

Asked for and chosen by Brady, 29 Dec 2026 (why, numbers, what was left out: `plan/COUNTERPLAY.md`). Built by the counterplay Claude on `claude/project-thread-mvucl6`.
**State 29 Dec, 03:45 ET: all written, 48 rules played without Studio, not yet run in the game.** What is in this page gets a "seen" when somebody saw it.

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
1. Insert 119167627605937, `Forge.sort(model, "PullKit")`, delete the model.
2. Insert 104197188084739, `require(CinemaBuilders.HelperKit:Clone())(model)`, delete the model.
3. For each map `require(CinemaBuilders.PullDowns:Clone())(workspace.Maps.<Name>)`. First with `{ dry = true }`: it lists the places. It takes its own pieces away before it puts new ones. **Again after every change to a map's houses.**

## How it keeps to the rules
- **The trap is found by looking, not by a sign:** cord and cans take the colour of the ground they hang over, no outline for him. If he stands or creeps within 15 studs the wind stirs them, very quietly.
- **One stun at a time:** falling things and flares share the 7 seconds in `Config.Stun.Immunity`.
- **Nothing gets pushed through the ground:** what fell becomes solid only when nobody is in it.
- **Nobody locked in:** whatever lies there he can smash, and survivors climb it (2.05 to 2.3 high).

## Tests
- `lune run tools/counterplay_test.luau`: the real modules in a small stand-in world.
- `DevTools/CounterBench`: every piece on a real map, in a test copy. How is at the top of the file.

## Where it stands, 29 Dec 2026, 03:48 ET
Belongs into the next version (Brady, 03:45 ET: "all this new stuff needs to be in"). Waits for its window in Studio, nothing of it is on `main` or in the shared place yet.
**Next, in this order**
1. Test copies are made from branch `step3` (everybody's work joined), not from this one: check it out, then `art/source/tools/counter_copies.sh`. Fixes go on this branch. In every copy first the edit steps of step 2: `PropMends`, `Limbs`, `MoreHides`, on the Wendigo's `TrainGaps`, for the Skinwalker the haired body (`MESSAGES.md`, 29 Dec, 06:00), then ours.
2. Open one copy, put both models in and run the three steps under "Into a place". Look at every spot, from both sides, then MapAudit.
3. `CounterBench`: `say`, `pulls`, `pulls dodge`, `cans 8`, `bandage`, `leave`, on all six maps.
4. Pictures of a hanging string through the monster's eyes: at a run, walking, standing. Hard to notice in a chase, to be found by somebody who takes their time.
5. All sizes of screen: highlights, the line for what you hold (`Client/Held`), the bar while your hands are busy. The middle at 65 % height belongs to `Client/Teach`.
6. `R.versus(list, "Helpers", { 0, 1 }, times, 2 / 4 / 7)`: with and without it. He should win 50 to 60 of 100. If he drops, fewer helpers first.
7. Pull request, `MESSAGES.md` to "Perfect Cryptids", `Lessons.Live.Bandage` and `.Cans` on and a word to the teaching thread, then `GAME_GUIDE.md`, `STATE.md`, `CHANGELOG.md`, the claim.

**Only people can judge:** whether the trap is fun, whether R is found in a panic, whether healing feels too strong.
