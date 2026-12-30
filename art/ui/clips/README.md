# The short films on the tutorial cards
Each picture is one film as a sheet of small pictures, recorded in the game, 1024 px at most. `Client/Cards` shows them one after another. Ids: `Shared/Art`, `Clips`.
The size since 29 Dec 2026, 21:45 ET: 448 x 252 (wide) or 256 x 256 (skill checks), 15 pictures a second, so one film is 2 to 6 sheets (`NAME_1.png`, `NAME_2.png` ...). The first version (256 x 144, 6 to 8 a second) looked choppy and soft to Brady. **Look at every sheet picture by picture before you upload it: does it show what the card says?** The first vault film showed no vault.
Make a new one: record in Studio, then `python3 tools/clip_sheet.py NAME video FROM SECONDS X Y WIDTH HEIGHT --cell 448x252 --rate 15` (it prints the line for `Shared/Art`), upload the sheets as images.
