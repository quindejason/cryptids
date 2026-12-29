# Hiding: Brady's new rules (27 Dec 2026)

> **Changed on 29 Dec 2026:** the monster no longer sees a hider until it knows of them, whoever stood there and looked for 3 seconds no longer finds them, roots are out. Whoever stays 25 s is put out of the place and can't hide for another 25 s. Rules: `method/shared-rules.md`, Hiding. Below is how the places and the moves were built, that still holds.

**State, 27 Dec, 23:00 ET: the first part is written on the branch `hiding`, not tried in Studio, not on `main`.** Comes after the publish of 27 Dec and Brady's playtest, the Wendigo's and El Silbón's maps first, then every map and monster. Brady sees a clip before it goes into a published version.

## Brady's words (27 Dec, 22:57 ET)
> "Also i changed my mind about hiding spots, i think some hiding spots should def be better than others, but i think if a monster walks right up to a hiding spot that a player is in, they get a prompt to pull the player out, and they rip the palyer out of the hiding spot, but it doesnt count as an attack, they ahve to attack separately after pullin the player out. And every hiding spot should show the player hiding, like under a proch, if u can get an angle to see under the porch u can actually see the player under it, and if they are in a wardrobe or smth, u can see the door slightly open and them inside stuff like that lmk if u get what i mean. But i think that still if players hide for too long you can hear their breathing inside if ur close enough."

They replace the rules in the head of `Game/Hides` where they differ.

## What changes
| | Today | New |
|---|---|---|
| Being found | a bar fills while the monster looks at the place (5 s near, 9 s far), then "HE FOUND YOU" | no bar: the monster has to see the player in there, hear the breathing, or walk right up to the place |
| Being taken out | the monster strikes, and that counts as the hit: hurt first, dead the second time | a prompt, only right at the place, facing it, with somebody inside. Pulling out does no harm. The blow comes separately |
| Seeing the player inside | the body is really there and shows through gaps, more by accident than on purpose | on purpose, in every place, from at least one angle a monster can reach |
| Good and bad places | all work alike | some clearly better: harder to look into, further from the work, or a second way out. Quick ones are weak |
| Hiding too long | nothing but the bar | breathing, only heard close by, louder with time |

## To settle in test rounds
- How near the prompt shows. Suggestion: about 6 studs and facing the place, so walking past does not give anybody away.
- The chance to run after being pulled out. The monster has to recover longer than the survivor stumbles, or the pull plus the blow is a sure catch. Start with the monster 1.2 s, the survivor 0.4 s, then measure who gets away.
- Whether the same place can be used again right away (today 25 s).
- Bots: when they walk up to a place, and that they pull instead of strike.
- The six monsters' own ways of reaching in. One move each for monster and survivor, seen from both views, nothing through porch, door or bark. Heavy, not a jump cut: today the survivor is outside within a tenth of a second.

## What stays
The places themselves, getting in and out, the view through the gap, no prompt for 25 s in the same place until tested, `Out` in front of whoever pulls (`before` in `Game/Hides`).

## What shows of the player today
**The Wendigo's map, 33 places** (pictures of 27 Dec, one of each kind, from in front of the opening):

| Kind | How many | What shows | Rating by the new rules |
|---|---|---|---|
| Hollow log | 6 | the whole back and head, from either end | weak, but two ends to get away |
| Snow hole | 5 | the whole crouching body through the hole | weak |
| Roots | 6 | head and shoulders, dark in front of the roots | middling |
| Hut | 1 | everything, once somebody stands in the door | weak |
| Bed | 3 | legs and an arm under the frame, lying down | good: only from low or from the foot |
| Outhouse | 4 | a slice of arm and side through the open gap of the door | good |
| Closet | 7 | a slice through the gap of the door | good |
| Hay | 1 | nothing at all | **has to show something** |

**El Silbón's map, 37 places:** closet 6, thicket 6, bed 5, jar 4, outhouse 3, maize 3, cart 2, tomb 2, canoe 2, truck, well, boat, confessional 1 each. No pictures yet, they come first.

**The other maps:** Loch Ness 89, Krampus 56, Bigfoot 54, Skinwalker 38, Yeti 35. Later.

**Don't try to measure with rays how much of a player shows** (tried 27 Dec, 23:07 ET): the visible models don't stop rays, only the invisible collision parts do, so a closed wardrobe counted as open from every side. It needs pictures with a body in the place, from the monster's height, at about 5, 12 and 25 studs.

## The view from inside (Brady, 27 Dec, 23:13 ET: "hiding just shows the player eeverything, theres no like effect of peeking thru a closed door")
**Why:** the camera (attribute `Eye`) sits 1 to 6 studs in front of the body, outside the gap, so nothing is around it. **Way:** move it back to where the head really is, so the place's own door, planks, rim and leaves frame the view; the door only a crack open; the head shifts sideways a little against the turn (`Client/Hides`: x = -yaw / SIDE * lean), so you peek round the edge. Where a place has no inside (hay, snow, bushes, maize), copies of its own mesh near the camera. Look at one of each kind with single pictures in Edit before any playtest, then on phone size.

## The branch `hiding`
Written: `Config.Hide` (all numbers), `Game/Hides` (`reaches`, `rip`, `reachIn`, breathing in `step`), `Game/Combat` (a blow no longer drags anybody out), `Game/Bots` (reaches in instead of striking), `Client/Score` (breathing, your own and others'), `Client/Warn` (the two signs of the old bar are out, "YOU'RE BREATHING LOUDLY" is in).

Still missing, in this order:
1. Try it: prompt only right at an occupied place and not through a wall, no harm, no blow for 1.4 s, who gets away, breathing by distance, bots.
2. `Effect "Ripped"` is sent and nobody plays it yet: the move of monster and survivor, sound, both views. The Wendigo and El Silbón first.
3. Show the body in every place, starting with the hay pile. Pictures of El Silbón's 37.
4. Rate the places and make the difference bigger.
5. The tutorial lines and tips that still speak of the old bar.

## Built (28 Dec 2026), all in the shared place
- **Rip-out:** right at an occupied place the monster gets a prompt (`Config.Hide`: within 5.5 studs, hold 0.35 s). `Shared/Drag` has the times both sides use, `Client/Drag` the view of whoever is pulled, `Game/Hides` `rip` the rule, `Acts.Pull` and `PullLow` the moves from Blender (`pull-out-moves.md`).
- **No harm by itself:** the monster can't hit for 1.4 s, and whoever was pulled out stumbles for 0.4 s and can run. A flare in time makes it let go.
- **Always let go where you can run:** `Game/Exits` looks for a free spot, first straight out, then round. Tried in all 33 places of the Wendigo and all 33 of El Silbón.
- **The view from inside** is a crack, straw, snow or roots (`Client/Hides`, table `Peek`). A tomb still shows nothing.
- **Breath** (`Client/Breath`): about 7 seconds with Space, heard within about 10 studs with a clear line. During Hunger everybody can hold it, at 40 % speed.
- Two of these a monster's own file can change: `kit.onSlip(actor)` (somebody got out of its grip) and `kit:marker(..., { seen = ... })`.
- **Not tried:** two real people, a phone, a gamepad, the sounds by ear.

## In and out without going through things (28 Dec 2026, evening, all monsters)
- **Dragged out from under a bed** the body lies with the legs behind it under the boards and rises only once it is clear of the frame (`Shared/Drag`, `rise`, `turned`). Before that the legs went through the mattress from 0.56 to 0.76 s.
- **Out of a chest** (`o.box`) it goes over the side first, the legs come down last.
- **How somebody lies** is `lying` in `Game/Hides`: `LONG` keeps the feet out of the wall behind the bed, in a chest the body lies lengthwise.
- **By oneself** (`Client/Gait`, the "cut", 0.6 s): under a bed first down, then across. Into a chest first across, then down. Out the other way round.
- **Others don't see arms and legs of somebody in a chest** until they move (`tuck`).
- **Looked at from outside:** three beds, two chests, closet, outhouse, log, snow cave, two heaps of hay, dragged out by the Yeti. As the hider: a bed and a chest. **Not looked at:** through the monster's eyes, getting out by oneself, bunks in huts, the other monsters.

## Small cracks, slats and one breath (28 Dec 2026, 21:31 ET, after Brady's playtest). Written, not yet run
- **Brady:** the door is "open wayyyy too wide, it would be way too easy to notice, it should only be liek small cracks and only with close looking should u be able to see the hiding player. plus the cabinet has slits in the door anyway", and "THE BREATHING WHEN U HIDE SOUNDS ALL WRONG".
- **How far:** `Config.Hide.Crack` 0.04, `Cracks` for a tomb slab 0.22, a confessional curtain 0.2 (0.12 showed only the wall) and a chest's lid 0.07. The hider's own door stands the same as everybody else sees it.
- **The view:** from `BEHIND` 0.75 studs behind the door through its slats. A door needs slats with gaps of about 0.14 studs at 4.3 to 6 studs high. Painted slits don't count.
- **Breath:** nothing else may breathe while somebody hides (the panting loop did, `Client/Score`). All breaths are one voice, uneven, louder and quicker for the first four or without stamina.
- **The slat before the eyes:** the new closet door is open at 4.58, 4.98, 5.38 and 5.78 of its 7.6 studs. `slit` in `Client/Hides` puts the eyes at the nearest one. Another door with slits needs its own heights.
- **A chest:** the eyes were at the height of its wall and saw the lining. Now right behind the front rim, 0.18 below the upper edge (`Peek.Chest`: `top`, `back`). Higher than that they are inside the hollow lid and look through its back side.
- **Things worn on arms and legs** (`Band` in the limb, sleeves) are hidden together with the limb in a chest (`Client/Gait`, `tuck`). They stuck out of the wood by themselves.
- **A confessional:** the body kneels 0.6 further back (`FORTH` in `Game/Hides`), or the hands come through the curtain.
