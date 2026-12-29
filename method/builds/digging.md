# Digging, filling a grave and the blasting box (29 Dec 2026)

**Why:** Brady, 29 Dec 2026, 01:33 and 01:35 ET: *"the diggign animation is a bit weird"* and *"when you press down on the dynamite too its glitched"*.
**State:** drawn, looked at frame by frame in Blender, exported. **Not seen in the game yet.** Brady hasn't judged it.

## What was wrong
- **Digging:** the hands paddled in turn a quarter of a stud over the ground, the back hardly moved, one knee was up. Nothing was grabbed and nothing was thrown, and the clods jumped out of the middle of the hole by themselves, on the beat of the bar and not of the hands.
- **Filling a grave** used the same move, so they dug where they should have filled.
- **Blasting box:** the arms went hand over hand as on a rope, the handle stood still over their heads and jumped down in one frame when the job was done. The server and every screen moved it at the same time.

## How people do it, and what was made of it
Drawn from how hand digging works, not from a filmed reference: both knees down and apart, the load is moved by the hips and back and not by the arms, and it goes to the side and not up.

| Move (`art/source/survivor/clips.py`) | Round | What happens |
|---|---|---|
| `Dig` | 1.84 s, two scoops, right and left | .13 reach up and out, .28 **the back drops them in** (snap, chest -26 to -42, hips .16 ahead), .40 to .54 the hips go back .4 and rake it to the knees, .75 the chest turns 25 degrees and it flies to one side. The head follows a tenth of a second later |
| `Fill` | 1.84 s, two sides | .24 one arm reaches out 1.9 studs to the heap, .50 the chest turns and sweeps it in, .84 the hand presses it down, while the other hand holds the edge |
| `Pump` | 1.15 s | up on the toes, .43 down with the whole weight hanging on the bar, slower up again |
| `Slam` | .95 s, once | a breath at the top (.22 to .31), .44 all the way down, they lean on it and look up at the tunnel |

`both_sides()` draws one half and gives the other one in a mirror, near hand and far hand changed over.

## Things that move with the hands
- **Earth** (`Client/Work`, `handful`): it lies in the hands from .17 to .405 of each half and flies .38 s to the side they throw it. `Gait.at(char)` says which move somebody is in and where in it. The heap beside the hole then grows with the bar.
- **The handle** (tag `Pumped`): it is where the hands are, on every screen, and it turns across whoever stands there. It doesn't matter how tall they are or which side they came from. The server only says `Down` at the end.
- **What somebody carries to a job** (`lay` in `Client/Work`): while they fill a grave the bone lies in it, on every screen, and it is back in their hand when they stop. It used to go through the ground with their left hand.
- **A job whose hands lie on the thing** needs `near` in `Shared/Jobs` (1.88 here): then they stand .75 from the wood instead of 1.6.

## For the next one
1. Draw the contact first: where are the hands when the thing moves? Then let the thing follow the hands, not a clock of its own.
2. A work move needs one frame where the weight arrives. Two keys less than .16 s apart, the second one "snap", and hips, chest and hands get there together. Everything else may drift.
3. `check.py` finds flicks, and a hand target further than an arm: shorten the way of the hand, or turn the chest further, before the elbow locks.
4. Blender's own Python runs without the program: `pip install bpy`, then `look.py`.
