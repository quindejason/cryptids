# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**State, 2026-12-29 17:30 ET: LIVE as version 722, "19 beta", since 17:30 ET.** Ways back: 713, 683. 714 to 721 are automatic saves of half-built maps.

## CARRY ON HERE: the next update, state of 29 Dec 2026, 19:15 ET
**Goal (Brady): everything of tonight in one update, tested, with pictures of everything new on phone and computer looked at, then saved and published. What doesn't work is fixed first, the update waits.**
1. **In the shared place, not published:** `step3` up to `bedbf02e` (phones, hiding with 16 s, shop, large lobby signs, flares 7, 9, 11 ..., Yeti "Longest"). Pack for the next join: `push.py bedbf02e` as the base. Only a comment in `Shared/Config` is newer.
2. **Still missing:** the tutorial cards with clips and the Help button, branch `claude/project-thread-fmh9gj`. Check the authors before merging, take the shop only by squash. Then Luau check, pack, install, look at them on a phone and a computer.
3. **Yeti:** bot rounds on the new numbers: 2 survivors 2 of 2 away in 290 s (one round). Still to run: 3 survivors, and 2 once more. Goal a third to half away. If both rounds with 2 end with everybody away, take `Few` from 1.9 to 1.7.
4. **Still to look at on a phone:** candle and boot skill checks, view of Bigfoot and the Skinwalker while walking, round buttons as the disguised Skinwalker.
5. **Final check:** all six maps in both roles without script errors, one round with 7, clean state (`method/PUBLISHING.md`; no Test attributes on `ServerScriptService.Game`, `Config.Wait.People` in Studio is 6), save as "Good to publish: 20".
6. **Publish** needs one press on Allow at the PC for the whole screen (asked at 18:53 ET, no answer, Brady was away). Or Brady: File > Publish to Roblox in the open window, after step 5.
7. Then: version number to the coordinator, `STATE.md`, date line in `method/PUBLISHING.md`, `step3` into `main`.

## How to put a change after 722 into the place
1. The place has the scripts of `a9e8270e` (722). On `step3`, all committed: `COMMITTED=1 python art/source/tools/push.py a9e8270e packN.rbxm; git reset -q`. Upload the pack as a Model of the group (assets API).
2. In Edit: `require(game.ServerStorage.CinemaBuilders.Sync:Clone())(<the model>, "<date>_step3x")`. It makes the backup itself.
3. Only when a map changed: `CinemaBuilders/StepThree` (or `SightBreaks` for that map), then `SmallMaps` for the Wendigo and Bigfoot. Right is "Missing models: none".
4. Clean state as in `method/PUBLISHING.md`, save as "TEST, not ready to publish", start both roles on all six maps, no script errors.
5. Save as "Good to publish: 19" and publish (`method/PUBLISHING.md`, "How a Claude publishes it"). Tested versions may be published without asking again (Brady, 13:09 ET). Then tell the coordinator the version number: the shop thread switches the products on.

## Open before strangers and ads
- The milder numbers for Krampus, the Skinwalker, El Silbón and the Yeti against 2 to 4 (`Group = "Small"`, on `step3` after 722): goal a third to half away in bot rounds with 2 and 3. Nothing changes against 7.
- Rounds with 7 on the new maps: Krampus, El Silbón, Yeti, Skinwalker. The Wendigo's small map.
- Items by hand (chest, flare, bandage), the last jobs, frame rate at phone settings (the Skinwalker's map has the most new parts, 598).

## What has been played
| Map | Starts in both roles in the place | Bot rounds on the new map, got away / seconds |
|---|---|---|
| Bigfoot | yes | against 2: 1/279, 1/315, 1/402; 3: 2/262; 7: 2/574. He stays at 15.8 |
| Wendigo | yes | not yet (counterplay played one) |
| Krampus | yes | 2: 0/347 |
| Yeti | yes | 2: 0/288 |
| El Silbón | yes | 2: 0/312 |
| Skinwalker | yes | 2: 0/271 |

**Known and left:** in one of four takes of Krampus's kill the clothes of the person in his basket hung beside him for 0.4 s. The cause isn't found.
