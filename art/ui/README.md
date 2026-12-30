# Screen pictures

Claude's designs for the case file look, made on 23 Dec 2026. quindejason hasn't approved them one by one.

- The pictures are uploaded to Roblox. Their ids are in `scripts/ReplicatedStorage/Shared/Art.luau`.
- `icons.png` is a 4 by 4 sheet of 128-pixel cells. The order of the icons is in the same script.
- `icons2.png` is a second sheet, 4 by 3 cells: what each monster can't stand, crouching, and the abilities of El Silbon, the Wendigo and Krampus. `../source/timber/charms.py icons` draws it.
- `icons_fork.png` has the four pictures of Bigfoot's mission (logs, pump, wheel, bridge), drawn by `icons_fork.py`. Uploaded as 79247625987932.
- `icons_pueblo.png` has the four pictures of El Silbón's mission (bone, chime, grave, tune), drawn by `icons_pueblo.py`. Uploaded as 113506925120764.
- `icons3.png` has the four pictures of Krampus's mission (boots, present, candle, shrine), rendered in Blender by `icons3.py`. Uploaded as 92076174493204.
- `flame.png` is 16 pictures of one flame, 4 by 4, for a ParticleEmitter (`Flipbook`). Roblox's own fire picture is dark grey and looks like brown smoke in front of snow. `flame.py` draws it (run it with Blender's Python). `Art.Flame`, used in `Client/Charms`.
- `hair.png` is the Yeti's hair in front of his own eyes, for running downhill. `hair.py` draws it.
- `signs.png` holds the pictures over the doors of Krampus's village, 256 pixels each. `Art.sign("Bell")` finds one.
- `photo_ElSilbon.png`, `photo_Wendigo.png`, `photo_Krampus.png` and `photo_Double.png` (two of the same person, one with the lamp in the wrong hand) are screenshots of our own maps, aged by `../source/tools/old_photo.py`. Look for the monster in them.
- `logo.png` is the name over the lobby, WHO'S HUNTING YOU TONIGHT?, 1024 x 320, colours in the picture. `logo.py` draws it (Python with Pillow and numpy, the font from Studio's `content/fonts`). `Art.Logo`. `draw.swift` still holds the old CRYPTIDS one.
- `draw.swift` draws all of them. It needs a Mac with Roblox Studio installed, because it uses Studio's Special Elite font. Compile it with `swiftc`, then run it with the output folder as its only argument.

- `dive.png` is the circle on the ground where Mothman comes down, `moth.png` four moths, 2 by 2, for his body falling to dust. `dive.py` and `moth.py` draw them (Blender's Python).
- `evidence.png` is the sign for Evidence, the game's money: a torn scrap of our paper with a typed red question mark. 256 x 256, read at 18 pixels. `evidence.py` draws it. Uploaded as 70835317746690 (`Art.Evidence`).
- `icons_menu.png` has the three pictures at the lobby's menu entries that `icons.png` lacks: tag (shop), folder (case files), gear (settings). `icons_menu.py` draws it. Uploaded as 72259399580921.
- `icons_volume.png` has the two at the sliders for how loud it is: loudspeaker (Sound), two notes (Music). `icons_volume.py` draws it. Uploaded as 71038923466606.
- `loading/` is the loading screen (28 Dec): `shapes.py` renders each monster from its own rigged model, standing and at the glass; `case.py` the hall's tall case from the front; `sheet.py` packs the standing ones on one sheet; `preview.py` draws the screen outside the game. Uploaded as images of the group: the sheet 134343750872065, the case 73736453657378, at the glass Wendigo 111556383729034, El Silbón 76507732907671, Bigfoot 125807421704034, Krampus 76059745255124, Yeti 87865866536924, Skinwalker 99074835020882. Used by `ReplicatedFirst/Loading`. How: `../../method/builds/loading-roulette.md`.
- `loading/`, second try (28 Dec, evening; Brady: no leap, tubes like the trend's): `tube.py` renders one glass tube from the front (riveted steel cap and base, a white ring lamp, glass) as three pictures from one camera: front, the pale light inside, the floor inside. `tubesheet.py` packs them on one sheet, `room.py` renders the red cellar behind the row. Uploaded as images of the group (Brady's yes, 28 Dec 20:07 ET): the tube sheet 124130531019485, the room 95314862252152. Of the first try the screen still uses the sheet of standing monsters (134343750872065); the case and the six pictures at the glass are no longer used.
- `loading/loading_night.png` (103830385863467) and `loading/loading_fog.png` (125820043232057) were the loading screen before that: a night wood, and fog that drifts across it. `loading/night.py` draws both. No longer used.
- `item_boost.png` and `item_double.png` are the icons of the two Robux items on the Creator Dashboard. `item_icons.py` cuts them from `../our-four/wendigo-sheet.png`.
- `prompts/`: one picture to attach to each ChatGPT prompt in `../../plan/ART-PROMPTS.md`, parts 4 and 5.

## Brady's pictures (ChatGPT, 27 Dec 2026)
- `chatgpt/`: the originals as Brady sent them. Spares there: the Wendigo in the tube (second choice for the icon), hiding from El Silbón (too dark for the page, good for posts).
- `symbols1.png`, `symbols2.png`: the game's symbols, 4 by 6 cells of 128. `symbols.py` cuts them. The order is at the end of `Shared/Art.luau`.
- `symbols3.png`: six more (Brady, 29 Dec 2026), 4 by 2 cells of 128, two free: chest, climb, hide, pull down, bandage, cans. `Art.Third`, **not uploaded yet**.
- `game/`: what is on the game's page and on the items. `icon.png`, `thumbnail1` to `3`, `shop_boost.png`, `shop_double.png`. Not used yet: `shop_second.png` (second monster), `shop_choose.png` (choosing a monster), `spare_*`.
- `game/before-2026-12-27/`: the old icon and thumbnail.

## The set of 27 Dec 2026, evening
Brady: "Yeah put mine in for now". It goes on the page with that evening's publish, `CHANGELOG.md` says when. The last pick, together with Jason's pictures, comes later.
- `game/icon.png` (Wendigo with red eyes, 99127914557317), `thumbnail1_wendigo_snow.jpg` (89432566147806), `thumbnail2_whos_hunting_you.jpg` (109729081115470), `thumbnail3_el_silbon_corn.jpg` (71340805769393), in that order. Spare: `spare_icon_el_silbon.png`.
- **On the page since 28 Dec 2026, 00:06 ET**, uploaded through the Creator Dashboard, so the live ids differ: icon 109239835347264, thumbnails 113503248496677 (snow), 75069506345286 (title), 127736006503620 (corn). Home set: 88007171779034, 108054382311638, 124381829545486.
- **Since 28 Dec 2026, about 04:00 ET** (Brady: "our main thumbnail like the first one u see should be the one of the wendigo escaping containment"): order on the page is 75069506345286 (title, Wendigo breaking out), 113503248496677 (snow), 127736006503620 (corn). On Roblox's home page only the breakout picture is active.
- **Since 28 Dec 2026, 14:26 ET** (Brady picked two of the new pictures: "I like this two the best", and for the tubes: "definitely the first pic ppl see, and throw it into the home page recs"):
  - Icon: `game/icon.png`, half player, half Wendigo. The one before (Wendigo with red eyes, 109239835347264) is `game/before-2026-12-28-afternoon/icon.png`.
  - Page order: 111689030546526 (`game/thumbnail4_tubes_you.jpg`, YOU and the arrow), 75069506345286 (title, breakout), 113503248496677 (snow), 127736006503620 (corn).
  - Roblox home: the tubes and the breakout picture, both active, test started 28 Dec 2026 with 0 impressions for everything. Roblox advises at least 7 days between tests and says results mean little under 1,000 players a day.
  - Originals: `chatgpt/icon-half-player-half-wendigo.png`, `chatgpt/thumbnail-tubes-you.png`. Uploaded from Roblox's 768-wide copy, scaled up.
- **Since 28 Dec 2026, 14:35 ET** (Brady let Claude pick four and the order; "u can js put the krampus one in now cuz we not gna let ppl play til he's in"; for home "select all and have it optimize"). Icon unchanged.
  - Page order: 111689030546526 (YOU, Wendigo), 96929951005331 (`game/thumbnail5_el_silbon_steps_out.jpg`), 72922357574745 (`game/thumbnail6_who_will_you_be.jpg`), 75069506345286 (breakout). Off the page, not deleted: 113503248496677 (snow), 127736006503620 (corn).
  - Roblox home: the same four, all active, started 28 Dec 2026 with 0 impressions. Roblox allows at most 5. Leave it alone for 7 days once strangers can play. Numbers: dashboard > Thumbnails > Home Page.
  - **The game must not open to everybody before Krampus can be played:** picture 3 shows him.
  - Spares from Brady: `chatgpt/thumbnail-tubes-you-elsilbon.png`, `chatgpt/icon-half-player-half-elsilbon.png` (too dark for an icon, his eye can hardly be seen).
- **Since 28 Dec 2026, 14:47 ET, until 15:01 ET** (Brady sent 12 more: "Here's some more of u like any"; the picks are Claude's). Icon unchanged.
  - Page order: 111689030546526 (YOU, Wendigo), 105883338988422 (`game/thumbnail7_hunt_hide.jpg`), 100688393630231 (`game/thumbnail8_thats_you.jpg`), 72922357574745 (`game/thumbnail6_who_will_you_be.jpg`), 125433277354040 (`game/thumbnail9_its_your_friend.jpg`).
  - Off the page, kept for ads: 96929951005331 (El Silbón steps out), 75069506345286 (breakout).
  - Roblox home: the same five, all active, 0 impressions so far. **The 7 days without changes start when the game opens to everybody.**
  - All ad pictures: `../ads/`.
- **Since 28 Dec 2026, 15:01 ET, until 29 Dec, 23:58 ET** (Brady: "make the first one be the YOU, with el silbon. We need more el silbon representation in here. Also I don't like the 5th one swap that out"). Icon unchanged.
  - Page order: 96929951005331 (`game/thumbnail5_el_silbon_steps_out.jpg`), 105883338988422 (HUNT / HIDE), 100688393630231 (THAT'S YOU?), 72922357574745 (WHO WILL YOU BE), 133892139639679 (`game/thumbnail10_who_did_you_get.jpg`), 111689030546526 (YOU, Wendigo). The page takes more than five.
  - Off the page: 125433277354040 (IT'S YOUR FRIEND). **Brady doesn't like it: not on the page, not in ads.**
  - Roblox home: the first five of that list, all active (5 is Roblox's most), 0 impressions so far. The 7 days without changes start when the game opens to everybody.
- **Since 29 Dec 2026, 23:58 ET, this is the set** (Brady, 23:18 ET: "lowk nobody knows its you or you vs 7 could replace one thing on our experience details page if you think any of our current ones are bad"; the pick is Claude's). Only the fifth picture changed: at phone size WHO DID YOU GET? was a dark near-twin of WHO WILL YOU BE, YOU VS 7 is the brightest and clearest.
  - Page order: 96929951005331 (YOU, El Silbón), 105883338988422 (HUNT / HIDE), 100688393630231 (THAT'S YOU?), 72922357574745 (WHO WILL YOU BE), **128188799188187 (`game/thumbnail11_you_vs_7.jpg`)**, 111689030546526 (YOU, Wendigo). Approved by Roblox.
  - Roblox home: the first five of that list, all active, new test started with 0 impressions. The 7 days without changes start when the game opens to everybody.
  - **To put WHO DID YOU GET? back:** the picture still exists (133892139639679, `game/thumbnail10_who_did_you_get.jpg`, alt text "Three players look at El Silbon in a glass tube under the words Who did you get?"). Send `previews` with it in fifth place (`../../LESSONS.md`, "Uploading pictures to Roblox without a file picker"). On the dashboard's Home Page tab it is still in the list: tick it, untick YOU VS 7.
  - Spare: 133268098052863 is the same picture as a plain Image, used only for the upload.
- **Not for the page:** YOU'RE THE MONSTER, YOU'RE BEHIND HIM and NOBODY KNOWS IT'S YOU (29 Dec 2026) are for ads only (Brady). `../ads/README.md`.
- **To go back:** `game/before-2026-12-27-evening/`. Icon 134600291109744, thumbnails 138436080847798 (Krampus, title), 104276751580939 (Bigfoot), 94920858259329 (tubes).
- `game/new-from-quindejason-2026-12-27/`: four pictures quindejason sent on 27 Dec 2026, 18:37 ET, 1672 x 941, the originals. All four have the game's name bottom left and a flashlight in a survivor's hand: `wendigo_crouching_on_ice.png`, `wendigo_behind_the_tree.png`, `el_silbon_on_the_trail.png`, `el_silbon_counting_bones.png`. Not uploaded to Roblox and not on the game's page.

