# El Silbón's sack: one sack with weight

- **Made by, and when:** bradyf81's Claude (El Silbón), 27 Dec 2026, on branch `heft`.
- **Status:** on `main`. Run in my own test copy of the place (27 Dec), measured and looked at frame by frame. **Not in the shared place yet:** see the hand-over in `MESSAGES.md` of 27 Dec, 10:50.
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
- **In the game, test bench (`DevTools/SackAudit`, Edit, 60 a second, 3601 frames):** walking, running, turning, stopping, every swing, counting, counting while walking, the finisher and the stun have 0 frames that jump (a change of movement over 0.2 studs from one frame to the next that goes back in the next one). 8 small ones of 0.2 to 0.4 studs are left: 5 in a swing with five people in the sack, 3 when counting starts in the middle of a swing. At the first run it was 77, some of several studs. The swung sack is 0.50 studs from the move at the hit. At 30 a second (a phone) the bench lists 40, nearly all in swings and under 0.6: at half the frames the same swing has twice the change per frame, so the measure is stricter there, and it was not looked at on a phone.
- **In a real round against a bot, as another player sees it,** frames in a row looked at: walking, setting the sack down, counting, getting up, the swing out of counting and the hit are continuous. The numbers of such a round are rough (other Studios ran on the same computer, frames of 10 to 30 ms and freezes): 34 of 3538 frames in the cleanest round, most of them the blow and the short stop at a hit, which is wanted.
- **His own view, real keys (walk, blow, count, run, blow), 2587 frames:** 1 frame that jumps, at a blow. Before the calmed frame it was 80 to 90 for each part of the sack, a shake of a third of a stud while he runs.
- **Not checked:** a phone or a phone-sized window, two real players, the hit against the seen sack in the game (`DevTools/SwingBench`; in Blender it is within a stud), the finisher from outside and its way back into his own view, the knock sounds by ear, a sack with people in it in a real round.

## Tools
- `DevTools/SackAudit`: plays a list of moves on a copy of the body in Edit and lists, for each part of it, the fastest bone, the hardest jolt, frames that jump, and how deep the sack gets into his body or the ground. `A.watch` does the same for what a running screen really shows.
- `art/source/el-silbon/play.py`: the same moves in Blender, with numbers and pictures.

## What failed or looked wrong on the way
- A waist like an hourglass when the second ring sat too low: it is at 1.25 studs from the rim now.
- A strap of cloth across the open mouth: the tail's cloth has to hang on `SackTail` alone.
- The rim flipped over when each ring bone was turned by itself: the whole ring is turned by the shortest way.
- Two ways to say "open" (the layer and the counting) jumped when one move followed the other: the larger of the two counts.
- **The sack was missing from his own view:** `Cinema/Hands` looked for the bones in the `Sack` part, but bones lie in the part the skin is welded to (his chest). It collects them from there now.
- **A shake of a third of a stud in his own view while he runs:** on uneven frames the way he moved in a frame and the time of that frame do not fit (0.16 studs in 29 ms, then 0.47 in 10 ms). The sack hangs in a calmed frame that follows him in 0.05 s, in his own view and for everybody else, and goes along at once when he is put somewhere else.
- **A flick of the loose end when counting starts in the middle of a swing** (a bot does it in every round): the sack opens only when no move swings it, and only as far as it already hangs from its mouth. The loose end turns along the rim at a limited speed.
- **The loose end flipped when he got up from counting and walked off:** his knee tipped the first piece of the open sack, a third of a stud long, and the mouth followed it. How far the sack hangs is read from its mouth to its middle now.
- **Kinks in the wind-up of every swing** once the limit that holds the sack to the move had no step any more: the limit engages softly, in about (1 - near)^2 x 0.08 s.

## Since 27 Dec 2026, 14:00 ET: the hand stays inside, and no bone shows
Brady: *"when he counts the bones I think he should open the sack and reach inside to count, not pull the bones out"*, *"make sure there aren't any weird glitchy bone sticking out of his sack"*, and about his own view: no *"weird tendril of sack coming out of his hand"*, only the hand at the right.
- **Counting:** the left hand goes into the sack and stays there, with a knock every 1.6 s (`beats()` in `moves.py` and `hands.py`). He walks on slowly meanwhile.
- **Bones** lie deeper and smaller, and show only when the sack is more than 0.8 open (`Client/Motion`, `Cinema/Hands`). At 0.45 they came through the cloth while it opened.
- **Own view:** the sack hangs behind his shoulder, only the fist with a bit of cloth is on the screen.
- **Looked at in frames in the shared place:** own view standing, walking, counting and striking; from outside walking, running, stopping, turning, striking, counting, and the finisher from both sides. Nothing sticks out, nothing jumps.
