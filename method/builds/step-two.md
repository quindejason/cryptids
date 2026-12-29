# Step two of 29 Dec 2026: how it goes into the place

Branch `next18`. In the place before it: version 706, scripts of `main` a754a956. **Way back: 706.** Written for whoever has to finish it without the chat.

## Order
1. **Scripts,** all in one pack: `art/source/tools/push.py a754a956 <file>.rbxm`, upload, then `CinemaBuilders/Sync` with a backup name.
2. **The Skinwalker's body,** after the scripts: copy `ReplicatedStorage.Cryptids.Double` to `ServerStorage` as `Backup_2026-12-29_DoubleBare` (quindejason's body, must stay), then `require(game.ServerStorage.CinemaBuilders.Body)("Double", game:GetObjects("rbxassetid://74151800100957")[1])`. Right is 24 pieces, 31 bones, `Tall` 4.72. Look once at the lobby and the case file, where a posed copy stands.
3. **Snow and maps, before anybody plays:** `CinemaBuilders/StepTwo` runs `BurrowKit` first (the Yeti's snow, model 82715617505649, 13 pieces; without it survivors see no mound at all), then `PropMends`, `Limbs`, `TrainGaps`, `MoreHides` and `Cover` in this order and says what each did. Its head has the two lines to paste.
   `MoreHides` placed 3 at Bigfoot, 2 Yeti, 4 Krampus, 6 Skinwalker, 5 El Silbón, 9 Wendigo in the hiding thread's copies, before the solid props. Look at each new place once (`Props`, attribute `MoreHide`). Without `Cover` whoever hides in a costume or a stable stall sits in plain sight.
4. **Look before saving:** `DevTools/Blocked` on each map (new hiding places in front of a door?), then one start as survivor and one as monster on each map, no errors.
5. **Save** with a title that begins with TEST until the bot rounds are through.

`ShoreMarks` stays out: on the real map its fence parts have no `Unit`, it stops by itself.

## What is joined, and who ran it
| Part | Commit | Ran |
|---|---|---|
| Bigfoot's tracking, direction of calls | `step2-calls` | yes, real rounds, 29 Dec 06:20 |
| Haired Skinwalker, new kill, calm crowd | 71bb690f | yes, own copy, 29 Dec 06:00 |
| Hiding, lost people, tasks while he sleeps | fbe271aa | yes, all six maps, own copies, 29 Dec 07:50. `Cover` has to run again on the maps, StepTwo does it |
| Films, endings, kills in third person | 913d24c4 | yes, but for two late fixes, to be seen in a whole round: the Wendigo's ice (`Client/Lens`) and the snow at the end of the Yeti (`Client/Closings/Yeti`), own copies, 29 Dec 07:15: six kills, six closing scenes, three scenes for time running out. Test list for the join: MESSAGES.md, 07:15 |
| Chain aimed by hand | 960a43b3 | yes, on `next18`, own copy, 29 Dec 07:40 |
| Snow mound, burning juniper | 2b265142 | not yet |
| Solid props, vaults, slipping past, train | 6261ac89 | not yet. If the weekly usage nears 80 % first, step two is saved without it |
