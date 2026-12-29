# What we sell for Robux, made worth it: the first three (28 Dec 2026)
Brady, 28 Dec, 21:52 ET: *"make sure all the skins and cosmetics u sell and all the catch effects look cool like actually cool with in depth animation and modeling in blender cuz they rlly need to be worth the robux, so they should actually look epic"*.
**State 22:28 ET: made and looked at in Blender only. The game code compiles, nothing of it has run in Studio, nothing is uploaded, no picture ids are filled in.** One of each kind first; the rest after Brady has seen clips of these three from the game.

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

## To put them into a place
Upload the three glb files and their pictures; fill the ids into `Specs.Ember.sheets`, `CinemaBuilders/Crow` and `CinemaBuilders/FireflyJar`; run the three builders while editing. For the monster without buying: `TestLook = "Ember"` with `TestCryptid = "Wendigo"` and a bot as the monster. For the crows: `require(Client.Catches).kinds.Crows(position, from)`.

## Lessons
- A drawing with cracks everywhere hides the shape: keep big parts black, let the light come from inside.
- Fold a wing at its joints and lag the hand behind the arm; without the lag a flock looks like paper.
- A crowd needs one face: thirteen birds are weather, the fourteenth looks at you.
