# Hands-on tasks

One system for every job a survivor does with their hands. Rebuilt on 27 Dec 2026 after Brady played the first one.

**Brady, 27 Dec 2026:** "the tasks r unclear and when ur in a task it's hard to figure out what to do and they are a bit to long ... too complicated to complete. And glitchy sometimes cuz of the models." "The mini games r fun but too much, make it way simpler and less like immersive, so the player can still be aware of their surroundings ... also make sure it shows the person facing towards their task, not glitched out."

So: no camera of its own, no tool and no hand in the picture, no dragging or circling. The first version (camera leans in, five kinds of small games) is gone. Don't bring it back.

## What the player gets
1. `E` at the spot. **The view stays theirs:** they look around freely and hear the monster.
2. **One input for the whole job, one of two:**
   - **Hold:** keep `E` (a finger, a button) down, a bar fills. Let go and it stops, press again and it goes on.
   - **Tap:** press when the mark is in the bright part, 4 to 9 times. A miss is heard by the monster.
3. The body turns to the job and does one clean movement (dig, turn, pull, push, paint, strike), seen by everybody.
4. **Out of it at once:** let go, `E`, walk away, or be hit. What is done stays done.

**Times:** 3.5 to 6 s for a job, 9 to 11 s for a final. One person can do each of them.

## Where things are
| What | File |
|---|---|
| The jobs as a table: input, seconds, pose, what moves | `Shared/Jobs` (its head explains every word) |
| What moves on the thing, and holding | `Client/Work` |
| The tapping | `Client/Beat` |
| The prompt and its bar | `Client/Hud` |
| How the body works | `Labour` in `Client/Bodies` |
| Counting, noise, who may, who is thrown out | `Kit:hands` in `Game/Kit` |
| Does and films them for you | `DevTools/WorkBench` |

A scenario only says `kit:task(part, { action = "Turn the winch", job = "Winch", ... })`. The server writes `Work` (0 to 1) on the part, `Working`, `WorkAt` and `WorkDone` on the person. Screens only draw what these say, so two people always see the same.

## Rules
- **One input a job,** and the prompt says it: "Hold", then "Keep holding". Never two stages with different inputs.
- **You see it happen on the thing itself:** the mound sinks, the crank turns, the post turns blue. That says more than a bar.
- **Nothing hangs in the air and nothing is larger than a hand** where the player looks. Clods and coal are 0.4 to 0.6 studs, and they land or vanish. Big lumps looked like a fault.
- **One hint at a time.** With a job's prompt on the screen, "Climb over" stays away (`View.prompting`).
- **Whoever is freed steps back** two studs, turned to the one who did it, not up into their face.
- **One at a job,** `many = true` lets several help and goes faster, `own = true` (a grave) gives everybody their own and starts from nothing for the next one.
- **The server counts.** It never trusts a screen that says "done".

## Traps
- **Roblox ends a prompt's hold when the prompt leaves the screen.** So `Client/Work` follows the key, button or finger itself (`View.holding`) and tells the server when it is let go. Don't listen to `PromptButtonHoldEnded`.
- **Pieces of the map come late** (`StreamingEnabled` is on in the live place). Ask for a piece again every time, remember where it rested, and never move it twice. Test copies made from a file have streaming off: turn it on before testing.
- **A test place may have `TestHold` saved** on `ServerScriptService.Game`. Then no round starts. Set it to nil.
- **Bots finish the jobs before you do.** `WorkBench.still()` on the server keeps them away.
- **A recording stops after 30 seconds.** One or two jobs each.
- In a recording from outside (`WorkBench.outside`) your own first-person hands float beside the head. Only you ever see those.

## Looking at a new job
`WorkBench.show("Name", H)` plays it once, half through your eyes, half from outside, and says how the body stood. Then with two real players: both at one spot, one walks away. Then hit during it, `E`, walking away, a miss. Then 844x390 with `AsTouch` on your player.

## The jobs, played on 27 Dec 2026
| Monster | Job | Input | Seconds |
|---|---|---|---|
| Wendigo | dig out the lost / signal fire | hold / tap | 3.5 / 5.6 |
| | steam engine / handcar | hold / tap | 11 / 10 |
| Krampus | boots / shrine | hold / tap | 4.5 / 3 |
| | big bell | tap | 9.6 |
| Skinwalker | paint / burn the nest | hold / tap | 5 / 3.2 |
| | road gate | tap | 9.9 |
| El Silbón | bury a bone / chime | hold / tap | 4.5 / 3 to 5 |
| | his tune | tap | 5 to 7 |
| Yeti | blast the slide / wires | hold / tap | 5 / 3.1 |
| | blasting box | tap | about 10 |
| Bigfoot | winch / five pump repairs | hold / tap | 5 / 3 to 5.5 |
| | truck / rope bridge | tap / hold | 10 to 11 / 11 |

- `Kit:several(list, o)`: the same job at several places, only `need` of them. When enough are done the others close by themselves.
- `DevTools/RoundBench`: whole rounds with bots from one line, with times for every part and the errors of both sides.

## Where this stands (27 Dec 2026, 08:00 UTC, stopped in the middle: usage limit). Branch `tasks-simple`, not on `main`
**Mini-games** (Brady, 27 Dec 2026: digging by holding E is good, "lighting fires or screwing should have some sort of like, mini game, js not over complicated and ez to do, and not so immersive u dont know if a monster is running up on u"). `Client/Beat` has three kinds in one small dial, low on the screen, one button for all: `strike` (rings meet, a match), `turn` (a mark goes round a screw), `swing` (a lever, press at each end). A job picks one with `game = "..."` in `Shared/Jobs`; how much is lit and how fast is `ROOM` and `ONCE` in `Client/Work`.
- **Approved by Brady, 27 Dec 2026, 03:27 EST,** from the clip of the screw one: "Make the mini game slightly longer", "I like the idea that u can move ur camera while doing the mini game it seems good run it up". **Nothing in the game may turn the view during a job.**
- Written into every job it fits, about 6 s each: strike = SignalFire, Shrine, Burn. turn = PumpPlugs, PumpBelt, PumpHose, Wires, TruckStart. swing = HandCar, BigBell, Rope, BlastingBox, RoadGate, Chime, Tune. PumpFuel and PumpClog are held now. **Not run in Studio yet**, so the times in the table above are the old ones.
- Not tried: a miss in the new dials, phone size, gamepad. `WorkBench` has a new `B.gaps(0.25)` that lists what hangs over the ground, not run either.

**Things on a slope** (Brady: the snow mound "is not flush with the surface"). `Spots.lie` leans a thing with the ground and sinks it until no edge is free, `Spots.settle` does it for what stands on the map already. Mounds: seen before and after at a spot of about 20 degrees, good. Bumpy spots are left out now (`lies` in `Spots.find`): not measured. Signal fires 1, 2 and 6 had one side in the air: fixed, seen once in play, not measured. **Still to check the same way:** graves, nests, boots, rock slides on the other maps.

**Still open:** round length with `EACH` 0.7, at most 5 (`Game/Anywhere`), against 269 s quiet and 196 s with a hunting Wendigo; one video of all six monsters' tasks; hand-over in `MESSAGES.md`, `CHANGELOG.md`, `STATE.md`; the claim in `CLAIMS.md` is still held.
