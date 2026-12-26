# Screen pictures

Claude's designs for the case file look, made on 23 Dec 2026. quindejason hasn't approved them one by one.

- The pictures are uploaded to Roblox. Their ids are in `scripts/ReplicatedStorage/Shared/Art.luau`.
- `icons.png` is a 4 by 4 sheet of 128-pixel cells. The order of the icons is in the same script.
- `signs.png` holds the pictures over the doors of Krampus's village, 256 pixels each. `Art.sign("Bell")` finds one.
- `photo_ElSilbon.png`, `photo_Wendigo.png`, `photo_Krampus.png` and `photo_Double.png` (two of the same person, one with the lamp in the wrong hand) are screenshots of our own maps, aged by `../source/tools/old_photo.py`. Look for the monster in them.
- `draw.swift` draws all of them. It needs a Mac with Roblox Studio installed, because it uses Studio's Special Elite font. Compile it with `swiftc`, then run it with the output folder as its only argument.
