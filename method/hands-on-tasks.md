# Hands-on tasks

One system for every job a survivor does with their hands. Rebuilt on 27 Dec 2026 after Brady played the first one.

**Brady, 27 Dec 2026:** "the tasks r unclear and when ur in a task it's hard to figure out what to do and they are a bit to long ... too complicated to complete. And glitchy sometimes cuz of the models." "The mini games r fun but too much, make it way simpler and less like immersive, so the player can still be aware of their surroundings ... also make sure it shows the person facing towards their task, not glitched out."

So: no camera of its own, no tool and no hand in the picture, no dragging or circling. The first version (camera leans in, five kinds of small games) is gone. Don't bring it back.

## What the player gets
1. `E` at the spot. **The view stays theirs:** they look around freely and hear the monster. Nothing in the game may turn the view during a job.
2. **One input for the whole job, one of two:**
   - **Hold:** digging, painting, filling, pouring. Keep `E` (a finger, a button) down, a bar fills. Let go and it stops, press again and it goes on.
   - **A mini-game:** one button, one small dial low on the screen, 5 to 11 good presses. A miss is heard by the monster and costs a moment, never what is done.
3. The body turns to the job and does one clean movement (dig, turn, pull, push, paint, strike), seen by everybody.
4. **Out of it at once:** let go, `E`, walk away, or be hit. What is done stays done.

**The three mini-games** (`Client/Beat`, chosen with `game = "..."` in `Shared/Jobs`; how much is lit and how fast: `ROOM` and `ONCE` in `Client/Work`):
| `game` | What you see | For |
|---|---|---|
| `strike` | a ring shrinks onto another, a match | fires, candles, nests |
| `turn` | a mark goes round a screw, press in the light | plugs, belts, hoses, wires, a crank |
| `swing` | a lever swings, press at each end | handcar, bells, chimes, gate, blasting box |

**Brady, 27 Dec 2026:** digging as holding E "is good"; "lighting fires or screwing should have some sort of like, mini game, js not over complicated and ez to do, and not so immersive u dont know if a monster is running up on u". Then, from the clip: "Make the mini game slightly longer", "I like the idea that u can move ur camera while doing the mini game it seems good run it up".

**Times:** 4 to 5.5 s for a job, 8.5 to 11 s for a final. One person can do each of them.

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
| Wendigo | dig out the lost / signal fire | hold / strike | 3.5 / 4.5 |
| | steam engine / handcar | hold / swing | 11 / 9.3 |
| Krampus | boots / shrine | hold / strike | 4.5 / 4.5 |
| | big bell | swing | 9.3 |
| Skinwalker | paint / burn the nest | hold / strike | 5.1 / 4.5 |
| | road gate | swing | 9.3 |
| El Silbón | bury a bone / chime | hold / swing | 4.6 / 5.5 |
| | his tune | swing | 6.5 |
| Yeti | blast the slide / wires | hold / turn | 5.1 / 4.6 |
| | blasting box | swing | 9.3 |
| Bigfoot | winch, fuel, clog / belt, plugs, hose | hold / turn | 5 / 4.4 to 4.8 |
| | truck / rope bridge | turn / hold | 8.4 / 11 |

These are the times of `WorkBench`, which never misses. A person needs a little longer.

**Whole rounds, six bots and a hunting bot, 27 Dec 2026** (`RoundBench.whole`, one or two rounds each, before = the old tasks): Wendigo 143 and 169 s (196), Krampus 165 and 142 (241), Skinwalker 209 and 234, El Silbón 176 (173 to 207), Yeti 186, Bigfoot 173. Bots know every place and never look around, so people take much longer. If rounds feel short, raise `EACH` or `MOST` in `Game/Anywhere`, not the length of a job.

- `Kit:several(list, o)`: the same job at several places, only `need` of them. When enough are done the others close by themselves.
- `DevTools/RoundBench`: whole rounds with bots from one line, with times for every part and the errors of both sides.

## Things on a slope
Brady, 27 Dec 2026: the snow mound "is not flush with the surface it's always flat and then that makes it hover sometimes". `Spots.lie` leans a thing with the ground and sinks it until no edge is free, `Spots.settle` does the same at the start of a round for what a map was built with. Used for the mounds, the signal fires and the Skinwalker's nests. **After every new thing on uneven ground:** `WorkBench.gaps(0.25)` on the server lists what stands free. Look at each line, it also finds things that hang on purpose. All six maps are clean.

## Not tried
A real finger on a real phone, a controller, and two real people at one mini-game. Misses were tried with `strike` only, the other two use the same code.
