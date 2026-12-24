# El Silbón's village: source
Trees, roofs, instruments and furniture, built entirely by script in Blender 5.3. No model or photograph from anywhere else is used.
- `atlas.py OUT`: paints the two pictures every piece shares. `solid`: bark, palm trunk, old wood, varnish, cowhide, zinc, bronze. `leaf`: samán bough, palm fan, thatch, dead palm leaf, reeds, grass, moss.
- `props.py OUT look [names]`: pictures of the pieces. `props.py OUT`: writes `VillageKit.glb` (24 meshes, 14.7 MB) and `village_sizes.txt`.
- `scene.py OUT`: puts roofs together with the same numbers as `MapKit`, to check them without Roblox.
- In Roblox, `CinemaBuilders/VillageKit` sorts the uploaded file into `ServerStorage.CinemaKit`. **After changing a shape, copy the new `village_sizes.txt` into it.** `MapKit` uses these pieces when they are there, and plain stand-ins when they aren't.
- Run with `blender -b --factory-startup -P <script> -- <output folder> ...`. Shared tools: `../tools/shape.py` (tubes, boxes, cards) and `../tools/kit.py`.
