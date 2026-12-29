# The Skinwalker against the playtest rules of 28 Dec 2026
**bradyf81's Claude, 28 Dec 2026.** Brady, 14:50 ET: quindejason is not done with him, we polish alongside his Claude, in small pieces that are claimed one by one. Bigger changes to map or mission go to his Claude as a proposal first. Brady keeps the mission (`MESSAGES.md`, 14:14 ET). Brady, 15:44 ET: scan for clipping, look at everything frame by frame, fix what turns up.

## Done, in this order
| What | Where | Checked how |
|---|---|---|
| **More tasks:** 8, 12, 18 with 2, 4, 7 survivors (it was 6, 10, 14). One bot round each: 5:25, 5:16, 6:10 | `Scenarios/Double` | `R.whole`, no errors. One round each is little: the length still swings by about a minute |
| **A chest at each of the three starts** | edit step `CinemaBuilders/SallowStarts` | opened in rounds. The one by the start was empty in 4 of 4; since 20:00 the first salt always lies in it (`Game/Round`), 6 of 6 |
| **The move for dragging somebody out,** new, from Blender | `Moves/Double`, `Views/Double`, `art/source/skinwalker/pulls.py`, `pulls_view.py` | a bot out of all 38 hiding places, his eyes, the hider's eyes, from outside |
| **His face came through the closet door** on the hider's screen | `Client/Hides` (all monsters): the door is pushed to while the monster's head is near | hiding places 14 and 33, played |
| **A flare during the drag froze the monster for the rest of the round** | `Game/Hides` (all monsters) | flare at .05, .3 and .6 s |
| **Small things on the map:** barn lamp in the air, three lamps without a cord, tables in the way of two closet doors, two chests above the ground, **the mill's door across its own doorway** | edit step `CinemaBuilders/SallowMends` | he walks in and out of the mill now |
| **The loading screen stopped on an error** | `ReplicatedFirst/Loading`, `Client/Pounce` (`ColorMapContent`, not `ColorMap`) | gone in play. Pounce: not with a real player |

**Doors:** he walks through all 11. The store has a post in the middle before its door: he goes round it on either side, straight at it he stops. In MinerHouse2 and 3 furniture stands 3.6 studs behind the door; he turns aside.

**Seen in Studio after that (18:30 to 18:45 ET):** the hammer in the film no longer comes through the man (every .07 s of the first board). In Fold and Unfold his hands no longer go through each other, by the real button (new keys from Blender, `art/source/skinwalker/view.py`). At phone size (iPhone 7 in Studio's simulator, lying): attack, burst, Lunge, drag-out from closet 14 and the finisher, all clean at .25 s steps.

**19:05 to 20:05 ET:** `DevTools/VaultMap` found 341 places to climb, none a trap (the floor of every house was filled from its door). 24 of 25 house windows climbed with the real key. Night seen outside and in ten houses. The sheets over the mirrors and the kettles burned out in a flashlight, now `(150, 142, 130)`. At phone size a face tapped, Fold and Unfold clean; the row of faces moved up from under his buttons (`Client/Faces`).

## Still open, in this order
1. **The short clip for Brady,** from both sides. Not made.
2. **A whole round** to its end since the changes of 20:00.
3. **A boarded house:** can somebody sit in it all round?
4. The church window at (-105, 29): the way over it is not offered from where I stood.
5. `PoseAudit("Double", ...)`, not run. A real phone, a gamepad, two real people.
6. **Small, known:** the last two keys of `Kill` in his own view (1.75 and 2.0) still cross the arms the old way, almost all of it in the black. Nearer than about 1.7 studs to a wall the hands can touch in Fold. On a phone "ONE IS LEFT" stands right on top of the line "Ruth is missing" (shared `Client/Hud`, all monsters).

## Into the shared place
1. Scripts from `main`.
2. In Edit, on the map **as it stands**, once each, in this order: `require(ServerStorage.CinemaBuilders.SallowStarts:Clone())()`, then `require(ServerStorage.CinemaBuilders.SallowMends:Clone())()`. Both may run again: SallowMends only does what is still missing.
3. **Do not build his map anew with `CinemaBuilders/Double`.** With today's house kit the barn loses its front door (10 of 11), and `SallowTasks` stops at "Door11". Probably from the changes to `CinemaBuilders/PineHouses` on 28 Dec (`cc1d46c`, `23ff71d`, `8159042`), not proven. And no `A.clean` on this map.

## Clipping scan
7,469 parts, 428 spots. By far the most are meant that way: corn, sticks and stones to walk through, bulbs on strings, grave earth, laurels in fences, simple boxes under tables.

**Left as they are, small** (square studs of two faces in one plane): Homestead 1.8, Church 1.2, 1.1 and .7, Mill 1.2, Tipple .9, Store .7, StockBarn .6. The church tower's walls get worse, thinner or thicker. Ground comes up to .32 through the edge of the homestead's floor, latrines .27, the stones of `Slide3` hang .42, a laurel stands in `FarTree1`.
**In the way of something** (`DevTools/Blocked`): Box17 and Box18 by a bunk 1.1, Hide17 .3, Hide29 by a laurel 2.2, Hide34 .9, Hide38 1.3, a window of MinerHouse1 by the solid box of `BunkBroken` 2.9, the store's post.

## What else was looked at
- **Finisher, attack, burst out of the skin, Lunge:** clean from his eyes and from outside, the finisher from the victim's too.
- **Disguise by button:** from outside clean. The grey patch on the ground is his shed skin, a clue. From near it is flat, with a face like a loose disc.
- **Both endings, as moving pictures:** clean. The headlights burn the white gate out for about two seconds.
- **The opening film, as a moving picture:** in take 4 the hammer came out through the man's back at every blow on the first board. Stills hadn't shown it. Fixed. In take 6 one white cap glows.
- **From outside, a closet door that he throws open** sweeps through his head and left hand for about a tenth of a second (.48 to .58 s).

## Learned
- **Peace mode (`TestPeace`) freezes the monster, also when you play it.** Abilities, doors and walking looked broken until it was off.
- **Boards go up fast.** Try doors early in a new round with two bots.
- **Play one ending per round.** The winning one drives the truck off the map, and the losing one is set up behind the same truck: everybody hangs in the sky then.
- **A test copy with one map gets stuck in the roll** when the draw picks another monster. Give `TestCryptid` a moment before `Start`, and look at the console first.

## The first look, 14:45 ET (before the work)
### What already fits
- **Two abilities, one to find and fool, one to catch:** Borrowed face (28 s) and Lunge (30 s), 8 s apart (`Config.Apart`). That is Brady's method. **Nothing to add.** The leap out of the skin is his attack in disguise, not a third ability.
- **Counterplay to the disguise:** lamp in the left hand, boards he can't pass in any shape, graves that take faces away, salt, half a second of warning before he tears out.
- One steady speed (17), no `Winded`. Both jobs have two skill checks and are heard (150 and 130 studs). Signs only after a player has seen the thing.

### What didn't fit, worst first (1, 2 and 3 are done)
| | Found | Where |
|---|---|---|
| 1 | **Rounds are far too short.** His Claude's bots: 2 survivors 3.2 minutes, 7 survivors 4.8 and 3.0. The aim for bots is about 4.2 and 7.8 (`TODO.md`, "Length of a round"). 4 survivors were never measured | `each`, `most` in `Scenarios/Double`, `Boards` and `Unearth` (9 s each) in `Shared/Jobs` |
| 2 | **No move for dragging a hider out:** his table has no `Pull`, `PullLow` or `Rip` | `Cinema/Moves/Double`, `Cinema/Views/Double`, made in Blender |
| 3 | **No chest at the three starts,** so no salt for sure near the start. Chests stand only inside houses | `CinemaBuilders/Double` |
| 4 | **About 31 small things** (crates, drums, wheelbarrows, sacks) stand in the open, by the builder's lists. The rule wants few and large ones. How many are really in a path: `DevTools/InTheWay` | the lists in the `Fair` and `Yards` groups |
| 5 | **The stock barn's door is about 60 studs from the second start** (214, -28). On Krampus's map nothing is nearer than about 85 | `chosen` in `Scenarios/Double` |
| 6 | **Opening film 57.8 s.** Brady wants them shorter, Krampus's has 32.8. Without voices so far. Its story is quindejason's | `Cinema/Films/DoubleCrowd` |

### To find out in Studio
- Ways in: all front doors are 4.5 x 7.5, just over what the stoop needs (7.4 x 4). He stands 9.4 high, so walk him through every one, and up to the tipple's rooms.
- Windows to vault are in the church, homestead, mill, store, school and the miners' houses. None are noted for the barn, stock barn and tipple.
- A boarded house is safe for good once he has torn two open. Can somebody sit in one all round? The clock lets him win, but that is no fun for either side.
- `Cover`, `DoorsOut`, `Blocked`, `InTheWay` on his map; hiding places with their ways out (`tools/Outs`); the night with and without a flashlight.
- Attack, finisher, Lunge, leap out of the skin and closing films in frames from both sides, on PC and phone size.
- What his Claude lists as not tried: `skinwalker-lunge.md`, `skinwalker-tasks.md`, `skinwalker2.md`.

### Research so far (thin: one search each, no page read in full)
- A review of Propnight found its disguise killer almost too strong. So the tell has to stay readable, and the change back has to cost something.
- Wind-up makes a blow readable, a long blend from the move before can hide it. Heavy bodies start slowly and need a long follow-through.
- Still to look up: how players judge disguise monsters in games close to ours.

**Second round, 28 Dec, 15:15 ET (player forum posts and a wiki, opinions, no numbers from a developer):**
- Players disagree about Propnight's disguise killer: some say he can't be escaped, others that he is easy to counter. The wiki says he was made weaker and is rarely played since. So change his numbers by what our rounds show, not by what one side says.
- What survivors there do against him: talk to each other and check whether a friend is really that friend. Ours have no voice for that in the game, so boards, graves and the lamp hand have to do it.
- Evil Dead: friends can bring a possessed player back, so the group has an answer. Ours is the grave that takes the face away.

**Not used so far:** `Anywhere.new(..., { long = true })` makes jobs 1.1 to 1.4 times as long from 4 to 7 survivors. It is free for the Skinwalker. To be measured with bots together with proposal 2.
