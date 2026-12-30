# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**State, 2026-12-29 17:30 ET: LIVE as version 722, "19 beta", since 17:30 ET.** Ways back: 713, 683. 714 to 721 are automatic saves of half-built maps.

## CARRY ON HERE: state of 2026-12-29 22:22 ET
**Version 744 is live, scripts of `step3` at `556b662a`. The shared place is that version, nothing unsaved.**
1. **Bigfoot is out of `Config.Ready` until his freeze is understood.** What is known: `STATE.md`, first lines. Not tried in the shared place: a win with the truck's closing film, then two minutes in the lobby. That was the fifth case in the other copy. Look at the device simulator and the graphics level there too.
2. **Second small update, the same night.** Joined in `step3` at `56e6e7b9`, not run in Studio yet: the escape task by survivors alive (`Config.Tasks.Escape`) and the speed work (`method/speed.md`). Uploaded as a pack: Model 118342757066676, base `556b662a`, label `2026-12-29_step5a`. **Not installed.** Still to come: larger prompts and an easier chain on phones (thread of the phones). To check after installing: `Jobs.TruckStart.seconds` = 40 + 5 times `Alive`; a Wendigo round and one other with sound; colours in the draw; the settings page keeps what is set; buying with Evidence.
3. **Brady's notes from the playtest of 29 Dec, 22:25 ET,** first of all when they come.
4. Tell the coordinator before a publish, wait for the answer, then ask for the screen: one press on Allow, which works from Brady's phone. With the screen: `open_application` first if the desktop is in front, then File > Publish.
What was seen and what wasn't: `CHANGELOG.md`, 29 Dec, 21:40 ET and the entry of this publish.

## How to put a change after 722 into the place
1. The place has the scripts of `556b662a` (744). On `step3`, all committed: `COMMITTED=1 python art/source/tools/push.py 556b662a packN.rbxm; git reset -q`. Upload the pack as a Model of the group (assets API).
2. In Edit: `require(game.ServerStorage.CinemaBuilders.Sync:Clone())(<the model>, "<date>_step3x")`. It makes the backup itself.
3. Only when a map changed: `CinemaBuilders/StepThree` (or `SightBreaks` for that map), then `SmallMaps` for the Wendigo and Bigfoot. Right is "Missing models: none".
4. Clean state as in `method/PUBLISHING.md`, save as "TEST, not ready to publish", start both roles on all six maps, no script errors.
5. Save as "Good to publish: 24" (or the next free number) and publish (`method/PUBLISHING.md`, "How a Claude publishes it"). Tested versions may be published without asking again (Brady, 13:09 ET). Then tell the coordinator the version number: the shop thread switches the products on.

## Open before strangers and ads
- The milder numbers for Krampus, the Skinwalker, El Silbón and the Yeti against 2 to 4 (`Group = "Small"`, on `step3` after 722): goal a third to half away in bot rounds with 2 and 3. Nothing changes against 7.
- Rounds with 7 on the new maps: Krampus, El Silbón, Yeti, Skinwalker. The Wendigo's small map.
- Items by hand (chest, flare, bandage), the last jobs, frame rate at phone settings (the Skinwalker's map has the most new parts, 598).

## What has been played
| Map | Starts in both roles in the place | Bot rounds on the new map, got away / seconds |
|---|---|---|
| Bigfoot | yes | against 2: 1/279, 1/315, 1/402; 3: 2/262; 7: 2/574. He stays at 15.8 |
| Wendigo | yes | not yet (counterplay played one) |
| Krampus | yes | old numbers 2: 0/347. Milder ones 2: 0/193, 1/410; 3: 1/403 |
| Yeti | yes | old numbers 2: 0/288. Milder ones 2: 2/290, 0/413, 0/471; 3: 0/408, 3/285; 7: 3/376 |
| El Silbón | yes | old numbers 2: 0/312. Milder ones 2: 0/341; 3: 2/316 |
| Skinwalker | yes | old numbers 2: 0/271. Milder ones 3: 2/274 |

**Known and left:** in one of four takes of Krampus's kill the clothes of the person in his basket hung beside him for 0.4 s. The cause isn't found.
