# Things to pull down and smash, the bandage (and the string of cans, asleep)

Asked for by Brady, 29 Dec 2026 (why, numbers, what was left out: `plan/COUNTERPLAY.md`). Built by the counterplay Claude on `claude/project-thread-mvucl6`.
**Second version, 29 Dec afternoon.** Brady, 13:36 ET: *"it needs to be easier to do as u run by, like they should get highlighted when ur running towards them and have sum time to plan to pull them down [...] the smash needs to look clean and be integrated well. Keep them but make it clear to the survivor what is and isn't a pulldown and have enough of them that they actually get used"*. 13:43 ET: **the only items are flares and bandages.** 14:17 ET: *"make sure players can hold 2 bandages, 2 flares, 1 flare 1 bandage"*. The six monster items and the cans are asleep, nothing of them is deleted: `Config.Charms.On = 1` and `Config.Helpers.Strings` wake them.

## Where it stands, 29 Dec 2026, 15:20 ET: paused, in the next update
Brady, 15:12 ET: *"we can do pull downs in the next update but if we do that remove the pushing over trees thats in the game rn. And make sure its not in the tutorial."*
- **`Config.Topples.On = 0`:** nothing can be pulled down or pushed over, nothing of it stands on a map in a round, and the lessons and tips don't speak of it. 0.5 = only the trees, 1 = everything.
- **Flares, the bandage and the two places are not touched by it.** They go into the version of tonight.
- **Written and right outside Studio (66 rules, `lune run tools/counterplay_test.luau`):** all of the pull-downs below. **Never run in Studio:** `PullDowns` and `PullBits` on the maps, the red edge and the sign, the fall, the six smashes, the chases.
- **To go on:** `counter_copies.sh` makes copies with the switch on. In each, while editing, `StepThree`, and read how far apart they stand. Then, in a round, `CounterBench`: "pulls", "pulls dodge", "chase 10 8", "chase 15 8", "chase 20 8", "chase 30 8", each also with "none" to compare. Look at every smash from the side and through the monster's eyes, and at a phone size.
- **Then a clip of a chase from both sides goes to Brady, before it goes in.** After their yes: `On = 1`, `StepThree` in the shared place, the lesson "Pull it down" comes back by itself.

## Pulling down while you run
1. **Seen in time:** the light edge comes on `Light.Seconds` (2.7 s) of sprinting ahead, only for what lies ahead of you, strongest on the nearest. Calm when nobody runs. (`Client/Pulls`)
2. **One tap** from 17 studs before it to 10 behind it, at full sprint. No stopping, no turning round. `Topples:ask` waits, at most 1.3 s, until it will come down **behind** the one who pulled: never on them, never in their way.
3. **What stands by itself** (trees, and pieces with the attribute `Free`) falls to where it shuts his way best.
4. **From half way down nothing gets through:** no blow reaches the survivor (`Combat.shut`), he is stunned if he is under it or runs into it. That is the answer to "they r gna be able to hit u nah?".
5. **The sign:** a red rag on a rope. On every one of them, trees too, and on nothing else. It leaves with the thing.

## Two places, any mix (`Shared/Pack`)
- Flares are always Q, bandages always R (on a phone each its own button), however many there are. Nobody chooses a place. The button says "2 flares".
- **Full:** picking up the other kind swaps it. The line says so before: "Swap for a bandage. Your flare stays here". In a chest it says "Click to swap". Two of a kind and one more of it: refused.
- `Pack.leaves` answers from the attributes of the body, so the screen and the server can't disagree. Nothing else may set `Flares`, `Helper`, `Helpers`.
- How many there are for 1 to 7 survivors: flares `Config.Stun.Flares`, bandages `Config.Helpers.Many`. With two or three survivors everybody also starts with a flare (`Config.Stun.Gift`).

## The smash
Each body has its own act `Smash` in `Cinema/Moves/<Id>` and `Cinema/Views/<Id>`: a first blow that cracks it, a wind-up, a second that breaks it, the recovery. Bigfoot needs only one. El Silbón swings the sack.
- Sources: `art/source/tools/smash.py` (body), `smash_view.py` (his own eyes), called from each creature's `moves.py` and `view.py`. Look at them without the game: `sticks.py`, `stick_view.py` (how is at the top of each).
- **Into the game's files only with `art/source/tools/act_in.py NEW.luau GAME.luau Smash`.** The files in `scripts/` have been changed by hand since they were exported, a whole export would undo that.
- `Client/Topples` puts the broken pieces exactly over the whole at the first blow, so nobody sees the change, and lets them fly from where his fists came down at the second.
- Blows, seconds: `Config.Topples.Smash`. How far he stands from it: `Config.Topples.Stand`.

## What is where
| Part | Server | Client | Numbers and words |
|---|---|---|---|
| Pull down, fall, smash (trees too) | `Game/Topples` | `Client/Topples` | `Config.Topples` |
| Second pocket (R, L1, thumb button): bandage (cans asleep) | `Game/Helpers` | `Client/Helpers` | `Config.Helpers` |
| Where a string can hang (the same answer for both sides) | `Shared/Span` | `Shared/Span` | top of the file |
| The line for everything you hold, old things too | | `Client/Held` | `Tip` in `Config.Stun`, `Config.Charms`, `Config.Helpers`; `Config.Carries` |
| Sliders in F2 > Balance: all of it on or off, how many helpers | | | `Shared/Balance` ("Helpers", "HelpersExtra") |

**A new thing to carry needs a line in `Config.Carries`, a new item a `Tip`.** Without one it says "Bring it to where it belongs".

## Models
- `art/source/helpers/pulldowns.py` (workshop `forge.py`): `PullShelf`, `PullCart`, `PullBoards`, `PullCrates`, `PullSledge`, `PullSnow`. The rope with the red rag is on every one: it is the sign "this comes down". Uploaded as **119167627605937**.
- `art/source/helpers/pullbits.py`: `PullLogs` and `PullHay` (stand in the open), `PullBand` and `PullRag` (the sign for a tree), and every piece broken (`<Kind>Bit1..n`, `TreeBit1..5`). Uploaded as **123329354221030**. `CinemaBuilders/PullBits` puts the broken ones into `ReplicatedStorage.PullBits`.
- `art/source/helpers/hands.py` (workshop `propkit.py`): bandage, bundle of cans, one can, three splinters. Uploaded as **104197188084739**.
- Both render without a graphics card with `CYCLES=16 python3 X.py -- OUT look`.

## Into a place, in Edit
After the scripts and **after `StepTwo`** one call does it all, a minute a map: all three kits from the group's assets, the broken pieces, then the pull-downs for every map that is there.
```lua
_G.S = {} task.spawn(function() require(game.ServerStorage.CinemaBuilders.StepThree:Clone())(_G.S) end)
return table.concat(_G.S, "\n") -- again until the last line is ALL DONE
```
Right is "Nobody further than" about 60 studs from one, and "Missing models: none". It takes its own pieces away first. **Again after every change to a map's houses.** `require(CinemaBuilders.PullDowns:Clone())(map, { dry = true })` only says where.

`PullDowns` finds the places by itself. It keeps out of windows, doors, snow drifts and whatever else is drawn there (it reads the models through `DevTools/PlayAudit`, because many can't be hit by a ray), and puts no shelf to a fence. It always goes on where the biggest hole is: a wall first, otherwise something that stands by itself with a way past on all four sides.

## How it keeps to the rules
- **The trap is found by looking, not by a sign:** cord and cans take the colour of the ground they hang over, no outline for him. If he stands or creeps within 15 studs the wind stirs them, very quietly.
- **One stun at a time:** falling things and flares share the 7 seconds in `Config.Stun.Immunity`.
- **Nothing gets pushed through the ground:** what fell becomes solid only when nobody is in it.
- **Nobody locked in:** whatever lies there he can smash, and survivors climb it (2.05 to 2.3 high).

## Tests of the second version
(to be filled in after the run in Studio)

## Tests of the first version (four survivors, 12 pieces a map)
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
