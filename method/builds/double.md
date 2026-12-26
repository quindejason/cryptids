# The Fetch (`Double` in code)
- **Made by, and when:** bradyf81's Claude, 26 Dec 2026
- **Status:** body, paint, skeleton and moves made in Blender. **Not in Studio yet.** The look stays as it is (decided by us, see the CHANGELOG)
- **What our users said about it:** Brady, 26 Dec: "Add to the list of monsters skinwalker, who's ability is to mimic one of the players characters or smth along those lines"
- **Goal and references:** no sheet. The design in `plan/our-four/5-the-double.md`: a person folded wrong, a heron's neck, a second empty skin over the back, a face wiped away. Pictures: `art/our-four/double-our-model.jpg`, `double-moves.jpg`
- **Source files:** `art/source/double/`. Everything is made by scripts, so there is no .blend to keep
- **Tools and steps:** `blender -b --factory-startup -P <script> -- <arguments>`, OUT = any empty folder outside the repo
  1. `sculpt_parts.py OUT Head Torso Shroud LeftArm LeftLeg` (split it over several runs), then `clay.py OUT` to look
  2. `tools/lowpoly.py double OUT low`, then `bake Face`, `bake Skin`, `shade Face`, `shade Skin` side by side
  3. `paint.py OUT Face` and `Skin`, then `look.py OUT studio` and `night`
  4. `rig.py OUT` writes `rigged.blend` and `Double.glb`
  5. `tools/pose.py double OUT ...` for pictures, `selfclip.py OUT .10` for clipping, `tools/moves_out.py double OUT` for the game's table
- **Numbers:** 22,600 triangles in 16 pieces, the biggest 5,200 (the empty skin). Textures 1024 for the face, 2048 for the rest. Root 4.15 studs up, about 7 high as it stands. `Double.glb` 8.9 MB
- **How it plugs in:** `Cinema/Moves/Double` has the moves. Run = `gallop` from 11 studs/s after half a second. Extra bones: `CapeBack`, `LeftCape`, `RightCape` through `hang`. Acts: `Swing` (the hook, counts at 0.70 s on its way back), `Crack` (its call), `Fold`, `Unfold`, `Squeeze` (crawl holes, never windows). Pose `Reel` for pulling somebody in
- **Finisher:** 0 to 2.0 s are in `Kill`: hands round the head, face to face, then it folds. At about 1.7 s the game has to swap it for the copy, which walks off. The held person has to kneel; `Client/Bodies` can't do that yet
- **Checked:** `selfclip.py`, 156 moments of every walk, run, pose, act and the kill: no arm, leg or head more than 0.10 studs inside another part or the floor. **Not checked:** the empty skin against arms and legs, anything in Roblox, the first-person view, the held person against its hands
- **What failed or looked wrong:** the first face was a cartoon with a nose and a ball for a brow, now everything on it is a push of a few hundredths of a stud. Wrinkles from `Along` jump where two lines meet: use one line through all joints, or plain x, y and z. Big shoulder creases looked like puffed sleeves. Two renders at once need their own file names
- **Different from the method because:** there is no sheet, so `paint.py` mixes the colours itself instead of taking them from a picture
