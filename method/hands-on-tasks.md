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
- Non-solid things between your eyes and the work (a rope post, a twig) are hidden while you work (`between` in `Client/Work`). If the place is one piece of something bigger, a pump for example, write `whole = true` or all of it is hidden.
- `pour` can show a model of its own: `model = "HandCan"`.
- Bare metal burns out white in a torch this close: the torch goes down to 0.3 (`Client/Night`), the tools are tinted grey.

## Where the idea comes from
Among Us tasks are short, wordless and different from each other (https://bo3.gg/articles/full-list-of-among-us-tasks-detailed-guide).
Dead by Daylight makes the miss loud, which is why people sweat over a generator. We took the small different movements from one, the loud mistake
from the other, and left out the window over the screen: ours happens in the world, in first person.

## The second objectives
Every round is two jobs now, and the second one is somewhere else and louder. The monster knows where, too, so there is always more than one place for it.

| Monster | First | Second | Kinds of work |
|---|---|---|---|
| Bigfoot (new, 26 Dec evening) | winch log jams loose and mend pumps, in any order | crank the truck, or let the rope bridge down | crank round 12 times; five different repairs (belt, fuel, plugs, hose, twigs), then pull the starter in the light |
| El Silbón | bury a bone in any of six graves | ring chimes. The end: his whole tune on seven bells, twice, at the chapel or the school | strike in the light |
| Wendigo (new, 26 Dec evening) | dig out the lost and light signal fires, in any order | engine: coal and lever, or handcar: ice and pumping | three logs, a match, hold it to the bark, blow (14 s). Digging 10 s, the two ways out 20 s |
| Yeti (new, 26 Dec evening) | blast slides off the line and join the wires on the poles, in any order | the blasting box at one of two tunnels | two sticks into the cracks, a match, hold it to the fuse (6 to 10 s); two wires to their clamps, turn the nuts (8 s); clamp, wind up in the light, pull, push (15 to 19 s) |
| Krampus (new, 26 Dec evening) | boots with a present beside them and shrines of Saint Nicholas, in any order | the big bell, at the church or at the mine | six gifts into six boots (11 s); a match and a candle, three times (12 s); fourteen pulls at a rope (19 s) |
| Mothman | power at the boxes | open the ways over the river, then cross | hang the lines on the right hooks, then the lever (`Power`) |
| Skinwalker (branch `double`) | paint the doors blue | burn its nests, then out by one of three roads | four strokes of the brush; strike a match, hold it to the hair on both sides |

- `Kit:several(list, o)`: the same job at several places, only `need` of them. When enough are done the others close by themselves.
- A stage that finds nothing to work with on its map (El Silbón's chimes on the old map) is left out, so a map can be changed without breaking the round.
- `DevTools/RoundBench`: whole rounds with bots from one line, for all monsters, with times for every stage and the errors of both sides.

**Whole rounds with six bots and a peaceful monster (26 Dec 2026).** This is only the time the work takes, not a real hunt: Krampus 170 s, Yeti 217 s, El Silbón 183 s, Bigfoot 313 s, Wendigo 269 s.
- **Work with targets on a thing that has a front** (boots, a shrine): give the job `face = V3(0, 0, -1)`. Without it the picture comes from where the player stands, and from the side the circles miss the boots (Krampus, 26 Dec 2026).
