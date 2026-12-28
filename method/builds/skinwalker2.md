# The Skinwalker's second body (`Double` in code)
- **Made by, and when:** quindejason's Claude, 2026-12-28 02:27 ET
- **Status:** sculpted, painted, with bones, posed in pictures. **Not in Studio yet. The game still has the haired body** (`double.md`)
- **Goal:** quindejason's written description and a trail camera picture he sent on 28 Dec (not in the repo: we don't know whose it is). Pictures: `art/our-four/skinwalker2-sheet.jpg`, `skinwalker2-night.jpg`. He hasn't said yet what he thinks of it
- **Source:** `art/source/skinwalker/`, all scripts, with the shared tools in `art/source/tools/`
- **Steps** (OUT = a folder outside the repo): `sculpt_parts.py OUT Head Eyes Teeth Body`, `tools/lowpoly.py skinwalker OUT low`, then `bake Face`, `bake Skin`, `shade Face`, `shade Skin`, `paint.py OUT Face`, `Skin`, `rig.py OUT`, `poses.py OUT crawl | night | sheet | glb`. About eight minutes together
- **Numbers:** 24,971 triangles: body 16,591, head 6,600, teeth 1,300, eyes 480. Two texture sets of 2048 (colour, normal, roughness). 62 bones, 8 of them handles. 9.4 studs standing, 3.9 crawling, 3.2 wide at the shoulders
- **Without Blender's program:** `pip install bpy OpenImageIO`. `openvdb` lies in `bpy/<version>/python/lib/.../site-packages`: put that folder on the path
- **Learned:** `chain` and `curve` grow fatter with a big `k`, so thin things need a tiny radius. A row of cuts for the mouth scallops the lips: cut the opening in one piece. Head and body are two meshes with the same neck, and everything rough fades out towards the seam
- **Bones:** Roblox's part names, with `Spine`, `Neck1` and the clavicles between them. **The game's own movement code doesn't know those three yet,** and its `gallop` and acts are made for the old body's joints
- **Not done:** clean edge loops (it is reduced from the sculpt, so the mesh is triangles), the game's moves on this body, its own view, hit shape, Roblox upload, clipping check

## Second pass, 2026-12-28 02:47 ET
quindejason on the first: "make it look 1000000000x better and scarier and look at our other creatures for reference". Held against the sheets of the Wendigo and Krampus:
- **Skin was plastic.** Now cords that follow every limb (`Along.grain`, sharp), muscle fibres that run to the shoulder, creases at the joints, raised veins, finer voxels (0.0108 for the body). Dirt in each crease from the baked edges, worn pale where bone pushes.
- **Hands and feet die off to black,** as on the Wendigo's sheet.
- **Face:** black sockets twice as deep, the lower lids sag and show red, a gaping crooked mouth, longer and uneven teeth, one eye a little lower than the other.
- **Pictures** with hard light from above and cold light from behind (`stage` in `poses.py`).
- **Learned:** even waves of wrinkles look like a seashell, so noise decides how deep each one is. Red sores looked like polka dots, because the body's texture is a mirror image. Paint and bake always together: a new mesh has a new layout.
