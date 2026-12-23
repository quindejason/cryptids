# The four creatures, as found on 23 Dec 2026

Read from the Studio place, the scripts and the notes by bradyf81's Claude, without changing anything. Made by quindejason's Claude, who is still working on them. **Please correct anything wrong and fill in "not recorded".**

**Status:** rigged, painted and furred bodies stand in `Workspace` (`Chupacabra`, `Mothman`, `Bigfoot`, `Yeti`). As far as the scripts show, rounds still use the block bodies from `Game/Looks`.

## Body
1. `generate_mesh`: one piece, 20,000 triangles, arms away from the body. Several tries of each are kept in `Workspace` as `Raw...`.
2. `generate_texture` on Quality, with plain, matte wording. Kept as `Tex...` and `OldTex...`.
3. `auto_setup_avatar` with extra joints: 15 standard parts, plus toes, spine, chest, clavicles and four fingers of three bones.
4. `CreatureBuilders.Paint` turns the picture into a game skin at 2048 px: darker and less colourful, shaded in creases by casting rays, relief made from the painted detail, roughness, and a glow mask for the eyes. One skin is shared by every part.
5. `CreatureBuilders.Fur` grows hair cards: three segments each, rooted in the skin, combed down, tinted by the skin, and moved by the same bones. One extra mesh per body part.
6. `CreatureBuilders.Recipes` holds each creature's settings.

| | Eye glow | Fur cards per square stud | Fur | Special |
|---|---|---|---|---|
| Chupacabra | Red, strength 9 | 26 | Mange: bristles on the spine and neck, mostly bald | Wet black eyes, pale teeth, darker back |
| Mothman | Red, strength 3 | 60 | Long pale collar, short elsewhere | Eyes made of hundreds of facets |
| Bigfoot | Amber, strength 5 | 92 | Long, except face, hands and feet | Mud to the knees, bare leathery face |
| Yeti | Cold blue, strength 16 | 82 | Longest, a cape on its back. Bare chest and skull | Empty sockets, frost on top surfaces |

- **Not recorded:** the exact prompts, triangle counts with fur, and test results on a phone.
- **Not finished:** at least one of Bigfoot's fur meshes (`FurUpperTorso`) has no saved mesh id, so it may be a preview that disappears when the place is reopened.
- **Not in this repo:** `ServerStorage.CreatureBuilders`. Please export it.
- **Wings:** Mothman gained `LeftWing` and `RightWing` on bones `LeftWing1`–`LeftWing4` and `RightWing1`–`RightWing4` while this was being written, so this page is a snapshot.
- **Jaw or tail bones:** none were found on any of the four.

## Movement now
`Client/Bodies` adds poses on top of Roblox's standard walk and run: a lean for each creature, breathing, head sway, a swing, a choke, a stunned cower, and flapping for Mothman. It speeds the walk up or down to match the ground. Nothing is animated clip by clip yet.

## Abilities now (`Game/Combat`)
| Creature | What happens | Cooldown | Warning now |
|---|---|---|---|
| Chupacabra | +26 speed for 0.75 s and grabs the first person it reaches | 12 s | None before it moves |
| Mothman | Rises 13 studs, +13 speed for about 3.4 s, can't attack in the air | 16 s | The climb |
| Bigfoot | Slows everyone within 42 studs for 3.5 s | 20 s | 0.7 s wind-up |
| Yeti | 9 s of whiteout | 32 s | None before it starts |

## Kills now
Reach 8 × √scale, in front and in clear view. 2 seconds, then 4 seconds of recovery. A flare within 26 studs saves the victim. The same choke pose and screen shake are used for all four.

## To match the method
Remake each body in Blender at the same final height with the same joint names, using these as the look to aim for. Then clips from Blender, a kill for each, and warnings for the pounce and the whiteout. **Keep these versions.** Bigfoot first.
