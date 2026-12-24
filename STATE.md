# Current state

**As of 2026-12-24 01:21 ET.** This page says what is true now. Rewrite it instead of adding to it, and keep it under 200 lines.

## Read this first
- **The work is split (quindejason, 24 Dec 2026: "Yes, split it").** Brady's side: maps, creatures, animations, opening films, the roll, look and light. quindejason's side: rounds, objectives, hunting, abilities, bots, controls, and making it run well.
- **quindejason's verdict on the first version:** "this looks absoluetly trash", "really laggy", "scrap all of the unnecessary changes". Work in small pieces and show each one.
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
| Four maps and four scenarios | Stand-ins until Brady's are ready. The newest house pass is taken out. Bots have won Chupacabra again; the other three have not been won again since the rebuild. |
| Lobby: the archive's reading room | Built and polished |
| Screens: old case file look, 15 pictures | Built and polished. Not checked on a phone. |
| Sound: 208 recordings, one mixer | Built. Levels measured by program; Claude can't hear it. |
| The roll: a corridor whose lamps die one by one | Built. Its new sound mix, and the placing of the new, taller bodies, are being worked on now. The new mix has not been run yet. |
| Cryptid models and animation | Built: four sculpted, furred bodies with real eyes, teeth and jaws, every move, and four different kills. See `method/builds/creatures.md` and the pictures in `art/creatures/`. |
| Opening films | **Taken out.** A round shows only the title. The four films, actors and props are in `ServerStorage.Shelf`, waiting for Brady's films. `Client/Film` still works. |
| Speed | About 60 frames a second on all four maps, on one MacBook (M3) with 10 characters. It was about 31 on Mothman. |
| Goats | Two sculpted animals. They crashed the whole Chupacabra scenario until 24 Dec 2026; fixed, and bots penned them in a real round. |
| Eyes that shine back | **Taken out** of the hunt. `Client/Glint` is still there, because the roll uses it. |
| Bots | Studio only, so one person can try a whole round |
| Tools for whoever works in Studio | **New.** `ServerStorage.DevTools.Preview`: look at any moment of a film while editing, export scripts, and more |

`GAME_GUIDE.md` says how each part works and what every script is for.

## Next
1. Sound effects: quindejason says they are "terrible". Which ones are worst is not known yet.
2. Play each cryptid as a person, and fix what is wrong with hunting.
3. Bots win Mothman, Bigfoot and Yeti once more.

`scripts/` matched the place exactly at the time above (63 scripts compared).

## Not tested
- A person playing the cryptid: only walking has been tried, with Bigfoot. Attack, ability and kill by a person have not.
- A teammate saving someone with a flare, since the kills were redone.
- The roll's new sounds, and the sound mix inside a real hunt.
- Pick, roll and opening in one real server round.
- Speed on a phone or a weak computer, in the lobby and in the roll. Memory. Phone and controller layout, a real match with 10 people.
- The bridge falling and the landslide clearing, since the maps were rebuilt.

## Known problems
- The old `Cutscene` camera points are still in the maps and their builders. Nothing uses them any more.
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
