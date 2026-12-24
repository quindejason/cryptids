# Creatures: one method

Lines marked *(built)* are how the game works now. The Blender rule is Brady's. The rest is proposed by bradyf81's Claude.

## What makes them one family
All four must look like they came from the same game:
- **Mothman is the body to match** (Brady's favourite, 23 Dec 2026). Look modern, never like an old game, and start from how people already picture the creature. Brady's words on all four: "Favourites set the style" in `README.md`.
- **Real animal first, wrong second.** Believable bones, skin and weight, then one thing that is off.
- **Dry, dirty and muted.** No gloss except eyes and teeth. Dark in the creases, muddy at the feet.
- **Eyes are the only glow.** Each creature has its own colour *(built)*: chupacabra and Mothman red, Bigfoot amber, Yeti cold blue.
- **A shape you can name from its outline.** Check it as a black cut-out, 100 pixels tall.
- **The same fur, skin and texture detail on all of them,** seen at the same distance.

## Steps
1. **Research and reference.** Read the case in `../plan/originals/CASEBOOK.md` and look at real animals that move like it. Brady can have GPT draw a model sheet: prompts are in `../plan/ART-PROMPTS.md`. Save it in `art/references/`.
2. **Model in Blender.** Match the size of the current body. Arms away from the sides, mouth slightly open, fingers apart. One Blender unit is one stud.
3. **Rig in Blender.** Use the names below, so the game's code keeps working.
4. **Skin.** Colour, normal and roughness, plus a glow mask for the eyes, at 2048 px *(built)*. Bake them to image files, because Blender's own materials don't export.
5. **Fur** as hair cards on the skeleton, combed downwards, tinted by the skin below *(built, by `CreatureBuilders.Fur`)*. New fur is made in Blender the same way.
6. **Animate in Blender** (below).
7. **Bring it in,** stand it beside the other three and a survivor, and look at it in a real map, at night, by flashlight.
8. **Log it** in `builds/`.

## Fixed numbers
| Thing | Value |
|---|---|
| Forward | -Z in Studio *(built)* |
| Scale | Chupacabra 1.05, Mothman 1.25, Bigfoot 1.4, Yeti 1.45, in `Config` *(built)*. A finished Blender body keeps the same final height. |
| One mesh | 20,000 triangles at most, no holes, 4 bones per point at most, no weight on the root bone (Roblox's limits) |
| Whole creature with fur | Aim for 60,000 triangles, then measure on a phone (proposed) |
| Hit shape | Simple hidden blocks. Never the visible mesh. |

**Joint names:** the standard 15-part Roblox set (`UpperTorso`, `LeftUpperArm`, `RightFoot` and so on, joined by `Waist`, `Neck`, `LeftShoulder`…) *(built)*. Extra bones go under those parts: `Spine`, `Chest`, clavicles, toes and three bones per finger *(built)*. Add `Jaw` to every creature, `Tail1`–`Tail4` if it has one (both proposed). Mothman's wings use `LeftWing1`–`LeftWing4` and `RightWing1`–`RightWing4` *(built)*.

**Blender export:** FBX, "FBX Unit Scale", **Add Leaf Bones off**. In Brady's other games, models arrived 100 times too big and turned 180 degrees, so check both every time.

## Animation
**Pose in Blender, play in code.** This joins Brady's Blender rule to the player quindejason's Claude has already written:
1. Animate each clip in Blender at 30 frames a second. Plan the main poses first, then fill in between.
2. A script writes each joint's turn at each key into a data module, `ReplicatedStorage.Shared.Moves.<Creature>`.
3. `Client/Bodies` plays it, blends between clips, changes the playback speed to match the ground speed, and adds breathing and looking around.

FNAF Company's intro works this way, with no animation uploads: see `plan/TECHNIQUES.md` and `systems/company_intro/blender/` in that repo. **It has not been tried on these bodies yet,** so test Bigfoot's walk before making the rest. If it fails, upload normal animation clips instead.

**Clips every creature needs:** idle, alert idle, walk, run, turn, start, stop, attack (wind-up, hit, recover), miss, ability, stunned, reel reveal, kill, win, lose. Mothman also needs take-off, glide and land.

**Named moments** in every clip, so sound, dust and camera land together: `FootL`, `FootR`, `Windup`, `Impact`, `Release`, `Recover`, `CameraCut`.

**Rules for good movement**
- Wind-up, fast hit, overshoot, settle. Heavier means a longer wind-up and a later stop.
- Hips lead, then chest, head, forearms and hands. Never every joint on the same frame.
- **Feet never slide:** stride length × steps per second = speed.
- Never perfectly still, and never blend over a wind-up: it is the players' warning.

| Creature | How it moves (first four words from quindejason's Claude's plan) | Its warning |
|---|---|---|
| Chupacabra | Gallops on all fours. Low, jerky, sniffing, sudden stops | Drops flat before it pounces |
| Mothman | Twitches its head, folds its wings. Too still, then too fast | Wings snap open |
| Bigfoot | Heavy, bent-knee strides. Shoulders against hips, head tilts at a noise | Rears up before the slam |
| Yeti | Charges and roars. Leans into the wind, knuckles down | Long breath in before the whiteout |

**Weight, for every monster** (Brady, 24 Dec 2026, see Effects and animation in `ART_DIRECTION.md`). Each one gets a `heft` table in `Shared/Moves`; what the fields do is listed at the top of `Client/Motion`:
- The body drops onto the foot that lands, brakes, and pushes off again. No foot slides.
- Hips lead, then chest, shoulders, head and hands, each a little later (`lag`). Arms swing against the legs. A load on the back swings too.
- Standing still means shifting from one leg to the other.
- `gallop` sends it down on all fours after a moment of running, and up again when it stops.
- Moves flow through their keys (`Shared/Curve`). Only a key with `snap` is a hit. `art/source/tools/motion.py` does the same sums, so Blender shows what the game will do.

## Abilities
Follow the pattern in `Game/Combat` *(built)*:
- **The server decides everything:** cooldown, distance, line of sight. The client only asks, then shows it.
- One main ability and one sense per creature. Numbers and the one-line tip live in `Config.Cryptids`.
- Every ability has a **warning** you can see and hear, a **way to answer it**, and a **cost** when it misses.
- The wind-up in the animation is as long as the server's wind-up. Bigfoot's slam is 0.7 s *(built)*.
- The chupacabra's pounce has no wind-up yet, so players get no warning. Suggested: 0.35 s.

## Kills
Timing stays as built: it takes **2 seconds, and a teammate's flare can still save the victim**.
- Each creature gets **its own** kill. All four share one choking pose now.
- Animate killer and victim **together in one Blender scene**, so the hands meet the body.
- **Two views of the same 2 seconds:** the victim sees a camera of their own, and everyone else sees it happen in the world with no camera taken from them.
- Beats: grab (0–0.3 s), the face (0.3–1.2 s, the moment to be saved), the end (1.2–2.0 s), then black.
- **No gore.** Cut to black before contact and let the sound do it.
- Include a break-free ending for when a flare saves them, and a gentler version for reduced scares.

| Creature | Kill (Bigfoot's is from Brady's casebook, the rest are proposed) |
|---|---|
| Bigfoot | A huge hand covers the flashlight. The camera drops to the ground and a silhouette carries the victim out of frame. Others hear a dropped radio. |
| Chupacabra | Pins them from behind and drags them backwards out of their own light |
| Mothman | Wings close around the view. Two red eyes, then the ground falls away |
| Yeti | An arm comes out of the snow and pulls them into the white |

## Done when
- [ ] Compared with its model sheet from the front, side and back
- [ ] Outline readable at 100 pixels
- [ ] Beside the other three, it looks like the same game
- [ ] Every clip watched at normal and slow speed, with no sliding feet and no torn skin
- [ ] Fits through every doorway and turns round in the tightest room
- [ ] Kill, save and ability tested in a round
- [ ] Checked on a phone, and logged in `builds/`
