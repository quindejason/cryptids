# Step two of 29 Dec 2026: how it goes into the place

Branch `next18`. In the place before it: version 706, scripts of `main` a754a956. **Way back: 706.** Written for whoever has to finish it without the chat.

## Order
1. **Yeti's snow kit first.** Without `BlockA` to `BlockE`, `DriftA`, `DriftB`, `Pit` in `ReplicatedStorage.YetiBurrow` survivors see no mound at all. Asset and steps: from the Yeti's thread (`method/builds/yeti.md`, "The mound").
2. **Scripts,** all in one pack: `art/source/tools/push.py a754a956 <file>.rbxm`, upload, then `CinemaBuilders/Sync` with a backup name.
3. **The Skinwalker's body,** after the scripts: copy `ReplicatedStorage.Cryptids.Double` to `ServerStorage` as `Backup_2026-12-29_DoubleBare` (quindejason's body, must stay), then `require(game.ServerStorage.CinemaBuilders.Body)("Double", game:GetObjects("rbxassetid://74151800100957")[1])`. Right is 24 pieces, 31 bones, `Tall` 4.72. Look once at the lobby and the case file, where a posed copy stands.
4. **The maps:** `CinemaBuilders/StepTwo` runs `PropMends`, `Limbs`, `TrainGaps`, `MoreHides` and `Cover` in this order and says what each did. Its head has the two lines to paste.
5. **Look before saving:** `DevTools/Blocked` on each map (new hiding places in front of a door?), then one start as survivor and one as monster on each map, no errors.
6. **Save** with a title that begins with TEST until the bot rounds are through.

`ShoreMarks` stays out: on the real map its fence parts have no `Unit`, it stops by itself.

## What is joined, and who ran it
| Part | Commit | Ran |
|---|---|---|
| Bigfoot's tracking, direction of calls | `step2-calls` | yes, real rounds, 29 Dec 06:20 |
| Haired Skinwalker, new kill, calm crowd | 71bb690f | yes, own copy, 29 Dec 06:00 |
| Hiding, lost people, tasks while he sleeps | 3e970f48 | on the maps of the Wendigo, the Yeti, El Silbón and Krampus; the Skinwalker's and Bigfoot's are open |
| Films, endings, kills in third person | 3b79b591 | being run |
| Chain aimed by hand | c6124244 | not yet |
| Snow mound, burning juniper | af7a6b1e | not yet |
| Solid props, vaults, slipping past, train | 6261ac89 | not yet. If the weekly usage nears 80 % first, step two is saved without it |
