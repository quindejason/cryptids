# Hands-on tasks

One system for every job a survivor does with their hands. No bar to hold a key for: you do it yourself.
Brady asked for it (26 Dec 2026): objectives more interactive, in the manner of Among Us, one reusable task system.

## What the player gets
1. `E` at the spot. The camera leans in (a third of a second), your own hand and the tool are in front of you, one line says what to do.
2. A few seconds of work: turn a nut round, pour without spilling, drag a clamp to its pole, push earth over a bone, strike a match.
3. **Hurry, and it slips.** The monster hears it and sees "Somebody slips" for a moment where it happened. Calm hands make no noise.
4. **Walk, or press `E` again, and you are out of it at once.** Being hit throws you out as well. What you had done stays done.

The world stays around you the whole time: no window covers the screen, you hear him, and you can be caught. That is the tension of it.

## Where things are
| What | File |
|---|---|
| The jobs, as a table: stages, places, tools, words, sounds | `Shared/Jobs` |
| The picture, the hand, mouse, finger and gamepad | `Client/Work` |
| Counting, noise, who may, who is thrown out | `Game/Kit`, `Kit:hands` |
| The tools in your hand | `art/source/timber/hands.py`, `CinemaBuilders/WorkKit` → `ReplicatedStorage.WorkKit` |
| A robot that does them, for pictures and times | `DevTools/WorkBench` |

A scenario only says `kit:task(part, { action = "Bolt on the wheel", job = "Wheel", ... })`.

## The five kinds of stage
| kind | what the hand does | what goes wrong |
|---|---|---|
| `turn` | hold, and go round a ring | faster than 13 rad/s slips |
| `pour` | hold, and keep a mark inside a moving light | outside it spills |
| `fit` | drag a piece to its place | the wrong place slips |
| `stroke` | hold, and pull or push along a line | over the speed limit slips (or, for a match, too slow does nothing) |
| `beat` | press in the light (`Client/Beat`) | a miss slips |

## Rules
- **5 to 8 seconds** for somebody calm, at most two kinds of stage in one job, one short line for each.
- **One at a job.** The next one reads "Somebody is at it already", and may take over after 8 seconds of nothing, so nobody can block the engine. `many = true` (digging somebody out) lets several help, `own = true` (a grave) gives everybody their own.
- **The server counts.** A step faster than a quarter of a second throws you out; a slip is only heard, never trusted for anything else.
- **Bots** stand there for the job's `seconds`. They don't take it out of a person's hands.
- `side`, `pitch`, `out` choose where you look from. Look at every new job at 844x390 with `WorkBench`: both ends of a movement must be on the screen and clear of the buttons.
- Non-solid things between your eyes and the work (a rope post, a twig) are hidden while you work (`between` in `Client/Work`).
- Bare metal burns out white in a torch this close: the torch goes down to 0.3 (`Client/Night`), the tools are tinted grey.

## Where the idea comes from
Among Us tasks are short, wordless and different from each other (https://bo3.gg/articles/full-list-of-among-us-tasks-detailed-guide).
Dead by Daylight makes the miss loud, which is why people sweat over a generator. We took the small different movements from one, the loud mistake
from the other, and left out the window over the screen: ours happens in the world, in first person.
