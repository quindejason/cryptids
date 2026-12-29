# What we sell for Robux, made worth it (28 and 29 Dec 2026)
Brady, 28 Dec, 21:52 ET: *"make sure all the skins and cosmetics u sell and all the catch effects look cool like actually cool with in depth animation and modeling in blender cuz they rlly need to be worth the robux, so they should actually look epic"*.
Brady on the first three, 28 Dec, 22:45 ET: *"i love these thigns u showed me in the screenshots"*. 22:54 ET: *"the skins shoudldnt give or take away an advantage from the monster as much as possible"*. 29 Dec, 00:41 ET, on the next ones: *"skins r lookin good lookin good"*.
**State, 29 Dec, 01:40 ET: all twelve are made and looked at in Blender only. The game code compiles and ran in a pretend Roblox (`tools/playact`), nothing of it has run in Studio, nothing is uploaded, no picture ids are filled in.**

## What the best ones have in common (looked up first)
- A clear idea you can say in one line, and it shows from far away: new parts and shapes, not another colour. The dearest killer skins on Roblox are the ones furthest from the plain model.
- Moves, effects and sounds of their own, most of all in the kill. Dead by Daylight marks the outfits that change the kill.
- Same silhouette, size, timing and loudness as the plain one: "No pay-to-win. No pay-to-lose." (Riot, on Valorant's skins)
- Sources: playvalorant.com "The craft and fantasy of Valorant weapon skins"; deadbydaylight.wiki.gg "Rarities"; boundbyflame.com and rblxguide.com on Bite by Night and Forsaken.

## Ember heart (Wendigo, 199)
- **Model:** `art/source/wendigo-ember/`. A body of its own on the Wendigo's skeleton: the chest is a burnt, hollow cage, broken open at the left; in it hangs a heart of slag on burnt cords (`Core`, a piece of its own). Charcoal skin with cracks of fire, a bone skull with coals for eyes, fire in antlers and claws. 33,092 triangles (plain: 29,199). Same bones, height and hull.
- **Glow:** `SurfaceAppearance.EmissiveMaskContent`, one mask for each picture (`*_glow.png`). It blooms and casts no light.
- **In the game:** `CinemaBuilders/Body` with a third argument, `require(Body)("Wendigo", model, "Ember")`, gives `ReplicatedStorage.LookBodies.Ember` (tag `LivingLook`). `Looks.body(id, key)` picks it for the round, the roll, the films, the end of a round and the shop. `State.Look` = what tonight's monster wears.
- **Its life:** `Client/Living`. The heart knocks twice and rests, faster when it runs. It flares with the scream (1.0) and with a blow (0.4). Fire on the tips of the antlers and in the chest, sparks behind it. In the catch the snow burns instead of freezing, and the victim turns to coal: as long, large and loud as the ice.
- **Fair (Brady, 28 Dec, 22:54 ET: no advantage and no disadvantage):** as first painted it was 0.35 times as bright as the free Wendigo, so harder to see in the dark, and its fire gave it away. Now its pictures are ash grey, matched by `tools/match.py` (Bone, Skin, Fur, `more=1.21`). Measured with `tools/seen.py` against the free one, 1.00 = the same: outline 1.00, flat dim light 0.95, flashlight 1.02. In the hunt others see it without any glow, fire or spark until 14 studs. Its owner, the draw, the catch, the films and the shop have the dark, burning one (`Deep` in `CinemaBuilders/Body`, `Client/Living`).
- **Still to look at in the game:** 40, 60 and 100 studs, in his snowstorm, with and without a flashlight. Whether the colour of the skin also darkens its glow.

## A murder of crows (catch effect, 199)
- **Bird:** `art/source/crows/crow.py`. One skinned piece, 15 bones, every feather a blade of its own (3,432 triangles), scowling brow, glowing eyes.
- **Scene:** `flight.py`, 3 seconds, one take. Ten fall out of the dark in a turning ring, close to a column, three tear at the body, the old one lands on top. At 1.9 s all burst away, he calls at whoever did it, and flies past their face. It writes `Shared/CrowFlight` (20 keys a second, 31 KB); `Client/Crows` plays it. `flight.py -- <folder> film catcher|low|beside|above` renders it.
- 14 birds, 8 on a phone; close walls draw the ring in. Real feathers rock down after it.

## Jar of fireflies (light, 149)
- **Model:** `art/source/fireflies/jar.py`. Rusty tin lid with punched holes, wire handle with a wooden grip, moss, ferns, toadstools, a forked twig, a blank paper tag. The firefly has a shield, wing cases, wings, legs and a lamp (774 triangles, 5 bones).
- **Its life:** `Client/Swarm`. Ten beetles (five in somebody else's hand) sit, crawl up the glass, open their cases, fly and settle. Each blinks in its own time, every 9 to 16 s one light runs up through all. They fly up when you run. The jar swings from the handle, the tag from the jar.
- **Fair:** the beam is `Looks.beam`, as bright as the plain one. The light in the jar reaches 2.6 studs.

## The other five monsters (199 each)
Each is a body of its own on the free one's skeleton, in a folder of its own under `art/source/`, and lives through `Client/Living` (`Lives.<key>`).
| Look | One line | What lives | Next to the free one: outline, by moon, by torch |
|---|---|---|---|
| The white one, Bigfoot, `bigfoot-white/`, 42,085 triangles | A white Bigfoot's hide with nobody in it, laced shut down the front | two cold lights far back in the hood follow you, the lacing gives and shows more of the light | 1.00, 1.01 to 1.05, 1.03 to 1.09 (with a tint, see below) |
| Coal sack, Krampus, `krampus-coal/`, 46,299 | A cast-iron stove that got up and walks; somebody very bad is in it | stovepipe horns smoke, the hands on the grate shake it (`Grip`) | 1.00, 0.97, 1.02 |
| Black ice, Yeti, `yeti-ice/`, 50,067 | What the glacier gave back, with the climber frozen in his belly | the climber's lamp stutters, and he knocks | 1.02, 1.00, 1.05 |
| The scarecrow, El Silbón, `el-silbon-scarecrow/`, 40,068 triangles, 9,972 of straw, 4,300 of crow, and the sack | He is a scarecrow, sewn up out of his own sack, and nobody took him down from the pole | the fire behind the stitches flickers and flares; the crow on the post looks round, flies off when he whistles or strikes, comes back once he is quiet (`Client/Living`, `perch`) | 1.03, 1.00, 0.96 (the crow left out: in the hunt nobody else sees it) |
| The drowned one, Skinwalker, `skinwalker-drowned/`, 47,875 triangles | He was chained to the bottom of a quarry; the eels in his ribs stood him up | waterweed hangs over head and back and sways like hair; two eels slide through the ribs for ever, one looks out of the belly, one out of the empty eye; the chain swings | 0.99, 0.98, 0.97 next to the long-haired one (seen from the front 0.85, from behind 1.15) |

- **Fair, the way it is done:** `tools/match.py` moves the colours of a sheet (or one piece of it, `Hide:Stove+Grip`) until it is as bright as the free one, painted fire left out. Where the look itself is brighter (the white one), it prints a tint (`hunt` in `Specs.*.sheets`) that only others see in the hunt. `tools/seen.py` measures outline, moon, torch and what still glows. Others see no glow in the hunt until 5 to 14 studs.
- **An endless eel:** its skin repeats every `STEP`; a bone sits at each `STEP`; each bone slides to the place of the next and starts again. Nobody sees where, and both ends lie in the flesh.
- **The drowned one hangs on the free one's hair.** Bald he covered a fifth to a third less of the picture than the Skinwalker with the long black hair, so whoever bought him would have been harder to spot. Now he wears the same leaves of hair, painted as kelp (`paint.py OUT Weed`), on the same bones: `rig.py OUT OUT_OF_DOUBLE` takes them out of the finished `double/`, lifts them until no skin pokes through, and takes away the few that would stick to his eyes and mouth. Match: `match.py FREE OUT Face "Skin*1.06" "Weed=Fur*2.1" Eel=Skin`. **If the free one gets other hair, build him again.**
- **Clear at a glance (Brady, 29 Dec 2026, 03:12 ET, about Moth-eaten: "it looks a bit weird like im not quite sure whats goin on here").** Test for every look: draw it in the dark at a sixth of its size, front, three quarters and back, next to the others, and ask whether somebody who hasn't read the name knows what it is. Moth-eaten failed: the free one's outline with green dots. It is gone from the shop (sources stay in `el-silbon-moths/`) and the scarecrow took its place and its product. What made it work: **one thing everybody knows**, said by the big shapes and colours (straw hat, checked shirt, sacking face, straw at the cuffs, post, crow); **one light in one place**, where the face is; the rest old and dirty (clean and bright it looked like a cartoon).
- **Rows of lights look like fairy lights.** The eels of the drowned one had bright spots; from afar you saw a string of lamps. Now the light is behind them, in the chest, and they are dark shapes in front of it.
- **The crow's own check:** `tools/playact/crow.py` plays the real `Client/Living` and draws it. The pose was right the first time, the direction it flew in was not (tail first), and its open wings cut through the brim of the hat: near the post it now beats them low, and it leaves before the brim comes down on it (he leans his head back up to 21 degrees while he whistles; from 12 the brim would touch it).
- **Pieces on skin** (mussels, chain) are cut into one piece for each part of the body, because a skin only follows the bones of the part it is joined to.

## The other two lights
- **Grave lantern (199)** and **The specimen (249):** `art/source/keepsakes/`, alive through `Client/Kept` (somebody small and shrouded swims round in the lantern, now and then notices you, comes to the glass and stares; the thing in the tube is awake: its eye follows you, its arms creep over the glass, sometimes it slaps it). Beam as bright as the plain one, like every lamp. All three lamps are built by `CinemaBuilders/LivingLamps` (was `FireflyJar`).

## The other two endings
- **Burnt to ash (149):** `art/source/ash/`, `Client/Ash`. A burnt body in 33 pieces gets up, reaches for whoever did it and falls apart.
- **Case closed (99):** `art/source/casefile/`, `Client/CaseFile`. The file shuts on them, they push from inside, a red-hot iron closes it for good.

## Looked at up close: the shop's dark room
`Client/Inspect`: a room at (-110, -90, 0), under the lobby, on your own screen only. The real body, lamp or ending stands in it; turn, zoom, and one button that makes it do its thing. The page itself (`Client/Purse`) shows only a small picture, the name and the price. What Brady asked for: `plan/SHOP.md`.

## To put them into a place
Upload the glb files and their pictures; fill the ids into `Specs.<key>.sheets` (`CinemaBuilders/Body`), `CinemaBuilders/Crow`, `LivingLamps`, `Ash`, `CaseFile`; run the builders while editing, and `NewSack` once more for the scarecrow. For the monster without buying: `TestLook = "Ember"` with `TestCryptid = "Wendigo"` and a bot as the monster. For the crows: `require(Client.Catches).kinds.Crows(position, from)`.

## Lessons
- A drawing with cracks everywhere hides the shape: keep big parts black, let the light come from inside.
- Fold a wing at its joints and lag the hand behind the arm; without the lag a flock looks like paper.
- A crowd needs one face: thirteen birds are weather, the fourteenth looks at you.
- Something small and wrong up close beats more fire: a hand on the grate, a lamp that still burns on a dead climber, an eel that looks out of an eye.
- Hard, broken surfaces unwrap into thousands of islands and waste the sheet: `CALM` in the spec puts even pieces together first (4 to 40 percent of the sheet used); `FINE` gives a small face more triangles and more picture.
- A thin shell over a hollow gets the picture of its inside baked on its outside. Leave the wall thicker than the bake reaches, and end the hollow above the edge of the hole.

## The drowned one, on the hairless body (29 Dec 2026)
- `art/source/skinwalker-drowned/`, body 101635400225905, kelp 124988237826156. Straps of kelp on head, back and hips, eels in the ribs, one eye glows. Shop picture `art/ui/products/Drowned.png`. The product (off sale) stays the same. The picture of all six (`Cast.png`) still shows the haired Skinwalker.
- **Seen in a round** as the one who plays it and as a survivor. Close by it wears its full paint and is brighter than the free one; in the hunt from far away (`Hunt` on its parts, `Client/Living`) it is as dark as the free one, seen side by side under the same lamps.
- To try a look: `TestLook` on `ServerScriptService.Game` only dresses a bot. For yourself, in a copy: in `Game/Round` change `or not player and look or nil` to `or look`.
