# How a survivor moves
Brady, 27 Dec 2026: "animations r prob the most important thing, second to models and sound effects", "make those environmental animations and monster animations and player animations and EVERYTHIGN be super duper high quality and clean asf, unlike it is rn."

**Status:** on the branch `player-moves`. **It has never run in Roblox yet.** Everything below was tried outside Studio only (see Test). Before it goes anywhere it has to be looked at in Studio: own view, another player, bots, a real round.

## What it replaces
Three stock Roblox tracks (idle, walk, run), and limbs that were bent by code for everything else. Now every move is drawn in Blender, and one script plays them on any avatar. Bought or worn animation packs don't show in a round.

## The parts
| What | Where |
|---|---|
| The drawings: walk, jog, sprint, sneak | `art/source/survivor/gaits.py` |
| All other moves: standing, looking round, hurt, tired, three climbs, falling, three hiding poses, eight tasks, throw, show, pick up | `art/source/survivor/clips.py` |
| The body they are drawn on, knees and elbows | `art/source/survivor/r15.py` |
| Into the game: 40 numbers a picture | `export.py` writes `Cinema/Acts/<Set>.luau`, read by `Shared/Acts` |
| Playing them | `Client/Gait` works out the whole body once a frame, `Client/Bodies` puts it on the joints |
| Footsteps | `Gait.onFoot` tells `Client/Steps` when a foot really comes down |

Change a move: edit `clips.py` or `gaits.py`, run `check.py` (finds flicks, hands too near to the shoulder, legs that are too short), look at it with `look.py` in Blender, run `export.py`, then the test.

## Rules that made the difference
- **Knees and elbows are built on their hinge,** never on "the knee points there". When a heel comes up behind, or an arm is straight, that second way turns over from one picture to the next (up to 255 degrees).
- **A hand nearer than 0.75 to its shoulder, or an ankle that near to its hip, makes the limb spin.** Draw such a pose with joint angles, or keep away from it.
- **The part of the foot that is on the ground stays there.** The ankle rolls round the heel and the toes. Without that a foot slides although the drawing is right.
- **Whatever is new starts with the old pose and its speed,** and only the difference fades. A foot in the air keeps its speed too.
- **Nothing starts at full speed.** Leaning, crouching and shifting weight ease in and out.
- **A foot that stands too far away takes a quick step.** It never slides back.
- **A hard stop:** one foot lands in front and holds, the body settles over it, and the standing pose is mirrored so that this foot stays in front.
- **Landing:** the legs reach for the ground before it is there, then the knees give way.
- **Stairs:** the front of the foot decides on which step it stands. The body goes up evenly.
- **A climb follows the place, not the clock:** the hand is on the wood when they are above it. Heights above the wood are the same for everybody, below it the leg's own length counts.
- **Input is never delayed.** Speed, hitbox and the moment a throw leaves the hand are unchanged.

## Test without Studio
`art/source/survivor/test` runs the real `Client/Gait` with the real data on made-up ground, 60 pictures a second, in seconds. Needs a Python with numpy (the one inside Blender works).
- `all.py` runs all 21 scenes, `all.py slim small wide` other bodies, `all.py normal stairs` one scene. It lists feet that slide or go into the ground, joints that jerk and legs that don't reach, with the time.
- `FPS=15 sim.py stairs` plays it as on a weak phone (30 and 15 tried on seven scenes: nothing blows up, feet stay planted).
- `DBG=1.6,1.8,L sim.py stairs` prints the left leg picture by picture.
- `view.py` in Blender draws pictures in a row. **Look at them too:** the numbers were fine while the hard stop looked like falling over backwards.
- `film.py` films a dressed test body, for somebody who wants to judge a move on a phone. It showed at once that the arms stood too far out, which no side view and no number did.
- It knows how a body is built only from the usual R15 measures, and has no physics. It can't judge the look in the game, first person, hands on real handles, or the cost.

Last result, four bodies: no flips, nothing that isn't a number. Biggest jerks left are the first step after standing and take-off for a climb (about 35 degrees a picture), and a turn on the spot in a sprint (40).

## Not done
- Everything in Studio (above), then before and after for Brady.
- Hands on the real handles of a task (`WorkAt`), doors, sitting, lobby.
- Lying down in a log: the feet may go 0.2 to 0.3 studs into the floor for a moment.

## Where to carry on (paused 27 Dec 2026, 08:25 ET, weekly usage limit)

`main` up to 1275bee is merged in, the Luau check finds nothing. The scenes were not run again after that merge: run `all.py` first. Still nothing has run in Roblox.

1. Film the other scenes with `film.py` from the front, the side and the back, as was done for walking and running: idle, creep, hurt, tired, lamp, carry, throw, work1, work2, hide, strafe. The arms standing too far out only showed there.
2. The flashlight is a real model now (`Client/HandLamp`, held by its ribs, 0.72 behind the glass). See if the lamp arm and the grip still fit it.
3. In Studio, on the regular turn: film how it is now, then the new moves (own view, another player, bots, climbs, stairs, hiding places, tasks at their real handles, the stumble).
4. A clip of the test body is with Brady since 04:35 ET: walk and stop, climbs, stairs and landing. No answer yet.
