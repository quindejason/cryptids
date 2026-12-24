# Current state

**As of 2026-12-23 15:03 ET.** This page says what is true now. Rewrite it instead of adding to it, and keep it under 200 lines.

## Read this first
- **The game is built in a Roblox Studio place that quindejason has open.** This repo has the notes, a copy of the scripts (`scripts/`) and the pictures (`art/`). The maps, props, creature models and remotes exist only in that place, so a Claude without it can read and change the code but can't run the game.
- **The goal and next steps are in `plan/`,** added by Brady on 23 Dec 2026. Several points still need Brady and quindejason to agree: see `plan/COMPARISON.md`.
- **Brady's four monsters are chosen:** Wendigo, El Silbón, Krampus and the Loch Ness Monster. Reference sheets are in `art/our-four/`, designs in `plan/our-four/`. Their maps, jobs and abilities are proposed, not approved.
- **New, in Brady's separate test place and not in the game:** a roll with glass bays, and El Silbón's village, body, opening film and sounds. What works, what doesn't and how it plugs in: `method/builds/our-place.md`.
- **Brady likes Mothman's body** and wants changes to the other three: `method/README.md`.
- The game has never been published, and nobody but Claude and bots has played it.
- The game itself was made on 23 Dec 2026 by quindejason's Claude.

## What exists in the Studio place
| Part | State |
|---|---|
| Round: lobby, random pick, roll, opening, hunt, results | Built. Bots have played rounds with the cryptid awake on all four maps, before the new openings went in. |
| Four maps and four scenarios | Built with realistic materials, props, lights and weather. A second detail pass on the houses is being done now. Winning each scenario has to be tested again since the maps were rebuilt. |
| Lobby: the archive's reading room | Built and polished |
| Screens: old case file look, 15 pictures | Built and polished. Not checked on a phone. |
| Sound: 208 recordings, one mixer | Built. Levels measured by program; Claude can't hear it. |
| The roll: a corridor whose lamps die one by one | Built. Its new sound mix, and the placing of the new, taller bodies, are being worked on now. The new mix has not been run yet. |
| Cryptid models and animation | Built: four sculpted, furred bodies with real eyes, teeth and jaws, every move, and four different kills. See `method/builds/creatures.md` and the pictures in `art/creatures/`. |
| Opening films | **New.** The film player and the chupacabra's film (10 shots, 22.2 s) are done as still pictures in the editor: see `art/films/`. **No film has run in a game yet.** Mothman, Bigfoot and Yeti are being made now. |
| Film actors and props | Five people, a lantern, and new today: a car, a flashlight, a cracked bridge joint, footprints, a snowdrift. The new ones are still being adjusted. |
| Goats | Two sculpted animals with bones, now with weathered coats and real eyes. They stop and stare when the cryptid is near. Not tested in a running game. |
| Eyes that shine back | **New.** The cryptid's and the goats' eyes light up in a survivor's own flashlight. Not tested in a running game. Mothman's eyes were added in the place after the last export. |
| Bots | Studio only, so one person can try a whole round |
| Tools for whoever works in Studio | **New.** `ServerStorage.DevTools.Preview`: look at any moment of a film while editing, export scripts, and more |

`GAME_GUIDE.md` says how each part works and what every script is for.

## In progress
Being built at the same time, all under the same claim:
- The films for Mothman, Bigfoot and the Yeti
- The horror detail pass on houses and props
- The roll's sound mix, with the new bodies in the corridor

After that, in this order:
1. Play everything in a running game and fix what is wrong: the four films with sound, the roll, a hunt as survivor and as cryptid, goats, eye-shine.
2. Test all four maps with bots again, and run both clipping checks again.
3. Clean up the place and export every script again.

**The copies in `scripts/` are from 2026-12-23 14:58 ET,** except the map builders, `Client/Roll` and the three unfinished films. Those are being changed right now, so the map builders and `Client/Roll` here are older than the place, and the three films are missing. `Config`, `Audio`, `Moves`, `Make` and `FilmProps` have changed in the place since then as well.

## Not tested
- **Every change to the scripts since 13:52 ET,** in a running game: the film player, the chupacabra's film, titles, light and weather per shot, eye-shine, goats.
- A person playing the cryptid: only walking has been tried, with Bigfoot. Attack, ability and kill by a person have not.
- A teammate saving someone with a flare, since the kills were redone.
- The roll's new sounds, and the sound mix inside a real hunt.
- Pick, roll and opening in one real server round.
- Phone and controller layout, performance and memory, a real match with 10 people.
- The bridge falling and the landslide clearing, since the maps were rebuilt.

## Known problems
- **Openings are half-finished.** In the scripts exported here, Mothman, Bigfoot and the Yeti have no film, so theirs should be about 20 black, silent seconds and then the title. The chupacabra's length in this copy of `Config` says 20 instead of 22.2, which cuts its title short. In the place that number is already right, and first versions of the other films are being worked on.
- The old `Cutscene` camera points are still in the maps and their builders. Nothing uses them any more.
- House interiors are too clean and bare, above all on the Mothman and Bigfoot maps.
- Building doors don't open. The creaks are ambience only.
- A bot cryptid kills most bots within about 80 seconds. Bots play badly, so this says little about the balance yet.
- **Solved: white skins.** Bigfoot, Mothman and some props were plain white in a Studio window that had been open for about 11 hours. All 14 pieces tested came up painted in a freshly started Studio. Nobody has looked at them on another device yet.

## Things only quindejason can do
- Save the Studio place (File > Save). Claude does not publish it.
- Before release, consider Server Authority and `Workspace.PlayerScriptsUseInputActionSystem` in Studio.
- Answer the open questions in `GAME_GUIDE.md`, `ART_DIRECTION.md` and `plan/COMPARISON.md`.

## Watch out for
- This repo is public.
- Nothing syncs by itself. Pull before you work, and push after every working change.
