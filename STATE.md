# Current state

**As of 2026-12-23 13:52 ET.** This page says what is true now. Rewrite it instead of adding to it, and keep it under 200 lines.

## Read this first
- **The game is built in a Roblox Studio place that quindejason has open.** This repo has the notes, a copy of every script (`scripts/`) and the pictures (`art/`). The maps, props, creature models and remotes exist only in that place, so a Claude without it can read and change the code but can't run the game.
- **The goal and next steps are in `plan/`,** added by Brady on 23 Dec 2026. Several points still need Brady and quindejason to agree: see `plan/COMPARISON.md`.
- The game has never been published, and nobody but Claude and bots has played it.
- The game itself was made on 23 Dec 2026 by quindejason's Claude.

## What exists in the Studio place
| Part | State |
|---|---|
| Round: lobby, random pick, roll, cutscene, hunt, results | Built. Bots have played rounds with the cryptid awake on all four maps. |
| Four maps and four scenarios | Built with realistic materials, props, lights and weather. A second detail pass on the houses is still to do. Winning each scenario has to be tested again since the maps were rebuilt. |
| Lobby: the archive's reading room | Built and polished |
| Screens: old case file look, 15 pictures | Built and polished. Not checked on a phone. |
| Sound: 208 recordings, one mixer | Built. Levels measured by program; Claude can't hear it. |
| The roll: a corridor whose lamps die one by one | Built. Its new sound mix is written but has not been run yet. The figures still need placing for the new, taller bodies. |
| Cryptid models | **New.** Four sculpted, furred bodies with real eyes, teeth and jaws. See `method/builds/creatures.md`. |
| Cryptid animation | **New.** Every move and four different kills, posed in code (`Shared/Moves`, `Client/Motion`). |
| Opening cutscenes | Old simple version: three camera moves and a title card. Being rebuilt: the new player (`Client/Film`) and its actors exist, the four films don't yet. |
| Goats | **New.** Two sculpted animals with bones. They stop and stare when the cryptid is near. Not tested in a running game. |
| Bots | Studio only, so one person can try a whole round. They now look like ordinary people. |

`GAME_GUIDE.md` says how each part works and what every script is for.

## In progress, in this order
1. Last checks on the creatures: the renewed skins of Bigfoot and Mothman in a running game, and attacks, abilities and kills played by a person.
2. Run and measure the roll's new sound mix, and place the new bodies in it.
3. Rebuild the four opening cutscenes.
4. Horror detail pass on every house, inside and outside.
5. Play as survivor and as cryptid, then re-test all four maps.
6. Clean up the place and export everything again.

## Not tested
- A person playing the cryptid: only walking has been tried, with Bigfoot. Attack, ability and kill by a person have not.
- A teammate saving someone with a flare, since the kills were redone.
- The roll's new sounds, and the sound mix inside a real hunt.
- Pick, roll and cutscene in one real server round.
- Phone and controller layout, performance and memory, a real match with 10 people.
- The bridge falling and the landslide clearing, since the maps were rebuilt.

## Known problems
- **Bigfoot's and Mothman's skin was white in the running game** (fine in the editor). Both have new skins since, which still have to be looked at in a running game.
- Mothman's first cutscene shot is blocked by a branch and a roof.
- House interiors are too clean and bare, above all on the Mothman and Bigfoot maps.
- Building doors don't open. The creaks are ambience only.
- A bot cryptid kills most bots within about 80 seconds. Bots play badly, so this says little about the balance yet.

## Things only quindejason can do
- Save the Studio place (File > Save). Claude does not publish it.
- Before release, consider Server Authority and `Workspace.PlayerScriptsUseInputActionSystem` in Studio.
- Answer the open questions in `GAME_GUIDE.md`, `ART_DIRECTION.md` and `plan/COMPARISON.md`.

## Watch out for
- This repo is public.
- Nothing syncs by itself. Pull before you work, and push after every working change.
