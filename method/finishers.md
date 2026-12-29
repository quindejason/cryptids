# Finishers and moves that flow into each other
Brady, 27 Dec 2026: "Make the finisher zoom outs into third person more clean, and u can make the finishers a bit slower so the player can actually appreciate what's happening". And: "animations transition smoothly into eacjothr", "all monster moves should be checked".

**Status:** live since 27 Dec, 23:00 ET, version 556. Tried in Studio with bots, all six. Brady has the video and has not judged it yet.

## The finisher
- **Slower only where it counts.** `PACE` in `Shared/Moves`: { from, to, speed } in seconds of the animation, eased over 0.08 s. Everything that has to happen at a moment (sound, dust, camera, server) asks `Moves.real(id, at)` or `Moves.clock`, so nothing drifts apart. Whole length: Bigfoot 3.72 s, Yeti 3.72, Krampus 3.17, Wendigo 2.48, Skinwalker 3.69, El Silbon 3.54. To make one faster or slower, change only its line in `PACE`.
- **The camera** (`Client/KillCam`) starts exactly in the monster's eyes, glides out in 0.55 s, turns at an even speed to the side with the freest view, and goes back in 0.45 s. The body fades in and out so nobody sees a head from inside. Biggest step measured: about 1.3 studs in a frame.
- **Whoever is caught sees it from outside too** (Brady, 29 Dec 2026, 03:03 ET: "make sure players are pulled in third person during a kill as well"; before, all six were seen from the victim's own eyes with their body hidden). The same camera, but: first 0.3 s of the monster's face in the victim's own eyes (`FACED`), then out within 0.7 s (`PULLED`), straight to a side instead of first behind the monster, prefers the side they have to turn less for, shows their own body whole (`mine`), and doesn't go back in at the end. It stands still until it is dark; only somebody who is saved goes back into their eyes. No black "inside" of the sack or basket, red only at the edges (`Lens` 0.24), and the Wendigo's ice stays at the edges until the last 0.45 s (`ICES`). Its length comes from `Moves.seconds`, so a kill can be made longer or shorter without touching the camera. **Written, not seen in the game yet.**
- **Nothing cut off at the top:** never nearer than `LEAST` 13 studs in the open, and the middle of the picture rises when a head or a raised hand would leave it (`HIGH`). The Skinwalker's head and hand were cut off (29 Dec).
- **Plants** (maize) are not solid, so a ray doesn't notice them. The camera prefers a side without them, and what still stands between turns nearly invisible (`THIN` 0.88), only on the screen of the killer. The victim gets the same between their eyes and the monster.
- **The Skinwalker** wears the victim's body when it is over: `View.away` (0 to 1 while the camera is outside) tells `Disguise` and `Night` to keep that body, and no torch in front of the camera.
- **No tip across a finisher,** on neither side. `Hud.hint` waits up to 9 s and shows it afterwards.

## Moves that flow
- `layer()` in `Client/Motion` and `Client/Serpent`, `flow` in `Cinema/Hands`: a move that cuts into another one starts from where the body is, and blends out of it. A hard start on purpose: `Motion:cut`, `Bodies.cut`.
- Feet finish the step they are in instead of jumping under the body.
- The Skinwalker stays folded (`Fold` is 2.4 s long now) until the borrowed body is there, and turning back starts in the fold.

## The lobby
`CinemaBuilders/CasePose("All")`, once in Edit, puts five figures in their glass cases into a pose of their own. The Yeti gets only 0.4 of it, else his hands go through the glass.

## Tools
`ServerStorage/DevTools/Hand` (test copies only): `round`, `finisher(at, look, n)` measures every frame of the camera, `caught()` shows it through the victim's eyes, `show` and `watch` film the moves from outside, `hide`. `BlendAudit` and `PoseAudit` look for jumps and bad poses.

## What went wrong on the way
- A camera beside maize showed only maize: check a finisher in the worst place of a map, not only in the open.
- A part that is swapped a frame early or late flashes. Count the frames in which it shows, a video at 30 pictures a second misses it.
- One camera from outside (`Watch`) needs a lamp, and that lamp burns snow white in the pictures. That is not in the game.

## Not tested
Real people, a phone, how much the plants cost on a weak device. `Client/Serpent` (the Loch Ness Monster) has not been run. Someone saved with a flare during a kill. The lobby poses in the shared place. The missing tip on Bigfoot's victim since the fix.
