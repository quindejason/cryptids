# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**State, 2026-12-29 17:30 ET: LIVE as version 722, "19 beta", since 17:30 ET.** Ways back: 713, 683. 714 to 721 are automatic saves of half-built maps.

## CARRY ON HERE: state of 2026-12-29 23:42 ET
**Version 744 is live, scripts of `step3` at `556b662a`. The shared place has more, SAVED as version 749 ("Good to publish: 24"), NOT PUBLISHED: everything for the second small update of the night, scripts of `step3` at `a80153d0`** (packs with the labels `2026-12-29_step5a` to `step5f`; the last one is only the name of a funnel in `Game/Tally`), and both edit steps of the lobby (`HallSigns` once, the rim of the four game tables).
1. **In it:** Bigfoot back in `Config.Ready`; the escape task by survivors alive; half the sound memory and the other speed work; smaller screens on computers and in the phones' lobby (`View.grow`); the speeds of version 722 and shorter cooldowns, shorter still with more survivors (`Config.Group.Rest`); the signs at the sides and behind the spawns, the tables' faint edge; new films on the cards, the flare's reaction over 0.38 s. **Switched off:** the square round Krampus's target on phones (`Touch.Square`).
2. **Seen in the shared place:** Bigfoot, three rounds more with every ending and two minutes of lobby each, no freeze (6 of 6 there). At 1080p: lobby from two spawns and backwards, how-to card, shop with Packs, both sides in a round. Krampus's chain, 5 of 6 aimed throws. Bot rounds with two: Yeti 259 s, Krampus 229 s, all caught, both reached the escape. No script errors.
3. **Seen since:** a small phone (cards with the new films, lobby, both sides in a round, call wheel, gift box, Krampus's chain, nothing of the square). Whole bot rounds with three: Bigfoot 248 s and Skinwalker 339 s, all caught; El Silbón 284 s and the Wendigo 320 s, all three away. No script errors on either side, no freeze, longest pause 1.3 s. All 248 scripts compile. The flare's reaction was checked by the cards thread. **Not seen:** a round with the new `Game/Tally` (put in while the last rounds ran; only a name changed).
4. **Left to do:** publish 749 (one press on Allow for the screen). At 23:40 ET the computer's own safety check stopped the click on Publish; the coordinator was asked for Brady's words on it. Don't go around that check. Brady can do it by hand: File > Publish in that window, not "Publish As". Way back: 744.
5. **No Play in Studio while Brady plays on that computer** (RobloxPlayerBeta over about 400 MB).
What was seen before 744 and what wasn't: `CHANGELOG.md`, 29 Dec, 21:40 ET and the entry of that publish.

## How to put a change after 722 into the place
1. The place has the scripts of `a80153d0` (744 has those of `556b662a`). On `step3`, all committed: `COMMITTED=1 python art/source/tools/push.py a80153d0 packN.rbxm; git reset -q`. Upload the pack as a Model of the group (assets API).
2. In Edit: `require(game.ServerStorage.CinemaBuilders.Sync:Clone())(<the model>, "<date>_step3x")`. It makes the backup itself.
3. Only when a map changed: `CinemaBuilders/StepThree` (or `SightBreaks` for that map), then `SmallMaps` for the Wendigo and Bigfoot. Right is "Missing models: none".
4. Clean state as in `method/PUBLISHING.md`, save as "TEST, not ready to publish", start both roles on all six maps, no script errors.
5. Save as "Good to publish: 25" (or the next free number) and publish (`method/PUBLISHING.md`, "How a Claude publishes it"). Tested versions may be published without asking again (Brady, 13:09 ET). Then tell the coordinator the version number: the shop thread switches the products on.

## Open before strangers and ads
- Found 29 Dec, 23:14 ET, on a small phone: the call wheel stays open when a chest is opened, so the tray lies over it. Opening a tray should close the wheel (`Client/Boxes`, `Client/Calls`).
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
