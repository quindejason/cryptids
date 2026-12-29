# Bigfoot for Brady's playtest (28 Dec 2026)

Brady, 28 Dec, 02:28 ET: "make the next 3 monsters finished fully". This page is what he is now, what was tried, how he gets into the shared place, and where to carry on. The build before it: [`bigfoot.md`](bigfoot.md).

## What he is now
| | |
|---|---|
| Speed | 17, always the same. Survivors: walk 10.5, sprint 19.5, out of breath 13.5 |
| Catches with | **Ground slam**, every 30 s (with few survivors less often, see below): fists land after 0.8 s, a wave of 65 studs a second out to 56 studs. Whoever it reaches can't run for 4.5 s. **Anything solid from 2.5 wide and 4 high stops it**, so the answer is to get behind a trunk or a wall. Nobody has to jump |
| Finds with | **Scent**, every 32 s (Brady, 04:19: "I love this scent is good"): he sniffs for 1 s, then sees the footprints of the last 25 s for 8 s, up to 100 studs away. The trail stops 12 studs before somebody, 24 if they hide, and at water. Survivors within 60 studs hear him sniff. Found nothing: only 10 s to wait |
| Both | 8 s between the two. No Rampage, no Tree Knock, no Rock Throw (Brady) |
| The answer to him | the press camera, in chests and other things to search: three flashes, each blinds him for 2.6 s |
| Mission | winch log jams loose and mend pumps in any order (9 of each stand on the map. 2 survivors 4 + 4, 3: 5 + 5, 4: 6 + 6 (7 + 7 until 28 Dec, 19:08), 5 to 7: 8 + 8, always one spare of each), the water falls with each, then crank the truck **or** let the rope bridge down |
| Few against one | with 1 and 2 survivors both abilities rest 1.6 times as long, with 3: 1.5, with 4: 1.4 (`Few` in his part of `Shared/Config`, `Config.rest`). The last one alive gets 50 s for each task that is still open and 60 s for the way out, if that is more than 4 minutes (`Config.Last.Task`, all monsters) |
| Films | opening 37 s in seven takes, both jobs and both ways out in it. Four closing films of 7 s |

## Seen and measured in Studio, 28 Dec, 11:40 to 12:30 ET, on one PC with bots
- **Attack against walking:** hitting out all the time he covers 0.66 of the way he covers walking (`DevTools/PaceCheck`).
- **Slam:** 21, 30 and 40 studs away in the open they are slowed 1.25, 1.30 and 1.49 s after the key; behind a solid post 3.6 wide they are not.
- **Scent:** 188 prints checked by `DevTools/ScentCheck`, none in the air, in the ground or on water.
- **Rip-out:** frame by frame from the side out of a log, truck, tree, closet, outhouse, thicket and tent, and through the hider's eyes out of a closet, truck, tree and thicket. Once more from the side with the newer `Shared/Drag` ("straight out first") at a closet, truck, log, tree and tent: works.
- **Finisher** from his own eyes, a blow, a walk: they have weight, no script errors.
- **Opening film** in a whole round start. A switch box stood in the last picture: the camera stands 2.2 studs further right now.
- **Map before the new places:** 8,280 parts, 119 lights, 58 places to hide, 26 chests. `Blocked` found a broken bunk in a window, a stove and a table in front of chests: moved. `InTheWay`: what is left is large (bridges, the slide, the truck, log piles), two petrol cans and one oil drum.

**Bots against bots** (bots always know where everything is and never hide for long):

| Survivors | Work done after | Over after | Got away | First near somebody |
|---|---|---|---|---|
| 7 | 381 s | 459 s | 2 of 7 | 37 s |
| 4 | not finished | 372 s | 0 of 4 | 36 s |
| 2 | not finished | 167 s | 0 of 2 | 14 s |
| **7, new houses** | 222 s | 320 s | 3 of 7 | 55 s |
| **4, new houses** | 212 s | 248 s | 1 of 4 | 15 s |
| **2, new houses** | 88 s | 173 s | 0 of 2 | 48 s |

**With 9 jams and 9 pumps** (28 Dec, 16:00 to 18:32 ET):

| Survivors | Tasks | Rounds: over after, tasks done, got away |
|---|---|---|
| 7 | 16 | 412 s, all, 4 of 7. 687 s, all, 2 of 7 |
| 4 | 14 | his abilities as against seven: 345 s, 1, nobody (odd). 259 s, 11, nobody. Rest 1.2 times: 544 s, all, 1 of 4. 410 s, 11, nobody. Once more 12, nobody. Rest 1.4 times, as it is now: 304 s, 12, nobody |
| 4 | 12 (6 + 6, 28 Dec, 20:36 to 20:48) | rest 1.4 times: 316 s, 10, nobody. 335 s, 11, nobody |
| 2 | 8 | his abilities as against seven: 200, 193 and 236 s, 6 to 7, nobody. Rest 1.6 times, as it is now: 317 s, 6, nobody. 327 s, 7, 1 of 2. 408 s, all, 1 of 2. 197 s, 6, nobody |

Four bots mostly miss the last two or three tasks. Is it the same with people, raise his fourth number in `Few`, or take a task of each kind away. One round with seven did not count: the bot hopped at the foot of a log bridge for minutes while the last survivor stood still. `Game/Bots` gives up after 14 s and looks for the others now (all monsters, bots only).

The six rounds in the first table: one each, no script errors, the last three on the finished map with the scripts of 14:50. Krampus's bots lost all rounds with two as well: judge the balance with people, not with these.

## Learned on the way
- **`peace` in the test bench stands him still and swallows his keys.** Scent showed nothing until it was off.
- **Bots hop over what is in their path, players can't.** A hider popped up into the air after being dragged out: only the bots' path. They wait until `slowUntil` is over now.
- **The closing films need a round of their own:** played one after the other, the truck has already driven off in the third.
- **Furniture in front of windows and chests can't be seen from above.** Run `DevTools/Blocked` after each change of a house.

- **A dead lamp in its own pale colour still looks lit,** and pale steam in front of floodlights is a white ball: `Client/Truck` darkens the glass now, the steam is dark grey.
- **Small bits of dirt never with `sparkles_main`:** it is an eight-pointed star, and dark ones look like stars of dirt. A small, dark `smoke_main` is a clod. Pale dust in front of a monster's own light burns out to white: earth is (82, 71, 57) with `LightInfluence` 0.7.
- **Look at a film's camera moves in between, not only at the first and last picture:** the box on a line pole crossed the last shot for a whole second.
- **Phone in Studio:** `StudioDeviceSimulatorService:SetDeviceAsync("iphone_7")` in Edit before Play, `StopSimulationAsync()` afterwards, and the player's attribute `AsTouch`.

## The picture check, 28 Dec, 14:05 to 15:00 ET
Looked at in a round, from a survivor's height with the flashlight: **all 13 kinds of houses outside, and inside the cookhouse, barn, both bunkhouses, office, foreman, fuel shed, cabin, old camp, lumber shed and latrines, all 6 winches with their jams, 6 pumps, the truck crank, the bridge winch, 46 of 58 hiding places (every kind), the bridge, the tower, the camp.** Nothing floats, nothing stands in anything else.
- **His own view** walking with a player's controls into the office, the broken bunkhouse and the cabin: he doesn't get stuck, his head stays under the roof. Paths for his width lead into every house (`PathfindingService`, radius 2).
- **Stomp:** on a slope of 25 degrees it reaches people above, below and beside him (1.0 to 1.13 s after the key, 18 to 22 studs). From inside the office it reaches somebody outside through the torn hole, and not somebody behind the wall.
- **Fixed:** the green box in the last shot of the film; the stomp's dust (white glow, stars); the big round button for the left thumb on a phone (`Client/Beat`), which covered the task list on the smallest screens. It is the same button on every map.
- **Press camera:** the flash worked, but he didn't show it (his `Flinch` is 0 on purpose). `On.Charmed` sets `Dazzled` for `Charms.Bigfoot.Blind` seconds now, `Client/Motion` throws his arm over his eyes, standing and while he runs. The rules are unchanged: he runs on at 0.7 and hits you after 1.3 s if you stay where you are.
- **Phone, iPhone 7 sideways:** survivor, winch, pump, his own screen with both abilities.

## More tasks, 28 Dec, 15:23 to 17:40 ET (Brady, 15:17: "ensure that u didn't JUST make tasks longer but also added more")
**Three more log jams and three more pumps,** so 9 and 9. Each has a chest with a lantern, something solid, and at five of them a thicket. No two look alike:

| Place | Where | What it is |
|---|---|---|
| Jam 7 | -141, -276 | the upper creek: a log deck and a great rock |
| Jam 8 | 30, -71 | between camp and den: a tree that fell with its roots |
| Jam 9 | -41, 216 | below the fish hut: boards for the footbridge |
| Pump 7 | 283, -238 | the pump men's tent, you can hide in it |
| Pump 8 | -173, 276 | a root wall and a rock near the surveyors |
| Pump 9 | 175, -29 | under the power line: cable reels |

- **Nothing old moved:** only the first six of each clear the ground before the forest grows (`FIRST` in `CinemaBuilders/Bigfoot`), the later ones make their room afterwards.
- **Clipping scan of the whole map** (every solid part against every other, `GetPartsInPart`): a log deck in a tree, boards in a floating log, a tent in a fence, a cable reel in a line pole. All four moved. What is left are two old touches of a tree root (a board pile in the first camp, a fence post at the rope bridge) and pieces that belong together.
- **Frame by frame:** all 6 new places worked from the first turn to the end, through the survivor's eyes and from outside: the crank turns, the jam comes loose, all five repairs at the pumps, the water runs out of the hose. A survivor at winch 8 through his eyes. Winch 9 and pump 8 on an iPhone 7 sideways.
- **Fixed on the way:** the chest at jam 9 stood in the flood. The monster got two signs for one winch, "A winch" and "A machine", on top of each other: the word for the work stands alone now. Its signs ran through the announcement in the middle: they go above it (`Client/Cues`, `Client/Noises`, all monsters). In 110 s as the monster: no sign in the announcement, two words over each other in 8 of about 1,100 looks, only while one moves out of the way.

- **The closet door that is pushed to** (from the Skinwalker's thread): looked at from inside with him in front of it, frame by frame. No face through the boards, his hand comes through the gap, then he pulls.
- **Not looked at:** his eyes at the other five new places, phone size at the other four, as him on a phone with the new signs, real players, a real phone, a gamepad, sounds by ear.

## Into the shared place: everything is there
1. **Scripts from `main`.** New since 12:32: `Cinema/Films/Bigfoot`, `Client/Effects` (his dust, `Dazzled`), `Client/Motion` (one line, `Dazzled`), `Client/Beat`, `CinemaBuilders/PineHouses`, `Client/Truck`, `Client/Closings/Bigfoot`.
2. **Three house kits** (the group's models; Brady said yes to the last one on 28 Dec, 14:07): 101015099197818 (Barn, BunkStilts, Cookhouse), 75186708973477 (BunkRuin, FuelShed, LumberShed, Office, Shack), 101990680659084 (Cabin, FishHut, Latrine, OldCamp, Powder). In Edit, each: `require(game.ServerStorage.CinemaBuilders.Forge:Clone()).sort(game:GetObjects("rbxassetid://ID")[1], "PineHouses")`. It says 23 and 26 parts for the last two, "Not understood:" stays empty.
3. **Then the map,** all on ONE clone of `CinemaBuilders`: `Bigfoot(Vector3.new(18000, 0, 0))`, `SmallMaps("Bigfoot")`, `DoorsOut(map)`, `Cover(map)`, `Life.run("Bigfoot")`, last `DevTools/Blocked`. Expect 8,553 parts, 132 lights, 64 hiding places, 32 chests, 9 jams, 9 winches, 9 pumps, 29 trees to push over. No new models, no new uploads. `Blocked` names only tents, hollow trees and thickets by their own parts, and a few ferns.
4. **After it, last: `ForkMends`** (28 Dec, 20:29): `return require(game.ServerStorage.CinemaBuilders.ForkMends:Clone())()`. It moves furniture out of windows and walls, on the map that stands, once. 10 parts fewer. Run and looked at in the test copy, **not in the shared place yet**: after Brady's playtest.
   - Barn: the wall of tools between two posts of the back wall. Cookhouse: the coat pegs beside the torn door. Bunkhouse1: closet and one bed have changed places, one bed is gone. Bunkhouse2: one bed along the wall, the fallen rafter leans on it; the stove a stud away from the wall. The winches' lanterns stand on the ground.
   - **Lesson:** a new place for furniture is only right after a look at it with a lamp on. The first try hung the tools through a post and put the bed on a rafter; no scan had named either, because posts and rafters are part of the house's own mesh.

## Not checked
- Two real players, a real phone, a gamepad, the sounds by ear.
- The Dawn film in the game, him under a fallen tree, Scent on the bridges, a rip-out while he is stunned.
- The fish hut inside, the gold cabin only partly, nine thickets and three logs of the same kinds as the others.
- The hanging lamp in the office passes through his chest when he walks right under it.
