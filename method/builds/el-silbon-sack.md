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

## 28 Dec 2026: it lies in his fist, the loose end is calm, and a person fits into it
The owner: *"sack doesn't sit well in his hand"*, *"the tail of the sack wiggles too much"*, *"when dragging someone in, the sack is squished and must be longer and larger"*. The model is the same: **no new `Sack.glb`**. Heft, and with it Krampus's chain, is untouched.

**1. In his hand.** The neck and the loose end were turned by the bag that swings behind his back, so they turned inside his fist.
- Now his fist turns them (`Sack.neck`, `grip` in `Client/Motion` and `Cinema/Hands`). The cloth bends where it leaves the fist and gives way only to a pull right across his hand (over 75 degrees).
- His thumb closes round the cloth (`THUMB`, the same numbers in both files). It stuck straight out of the fist.
- The bag no longer swings through the arm he carries it with (it was 0.52 studs deep in it when he stopped). The arm counts only once the bag is home. Otherwise the bag stays hanging on his elbow on its way back.
- Own view: a new turn of the right hand at rest, at the hit and while he counts (`hands.py`, `Cinema/Views/ElSilbon`). While he counts his fist holds the rim from the right, and the loose end no longer lies across the open mouth.

**2. The loose end.** How far it turns in his fist, and how far its tip moves on his chest, 60 pictures a second:

| | before | now |
|---|---|---|
| walks | 36.5 degrees, 0.49 studs, 1.77 studs a second | 2.7 degrees, 0.04, 0.13 |
| runs | 17.9, 0.13, 0.40 | 1.4, 0.01, 0.03 |
| stops | 38.6, 0.48, 1.16 | 2.6, 0.03, 0.08 |
| turns while he runs | 57.8, 0.57, 1.11 | 4.8, 0.05, 0.08 |
| stands | 3.7, 0.05 | 0.5, 0.00 |

Cloth to palm while he moves: 0.02 to 0.03 studs.

**3. The finisher.** Two new layers in the move: `Long` (how much longer the sack, how much wider its mouth) and `Gulp` (a bulge that goes from the mouth to the bottom).
- The sack lies past his right knee, open towards the person, and his fist holds the rim (`DOWN`, `KNEEL`, `Kill`, `Victim` in `moves.py`).
- Length of the cloth, seconds in the test scene (it starts at 0.5): 4.3 at 1.4, 4.8 at 1.65, 5.3 at 2.0, 5.6 at 2.65, 5.3 when it hangs at 3.4, 3.5 on his shoulder. Before: 2.6 all the time while it swallowed, 3.6 on his shoulder.
- Thickness behind the mouth: up to 4.7 x 3.5 studs, before 3.1 x 3.0. The bulge in the lower half grows from 2.3 x 1.8 to 3.9 x 2.4.
- `Exact` = 1 while it opens and swallows. Left to its weight the bag caught on his knee and folded up from 5 of 13 beginnings (standing, running, stopping, with two people in it). Now all 13 end the same, at most 0.15 studs off the line.

**The rim.** An open ring keeps its own turn and goes on from there, at 10 radians a second at most (`ring.faces` in `Client/Sack`). Worked out anew in every frame it flipped by 1.2 studs once the neck was turned by his fist.

**Checked** in Blender with the game's own Luau (`art/source/el-silbon/real.py` runs it, `sack_look.py` makes pictures and numbers), in frame sheets of walking, the swing, counting, the finisher, the stun, the pulls and his own view:
- Hardest change of movement from one frame to the next: counting 0.15 studs (before 0.10), finisher 0.26 (before 0.19), the swing 0.71 as before.
- Back on his shoulder from 26 of 28 ends (counting stopped at any time, swings, stuns, the finisher). The other two are the ones with four people in it, see below.
- Luau check: no findings.

**Not checked:** anything in Studio or in a round, two players, a phone.

**Still not perfect**
- With four people in it the sack hangs 0.7 to 1.2 studs from its place after counting, as before.
- If he gets up from counting while he turns left by 150 degrees, the bag jumps 0.95 studs in one frame, as before.
- For about a quarter of a second, while it comes off or goes back on his shoulder, cloth passes through his forearm (counting up to 0.41 studs, before 0.47; finisher 0.34, before 0.20). While he holds the rim open for the person, it is up to 0.22 studs in his wrist.
- In the finisher the sack reaches about 5 studs to his right and back: next to a wall it goes into the wall.
- `art/source/tools/motion.py` does not know `grip`, `Long` and `Gulp`, so `play.py` still shows the old neck. Use `sack_look.py`.

## 30 Dec 2026: over the shoulder, not a snake
Brady, 20:13 ET: "el silbon sack looks dumb in his hand it looks like a snake rather than an actual sack resting on his shoulder".
- **Why it looked like that:** a long thin tube of cloth ran from the bag through his fist and out below it. In his own view that tube is all you see. From behind the bag was narrow.
- **Now** (`art/source/el-silbon/bag.py`, same bones, so no move had to change): a rope round the neck right behind the fist, pleats that are as wide as the shoulder half a stud further on, a short ruffle below the little finger, a fuller bag that hangs lower. Own pictures, because his eyes are half a stud away. `bag_straw.py` makes the scarecrow's colours for the same mesh.
- **Files:** model 108384802513682 (SilbonSack5; 3 and 4 are older tries), colour 87934794778064, scarecrow's colour 134926154159566, normal 130874389629780, roughness 106565826938356. 8,460 triangles, inside 3,300. `CinemaBuilders/SackShape` puts it on his body and the scarecrow's; the lobby figure comes from `CasePose("ElSilbon")`.
- **Numbers, all of them looks only:** `open` in `Cinema/Moves/ElSilbon` 1.05, 0.56 (the open sack had a waist), right wrist at rest in `hands.py`/`Views` (.86, -.78, -1.50), `w.slip` 0.3 in `Cinema/Hands`.
- **Learned in Studio, not visible in Blender:** (1) `DoubleSided` cloth over a dark lining comes through the lining as soon as the bones pull the sack open. So the cloth is one-sided, and only what has no lining (neck, ruffle) has a back modelled in. (2) A dark lining up in the narrow neck shows as black shreds in a swing, so it starts below the neck.
- **Seen in Studio, own copy, 800 scripts:** as him standing, running, whistle, counting, swing at nothing, hit, stunned by a flare, one whole catch; from outside standing on the map; body, lobby figure and scarecrow in Edit. No script errors in the output. **Only in Blender with the game's own scripts:** walking, running and swinging from outside. The film before the round never shows the sack; the closing uses his body.
- **Not tested:** vault, pulling somebody out, smashing, the closing, a phone, the scarecrow in a round, two real players. **Known:** the shoulder and sleeve press up to about 0.3 studs into the cloth (hidden in it, a few torn sleeve edges peep out at the front).

## 30 Dec 2026, second round: the handle as real as the bag
Brady, 20:51 ET, on the pictures of the first round: "The sack starts out too cartoonish and gets realistic rlly fast, try to blend it better and make the handle a lil less cartoonish and stuff". The shape stayed.
- **Why:** the bag's colours are painted, neck, end and rope were made of even noise, even folds and a clean striped rope, and the change took a third of a stud.
- **Now, all in `bag.py`:** `paint` lays pieces of the bag's own painted cloth over each other up to the rope (12, turned, soft ragged edges), and changes over from .55 to 1.75 studs with a torn edge. Dirt and grease at the grip, dark deep in the folds, worn along the top. `pleat` and `folds` make folds of uneven width. The rope has three strands, frayed ends and loose fibres (`loose`).
- **Sleeve edges that peeped out** under the sack: `bag_sleeve.py` measures them while he stands and writes `bag_over.json`, `bag.py` lifts the cloth over them. Only up to .085 studs and once: with more, or twice, it grows into bulges.
- **In use:** model 104224207644531 (SilbonSack6), colour 103713344656501, scarecrow's colour 122137847616297, normal 79255775888791, roughness 74900313244434. Sack 16,372 triangles (8,460 before), inside 3,300. `SackShape` = 4. Older tries, not used: 108384802513682, 98967410668751, 139250784555461, 102094628655829, 110505266192311, 79457466288797, 70885097772726, 105200688791018, 122724488805278.
- **Files:** `art/source/el-silbon/files/`: `sack.blend` goes into `bag.py`, `bag.blend` comes out; export and pictures beside it. Run from that copy it gives the same picture. The scarecrow's picture needs `bag_straw.py` first.
- **Learned:** (1) Roblox makes 1024 of a 2048 picture. Paint large, but bring it to 1024 yourself, and no thread thinner than 4 points of that. (2) 34 threads a stud looked like a chequered towel half a stud from his eyes; it is 60 there and 42 on the bag. (3) Pictures just uploaded stay white in Studio for a minute or more, also in Play. That is no mistake in the builder; look again before you search. `PreloadAsync` said Failure for pictures that did show.
- **Seen in Studio, own copy:** as him standing, counting and one swing at nothing; from outside, lower part of the sack only; lobby figure and scarecrow in Edit. The builder ran on bodies with the old sack, a second run changed nothing. No script errors.
- **Not tested with this mesh:** a catch, being stunned, running and whistling (seen with the first round's mesh, same bones). **Never tested:** vault, pulling somebody out, smashing, the closing, a phone (twice the triangles), the scarecrow in a round, two real players. **Known:** on the lobby figure a hole in the sleeve shows a bit of the sack.
