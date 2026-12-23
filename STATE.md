# Current state

**As of 2026-12-23 05:30 ET.** This page says what is true now. Rewrite it instead of adding to it, and keep it under 200 lines.

## Read this first
- **The game is built in a Roblox Studio place that quindejason has open.** This repo has the notes, a copy of every script (`scripts/`) and the screen pictures (`art/ui/`). The maps, props, creature models and remotes exist only in that place, so a Claude without it can read and change the code but can't run the game.
- **The goal and next steps are in `plan/`,** added by Brady on 23 Dec 2026. Several points still need Brady and quindejason to agree: see `plan/COMPARISON.md`.
- The game has never been published, and nobody but Claude and bots has played it.
- Everything below was made on 23 Dec 2026 by quindejason's Claude.

## What exists in the Studio place
| Part | State |
|---|---|
| Round: lobby, random pick, roll, cutscene, hunt, results | Built. Bots played it through on all four maps earlier, with the cryptid standing still. Not re-run since the maps were rebuilt. |
| Four maps and four scenarios | Built, then rebuilt with realistic materials, props, lights and weather. A second detail pass on the houses is still to do. |
| Lobby: the archive's reading room | Built and polished |
| Screens: old case file look, 15 pictures | Built and polished. Not checked on a phone. |
| Sound: 208 recordings, one mixer | Built. Levels measured by program; Claude can't hear it. |
| The roll: a corridor whose lamps die one by one | Rebuilt. Its new sound mix is written but has not been run yet. |
| Cryptid models | **In progress.** The game still uses block bodies. Four sculpted, textured models are chosen or nearly chosen and are being rigged. |
| Cryptid animation | Not started. The plan is in `GAME_GUIDE.md`. |
| Opening cutscenes | Old simple version: three camera moves and a title card. To be rebuilt around the new models. |
| Bots | Studio only, so one person can try a whole round |

`GAME_GUIDE.md` says how each part works and what every script is for.

## In progress, in this order
1. Four cryptid models, then all their animations.
2. Run and measure the roll's new sound mix.
3. Rebuild the four opening cutscenes.
4. Horror detail pass on every house, inside and outside.
5. Play as survivor and as cryptid, then re-test all four maps.
6. Clean up the place and export everything to this repo.

## Not tested
- A round with the cryptid awake: attacks, kills, saves, stuns, the four abilities, what each cryptid can sense, spectating.
- The roll's new sounds, and the sound mix inside a real hunt.
- Pick, roll and cutscene in one real server round.
- Phone and controller layout, performance and memory, a real match with 10 people.
- The bridge falling and the landslide clearing, since the maps were rebuilt.

## Known problems
- Concrete on the Mothman and Bigfoot maps is drawn as cobblestones: the `CaseConcrete` material variant uses the wrong picture. Remove the variant and rebuild both maps.
- Mothman's first cutscene shot is blocked by a branch and a roof.
- House interiors are too clean and bare, above all on the Mothman and Bigfoot maps.
- Building doors don't open. The creaks are ambience only.
- The goats are still simple shapes.

## Things only quindejason can do
- Save the Studio place (File > Save). Claude does not publish it.
- Before release, consider Server Authority and `Workspace.PlayerScriptsUseInputActionSystem` in Studio.
- Answer the open questions in `GAME_GUIDE.md` and `ART_DIRECTION.md`.

## Watch out for
- This repo is public.
- Nothing syncs by itself. Pull before you work, and push after every working change.
