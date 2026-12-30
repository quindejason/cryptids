# Step three of 29 Dec 2026: the version for tonight

Branch `step3`. Brady, 14:38 ET: *"by tn I want this game ready to be published with ads on it"*. Nothing new gets added, only fixes, balance and simplifying. **This page is enough to finish it without having been there.**

**In it:** shop, odds menu with the pass to pick a monster, lobby signs, teaching, flares and bandages in two places, one spare a task, skill checks where letting go by is a miss, noises by who listens, the last jobs as an alarm for the monster, Bigfoot's sparse prints, the speeds of 14:54, six films with a flare, no burrowing into houses, first part of the phone work.
**Switched off:** everything that falls (`Config.Topples.On` = 0, trees too), the monster items (`Config.Charms.On`), the string of cans (`Config.Helpers.Strings`).
**State, 2026-12-29 17:30 ET: LIVE as version 722, "19 beta", since 17:30 ET.** Ways back: 713, 683. 714 to 721 are automatic saves of half-built maps.

## CARRY ON HERE: state of 2026-12-30 04:27 ET
**Live: version 759, scripts of `dd6f03f8`. Way back: 753.**
**Saved and ready, not live: version 778, "Good to publish: 33, cover and hearing", scripts of `ddf85e04` (`next32`).** The shared window (Studio on Brady's computer) holds exactly that. Brady clicks File > Publish, or a Claude does once Brady is at the computer and accepts the card for the screen.
**Right after it is live:** look at the version list (`"published": true`) and at a fresh server; `next32` into `main` (main = live scripts); then into `step3` (in task code step3's `t.join` wins); STATE, this page, the claim of 01:46; tell the hiding thread (HideLook) and the page video that the window is free, both through the coordinator.
**Next save name:** "Good to publish: 34, ...". **Next pack:** base `ddf85e04`.
0. **The next update is being put together on `step3`, in the repo only.** What is in it: `CHANGELOG.md`, newest entries. **No Claude changes a speed** (Brady, 30 Dec, 00:10 ET), Brady does it in F2 > Balance. A saved number counts only while `Shared/Config` holds the number it was set against, so no number of `Balance.List` changes there without asking what stands under Changed. **Trap:** the balance branch (`claude/project-thread-id1r0r`) holds the speeds of 23:43 ET, Gust 0.6 and Hunger 1.5, and other numbers of that list (hearing): the eight go back to `a80153d0`'s before it is merged, `git merge` takes them without a conflict.
1. **What it adds to 744 and what was checked:** `CHANGELOG.md`, the entry of this publish, and the top of `STATE.md`.
2. **Next, Brady's wishes of 23:43 ET** (built elsewhere, ask the coordinator who has what): helping on every task has to speed it up, so tasks get longer with more people; a finished task is highlighted in yellow at the top right; (speeds: see 0); everybody starts with a flare; after the escape task everybody still has to go there to get out.
3. **On `step3` for the next update, not in the shared place** (put together 2026-12-30 00:33 ET): shop with cheaper packs and F2 > Cosmetics (`claude/shop-try-6fky0n`, db5afa7b), the flare throw (`claude/project-thread-67rmey`, 8a37cd0e, approved by Brady), private servers for admins (`claude/project-thread-e6tvw7`, fac5c483), phones (`phone`, 7922dbf9: the square of Krampus's chain is on, call-outs and the choice of a face close when a chest, a task or a menu opens). 759 (`dd6f03f8`) is joined too. 24 scripts against `dd6f03f8`, no edit step, no upload. The first 18 compile, nothing of it was run together yet. What to look at in the window: the three entries in `MESSAGES.md` (29 Dec 23:30, 30 Dec 00:23 and 00:32). After it is live: tell the shop thread, it puts the six cheaper packs on sale. **Still to come, once they report tested:** a small one for phones (goal and clock step aside for an open chest), collisions, the balance branch (see 0). Also waiting: unique skill checks per map.
4. **Publishing:** on 29 Dec, 23:40 ET the computer's own safety check stopped my click on Publish, although Brady had allowed the screen. It wants Brady's yes in the thread itself. Don't go around it: ask there, or Brady clicks File > Publish (not "Publish As").
5. **No Play in Studio while Brady plays on that computer** (RobloxPlayerBeta over about 400 MB).
What was seen before 744 and what wasn't: `CHANGELOG.md`, 29 Dec, 21:40 ET and the entry of that publish.

## How to put a change after 722 into the place
1. The place has the scripts of `dd6f03f8` (live since 759). On `step3`, all committed: `COMMITTED=1 python art/source/tools/push.py dd6f03f8 packN.rbxm; git reset -q`. Upload the pack as a Model of the group (assets API).
2. In Edit: `require(game.ServerStorage.CinemaBuilders.Sync:Clone())(<the model>, "<date>_step3x")`. It makes the backup itself.
3. Only when a map changed: `CinemaBuilders/StepThree` (or `SightBreaks` for that map), then `SmallMaps` for the Wendigo and Bigfoot. Right is "Missing models: none".
4. Clean state as in `method/PUBLISHING.md`, save as "TEST, not ready to publish", start both roles on all six maps, no script errors.
5. Save as "Good to publish: 32" (or the next free number) and publish (`method/PUBLISHING.md`, "How a Claude publishes it"). Tested versions may be published without asking again (Brady, 13:09 ET). Then tell the coordinator the version number: the shop thread switches the products on.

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
