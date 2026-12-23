# Lessons

Problems that cost time, and what fixed them, so nobody solves the same one twice. Group them by topic. For each one, write:

> **What happened**, the cause, the fix with exact steps or values, who found it and when, and whether the fix was tested.

General Roblox lessons from quindejason's other game are in [fnaf-company](https://github.com/quindejason/fnaf-company/blob/main/roblox/lessons.md). Check there too.

All of these were found by quindejason's Claude on 23 Dec 2026 while building in Studio. The fix was seen working unless the line says otherwise.

## Generated models and textures
- **A creature pipeline that works:** `generate_mesh` (one piece, 20,000 triangles, arms held away from the body) → `generate_texture` (Quality) on that mesh → `auto_setup_avatar` (Development, extra joints on, front angle aligned). Texture before rigging. The result is a skinned body with fingers and toes. Allow 3 to 5 minutes for the rig.
- **`generate_avatar` dresses creatures like people.** It gave Bigfoot and the chupacabra trousers and boots, after more than 15 minutes. Use the pipeline above.
- **The texture tool paints colour words literally.** "Yellowed" gave yellow paint, and "blue-black" gave bright blue. Use plain, matte wording and end with "muted, no bright colours".
- **Gore words are refused by the filter.** Describe the creature without blood.
- **`generate_material` didn't work** for us. We used the ambientCG pack listed in `ART_DIRECTION.md`.
- **Check what a material variant really looks like.** `CaseConcrete` turned out to be cobblestones on 293 parts. Fixed: the variant is gone and both maps were rebuilt.

- **The automatic skeleton pins faces to the chest and knows no jaw.** Turning the head stretched the neck and chin. Give the head its own bones, weigh the skin again, and put a dark plug in the neck so no gap opens (`Maw`, `Extras.throat`).
- **Eyes, sockets and open mouths on generated models are only painted on.** Cut the hole and build real eyeballs, lids, gums and teeth.
- **For people, ask for a "photogrammetry scan of a real" person.** "Film character", "lumberjack" or "helmet" give toys. The full sentence is in `method/builds/goats-and-people.md`.
- **Meshes with bones you added yourself** arrive without `Bone` objects. Create them, with the same names and places.
- **Generators refuse to run during a playtest,** and too many skins at once give error 429. Wait for the time it names.
- **Vertex and face colours are ignored on a part with a SurfaceAppearance.** Paint the texture instead.
- **Try textures without uploading:** `Content.fromObject(editableImage)` on a SurfaceAppearance shows at once while editing. Give all its maps that way, or none.
- **Players see one baked "texture pack" per skin, not its pictures.** Uploading many at once is refused without a word, and those parts are plain in the real game. Build one SurfaceAppearance, copy it to every part, one creature at a time, then run `Make.settle`.
- **A pack can exist and still never work.** Bigfoot and Mothman were white for players and fine in the editor. Look at every body in a running game, and use `Make.renew` for a new pack. (The renewed ones still have to be looked at.)
- **Thin sheets such as wings and fur cards:** a double-sided sheet is lit from the wrong side. Use two single-sided sheets back to back for wings, and single-sided cards for fur.
- **`EditableMesh:AddBone` needs `Virtual = false`,** and a bone named after a body part has to sit exactly on that part's joint.

## Bodies and animation
- **Humanoids switch torso and head collisions back on.** Setting `CanCollide = false` doesn't last. Put the parts in a collision group that touches nothing.
- **Bodies made by a script fall into loose blocks when they die.** Set `Humanoid.BreakJointsOnDeath = false`. For a limp body, switch off its AnimationConstraints (all but `Root`): the ball sockets underneath do the rest.
- **Carrying a victim during a kill:** the server anchors both, and each player's device moves the visible body through the `Root` joint's Transform. No fight over who owns the physics.
- **Move anchored bodies with `PivotTo`,** or the skin stays behind.
- **Check for parts passing through each other with a program,** not by eye: `CreatureBuilders.SelfClip` found hands 0.7 studs deep in chests during kills that looked fine from the front.

## Flickering surfaces
- **Two surfaces in the same place flicker.** `MapBuilders.Clipping` compares every pair of faces that overlap, found about 3,600 pairs on the maps, lobby and corridor, and moves them apart by a hair. It runs on every rebuild. Tested: 0 left everywhere after the rebuild.

## Light and dark
- **Very dark surfaces turn grey under a flashlight.** Roblox adds a grey sheen worth about 33 of 255 to everything. Keep skins and fur above about 40, warm-toned and rough.
- **A black, dense `Atmosphere` swallows light.** Set its density to 0 indoors and wherever a lamp has to reach.
- **New lights stay dark for a moment.** Shadowed lamps in the roll were late on the first showing. The corridor lamps now have no shadows, and the figures stand in front of the lamp.
- **Night screenshots come out black** if the camera jumps to a spot just for the picture. Hold the editing camera there for 2 to 3 seconds first, then capture without giving a camera position.

## Sound
- **A sound's loudest moment is often late.** Some roars peak more than 2 seconds in, so the scene cut away before the scare was heard. Measure the peak and start the sound early (`Sounds.hit`).
- **Silence makes the scare.** Stop every loop a moment before it.
- **Searching for audio is limited** to about 35 searches a minute.

## Building in Studio
- **`require` keeps the old code while editing.** Clone the module before running it again.
- **Grass grows through floors.** `Terrain.GrassLength` is down from 0.7 to 0.25.
- **In BuildKit, the fifth value of `b:light` is on or off,** not shadows. Set `.Shadows = false` on the light it returns.
- **`InputActionLabel` drew nothing** when we tried it. The key hints are our own.
- **Some free foliage looks like a cartoon.** Look at it at night, by flashlight, before planting a map with it.
- **Results of `execute_luau` are cut off at 100,000 characters.** Export scripts in pieces (`tools/export.luau`).
- **Code that contains `]]` can't be sent inside `[[ ]]`.** Use `[==[ ]==]`.
- **`upload_image` only takes web addresses.** Serve the folder on 127.0.0.1 and give it that address.
- **If the Mac's screen locks, Studio stops drawing:** screenshots fail and nothing that waits for a frame runs. Everything else keeps working.
