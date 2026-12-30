# Hands-on tasks

One system for every job a survivor does with their hands. Rebuilt on 27 Dec 2026 after Brady played the first one.

**Brady, 27 Dec 2026:** "the tasks r unclear and when ur in a task it's hard to figure out what to do and they are a bit to long ... too complicated to complete. And glitchy sometimes cuz of the models." "The mini games r fun but too much, make it way simpler and less like immersive, so the player can still be aware of their surroundings ... also make sure it shows the person facing towards their task, not glitched out."

So: no camera of its own, no tool and no hand in the picture, no dragging or circling. The first version (camera leans in, five kinds of small games) is gone. Don't bring it back.

## What the player gets
1. **Press `E` once** (Brady, 28 Dec 2026: "to do a task it should js be click to do it and then u do the skill checks to do the task, and u can cancel at any time and it saves ur progress"). **They look all the way round meanwhile** (Brady, 29 Dec 2026, 01:38 ET: "Change back to looking around 360 when doing tasks"; on 28 Dec it was only as far as a head turns). The body stays at the thing, the check and its line stay on the screen. Nothing else in the game may turn the view during a job.
2. **The bar fills by itself, and skill checks speed it up. Three checks in a task, five in an escape task** (Brady, 29 Dec 2026, 17:32 ET), with a quiet tick, and the moment to press comes at least a second later. In between only the word, the line and the bar stand there. One button for all of them, one small dial low on the screen. **One that goes by unpressed is a miss too, and a miss takes nothing away:** it is loud and puts you on Krampus's list (Brady, 29 Dec 2026, 13:13 ET). What is saved stays saved when you stop. Numbers below.
3. The body turns to the job and does one clean movement (dig, turn, pull, push, paint, strike), seen by everybody. Every check has its own movement and sound on the thing itself.
4. **Out of it at once:** `E`, walk away, or be hit. **Never because of a check, met or missed** (Brady, 30 Dec 2026), see "What ends a task" below. What is done stays done and stands on the prompt ("40% done"), also for the next person.
5. **The final task** has three named parts, each a little faster than the one before.

**Three kinds of skill check in the whole game** (Brady, 29 Dec 2026, 14:37 ET: "Yeah cut the skill checks to three that seems good ... each mission has all of the three cuz the primary two have two skill check types and then the escape task has the third"). `Client/Beat`, chosen with `game = "..."` in `Shared/Jobs`; how fast the mark moves: `ONCE` in `Client/Beat`. One button for all: a click, Space, A, a tap anywhere. There were six (`turn`, `lane`, `needle`, `swing` are gone); the code of all of them: git tag `six-skill-checks`. Don't bring them back without Brady.

| `game` | What you see | The one line on the screen |
|---|---|---|
| `strike` | a ring closes onto another | Click when the ring is on the orange |
| `hold` | a tube fills while you hold | Click and hold, let go in the orange |
| `bounce` | a mark goes round a circle. Press in the light: it turns round at once and goes for a second light on the opposite side. Both together are ONE check (Brady's idea) | Click when the mark is in the orange, twice |

| Mission | Two kinds of task | The final |
|---|---|---|
| Bigfoot | winches `strike`, pumps `hold` | truck, rope bridge `bounce` |
| Wendigo | digging people out `hold`, signal fires `strike` | coal, handcar `bounce` |
| Krampus | boots `hold`, shrines `strike` | big bell `bounce` |
| El Silbón | bones `hold`, chimes `bounce` | his tune `strike` |
| Yeti | dynamite `strike`, wires `bounce` | blasting box `hold` |
| Skinwalker | boards `strike`, graves `hold` | truck `bounce` |

- **`bounce`:** the grade is the weaker of the two presses, a miss on either is one miss. The light is a quarter wider in time than in the others (`Config.Tasks.Twice`), because two have to be met. The second one only counts 0.2 s after the turn, so a finger that trembles doesn't miss it.
- **Clear zones:** light blue is perfect, green is good, clear yellow is fine, five equally wide bands (`method/hud.md`).
- **Kinda hard on purpose** (Brady, 29 Dec 2026, 17:17 ET: "I think they should be kinda hard or else no noise is made and krampus ability is kinda bad"). `Config.Tasks.Within` 18, 54, 90 ms, `Touch` 22, 66, 110 ms, each to either side; before it was 12, 76, 152 and 18, 95, 185. Worked out for a player who is 70 ms off on a computer, 85 ms on a phone: one in five missed, in all three kinds. How far off people really are is a guess. Bots slip as often (`BOTS_SLIP` in `Game/Kit`).
- **A tap anywhere on a phone** (`Client/Beat`, "a finger anywhere", with `Client/Taps`): inside the light it counts the moment it comes down; beside it only a real tap (under 0.32 s, under 16 pixels) is a miss, so walking and looking round cost nothing.
- **Heaving at Krampus's chain** still is the hook over a bar (no `game`): Brady said on 29 Dec that getting off the chain stays as it is.

- **The bar** (Brady, 29 Dec 2026, 03:00 ET): "change quick time events to intermittent, so increase the passive increase of the bar and make the skill checks pop up every like 4-5 seconds but keep the other mechancis js change the numbers". This replaces the check every 1.5 s of 00:21 ET and the bar that took four times as long. What stays from 00:37 to 00:40 ET: "you dont NEED to do the skill checks, but they speed up ur progress but they are also a lil hard and its a risk cuz u could miss and get on the naughty list in krampus case, make noise, and lose progress"; "with half goods, 40% fines, 10% perfects, no misses you finish in 23s"; "without being too hard or complex or anything or boring". **Since 13:13 ET, after he had played 713:** "if you don't click in time during the quick time event and it goes past the thing or wtv it counts as a miss, but lowk don't make misses kill ur progress js make them make noise and put u on the naughty list for krampus". It replaces "letting one pass costs nothing" and the minus 5 %. Every piece is heard, also the ones that come by themselves (`Game/Kit`, `advance`). A piece that has come by itself waits up to 2.2 s for a check (`WAITS`). **Changed again at 17:32 ET,** after watching a clip: "I don't see any constant progress. Make sure the bar has constant progress with intermittent skill checks so they aren't constantly doing skill checks, space it out so there's 3 skill checks per normal task and 5 for an escape task". It did move, but only 2 % a second, about two pixels on a phone, and over half came in jumps. Now three quarters come by themselves (3.2 % a second, 1.3 % in an escape task), and the number beside the bar counts up.

| Worked out, not measured yet | A task, one alive | A final, four alive |
|---|---|---|
| his mix, no miss | 27 s | 57 s |
| an ordinary player, one in five missed | 28 s | 60 s |
| only perfect | 20 s | 44 s |
| one in three missed | 29 s | 63 s |
| nothing pressed | 37 s and three misses | 79 s and five misses |

- **Not to a beat:** the checks are spread over what is left of the bar, each up to 30 % sooner or later than even (`plan` in `Client/Work`): 4.5 to 9 s apart in a task, 7 to 14 s in an escape task with four alive (5 to 10 with one, 9 to 17 with seven). Each mark is a little quicker or slower than the last. Stopping and starting again brings no new ones (`spent`), and the server counts no more than 3 or 5 (`hits` in `Game/Kit`).
- **Several at one task share its checks,** rounded up: two people have two each, three have one each (an escape task: 3 and 2). So there are about as many as for one person, and nobody has them one after the other because the bar is quicker. In a grave everybody with a bone has their own three; whoever helps them shares.
- **Misses:** 0.6 in a task, 1 in an escape task for an ordinary player, that is 1.6 in a minute of work (1.2 in version 722, one in eleven missed but a check every 4.5 s).
- **Every check is graded** (Brady, 29 Dec 2026: "the center is marked, and the closer u get to it with ur click u get like perfect, good, fine, or miss ... kind of like dead by daylight", "pefect should be p hard to get, while good is like only a lil hard and fine shouldnt be too hard"): the middle is a thin white mark, round it the bright part is good, the darker rest fine.

| Grade | Off by at most | Fills | Meant to be, for an ordinary player |
|---|---|---|---|
| PERFECT | 0.018 s | 15 % | 1 in 6 (`bounce`: far fewer) |
| GOOD | 0.054 s | 10 % | 1 in 3 |
| FINE | 0.09 s | 7.5 % | 1 in 4 |
| MISS: LOUD | more, or not pressed | nothing, noise, Krampus's list | 1 in 5 |

  The same seconds in all kinds, so the light gets wider where the mark is quicker. A word in its own colour, with its own pitch. Judged by what stood on the screen, a finger on glass counts 0.03 s earlier (a guess). The server takes only these four, and nobody who says "perfect" nearly always (`Game/Kit`, `FLAWLESS`). All numbers: `Config.Tasks`.
- **No miss is counted when they couldn't press or no longer had to:** stopped with `E`, walked away, were hit, the bar was full, a menu or the chat was open, or the picture stood still for more than 0.2 s (`excused`, `passed` in `Client/Beat`). `hold`: 2.4 s to begin. Letting checks go by doesn't count as being there: after 20 s without a press somebody else may take over (`IDLE` in `Game/Kit`).
- **Small and large pieces:** `per` in a stage of `Shared/Jobs` = so many of its `n` for one thing (a nut is in after three or four). Never where a piece flies (`heap`, `fit`): it would hang in the air.
- **Pick the one that is most like what the hands do there.** The two kinds of task on a map never use the same one, so every map has at least two.
- **One line must say all of it** (Brady: "always shoudl be SIMPLE skill check and easy to understand, should be able to be explained in one line thats on the screen"). A kind that needs a second line is out. No fast clicking: it tires a thumb on a phone.

**Brady, 27 Dec 2026:** digging as holding E "is good"; "lighting fires or screwing should have some sort of like, mini game, js not over complicated and ez to do, and not so immersive u dont know if a monster is running up on u". Then, from the clip: "Make the mini game slightly longer", "I like the idea that u can move ur camera while doing the mini game it seems good run it up".

**What ends a task** (30 Dec 2026, after a friend of Brady's on a PC was "kicked out" at every check). Only these, the same for all 30 jobs and every device:
- **`E` (`X` or `B` on a gamepad, Stop on a phone).** While a check is there, and for 0.5 s after it, `E` is the press for the check and "Cancel" is not shown (`Beat.due`, `Beat.key`): it is the key that began the task, so people use it for the check too.
- **Walking away** (`leaves` in `Client/Work`): pushed for 0.35 s (was 0.2), a stick more than half way (was 0.3). Pushing against the thing, or a key still down from before, doesn't count until they are 4 studs further off than they were.
- **A hit, a catch, being more than the range and 4 studs away,** or the task is gone.
- **Not any more:** somebody else pressing the same prompt after 30 seconds without a check, the volume panel, standing a little behind a board. Roblox's own "Click to Move" is off while they are at a task: a click with the right button walked them away from it.
- **Why people leave a task** is counted from then on: Creator Hub, Explore, `TaskLeft`, by task and by reason (`Key`, `Walked`, `Hit`, `Far` ..). Look there first when somebody says it again.
- **Check:** `python3 tools/task_ends_test.py` runs every job with every kind of check. A new job is in it by itself.

**The escape task goes by how many survivors are alive** (Brady, 29 Dec 2026, 22:11 ET: "The ending task is too long with like one person ... in this game the map is super open ... Make them a tad bit shorter. But if u have a lobby of like 8 ppl it can be this length or longer ... since hella ppl can all work on it together"). `Config.Tasks.Escape = { 45, 5 }`: 45 s with one alive, 5 s more for each of the others. The numbers are Claude's. `Shared/Jobs` works it out again, on the server and on every screen, whenever State's `Alive` changes. What is done is kept as a share, so after a death the bar stays where it is and only the rest goes quicker. Worked out with `tools/escape_test.py`:

| Alive | One person at it, ordinary | One, only perfect | One, nothing pressed | Everybody at it |
|---|---|---|---|---|
| 1 | 45 s | 33 s | 59 s | 45 s |
| 2 | 50 s | 37 s | 66 s | 34 s |
| 4 | 60 s | 44 s | 79 s | 27 s |
| 7 | 75 s | 54 s | 99 s | 26 s |

**Times** (Brady, 28 and 29 Dec 2026): 28 s for a job alone, up to 46 with seven alive (Brady, 29 Dec, 23:50 ET: "make tasks slightly longer, besides escape task"), 45 to 75 s for a final. All of it is `Config.Tasks`; `n` in `Shared/Jobs` only says into how many pieces the work is cut that you see. `WorkBench.all(H)` times every job of a map.

**Measured on 28 Dec 2026, 21:50 to 22:46 ET, with the old, slower checks, played by the test hand:**

| Map | Job | Seconds |
|---|---|---|
| Bigfoot | clog, fuel, winch | 16.9, 16.8, 16.7 with 1 miss |
| Bigfoot | plugs | 22.2 with 3 misses |
| Bigfoot | belt, hose | 13.3 and 14.9, before each check got 0.2 s longer; not timed again |
| Bigfoot | rope bridge (final) | 62.2 with 4 misses |
| Bigfoot | truck (final) | 55 with 3 misses at the old pace; not timed again |
| Krampus | shrine | 17.6, with 3 misses 25.7 |
| Krampus | boots | 14.4 and 15.8 with 8 checks; has 9 now, not timed again |
| Krampus | bell (final) | 60.1 with 1 miss |
| El Silbón | chime, bone | 26 with 3 misses, 16 |
| El Silbón | his tune (final) | 61 with 3 misses |
| Yeti | wires, dynamite | 16.3, about 16 (13.0 for the last 78 %) |
| Yeti | blasting box (final) | 61.3 with 2 misses |
| Wendigo | digging out | 18.7 with 3 misses |
| Wendigo | handcar (final) | 63.4 with 3 misses |
| Wendigo | signal fire | not timed |
| Skinwalker | boards, grave | about 16, 20.6 with 1 miss |
| Skinwalker | truck (final) | 60.3 with 2 misses |

**The six old kinds, first test, still slow, 28 Dec 2026, 23:31 to 23:46 ET** (test copies, by the test hand unless it says real clicks; no script errors on Krampus, Yeti, Wendigo and Bigfoot):

| Kind | Job | Seconds |
|---|---|---|
| `hold` | Krampus's boots | 17.7 without a miss |
| `strike` | Krampus's shrine, Wendigo's signal fire | 16.7 and 16.7 without a miss |
| `strike` | Yeti's dynamite | 24.5 with 3 misses |
| `turn` | Yeti's wires | 16.2 without a miss |
| `needle` | Bigfoot's winch | 17.4 without a miss, about one press a second |
| `needle` | Yeti's blasting box (final) | 61.2 with 1 miss, the first 13 s with real clicks |
| `lane` | Wendigo's digging | 18.2 without a miss |
| `lane` | Wendigo's coal (final) | 61.0 with 1 miss |
| `swing` | Krampus's bell | only the first 9 s played |

- **`hold`: a press that comes a little too early counts as soon as the tube is ready.** Before, it was lost and they held for nothing. Tested with a real mouse button: let go too early, held too long, `E` while holding. Nothing hangs, no progress is lost.
- **A small phone (iPhone 7 in the simulator), 29 Dec 2026:** all six kinds seen, one line each. The end of the longest one (`hold`) lay under the round Call button, so on phones the check sits a little further left (0.455 instead of 0.5 of the width).
- **Real clicks:** they reach all six. A wrong one is a miss in `turn`, `strike`, `swing` and `lane`. Clicking blindly about every 0.7 s got 0 of 5, 0 of 5, 0 of 5 and 1 of 7, so hammering the button is no way through.
- **The storm wind on the Wendigo's map is loud under the digging.** The wind loop goes between 0.2 and 0.64 by itself. It is not a work sound that stays on.
- **Not tested yet:** a hit with a real click in `turn`, `strike` and `swing` (only misses, nobody could time one), the truck with `needle`, the rope bridge with `hold` and the bell with `swing` to the end (only the first 9 s), El Silbón's and the Skinwalker's jobs with their new kinds, a controller, a real phone.
- **Seen on the way:** Yeti's wires can be done from behind the board, where you see none of them.

**Sounds end with the work.** `Kit:hands` sends `Effect "Quiet"` when the last person lets go, and every work sound near that place fades. A recording that is a loop is marked `loop = true` in `Shared/Audio`; without that and without a length it plays for up to 40 seconds after the task, which is what Brady heard.

## Where things are
| What | File |
|---|---|
| The jobs as a table: input, seconds, pose, what moves | `Shared/Jobs` (its head explains every word) |
| What moves on the thing | `Client/Work` |
| The tapping | `Client/Beat` |
| The prompt and its bar | `Client/Hud` |
| How the body works | `Labour` in `Client/Bodies` |
| Counting, noise, who may, who is thrown out | `Kit:hands` in `Game/Kit` |
| Does and films them for you | `DevTools/WorkBench` |

A scenario only says `kit:task(part, { action = "Turn the winch", job = "Winch", ... })`. The server writes `Work` (0 to 1) on the part, `Working`, `WorkAt` and `WorkDone` on the person. Screens only draw what these say, so two people always see the same.

## Rules
- **One input for every job.** The prompt says what to do, then the same button does the checks.
- **You see it happen on the thing itself:** the mound sinks, the crank turns, the post turns blue. That says more than a bar.
- **Nothing hangs in the air and nothing is larger than a hand** where the player looks. Clods and coal are 0.4 to 0.6 studs, and they land or vanish. Big lumps looked like a fault.
- **One hint at a time.** With a job's prompt on the screen, "Climb over" stays away (`View.prompting`).
- **Whoever is freed steps back** two studs, turned to the one who did it, not up into their face.
- **As many as come can work on it, at every job** (Brady, 29 Dec, 23:43 and 23:51 ET: "every task should be helpable i noticed the fire tasks in wendigo werent"). `many` is gone. `own = true` (a grave): everybody with a bone has their own, whoever has none helps the one who is furthest. The later ones go round the thing until nobody stands in anybody (`beside` in `Client/Work`, `WorkSlot`). Lengths: `python3 tools/escape_test.py`.

| Alive | Alone | Two | Three | Four at it |
|---|---|---|---|---|
| 1 | 28 s | | | |
| 2 | 30 | 17 | | |
| 3 | 33 | 19 | 16 | |
| 4 | 36 | 21 | 17 | 13 |
| 5 | 40 | 23 | 19 | 14 |
| 6 | 43 | 25 | 21 | 16 |
| 7 | 46 | 27 | 22 | 17 |
- **The server counts.** It never trusts a screen that says "done".

## Traps
- **Pieces of the map come late** (`StreamingEnabled` is on in the live place). Ask for a piece again every time, remember where it rested, and never move it twice. Test copies made from a file have streaming off: turn it on before testing.
- **A test place may have `TestHold` saved** on `ServerScriptService.Game`. Then no round starts. Set it to nil.
- **Bots finish the jobs before you do.** `WorkBench.still()` on the server keeps them away.
- **A recording stops after 30 seconds.** One or two jobs each.
- In a recording from outside (`WorkBench.outside`) your own first-person hands float beside the head. Only you ever see those.

## Looking at a new job
`WorkBench.show("Name", H)` plays it once, half through your eyes, half from outside, and says how the body stood. Then with two real players: both at one spot, one walks away. Then hit during it, `E`, walking away, a miss. Then 844x390 with `AsTouch` on your player.

## The jobs as they were on 27 Dec 2026 (old: holding is gone, the times are longer now)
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
A real finger on a real phone, a controller, and two real people at one mini-game. 
