# Dragging a hider out, Hunger and the Chilling Whistle: Wendigo and El Silbón

Made 28 Dec 2026. Body: `Cinema/Moves/{Wendigo,ElSilbon}.luau`. Own view: `Cinema/Views/...`. New acts: `Pull` (closet, outhouse, confessional, hut, thicket), `PullLow` (under a bed, log, snow cave, roots, canoe, jar, cart). `Howl` and `Chill` replace the first, hand-written versions; their length and moments are the same.

## Files
| File (in `art/source/`) | What |
|---|---|
| `wendigo/reach.py` | Both monsters. A hand is a place (palm, way the fingers point, back of the hand, way the elbow points) and shoulder, elbow and wrist are worked out from it. `hider(t)` is where the one who is dragged out is, with the sums of `Shared/Drag` |
| `wendigo/pulls.py`, `el-silbon/pulls.py` | The body: one track for every part, each with times of its own |
| `wendigo/own_view.py` | While a hand holds something, the own view shows the hand of the body, seen from where the game puts the camera |
| `wendigo/pulls_view.py`, `el-silbon/pulls_view.py` | Camera, brim or antlers, and the hands before and after the hold |
| `wendigo/pull_look.py`, `pull_sheet.py` | Pictures of an act from any side or in the own view (wide or upright phone), and `numbers` |
| `wendigo/pull_out.py` | `python pull_out.py wendigo` or `el-silbon`: writes only these acts into the four game files. Every other line stays as it is, because some of them are hand-made |

`moves.py`, `view.py` (Wendigo) and `hands.py` (El Silbón) load these acts at the end. **Don't write the whole Luau files with the old exporters:** the hand-made lines would be lost.

## Moments
`Pull`, `PullLow`: 1.55 s, brace .20, grip .46, hit .92, up 1.25, blend .10 / .30 (own view .08 / .30). They stand 5 studs ahead inside; the monster goes 2.4 back from grip to hit; they are set down 4.5 ahead.
`Howl`: 2.2 s, shriek .62 to 1.24, drop at 1.5. `Chill`: 1.7 s, the blow leaves him at .90.

## How each one moves
- **Wendigo, Pull.** Left hand slaps the edge, body folds, and from .20 to .345 it is dead still while the skull tips over to look in. The right claw goes in (fastest joint: 23 degrees in a sixtieth of a second, the one intended snap) and closes on the outer shoulder. Then it sits back: hips sink .24 of a body height, arm almost straight until about .85, elbow bends last. The antlers come after.
- **Wendigo, PullLow.** Folds in half with the heels laid back (26 to 28 degrees) and stands up under the weight, legs first.
- **Wendigo, Howl.** Claws dug into its belly, one arm over the other; the throw goes hips, ribs, neck, jaw, arms, claws. Left arm high, right arm low and wide. Shiver every .056 s, never the same size twice.
- **El Silbón, Pull and PullLow.** The left hand does everything, the right one never leaves the sack. Brim first, then the head, then he folds from the hips. His arm is 2.95 studs and his shoulder 8.8 up, so he stays folded until they stand and only then straightens. He throws himself back at once; the elbow is nearly straight from .65 to .88.
- **El Silbón, Chill.** Breath in: hips, ribs, head back, the open palm comes up under his chin. He bends over it and blows, as one blows ash off a palm; hand and view go out with it, then brim and fingers shake until 1.26.

## Things that went wrong, so nobody does them again
- **The trunk must not rear up in the heave:** the arm gets too short and the hand lets go of them. Sit back and sink instead. `pulls.py` prints `TOO SHORT` when it happens.
- **An upper arm turned more than 80 degrees sideways spins on its way back.** Point the elbow lower. It prints `TURNED TOO FAR`.
- **Somebody lying under a bed is dragged by the shoulder, head first:** `Game/Hides` lays them with the head to the opening.
- **Own view, low places:** the game never looks lower than 4.5 studs under the eye, so the view goes down with the skull (`Cam` up -3 to -3.75).
- **The Wendigo's bracing hand covered them on a narrow screen.** In its own view it stands .45 further out than on its body.
- **El Silbón's hand went up through his brim in the whistle.** It is a good .8 under his mouth now.

## Checked
Looked at every act from the side, three-quarter and front, and in the own view (16:9 and an upright phone), with a grey man of 5 studs, 14 to 21 pictures each, several rounds. Measured every sixtieth of a second: the palm stays within .22 studs of its place on them (Wendigo) and .12 (El Silbón), knees and elbows bend the right way.
- The Wendigo's hoof tips go .15 into the ground at the deepest fold of `PullLow` (its other poses go .25 to .3), its claws .04 for a moment. El Silbón: nothing.
- The sack never touches his head or his hip. While he is folded the back of the straw brim presses up to .3 studs (.4 for a moment in `PullLow`) into the soft neck of the sack.

**Not checked here:** nothing was run in Studio. The pictures don't show the steps the game makes while the root goes back, real avatars with hair and hats, or the hiding places themselves (the bracing hand rests about 3 studs ahead of the root, a good 6 up in `Pull`, and about 3 up in `PullLow`).
