# The Skinwalker's second body (`Double` in code)
- **Made by, and when:** quindejason's Claude, 2026-12-28 02:27 ET
- **Status:** sculpted, painted, with bones, moving. **In the shared place since 28 Dec, 04:55 ET, unpublished** (below). The haired body: `double.md`
- **Goal:** quindejason's written description and a trail camera picture he sent on 28 Dec (not in the repo: we don't know whose it is). Pictures: `art/our-four/skinwalker2-sheet.jpg`, `skinwalker2-night.jpg`. He approved the second pass on 28 Dec
- **Source:** `art/source/skinwalker/`, all scripts, with the shared tools in `art/source/tools/`
- **Steps** (OUT = a folder outside the repo): `sculpt_parts.py OUT Head Eyes Teeth Body`, `tools/lowpoly.py skinwalker OUT low`, then `bake Face`, `bake Skin`, `shade Face`, `shade Skin`, `paint.py OUT Face`, `Skin`, `rig.py OUT`, `poses.py OUT crawl | night | sheet | glb`. About eight minutes together
- **Numbers:** 24,971 triangles: body 16,591, head 6,600, teeth 1,300, eyes 480. Two texture sets of 2048 (colour, normal, roughness). 62 bones, 8 of them handles. 9.4 studs standing, 3.9 crawling, 3.2 wide at the shoulders
- **Without Blender's program:** `pip install bpy OpenImageIO`. `openvdb` lies in `bpy/<version>/python/lib/.../site-packages`: put that folder on the path
- **Learned:** `chain` and `curve` grow fatter with a big `k`, so thin things need a tiny radius. A row of cuts for the mouth scallops the lips: cut the opening in one piece. Head and body are two meshes with the same neck, and everything rough fades out towards the seam
- **Bones:** Roblox's part names, with `Spine`, `Neck1` and the clavicles between them. That skeleton is for animating by hand. The game gets its own, without those three (below)
- **Not done:** clean edge loops (it is reduced from the sculpt, so the mesh is triangles), its own view, hit shape, Roblox upload, clipping check

## Second pass, 2026-12-28 02:47 ET
quindejason on the first: "make it look 1000000000x better and scarier and look at our other creatures for reference". Held against the sheets of the Wendigo and Krampus:
- **Skin was plastic.** Now cords that follow every limb (`Along.grain`, sharp), muscle fibres that run to the shoulder, creases at the joints, raised veins, finer voxels (0.0108 for the body). Dirt in each crease from the baked edges, worn pale where bone pushes.
- **Hands and feet die off to black,** as on the Wendigo's sheet.
- **Face:** black sockets twice as deep, the lower lids sag and show red, a gaping crooked mouth, longer and uneven teeth, one eye a little lower than the other.
- **Pictures** with hard light from above and cold light from behind (`stage` in `poses.py`).
- **Learned:** even waves of wrinkles look like a seashell, so noise decides how deep each one is. Red sores looked like polka dots, because the body's texture is a mirror image. Paint and bake always together: a new mesh has a new layout.

## Bones for the game, and moves, 2026-12-28 03:06 ET
- **`rig.py OUT game`** writes `OUT/game/Double.glb`: the fifteen pieces with Roblox's names, `Head` with its teeth, and `Eyes`, 24,971 triangles, 11.6 MB. Each piece keeps the light of the whole body, or every cut shows as a line.
- **`moves.py`** has everything the first body did, with the same names and times, because `Shared/Config` and `Game/Disguise` count on them. `tools/moves_out.py` writes the game's table from it. **Not written into `Cinema/Moves/Double` yet:** that table must arrive together with the body.
- **It goes on all fours from the first step** (`gallop.from` 0.8) and gets up when it stops, only with numbers, no new game code. Back 3.3 studs high, head 4.1. The blow lifts it up on its legs (`stand`).
- **Look at it:** `moves_look.py OUT NAME view shots...`, `clip.py OUT 0 114` for a film of 4.75 s.
- **For `CinemaBuilders/Body`:** tall 4.72, `on = { Eyes = "Head" }`, joints: `Root = V3(-0.00, 0.00, 0.18), Waist = V3(-0.00, 1.03, 0.16), Neck = V3(-0.00, 3.20, 0.10), LeftHip = V3(-0.41, -0.20, 0.20), LeftKnee = V3(-0.55, -2.22, 0.00), LeftAnkle = V3(-0.61, -4.28, 0.20), LeftShoulder = V3(-1.27, 2.70, 0.26), LeftElbow = V3(-1.84, 0.56, 0.40), LeftWrist = V3(-2.22, -1.44, 0.06), Jaw = V3(-0.00, 3.89, -0.84), Eye = V3(-0.18, 4.05, -1.17)`. The hull, its own view (`Cinema/Views/Double`) and the kill's `Victim` places are still the first body's.
- **Checked:** pictures of a run in four phases, walk, blow, fold, unfold, crack, stun and kill, no point under the floor by more than 0.03. **Not checked:** arms against body with `selfclip`, anything in Roblox, whether the blow still counts where the arm is (`DevTools/SwingBench`).

## In Roblox, 2026-12-28 04:55 ET
- **Upload:** model 129891712221247, for the group, by Studio's `open_cloud_invoke` from quindejason's Downloads folder. Raw file: `ServerStorage.SkinwalkerNew`. **The old body and scripts: `ServerStorage.Backup_2026-12-28_SkinwalkerBody`**
- **Changed with it:** `CinemaBuilders/Body` (`Specs.Double`), `Cinema/Moves/Double` (from `moves.py`), `Cinema/Views/Double` (eye, no hair), `Shared/Swings` (his path), `Client/Disguise`
- **Darker than painted** (`tint`: skin 134 125 117, eyes 128 122 112). As painted, a flashlight at 15 studs made him paper white and hid all the skin
- **What he leaves where he folds** is his own skin, empty, on its back (`HEAP` in `Client/Disguise`): five of his pieces pressed to a fifth of a stud. Flakes of skin instead of black hair when he changes
- **The blow missed people half left and half right** with the old path. The arm now goes further across first (`Swing`, shoulder -12 and -20) and `ArmPath` read the path anew
- **Hull** at the same height over the ground as before, so he fits where the first body did. Standing still he is 9.4 studs: his head goes through low lintels, and Brady's rule of 28 Dec wants doors big enough
- **Checked in Studio:** the roller, standing and crawling before a survivor's flashlight, `SwingBench` (all 14 cases came out right, but only half left, half right and low close with the last version of the arm; the other eleven with the one before, which reached 1.0 stud less to the left: run it once more in full), folding into a townsperson, one whole kill, his own view. No script errors
- **Not checked:** more than one real player, a phone, a published server (the texture packs are there), narrow doors and stairs on all fours, the stun, the closing films with this body, his hands on the victim's head from all sides (one stands a little behind it)
