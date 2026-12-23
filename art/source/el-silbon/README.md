# El Silbón: source
Built entirely by script in Blender 5.3, so anyone can rebuild or change him. No model from any other game is used.
- `skin.py`: head, chest, arms, feet. `cloth.py`: trousers, shirt, sleeves, hat, sack, hair. Sizes are read off Brady's sheet (`art/our-four/el-silbon-sheet.png`), 90.2 pixels to a stud.
- `parts.py OUT names...`: sculpts and stores parts. `compare.py OUT`: puts the sculpt beside the sheet.
- `build.py OUT low` then `build.py OUT bake Skin` and `bake Cloth`: the game-size mesh and its maps.
- Run with `blender -b --factory-startup -P <script> -- <output folder> ...`. Shared tools are in `../tools/`.
