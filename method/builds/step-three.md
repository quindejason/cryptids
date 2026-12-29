# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**Still to come:** branch `phone` (tapping, the three skill checks, Krampus's chain) and quindejason's Skinwalker body with a new drowned skin. If the body doesn't make it, the haired one stays.

## How to put it into the real place
1. The place has the scripts of `f9c688a7` (version 713, live). On `step3`, all committed: `COMMITTED=1 python art/source/tools/push.py f9c688a7 pack150.rbxm; git reset -q`. Upload the pack as a Model of the group.
2. In Edit: `require(game.ServerStorage.CinemaBuilders.Sync:Clone())(<the model>, "2026-12-29_step3")`. It makes the backup itself. Scripts that need a new neighbour (`Game/Burrow` needs `Rooms`) come in the same pack.
3. In Edit, one call: `CinemaBuilders/StepThree` (kits, rocks that hang in the air, signs, lamps, looks). Right is "ALL DONE", every thing of the shop "ok", "Missing models: none".
4. Clean state as in `method/PUBLISHING.md`, save as "TEST, not ready to publish". Then in Play: both roles start on all six maps, no script errors, shop, odds, lobby, late joiner.
5. Save as "Good to publish: 19". Publishing: File > Publish (never Publish As). Tested versions may be published without asking again (Brady, 13:09 ET), Brady has to press Allow twice. Then tell the coordinator the version number: the shop thread switches the products on.

## What has been played
| Map | Edit step in a copy | Skin and kill | Whole bot rounds with all of the above |
|---|---|---|---|
| Bigfoot | yes | white one: good | 2 survivors at 15.8: 0 of 2 after 294 s, 1 of 2 after 395 s |
| Wendigo | yes | burning one: good | not yet |
| Krampus | yes | coal: good, a catch effect not yet | not yet. Alarm of the big bell: yes |
| Yeti | yes | black ice: good | not yet. Burrow at houses: not yet |
| El Silbón | not yet | straw: by the shop thread | not yet |
| Skinwalker | yes | drowned, will be replaced | not yet |

**Known and left:** in one of four takes of Krampus's kill the clothes of the person in his basket hung beside him for 0.4 s. The cause isn't found.
