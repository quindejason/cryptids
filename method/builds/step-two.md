# Step two of 29 Dec 2026: how it goes into the place

Branch `next18`. In the place before it: version 706, scripts of `main` a754a956. **Way back: 706.** Written for whoever has to finish it without the chat.

## Order
1. **Scripts,** all in one pack: `art/source/tools/push.py a754a956 <file>.rbxm`, upload, then `CinemaBuilders/Sync` with a backup name.
2. **The Skinwalker's body,** after the scripts: copy `ReplicatedStorage.Cryptids.Double` to `ServerStorage` as `Backup_2026-12-29_DoubleBare` (quindejason's body, must stay), then `require(game.ServerStorage.CinemaBuilders.Body)("Double", game:GetObjects("rbxassetid://74151800100957")[1])`. Right is 24 pieces, 31 bones, `Tall` 4.72. Don't run a `:Clone()` of `Body` without a parent: it looks for `Stretch` beside itself and stops halfway with "attempt to index nil". If `Body` was already required in that Studio session, put the clone into `CinemaBuilders` first. Look once at the lobby and the case file, where a posed copy stands.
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
| Films, endings, kills in third person | 913d24c4 | yes, but for two late fixes, both seen in the whole rounds at 09:15 and right: the Wendigo's ice (`Client/Lens`) stays until the black, the snow at the end of the Yeti (`Client/Closings/Yeti`) leaves the wall readable. Own copies, 29 Dec 07:15: six kills, six closing scenes, three scenes for time running out. Test list for the join: MESSAGES.md, 07:15 |
| Chain aimed by hand | 960a43b3 | yes, on `next18`, own copy, 29 Dec 07:40 |
| Snow mound, burning juniper | 759b71c7 | yes, own copy, 29 Dec 08:10 |
| Solid props, vaults, slipping past, train | 5df50039 | yes, own copies of all six maps with every step of `StepTwo`, 29 Dec 09:20: `method/builds/collisions.md`. Its bot rounds on Bigfoot's map are owed, mine are below |

## Whole bot rounds with everything joined (29 Dec, 08:06 to 10:03 ET)
Own copies, one map each, after `StepTwo`. "Got away / seconds". No errors on client or server on any map.

| Map | 2 survivors | 7 survivors | Step one: 2 / 7 |
|---|---|---|---|
| Krampus | 0 / 298 | 5 / 304 | 0/182, 4/284 |
| Yeti | 0 / 244 | 4 / 331 | 0/155, 1/319 |
| El Silbón | 1 / 344 | 6 / 311 | 2/326, 6/255 |
| Wendigo | 0 / 168 | 4 / 334 | 0/279, 3/373 |
| Skinwalker (haired body) | 0 / 274 | 1 / 441 | 1/229, 5/344 |
| Bigfoot | 0 / 178 | 0 / 318 | 0/242, 0/427 |

One round each, so they show a direction, not a balance. Bigfoot is too strong, the Wendigo quick against two, El Silbón weak against many. Seen in pictures on all six: being caught, watching the others, the end by the clock, the closing scene, back to the lobby.
Found on the way: a flare next to a kill lit monster and victim white (`Effects.On.Flare`, light 7, now 2.6; the new value has not been seen yet). Open, small: El Silbón squats so high in his closing scene that he seems to sit on nothing.

## The real maps had no `Unit` marks (29 Dec, 10:10 ET)
`Forge` gives every part the number of the thing it belongs to (`Unit`). The parts in the shared place had none, the test copies have them. `PropMends`, `Limbs` and `MoreHides` read them, so in the shared place the first run made 216 bodies instead of 50 on Bigfoot's map and no rock smaller. Nothing of it was saved.
**Mended:** `art/source/tools/units.py` reads the marks out of the copies, uploaded as 92938690261058. In Edit each real part got the number of the part with the same name at the same place (39,795 of 42,665 rows, off by less than 0.06 studs). The rest (what the copies had already moved, plants and stones of the Wendigo that lie elsewhere) was grouped by name and place; where the maps are alike the number of groups is the same as in the copy. After that a dry run of `PropMends` gave the numbers of the copies on five maps; the Wendigo's has 5 tall rocks instead of 12, because its stones lie elsewhere.
**So:** before any builder that reads `Unit` runs on a map, count the parts that have it. And the Wendigo's copy isn't the real map: its train is the older open one. A whole round on the real map is owed.

## In the place (29 Dec, 10:49 ET): version 713, "Good to publish: 18"
| Map | Rocks lowered | Solid trunks | New hiding places |
|---|---|---|---|
| Bigfoot | 79 of 120 | 48 | 3 |
| El Silbón | 0 | 109 | 5 |
| Krampus | 15 of 22 | 36 | 4 |
| Yeti | 8 of 12 | 21 | 2 |
| Skinwalker | 28 of 41 | 10 | 6 |
| Wendigo | 4 of 5 | 33, and 3 train gaps closed | 9 |

Twelve starts and one whole round on the Wendigo's map (7 survivors, 306 s, 3 got away) without a script error.
