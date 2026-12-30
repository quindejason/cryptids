# El Silbon: body, hat, HUD (Brady's design note, 26 Dec 2026)

**Built 26 Dec 2026, version 395** (the HUD: [hud.md](hud.md)). Left: his eyes as two white points, the amber light on the kill, listening to the sack (only if he needs it), real people.
How the body does it (`Client/Motion`, numbers in `art/source/el-silbon/moves.py`):
- `load` presses the shoulder with the sack down, `loose` lets the free arm hang and come late, `turnLead` turns the head first, then the chest, then the hips. The sack goes on the old way in a turn (`drag`).
- **Counting, second version (27 Dec 2026).** Brady: "El silbon counting looks dumb both from player perspective and monster perspective". What was wrong: no bone was ever seen, from the front the hat hid hands and sack, the open sack hung in front of him like an apron, and he himself saw a white lump of cloth. Now:
  - He takes **one bone at a time** out of the open sack beside him, holds it upright next to his face, keeps still, lets it drop. A thigh, a forearm, another thigh, 1.6 s each. The click comes when a bone drops, and the first one drops when he begins to see who moves (`CountFrom`). Body, hands and clicks all use that beat.
  - Two poses, by whether he moves: tall, bent a little, the sack in his right fist beside him; or down on his heels with the sack on the ground. His face stays in sight in both. He is held down for the first 0.7 s only.
  - When somebody moves, his head snaps round to them. He reads how many are marked.
  - In first person the sack is at the lower right and the bone at the left edge, never where he aims.
  - The bones are drawn on each client (`Motion.bone`), from `ItemShelf.CountBones`, which his scenario puts there. Without it he counts with empty hands.
- Both hands are placed at the rim of the sack, not turned by angles, so they never float beside it. At a wall the sack and he move back, on a slope the sack stands on the real ground (`nudge`).
- The whistle rule is the one from the legend: loud = far, faint = near, the direction is always true. That is for survivors: he himself always hears the same whistle (Brady, 28 Dec 2026).
It belongs together with the sack attack and the sack kill in [monster-styles.md](monster-styles.md).
Brady made this note from a [Reel of another Roblox El Silbon game](https://www.instagram.com/reel/DhUH-AoR36i/).
**We take the ideas, never its models, words, layout or numbers.** Our own words for every title.

## What Brady definitely wants
1. **The hat is his signature:** his posture decides whether it hides or shows his face.
2. One shoulder carries the sack, the other arm hangs unnaturally loose.
3. Long strides, hunched, and the sack follows late.
4. He kneels over the sack for his ability.
5. A minimalist HUD: ivory serif, thin outlines around the key, an instruction that fits the situation.
6. Subtle signs for noise, with distance and direction.
7. Low camera angles that show how tall he is.

## Rules that win over the rest of this page
- **The monster player stays in first person** (Brady, 26 Dec: leave out anything that puts the player in third person, at least for now). No shoulder camera, no camera that pulls back. Executes stay in third person.
- For the monster player that means: hands and sack in view, the brim dips into the top of the picture when he bends, the view sinks when he kneels. **The brim never covers the aim point.** Low angles are for films, for the execute, and for what survivors see when they look up at him.
- The kill: knock down, open the sack on the ground, drag in, close, shoulder. Quick. Any ability stops when its button is pressed again. He can walk slowly while he counts. His whistle comes from where he really is. His footsteps are quiet, and heard when he comes near (30 Dec 2026).
- He kneels to begin the count. If he moves, he goes on slowly with the sack held low.
- **A noise sign stays where the noise was and fades.** It never follows anybody: a quiet survivor can still slip away.
- The HUD style is for **every** monster; ability and performance stay their own. It has to work with touch and controller and be readable on snow and in fog.
- Left out: the timing game with six bones, any lasting mark on a survivor.

## His body (a direction, not fixed numbers)
Sack on his right shoulder, left hand free.

| When | How |
|---|---|
| Stands | Loaded shoulder high, right hand holds the sack close. Left arm almost straight, fingers bent into an uneven hook. The head turns a little under a still brim, as if he heard something |
| Walks | A long leg reaches, the foot plants, then the hips travel over it; the back leg stays stretched a moment. The free elbow hardly moves, wrist and fingertips finish late. The bottom of the sack swings against his hip |
| Chases | Chest forward, longer push from the back foot, loaded side pressed down, the free hand opens as he gets close. The arm is only fully stretched in a real attack, so that survivors can read it |
| Turns | Brim first, then ribs, then hips; the bottom of the sack goes on the old way for a moment. Steering stays quick. Feet plant and turn, no sliding |
| Counts | Sack down, one bone at a time beside his face, dead still while he looks at it. Kneeling he is much smaller, the brim tips up so that the face can be seen |
| Catches somebody | Bent almost double, one big hand spread on the ground takes his weight, the other works on the victim. The hat hides the face, no HUD. The brim crossing the lens can be the cut. Only the people in it get this camera |

Going down, tried at 30 frames a second: 0 upright and listening, 4 the head turns down, 8 the knees give, 15 the sack touches the ground, 20 the hands are still (the count begins), 24 the cloth is still.
Elbows out, wrists hanging. Under the brim two white points for eyes. A small amber light against blue fog.

## The HUD
- **The hunt begins:** a short, widely spaced ivory title in the upper quarter, gone after about 1.5 seconds.
- **Walking around:** a dot in the middle, one action in plain words at about 79 % of the height, the real key in a thin cream outline. It changes with the action. Players who know it can hide it.
- **He hears something:** a small sign in the world with what it was and how far. Fades at the last place of the sound.
- **Counting:** short title, one instruction, a small progress. The world stays visible. Goes away on success, cancel or interruption, and he looks where he looked before.
- **Catching:** hints, signs and dot go away, and come back together with control.
- Key and words sit in the middle as one group, with a soft dark shadow. On touch the words stay clear of the thumbs. Every colour also has a shape. No clue may need hearing alone.

## Only if he still needs something: listen to the sack
A survivor disturbs a bone on a doorstep, he hears a short rattle. If he stops and holds, he lowers the sack, a thin ring closes, and he gets a short direction towards that doorway. Moving stops it. The survivor may be gone. The rattle must never cover a faint whistle.

## Order of work
1. Walk, sharp turn, chase and kneeling, looked at from both players' eyes, without HUD. Ask when it looks safe to run past.
2. Dot, one prompt, one fading noise sign, tried past a doorway.
3. Kneeling by a wall, on a slope, beside a short avatar.
4. The capture's camera and light last.

Check: brim against the aim point, sliding feet, slopes, walls, avatar sizes, clipping of the moving sack, hat and hands. Open: the legend says loud whistle = far, faint = near; compare with the rule in the game and tell Brady if they differ.
