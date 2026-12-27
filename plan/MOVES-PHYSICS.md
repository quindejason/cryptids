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

## Where it stands (27 Dec 2026, 03:00 ET, stopped because the usage limit was reached)
Everything is on branch `moves`, nothing of it is on `main`, **nothing has been run in Studio yet**.
- `Client/Chain` is rewritten on `Client/Heft` (merged from branch `heft`; no `Shared/Rope`). One rope from the wind-up until it hangs on his belt again: phases whirl, out, held, drop, back. The links are counted from the hook, run through his left hand and down to a coil of links welded to his `LowerTorso` (`wear`, `coil`). The hand point is worked out from the joints (`handOf`), in his own view from the copy `MonsterHands` under the camera. `Heft` got one change: `floor` may be a list, one height per point.
- New poses "Chain" (a wheel beside him, underhand, let go at .62) and "Reel" (hand over hand, 0.6 s a cycle) in `art/source/krampus/moves.py` and `view.py`, exported to `Cinema/Moves/Krampus` and `Cinema/Views/Krampus`. Looked at in Blender only: readable from outside; in his own view the furry forearm still covers much of the lower left when he lets go.
- Still to do for the chain: put the scripts into `moves-krampus.rbxlx` and run it (expect script errors, it was never run), check `Chain.luau` still has every name it uses (`Flight`, `A`, `Bodies`, `Eyes`, `View`, `Sounds`, `Debris`, `pi`, `V3`, `CF` come from the old head of the file), play "Reel" from `Client/Chain` even while the act "Chain" is still running (now it waits for `Bodies.free`) and slower while somebody is on it, look whether the server's `A.Miss` (0.8 s) and the start point in `Game/Combat` still fit what is seen, then frames from his eyes, the victim's and the side against the "done when" list above, and a before and after clip for Brady (before: `kr/x.mp4` at 13 to 15 s in the test folder).
- Then, in this order: the basket, the Yeti's finisher, the full pass.
