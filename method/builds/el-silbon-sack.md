# El Silbón's sack: one sack with weight

- **Made by, and when:** bradyf81's Claude (El Silbón), 27 Dec 2026, on branch `heft`.
- **Status:** written and measured in Blender. **Not run in Studio yet,** not in the shared place.
- **What our users said about it:** Brady, 27 Dec 2026, after his playtest: "Silbons sack doesn't move properly, like it should change position orientation and follow physics properly, this shoudl be the case with anything the monster holds as a weapon like krampus chain. But the stumble is good" and "The animations of the sack js aren't smooth, it's j teleporting into different positions rather than actually being animated".
- **Goal:** every change of the sack (shoulder to hand, hand to ground, opening, the swing, back over the shoulder) is one continuous movement led by his hand, and in between it behaves like a bag of bones: it lags, swings on, settles, sags when it is set down, and stays out of his body and the ground. The hit still lands where the sack is seen.

## Why it jumped before
1. **Four pieces, swapped in one frame.** `Sack` (shut, over the shoulder), `SackNeck` (for his own view), `SackOpen` and `SackInside` (for counting and the finisher) were switched by `Transparency`. Whatever the poses were, the change itself was a jump.
2. **One stiff block.** The shut sack turned around his fist as a whole. Between "lies on his back" and "hangs from his hand" there was only a blend of two rotations, so it cut through his shoulder.
3. **No weight.** Sway, thud and drag were small canned waves added on top. They did not know about his steps, turns and stops.

## How it is built now
| Part | Where | What it does |
|---|---|---|
| The model | `art/source/el-silbon/sack.py`, writes `sack.blend` and `Sack.glb` | One sack, two pieces: `Sack` (cloth, seen from both sides) and `SackInside` (dark lining). 25 bones, none parented to another: `Sack0` to `Sack3` down its length, `SackFatLeft/Right/Front/Back` for the bulge, two rings of eight around the mouth (`RimA0-7`, `RimB0-7`), `SackTail` for the gathered end in his fist. Shut, the rings are pulled to a knot. Open, they are spread to a round mouth |
| Weight | `Client/Heft` (shared with Krampus's chain) | A row of five points from his fist to the bottom. They fall, are pulled along, swing on and come to rest, and are pushed out of thick lines (his chest, head, legs) and the ground. `lead` says how much the move holds it, `exact` how closely it must be where the move wants it (the swing: never more than half a stud off). `drawn` is the pull the pose was drawn for, so it hangs as posed while he stands. Reports how hard it knocked into something, for the sounds |
| The sack on top of it | `Client/Sack` | Takes the fist, the layers of the move and the lines of his body, steps the weight, then places every bone: the length bones from the points, the bulge from how full and how squashed it is, both rings turned as a whole to face out of the mouth, the tail to the rim near his fist. Gives back where the bones inside it are |
| Everybody's view | `Client/Motion`, only `sack` and `bonesOut` | Fills in the fist, the layers `Held`, `Lead`, `Exact`, `SackDir`, `SackUp`, `Opened`, `Mouth`, `MouthDir`, `Fat`, the floor and his body, and calls `Client/Sack` |
| His own view | `Cinema/Hands` | The same sack with the same sums, hung from the fist he sees. Nothing is swapped there either |
| Measurements | `bag` in `Cinema/Moves/ElSilbon`, written by `art/source/el-silbon/moves.py` | Where the fist and the bottom are at rest, how thick it is, how loose and stiff, the knot, the rings |
| Into the body | `CinemaBuilders/NewSack` | Takes the upload, lines it up on the old sack's bones, welds it to the chest, removes the four old pieces, keeps the old body as `ServerStorage.Backup_20261227_ElSilbonBody` |
| Sounds | `Motion.knocked` in `Client/Effects`, `Client/Score` | `SackSoft`, `SackMid` or `SackHard` when it really knocks against him or the ground, by how hard, never two close together. `BoneDrop` when the bone he held goes back in |
| The same sums in Python | `art/source/tools/heft.py`, `motion.py` (`carry`) | To look at every move in Blender before it goes into the game: `art/source/el-silbon/play.py` |

- **Asset id:** `Sack.glb` is 70641648399503, uploaded for the game's group through Studio's `open_cloud_invoke`.
- **Numbers:** 0.37 MB. In the game its fist bone is at (0.58, 2.95, -0.62) from the root part and `Sack3` at (1.16, 1.4, 0.95).

## Checked
- **In Blender, 60 pictures a second, every bone:** walking, running, turning, stopping, the swing, counting, the finisher and back over the shoulder. The largest change of movement from one picture to the next is 0.37 studs while walking and 0.69 while the sack opens. In the swing the sack follows the move, which itself sweeps up to 3.8 studs a picture at its fastest.
- **The hit, in Blender:** at the moments the server counts the hit, the far end of the seen sack is within about 1 stud of the server's path. The touch radius is 2.1.
- **Luau check:** no findings in the changed scripts.
- **Not checked yet:** anything in Studio. Every move frame by frame in the game, as another player sees it, in his own view and on phone settings. The hit against the seen sack (`DevTools/SwingBench`). The finisher's start. The sounds by ear.

## Tools
- `DevTools/SackAudit`: plays a list of moves on a copy of the body in Edit and lists, for each part of it, the fastest bone, the hardest jolt, frames that jump, and how deep the sack gets into his body or the ground. `A.watch` does the same for what a running screen really shows.
- `art/source/el-silbon/play.py`: the same moves in Blender, with numbers and pictures.

## What failed or looked wrong on the way
- A waist like an hourglass when the second ring sat too low: it is at 1.25 studs from the rim now.
- A strap of cloth across the open mouth: the tail's cloth has to hang on `SackTail` alone.
- The rim flipped over when each ring bone was turned by itself: the whole ring is turned by the shortest way.
- Two ways to say "open" (the layer and the counting) jumped when one move followed the other: the larger of the two counts.
