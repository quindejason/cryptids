# Bigfoot for Brady's playtest (28 Dec 2026)

Brady, 28 Dec, 02:28 ET: "make the next 3 monsters finished fully". This page is what he is now, what was tried, how he gets into the shared place, and where to carry on. The build before it: [`bigfoot.md`](bigfoot.md).

## What he is now
| | |
|---|---|
| Speed | 17, always the same. Survivors: walk 10.5, sprint 19.5, out of breath 13.5 |
| Catches with | **Ground slam**, every 30 s: fists land after 0.8 s, a wave of 65 studs a second out to 56 studs. Whoever it reaches can't run for 4.5 s. **Anything solid from 2.5 wide and 4 high stops it**, so the answer is to get behind a trunk or a wall. Nobody has to jump |
| Finds with | **Scent**, every 32 s (Brady, 04:19: "I love this scent is good"): he sniffs for 1 s, then sees the footprints of the last 25 s for 8 s, up to 100 studs away. The trail stops 12 studs before somebody, 24 if they hide, and at water. Survivors within 60 studs hear him sniff. Found nothing: only 10 s to wait |
| Both | 8 s between the two. No Rampage, no Tree Knock, no Rock Throw (Brady) |
| The answer to him | the press camera, in chests and other things to search: three flashes, each blinds him for 2.6 s |
| Mission | winch log jams loose and mend pumps in any order (3 survivors 3 + 3, 6 and 7 survivors 6 + 6), the water falls with each, then crank the truck **or** let the rope bridge down |
| Films | opening 37 s in seven takes, both jobs and both ways out in it. Four closing films of 7 s |

## Seen and measured in Studio, 28 Dec, 11:40 to 12:30 ET, on one PC with bots
- **Attack against walking:** hitting out all the time he covers 0.66 of the way he covers walking (`DevTools/PaceCheck`).
- **Slam:** 21, 30 and 40 studs away in the open they are slowed 1.25, 1.30 and 1.49 s after the key; behind a solid post 3.6 wide they are not.
- **Scent:** 188 prints checked by `DevTools/ScentCheck`, none in the air, in the ground or on water.
- **Rip-out:** frame by frame from the side out of a log, truck, tree, closet, outhouse, thicket and tent, and through the hider's eyes out of a closet, truck, tree and thicket. Once more from the side with the newer `Shared/Drag` ("straight out first") at a closet, truck, log, tree and tent: works.
- **Finisher** from his own eyes, a blow, a walk: they have weight, no script errors.
- **Opening film** in a whole round start. A switch box stood in the last picture: the camera stands 2.2 studs further right now.
- **Map:** 8,280 parts, 119 lights, 58 places to hide, 26 chests. `Blocked` found a broken bunk in a window, a stove and a table in front of chests: moved. `InTheWay`: what is left is large (bridges, the slide, the truck, log piles), two petrol cans and one oil drum.

**Bots against bots** (bots always know where everything is and never hide for long):

| Survivors | Work done after | Over after | Got away | First near somebody |
|---|---|---|---|---|
| 7 | 381 s | 459 s | 2 of 7 | 37 s |
| 4 | not finished | 372 s | 0 of 4 | 36 s |
| 2 | not finished | 167 s | 0 of 2 | 14 s |

One round each, no script errors. Krampus's bots lost all rounds with two as well: judge the balance with people, not with these.

## Learned on the way
- **`peace` in the test bench stands him still and swallows his keys.** Scent showed nothing until it was off.
- **Bots hop over what is in their path, players can't.** A hider popped up into the air after being dragged out: only the bots' path. They wait until `slowUntil` is over now.
- **The closing films need a round of their own:** played one after the other, the truck has already driven off in the third.
- **Furniture in front of windows and chests can't be seen from above.** Run `DevTools/Blocked` after each change of a house.

- **A dead lamp in its own pale colour still looks lit,** and pale steam in front of floodlights is a white ball: `Client/Truck` darkens the glass now, the steam is dark grey.

## Not ready for the shared place yet: what is missing
1. **The kit `PineHousesB`** (BunkRuin, FuelShed, LumberShed, Office, Shack). Uploading it was refused by the permission check and waits for Brady's yes. `PineHousesA` is asset 101015099197818 (Barn, BunkStilts, Cookhouse). `PineHousesC` (Cabin, FishHut, Latrine, OldCamp, Powder) was accepted, its asset number has not been looked up yet. **`CinemaBuilders/PineHouses` already describes the new houses, so don't build the map in the shared place before all three kits are in:** walls you see and walls you bump into would differ.
2. **Then, in Edit:** sort each kit with `require(ServerStorage.CinemaBuilders.Forge:Clone()).sort(game:GetObjects("rbxassetid://ID")[1], "PineHouses")`, and on one clone of `CinemaBuilders`: `Bigfoot(Vector3.new(18000, 0, 0))`, `SmallMaps("Bigfoot")`, `DoorsOut(map)`, `Cover(map)`, `Life.run("Bigfoot")`, last `DevTools/Blocked`. Expect 8,280 parts, 119 lights, no missing models.

## Where to carry on
- **See once:** the last picture of the opening film. His hand hung in the air beside the redwood, he stands 1.4 studs nearer to it now (`wait` in `Cinema/Films/Bigfoot`).
- **Look at in Studio:** the ten small houses with their new kits, inside too; every winch and pump up close; the press camera on him; him in water and under a fallen tree; stooping through a door; the slam on a slope and in a doorway; Scent on the bridges and with 7 survivors.
- **Not tried at all:** two real players, a phone, a gamepad, the loudness of the last jobs and the sounds by ear.
