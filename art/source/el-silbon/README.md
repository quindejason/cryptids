# El Silbón: source
Built entirely by script in Blender 5.3, so anyone can rebuild or change him. No model from any other game is used.
- `skin.py`: head, chest, arms, feet. `cloth.py`: trousers, shirt, sleeves, hat, sack. Sizes are read off Brady's sheet (`art/our-four/el-silbon-sheet.png`), 90.2 pixels to a stud.
- `parts.py OUT names...`: sculpts and stores parts. `compare.py OUT`: puts the sculpt beside the sheet.
- `build.py OUT low`, then `bake Skin` / `bake Cloth`, then `shade Skin` / `shade Cloth`: the game-size mesh and its maps.
- `paint.py OUT Skin` / `Cloth`: colour and roughness, projected from the sheet, with weave, mud and creases on top.
- `rig.py OUT`: skeleton, weights, loose threads, straws and hair. Writes `rigged.blend` and `ElSilbon.glb` (20 pieces: the fifteen standard parts, plus shirt, hat, sack, hair, and the neck of the sack for his own view).
- `moves.py`: how he carries himself and every move he makes, in the same units as `Shared/Moves`. `act.py OUT NAME view shots...` draws them, with `+man` somebody he can hold. `moves_out.py OUT` writes them as the game's own table, `Cinema/Moves/ElSilbon`.
- `bag.py OUT [IN.blend] [NAME]`: his sack since 30 Dec 2026, built over the bones of `sack.py`. `bag_straw.py`: the scarecrow's colours for it. `sack_clash.py`: how deep his body sits in it. `bag_sleeve.py`: which torn sleeve edges it has to cover (`bag_over.json`). `files/`: the Blender files, export and pictures of the sack in use.
- `hands.py OUT look shots...` draws what the player who is him sees. `hands.py OUT lua` writes the same numbers for `Cinema/Hands`.
- `sounds.py`: the whistles, the band and how it dies away, the rain, all made from numbers.
- `show.py OUT NAME views...`: finished pictures, beside the sheet with `sheet`.
- Run with `blender -b --factory-startup -P <script> -- <output folder> ...`. Shared tools are in `../tools/`; `motion.py` there is `Client/Motion`'s maths in Python.
