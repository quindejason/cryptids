# Living bodies: feet that lie on a hill, heads that turn first
Brady, 28 Dec 2026, asked for procedural movement and inverse kinematics on top of the animations we have, "to eliminate stiff, robotic-looking movement where unintended", without touching combat, hit boxes, speed or how clever a monster is. And: "be very careful and check everything before fully saving them to decide if it looks better or worse".

**Status: built and tested outside Studio, switched off, not in any place yet. Nobody has seen it move. The scripts are on the branch `claude/project-thread-e06uim` until the trial.** It goes in only if the trial below looks better.

![Bigfoot on a 20 degree hill, now and new](../art/living/feet-on-a-hill.png)

## What the check of our bodies found
| Who | What it already does | What was stiff | Now |
|---|---|---|---|
| El Silbón, Bigfoot, Yeti, Mothman, Chupacabra | Steps planted by a solver, no sliding, follows heights and stairs, hips give way | The sole stayed level on a hill: toes in the ground, heel in the air | The sole lies on the slope, up to 20 to 26 degrees |
| Skinwalker (`Double`, the body he has today; check the new one again) | The same | The same, but its heel is high by design | Up to 12 degrees only |
| Wendigo, Krampus | The same, on hooves | Nothing: they stand on the tip of a hoof | Feet left alone. Only the head |
| All eight | Head follows the nearest survivor | It looked through walls and at people in hiding places, at once, head and chest together | It must be able to see them. A moment to react, then the head, then the chest, each monster in its own way. It hears a noise |
| Loch Ness Monster | Its own neck (`Client/Serpent`) | Nothing found | Not touched |
| Survivors | Feet locked, slopes, stairs (`Client/Gait`) | Nothing found on paper | Not touched. Watch them in the trial |
| Sack, wings, chains, heavy bellies | Their own solvers | Nothing found | Not touched |

**Why not Roblox's `IKControl` here:** all our joints are written by script in `PreSimulation`. That is after `IKControl` has run, so its result is overwritten and never seen. Our own solver (`Client/Motion`) already does the same work. `IKControl` is right for bodies that play normal animations.

**Where it would hurt, so we don't do it:** hooves tilted flat; the chest turning while on all fours (it pulls the hands off the ground); anything during a kill, a stun, a pose, a jump or a film; reaching for a survivor outside an attack, because the arm is a player's warning.

**Found on the way, not changed:** on stairs the toes of a monster can go up to 0.7 studs into the next step. It was like that before and is the same with this on. A good next step if the trial goes well.

## How it works
- `Client/Living`: one line of numbers for each monster (`Ways`), who it can see, and the two hooks into `Client/Motion`.
- `Client/Gaze` and `Client/Slope`: only sums, no game in them. They work in any game.
- `Client/Motion` and `Client/Bodies` ask `Living.on(...)`. Without it, every line does what it did before.
- Only on each player's own screen. The server, hit boxes and speeds know nothing about it.

**The characters are a Claude's first guesses. Nobody has chosen them:** El Silbón slow and sure, the chest comes 0.4 s after the head. The Wendigo like a deer: still, then the head is simply there, and the chest comes a second later. Mothman like an owl. Bigfoot and the Yeti turn with the shoulders. The Skinwalker is a little late and holds its head crooked too long.

## Switches
The first one that says something wins. The first two can be changed while the game runs.
1. Attribute `Living` (true or false) on one monster
2. Attribute `Living` on `workspace`
3. `Config.Living.On`, false as delivered

**To see what it does:** attribute `LivingShow` on `workspace`. Green: a standing foot and how the ground lies there. Orange: a foot in the air. Blue: the leg. Red: where it looks. White: at whom.

**To take it out:** `Config.Living.On = false`. Everything is as before at once.

## The trial in Studio: El Silbón first, then the survivors
El Silbón, because he has flat feet and both halves work on him. For whoever holds the shared place, once their own work is done. About 30 to 45 minutes.

1. **Save a way back.** Copy `Client/Motion`, `Client/Bodies` and `Shared/Config` to `ServerStorage` as `Backup_<date>_Living`.
2. **Compare first.** Read the live `Motion`, `Bodies` and `Config`. If they are newer than this branch, put only the marked lines in (search for `living` and `Living`), don't paste the whole script.
3. **Bring in** `Client/Living`, `Client/Gaze`, `Client/Slope`. Leave `Config.Living.On = false`.
4. **Play once with it off.** Nothing may look different and nothing may be red in the output.
5. **Choose him with F2:** El Silbón, play as survivor, "can't be caught".
6. **Record each scene twice,** same path, same camera: `workspace` attribute `Living` false, then true.

| Scene | Look at | Better means |
|---|---|---|
| He stands on a hill, seen from the side at foot height | Soles | Flat on the ground, no toes in it, no heel in the air |
| He walks up, down and across the hill | Feet, knees, hips | No sliding, no knee that snaps, no bobbing |
| He walks from level ground onto the hill and stops | The change | The foot turns while it is in the air, not after it stands |
| Stairs and a doorstep | Toes | No worse than before (they go into the step today too) |
| You come out from behind a wall, 30 studs away | Head, then chest | A short wait, the head first, the chest after it |
| You hide while he looks at you, and stand behind a wall | Head | He looks where you were for a moment, then away. He never follows you through the wall |
| Two survivors near each other | Head | He stays with one. No flicking between the two |
| Swing, kill, whistle, stun, being hit | The whole body | Exactly as before |

7. **The Wendigo,** the last five scenes only: his head. His feet must be identical.
8. **Survivors:** nothing of theirs was changed. Walk the same hill and stairs with an R15 avatar of normal size and a very tall one, and write down what looks wrong.
9. **Cost:** a full round with 9 survivors, `Living` off and on, on the oldest phone there is. Write down frames a second and the slowest frame (F2, bottom line). Expected from the tests: about 2 % more work for a monster's body, half a ray per frame. **Not measured on any phone.**
10. **Verdict, scene by scene:** better, the same or worse, with both recordings. One scene that is worse: fix it or leave that half out (`slope = 0` turns the feet off, `delay = 0` and `chestYaw = 0` most of the head). **Brady decides** from the recordings. Then `Config.Living.On = true`, and a line in `CHANGELOG.md`.

## Tested without Studio
`python3 tools/living_test.py <path to luau>`, 13 seconds, 87 checks, all passed on 28 Dec 2026. It runs the real `Motion` and `Living`.
- **Off means off:** 3600 joints of four monsters, every one identical to before.
- **On a 20 degree hill, how deep the toes are in the ground (studs):** El Silbón 0.33 to 0.00, Bigfoot 0.51 to 0.00, Yeti 0.53 to 0.00, Mothman 0.26 to 0.00, Skinwalker 0.23 to 0.09.
- **No foot slides and no joint jumps** that didn't before. Level ground stays the same.
- **Head before chest** (seconds until each has arrived): El Silbón 0.85 and 1.27, Wendigo 0.42 and 1.50, Mothman 0.15 and 0.63.
- **Not covered:** the look, the skin at the ankle, phones, real maps, being online.

## For an artist
No joint is missing for feet or heads. **Eyes:** none of the monsters has bones for them, so the head has to lead. To let the eyes go first, each needs two bones under `Head`, `EyeL` and `EyeR`, in the centre of each eyeball, and eyeballs as pieces of their own. Worth it only for those whose eyes you see up close.
