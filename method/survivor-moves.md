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

## The flare is thrown (2026-12-29 23:34 ET, Brady: "we should add a throwing animation for the flare")
Seen in Studio on 30 Dec, 00:14 to 00:22 ET (Krampus's map, a computer, bots). Clip `Flare` in `clips.py` (0.80 s, 60 pictures a second), `Client/FlareThrow`, the arm layer in `Client/Gait`.
- **The rules don't change:** the server decides at the press, as before. Only the picture comes later: flash, roar and hint now come when the flare arrives, about 0.16 s after the server's word (0.24 s at most).
- **Marks:** lit at 0.04 s, arm drawn back at 0.09, let go at 0.135. From drawn back to let go is 0.045 s, as in a real throw (42 to 58 ms, [measured on throwers](https://pmc.ncbi.nlm.nih.gov/articles/PMC3445080)). The other 0.66 s are the arm swinging across the body and coming down.
- **The wind-up hides the wait:** your own arm goes back at the press and waits drawn back until the server answers, then it whips. Everybody else sees it from 0.045 s on. No answer: the arm comes down.
- **Order:** chest first, then upper arm, then elbow. Elbow about 95 degrees drawn back, about 25 at the release. While moving the chest takes 0.7 of its share, the legs run on.
- **Something in the left hand:** the others see the right arm throw (mirrored). In your own view the thing dips out of the picture and comes back.
- **Flight:** 170 studs a second, 0.05 to 0.15 s to the monster. A miss lands, bounces and burns out in 2.4 s.
- **Your own arm:** the cut end of the upper arm showed as a block in the middle of the picture. An arm stretched far out needs a straight elbow (`bend` in `Arms.put`, 50 to 4 degrees) and has to point down out of the picture.
- **Only Studio showed it:** (1) a trail starts right before your own eyes, so its old end looked like a white plank. It gets thin at once (`THIN`). (2) With a present in both arms the right arm didn't throw: the hold under the box is laid on last and has to let go of that arm while it throws (`Gait`, "Front").
- **Known:** somebody whose hands are on a task (`Working`) shows no arm move, the flare still flies.
- **Look without Studio:** `tools/flare_test.py` runs the real script and writes `rows.json`, `art/source/survivor/flare_view.py` draws it from the thrower's eyes, `test/sim.py flare` puts it over running legs.

## Not done
- Everything in Studio (above), then before and after for Brady.
- Hands on the real handles of a task (`WorkAt`), doors, sitting, lobby.
- Lying down in a log: the feet may go 0.2 to 0.3 studs into the floor for a moment.

## In the shared place since 27 Dec 2026, 13:08 ET (version 504)
Filmed in Studio against the old moves, from the side and through the own eyes: walk, sprint, hard stop, turn, creep, hurt, climb, lighting a fire, digging. No errors. Not judged by Brady yet, not tried by two real people.

## Nobody jumps over what others have to climb (Brady, 27 Dec 2026, 13:22 ET)
*"rn vaulting is useless for survivors cuz monsters can jump at full speed over obstacles ... just give monsters a small Hop in case they need to climb up hills ... give the player small hops but make them vault over things"*, and out of breath *"they climb lver things much slower, so they can only loop for however long they have stamina"*.
- **`Config.Hop`** gives everybody one small hop, monsters and survivors. A monster gets over 1.9 studs and stops at 2.2 (measured walking and hopping against walls from 1 to 6 studs, with the Wendigo).
- **Survivors climb with the vault key.** Without breath the same climb takes much longer (`Vault.Tired`).
- **`DevTools/WayCheck`** walks every map without jumping and lists each task, box and hiding place that can't be reached. All of them can on the Wendigo's, El Silbón's, Bigfoot's and the Yeti's map. Still only by a jump: Box5 and Hide6 with Krampus, three places with the Skinwalker.
- **Traps:** `UseJumpPower` must be false or `JumpHeight` does nothing. Shins without mass slid over fences. A path starts at the feet, not at the middle of the body. Two hops need a pause between them.
