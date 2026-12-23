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
- **Check what a material variant really looks like.** `CaseConcrete` turned out to be cobblestones on 293 parts. Not fixed yet.

## Light and dark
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
