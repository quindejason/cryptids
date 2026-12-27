# Animations that follow physics: what Brady said, and the plan
Brady, 27 Dec 2026, 02:41 ET, after the video of all six finishers:
> "I think wendigo looks best in terms of finishers, krampus basket isn't big enough to fit a player so u don't actually see their full body fall in, also yeti looks kinda bad also krampus chain throw is shit it doesn't come from his hand at all, it should be like a clear chain he throws from SOMEWHERE, with a clean animation off the chain flowing out of his hand, hitting smth, and then being reeled back. All animations need to be fully animated and follow physics properly, that's a big issue rn."

Before and after clip to Brady after **each** step, looked at frame by frame first. Nothing is published.

## 1. Krampus's chain
**What is wrong now** (`Client/Chain`): in his own view the chain starts at a made-up point beside the camera (`handOf`), not at the drawn hand. Every phase is a drawn curve (sine waves, straight lines), nothing has weight. It appears out of nothing and vanishes: he wears no chain that gets less.
**How it has to be:**
- A coil of chain with a hook on his belt, always visible. While the chain is out the coil is small.
- Wind-up: hips and shoulders turn back first, the hook swings on a short end and pulls the arm with it. Release with the whole body, the arm follows through.
- One chain from the coil through the hand to the hook. Links are fed out of the hand as the hook pulls them. The hook keeps the flight of `Shared/Chain`, because the server hits by it. The rest is a simulated rope: gravity, equal links, ground and walls.
- A hit: it wraps, goes tight, both feel the jerk. A miss: the hook strikes, falls, lies on the ground.
- Back: hand over hand, link by link through the hands and onto the coil. The body leans against the weight.
- In first person the same chain comes from the drawn hands.
**Rope:** `Shared/Rope`: Verlet with small sub-steps, constraints one after the other from the hand on. Research: sub-steps give a tight rope more than extra passes do, and a rope under tension only keeps its length if the constraints are solved one after another ([Cornell slides](https://www.cs.cornell.edu/courses/cs5643/2025sp/slides/13pbd.pdf), [rope paper](https://arxiv.org/pdf/2202.09714), [Verlet and Jakobsen](https://hugonyberg.github.io/RopePhysics.html)).
**Done when:** 0 frames in which the first link is further than 0.3 studs from the drawn hand, no link longer than 1.1 times its length, no jump between two phases; seen from his eyes, the victim's and from the side.

## 2. Krampus's basket and finisher
Too small, so nobody sees a whole body fall in. The opening has to fit every avatar size, his carrying pose changes with it. The full body goes in, seen from both sides.

## 3. The Yeti's finisher
The Wendigo's is the bar. Compare frame by frame: anticipation, contact, weight, timing, camera. A heavy body speeds up as it falls, the legs bend to take the weight, loose parts follow later.

## 4. All moves of all six
Look for: snapping, sliding feet, floating or stiff parts, things without weight, bodies that ignore gravity. Worst first.

## State
Nothing built yet (27 Dec, 02:45 ET). Branch `moves`, test copies on Brady's PC.

## Where it stands (27 Dec 2026, 03:55 ET)
Everything is on branch `moves`, nothing of it is on `main`. Studio was short of memory, so only the chain has been run so far.

**Chain (run once with bots in a test copy, no script errors).** `Client/Chain` is rewritten on `Client/Heft` (merged from branch `heft`; `Heft` got one change: `floor` may be a list, one height per point). One rope from the wind-up until it hangs on his belt again: phases whirl, out, held, drop, back. The links are counted from the hook, run through his left hand and down to a coil of 28 links welded to his `LowerTorso` (`wear`, `coil`). The hand point comes from the joints (`handOf`); in his own view from the copy `MonsterHands`, but only while the camera is near it (`drawn`). Hauling plays the act "Reel" (`Bodies.doing` tells what he is doing). Poses "Chain" and "Reel" are in `art/source/krampus/moves.py` and `view.py`.
- Seen in frames of that run: a miss works, the coil is on him, the chain leaves his left hand as joined links and comes back. Not good enough then: in his own view the links were huge in front of the camera while he hauled and nothing was seen flying out; from outside the wheel went over his head and the links were thin. Changed after that and **not run again yet**: links are the size of the coil's (`THICK`), the belt point in his own view is lower, his hands are lower, he bows less when he lets go.
- Never run: a hit (wrap, tight, heave, snap), a wall, another player's Krampus, a phone, the "done when" list above.

**Basket (written, never run).** `art/source/krampus/gear.py` and `rig.py` have a basket 4.6 across and 4.4 deep. The body can't be built from source now (the intermediate `low.blend` is gone), so `CinemaBuilders/Stretch` makes the uploaded basket that size when `CinemaBuilders/Body` builds him, and leaves a new file alone. For a body already in a place it has to be called once (its header says how). The victim curls up (`tuck` in the Victim spec, `Bodies.struggle`), falls 5.6 studs in 0.24 s as things fall, lands at 1.96, and nothing is hidden any more (`real`). To check in the game: does the stretched basket look right and sit on his back, do the straps still meet it, does the curled body fit below the rim at every avatar size, both views.

**Yeti's finisher (written, looked at in Blender renders only).** Why the old one looked bad, held against the Wendigo's: he stood nearly still for 1.5 s, the squeezes moved a fifth of a stud, nothing carried weight, and the camera sat behind his back so his body hid the victim. New keys in `art/source/yeti/moves.py`: down to take them, legs drive up and his back leans away from the load, a shake left and right, a hard arch at the snap, arms open and the body falls as things fall. `KillCam` films a hug from the front side (`HUG`). Times of the sounds are unchanged. To check in the game: both views, hands on the victim, the camera side, feet.

**Next:** when a Studio slot is free (`studio-slots.txt`): `put.sh krampus yeti`, run each, frames from all sides, fix, then a before and after clip for Brady for each (before: `kr/x.mp4` 13 to 15 s, `kr/f1.mp4`, `ye/f.mp4` 20 to 26 s in the test folder). Then the full pass.

## Stopped 27 Dec 2026, about 05:20 ET (usage limit)
- **Chain: works in the game.** Hit (hooked and dragged in), miss, hit on a log, hand over hand with slack on the ground, no script errors. Films in the test folder: `kr2/p.mp4` (side, 1.4 to 7.4 s is the best "after"), `kr2/h.mp4` (his own eyes, a hit). Links lighter and thicker for onlookers, none nearer than 2.4 studs to his own camera (that last change is not looked at yet). The clip for Brady is not cut yet (before: `kr/x.mp4` 13 to 15 s).
- **Basket: nearly.** Big basket sits on his back, body is lifted over and falls in (`kr2/n.mp4` 20 to 22.6 s). Measured in the game: the landed body sat off centre and an arm and the head poked through the wall. Last change (not run): basket 5.0 wide, victim keys moved (x -.3, z 1.0, y 1.15), camera leaves to the side. **Check the x sign:** the basket's x is the body's x (same direction), the measured body was at basket x -0.3, so the key probably needs x +.3, not -.3. `moves-krampus.rbxlx` has the 5.0 basket saved; run `put.sh krampus` before opening.
- **Yeti: not run in the game.** `put.sh yeti` is done except the last Krampus files.
- To aim the chain at a bot in a test: `Remotes.Action:FireServer("Ability", { who = model, look = ... })`. `H.watch(eye)`: x forward, y up, z right.

## 27 Dec 2026, 08:45 ET: chain, basket and Yeti are on `main`
- All three run in the game with bots and no errors (see CHANGELOG of this time for what was and was not tested). Clips sent to Brady: chain at 08:21, basket and Yeti at 08:45. Waiting for their opinion.
- The x sign question from 05:20 is settled: the key's x is his right, measured body now sits at basket x 0.1, z -0.1.
- **Next: the full pass** over every move of all six for snapping, sliding feet, stiff parts and props without weight, worst first. Known weak spots: the chain's wind-up swing is short; in his own view the chain sits low.
