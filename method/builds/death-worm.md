# The Mongolian Death Worm's body
- **Made by, and when:** quindejason's Claude, 2026-12-28 07:44 ET. **Status: scrapped** by quindejason on 28 Dec 2026, 07:56 ET. Shaped and painted, no bones, nothing in Studio
- **Goal:** the Model part of [his plan](../../plan/our-four/reserves/death-worm.md). Pictures: `art/our-four/death-worm-sheet.jpg`, `death-worm-night.jpg`. quindejason hasn't said yet what he thinks of them
- **Source:** `art/source/death-worm/`: `worm.py` (shape), `skin.py OUT` (paints the textures), `look.py OUT sheet | night` (pictures). `pip install bpy opencv-python`. About four minutes together
- **How:** not a sculpt. One outline is turned round a bent line, and the skin is laid out in studs, so colour, normal and roughness are painted straight into the texture without baking. `mesh(e, points, line)`: mouth 0 to 1, points 0 to 1, and where the body lies
- **Numbers:** 24.5 studs long, 4.5 thick. 22,872 triangles: skin 20,544, twelve points 1,368, hooks 960. **The skin has to be two meshes** (front and back, it already has two texture sets of 2048), because Roblox takes 20,000 at most
- **Learned:** even pleats make the open mouth a seashell, so no two are alike and it sags. Fine lines both along and around look like woven cloth
- **Not done:** bones (14 along the body, two rings of six for the mouth, the points), the yellow-white spark between the points (it bends "eyes are the only glow", so ask first), moves, the far end up close, a check on a phone
