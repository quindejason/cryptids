# The Skinwalker (`Double` in code)
- **Made by, and when:** bradyf81's Claude, 26 Dec 2026
- **Status:** second body (Appalachian Skinwalker), paint, hair, skeleton and moves made in Blender. **Not in Studio yet, and Brady hasn't seen it yet.** The first body (The Fetch, with an empty skin over its back) is in git, commit 2cb453e, pictures `art/our-four/fetch-old-*.jpg`
- **What our users said about it:** Brady, 26 Dec: "Add to the list of monsters skinwalker, who's ability is to mimic one of the players characters or smth along those lines"
- **Goal and references:** no sheet. Modern pictures of the "Appalachian skinwalker" (image searches, none kept here) and `plan/our-four/5-the-double.md`. Ours: `art/our-four/skinwalker-body.jpg`, `-face`, `-moves`, `-scream`
- **Source files:** `art/source/double/`. Everything is made by scripts, so there is no .blend to keep
- **Tools and steps:** `blender -b --factory-startup -P <script> -- <arguments>`, OUT = any empty folder outside the repo
  1. `sculpt_parts.py OUT Head Jaw Torso LeftArm LeftLeg` (split it over several runs), then `clay.py OUT` to look
  2. `tools/lowpoly.py double OUT low`, then `bake Face`, `bake Skin`, `shade Face`, `shade Skin` side by side
  3. `paint.py OUT Face`, `Skin` and `Fur` (draws the hair)
  4. `rig.py OUT` grows the hair and writes `rigged.blend` and `Double.glb`. Then `haired.py OUT studio` and `night` for pictures
  5. `tools/pose.py double OUT ...` for pictures, `selfclip.py OUT .10` for clipping, `tools/moves_out.py double OUT` for the game's table
- **Numbers:** 34,700 triangles, about 12,700 of them hair. The biggest piece is the head with 7,200 (teeth and jaw). Textures 1024 for the face, 2048 for the skin, one for the hair. Root 4.15 studs up, about 7 high as it stands. `Double.glb` 7.9 MB
- **How it plugs in:** `Cinema/Moves/Double` has the moves. Run = `gallop` from 11 studs/s after half a second. Extra bones: `Jaw` (opens 48 degrees), and `ManeBack`, `LeftMane`, `RightMane`, `HeadMane` through `hang`. Acts: `Swing` (the hook, counts at 0.70 s on its way back), `Crack` (its call), `Fold`, `Unfold`, `Squeeze` (crawl holes, never windows). Pose `Reel` for pulling somebody in
- **Finisher:** 0 to 2.0 s are in `Kill`: hands round the head, face to face, then it folds. At about 1.7 s the game has to swap it for the copy, which walks off. The held person has to kneel; `Client/Bodies` can't do that yet
- **Checked:** `selfclip.py`, 156 moments of every walk, run, pose, act and the kill: no arm, leg or head more than 0.10 studs inside another part or the floor. Run again on the new body with the jaw open: 0 found. **Not checked:** the hair against arms and legs, anything in Roblox, the held person against its hands
- **What failed or looked wrong:** the first face was a cartoon with a nose and a ball for a brow, now everything on it is a push of a few hundredths of a stud. Wrinkles from `Along` jump where two lines meet: use one line through all joints, or plain x, y and z. Big shoulder creases looked like puffed sleeves. Two renders at once need their own file names
- **First-person view:** `view.py`, exported with `tools/hands.py double OUT lua` to `Cinema/Views/Double`. Swing, scream, folding and unfolding have their own arms; seen in pictures only
- **Next:** the houses of the hollow in `art/source/fair/houses.py`, then `CinemaBuilders/Double.luau`, then the hooks on branch `double`
- **Learned on the second body:** head and jaw are the same mass cut along one line (lips, then slanting to under the ear), or a gap shows. Paint the skin almost black where hair grows, then no bald patch shows. Hair over the eyes takes the fright away: nearly none grows on the brow. A dark mouth needs its teeth painted one by one, the sculpted ones melt when triangles are saved
- **Different from the method because:** there is no sheet, so `paint.py` mixes the colours itself instead of taking them from a picture

## Map, state on 26 Dec, about 7:15 AM ET
Map of the Skinwalker (Sallow Fork), first version runs in Blender: `scripts/ServerStorage/CinemaBuilders/Double.luau`. New models: `art/source/fair/small.py` (kit HollowThings), `fair/trees.py` (kit BareTrees, also for Mothman). `fair/see.py` shows a map with its ground: first export hollow.py, rides.py, trees.py, small.py, fork/houses.py, fork/wood.py and fork/gear.py into one folder, then `blender -b -P fair/see.py -- <folder> "church:-30,7,92>-100,14,42"`. About 2 minutes.
**Fixed 08:30 ET:** the missing forest was a bug in `tools/luau.py`, not in the map (see MESSAGES). 20 mirrors now, eight of them outside on easels. **Next:** a place of its own in Studio, uploads, all map checks, then the scripts on branch `double`.
**Not tested:** anything in Roblox, rooms, routes, walking, flicker of HollowThings read only as far as the tool printed.
**In Roblox since 07:40 ET:** kits uploaded for the game's group: BareTrees 98237710857708, FairRides 88999368344752, HollowThings 102044763226804, HollowHouses 90486198397200 (first version, church too grey). The map builds in Studio in 6 seconds in a local test place, not in the shared one.
