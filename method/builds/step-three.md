# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**State, 2026-12-29 17:30 ET: LIVE as version 722, "19 beta", since 17:30 ET.** Ways back: 713, 683. 714 to 721 are automatic saves of half-built maps.

## CARRY ON HERE: the next update, state of 29 Dec 2026, 21:10 ET
**Goal (Brady): everything of tonight in one update, published before the playtest at 22:25 ET, only when all of it is final. What doesn't work is fixed first.**
1. **In the shared place (scripts of `step3` at `31202d70`, pack 175), not published:** phones, hiding with 16 s, muffled sound, the round's clock, vote, flares, milder monsters against 2 and 3, lobby signs and the chess seat, shop with the last pictures, tutorial cards, a task heard over 50 studs. Last clean save: 738 (before pack 175).
2. **Newer on `step3`, not in the place yet:** `Client/Cards` of `e4528ee8` (the first film is there before the cards open). Base for the next pack: `31202d70`.
3. **Still missing:** AFK, branch `claude/project-thread-8i69cc`. Join it only after its second entry in `MESSAGES.md`. `Config.Idle.On = 0` switches it off; Brady's coordinator said it may go in switched off if it isn't tested by 21:30.
4. **Seen tonight without script errors:** all six maps in both roles (walk, both abilities, hit and kill, one task each), cards and shop on a computer and an iPhone 7 in the simulator, Postcard red on Krampus seen by a survivor at 9 and 26 studs. **Not yet:** the own hands in that coat, a round with 7 on the new Yeti map (running at 21:08), a last short look at all six with everything in.
5. **Then:** clean state (`method/PUBLISHING.md`; no Test attributes on `ServerScriptService.Game`, `Config.Wait.People` in Studio is 6), save as "Good to publish: 20".
6. **Publish** needs one press on Allow for the whole screen, which works from Brady's phone. Tell the coordinator first, then ask.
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
