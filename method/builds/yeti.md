# The Yeti: body, mountain, mission, film and sounds
- **Made by, and when:** bradyf81's Claude, 25 Dec 2026
- **Status:** **in the game and can be rolled.** No verdict from Brady yet
- **Goal and references:** `plan/other-four/2-yeti.md`, `art/other-four/yeti-sheet.png`
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, frozen coat, rig, moves, first-person view | `art/source/yeti/`. `elder.py` loads Bigfoot's scripts, because the two share skull, fingers and toes |
| Houses, monastery, chortens, flags, dynamite, plane | `art/source/himal/`. Two files for Roblox, see the head of `props.py` |
| The map at (20000, 0, 0) | `CinemaBuilders/Yeti` |
| The mission | `Game/Scenarios/Yeti`. All numbers are at the top |
| The film, five short takes, 47 s (28 Dec) | `Cinema/Films/Yeti` |
| Sounds | `art/source/yeti/sounds.py`, made from Bigfoot's unused recordings. Ids in `Shared/Audio` |

## Snow Burrow, his second ability (28 Dec 2026, Brady: "I love snow burrow but it needs real testing to be good")
**State: run in Studio on 28 Dec 2026, about 85 dives all over the map, seen from his eyes and from a survivor's.** Not tried by people yet. He dives into the snow, goes on as a ridge everybody can see, and bursts out beside somebody. It explains itself: a hump of snow comes at you.
| Piece | Where |
|---|---|
| Rules and his bot | `Game/Burrow`. Hung into `Combat.Second.Yeti`; the button is the shared slot for second abilities |
| Numbers | `Config.Cryptids.Yeti.Second` |
| Ridge, crater, lumps of snow, sounds | `Client/Burrow`, from two attributes of the body: `Burrow` ("Down", "Under", "Up") and `BurrowAt` |
| Dive, burst, what he sees | `Cinema/Moves/Yeti` (`Burrow`, `Burst`, `Below`), `Cinema/Views/Yeti` (`Tunnel`). Source: `art/source/yeti/` |
| The body below the ground | `Client/Motion`, channel `Under`: how many of his own heights he is down. Same in `tools/motion.py` |
- **His real body stays standing on the snow and walks like always.** Only the picture of it is lowered, and the ground hides it. So he can't get stuck under anything and never comes up inside something: walls, trees and people stop him as they do above.
- **Only in deep snow over earth:** the terrain under him must be Snow, with nothing solid within 15 studs over it. Ice, rock and roofs bring him up after 0.12 s. A path, a low wall or a stone may be crossed for 0.36 s: with 0.12 for everything he came up early at every strip of bare ground.
- **No way to travel faster:** dive, 5 seconds at 22.5 and the burst are about 112 studs in 6.3 seconds. On foot he makes 111.
- **Never into anything (Brady, 29 Dec: "make sure burrow gets blocked if you try to go inside anywhere with it"). Not run in Studio yet.** `Game/Rooms`: while he dives and is under, each of the 14 houses, both ways of the den, both tunnels and both halves of the plane is a solid block that only he feels (`Game/Ward`). He slides along the front, and between open door leaves there is a slope that leads him past. Beside a house any ground but ice will do, or the trodden strip there would throw him out. He can't start in a room or a doorway. On foot nothing changes.
- **Worked out from the map's parts, without Studio:** about 1,000 dives at the 38 ways in and 9,000 at the walls, from all sides, never one inside. Without the slopes he stuck between door leaves at 26 doors. A steep slope (45 degrees) still held him, 27 degrees doesn't. He still stops where he steers straight at a wall, at fences and wood piles near four doors, and at the rock beside the tunnels.
- **A new house or cave on his map** needs its line in `WALLS` or `CAVES` in `Game/Rooms`. `BurrowBench.doors()` then dives at every way in.
- **What makes it fair:** the ridge is big, throws snow, hums and shakes the ground within 34 studs. After the burst he stands for 0.45 s and can't grab for 1 s. A flare on the ridge brings him up stunned. Cooldown 32 s, the storm not before 8 s after it.
- **For survivors the ridge is 1.6 times as big as for him, with a plume of snow over it** (`BIG` in `Client/Burrow`). At its real size it was hardly to be seen from 40 studs at night, and then the ability is not fair. From 60 studs away it takes 2.7 s to reach somebody.
- **The model kit** is `YetiBurrow`, asset **82715617505649** (13 pieces), made by `art/source/yeti/burrow.py`. In Edit: `return require(game.ServerStorage.CinemaBuilders.BurrowKit:Clone())()`. `StepTwo` runs it first.
- **Test tool:** `DevTools/BurrowBench`.

### What stops him under the snow (30 Dec 2026, Brady: "make sure his burrowing is only blocked by things under roofs", then: "but make sure solid objects that players cant walk over and need vaulting he gets stopped by")
- **Goes through:** whatever is narrower than 1.7 studs (posts, lamps, thin trees), wires, and what hangs higher than 2.6 over the ground. **Stops him, he slides along it:** whatever a survivor has to climb (from `Config.Survivor.Vault.Low`), thick trees, rocks, logs, fences, walls, the edge. **Closed as a whole:** everything under a roof, also igloos, hollow trunks, latrines (`Rooms.roofs`, found by shape).
- **Ends the dive:** ice (0.6 s) and bare rock (1.2 s), as the survivors' card says. A trodden path doesn't any more; he can't dive in there.
- **How:** `Game/Loose` puts those things in the collision group `Thin`; his body is in `Below` while he is down. **Every script that sets the pairs of its own group has to name `Below` beside `Monster`** (`Ward`, `Crags`): `Ward` didn't at first, and he went two studs into every doorway.
- **Coming up:** `Loose.out`, the nearest free place, never through something solid. The server sees him about 1.5 studs behind where his own computer has him, so it looks ahead, stops him there and looks again after 0.22 s.
- **Seen in Studio** (his map with the cover of 30 Dec, one bot): 7 lines through the densest posts and thin trees, 94 to 102 studs each, an eighth ended at a thick spruce; along 9 houses he slid or was held; 8 dives at the edge held (before the last two fixes); 7 of the 38 doorway dives after the fix: held or slid past at 6, one didn't start; 6 of 6 came up free beside a post. The mound passes posts cleanly, his own view fades them. 17.8 ms a frame. **Not tried:** people, a slow connection, a phone.
- **Test:** `DevTools/BurrowBench`, `dense`, `solid`, `along`, `edge`, `beneath`, `doors`. With `TestPeace` on he stands frozen and nothing dives.

### The mound (29 Dec 2026, Brady: "burrow looks dumb from the outside, make the mound a bit better"). Run in Studio on 29 Dec on the Yeti's map: from a survivor's eyes near, at 45 studs, on a slope and in motion, through his own eyes, 13 dives all over the map, one real dive by the bot, and once with the phone's bigger blocks. No errors, 60 frames a second on this PC. Not seen on a real phone, not judged by Brady
- **What was wrong:** a stiff shell with scales slid over the snow, and its trail was a row of equal pieces that popped up. In Tremors a thing is pulled along under real dirt: the ground stays, only the bulge moves.
- **How it works now:** nothing slides. Two grids fixed to the map: blocks of crust (`CELL` 2.35 studs) and under them heaps of loose snow (`SOFT` 3.5) that close the gaps. `bulge(u, w)` is the height of the snow around him. Each block follows that height, leans with its slope, and falls back by gravity. Behind him it lies higher at the sides than in the middle for `LIES` 6 s, then sinks.
- **Where no block stands:** where something solid is between it and him, or where the ground is a rock. One ray down and one across, once for each block.
- **Look at it without Studio:** `art/source/yeti/burrow_film.py`, shots `near`, `far`, `slope`, `burst`. The numbers are the same as in `Client/Burrow`: change them in both.
- **The warning:** `Swell` 0.3 s before he bursts out the mound swells and he goes only `Creep` 12 fast. `Game/Burrow` sets `BurrowUp` (server time of the burst). A flare still brings him up at once.
- **Needs the new kit:** `BlockA` to `BlockE`, `DriftA`, `DriftB`, `Pit` have to be in `ReplicatedStorage.YetiBurrow` first. Without them survivors see no mound at all, so never install the script before the kit.
- **What the first look in Studio changed:** the pieces came in grey (an uploaded part has the default color) and looked like concrete rubble: `BurrowKit` colors them (228, 233, 245). The loose snow lay too deep and only slabs were to be seen: it comes 0.5 higher now, so it is a heap of snow with broken crust on it. `HIGH` 3.1 instead of 2.7, for 45 studs.
- **The bot dived hardly ever:** on his way to somebody he asks `Burrow.bot` once a second, not ten times, because he looks for his path in between. The chance goes by the time since he last asked now. The other monsters' second abilities (`Pounce`, `Chill`, `Hunger`) throw the same dice for each question and probably have the same fault: not looked at.
- **A dive that ends early in the woods at (-150, 122)** is right: there is a wooden floor.

## What makes him him
- **The animal is a bear on its hind legs:** feet wide apart, the trunk rolls over the foot that carries it, paws hang in front and flop, he stops and smells.
- **He is Bigfoot's cousin on purpose:** building on a finished monster took a fraction of the time. What must differ is the outline, the gait and how he plays.

## What failed, and what fixed it
- **Burying him under an avalanche:** he is a person and won't stand there. Never plan a step that needs the monster to do something.
- **Snow in a film burns out to white.** On snow, lights need about a third of what they need on earth. Measure with `film_dark.py`.
- **Footprints from the map's own model looked like wire rings.** Two flattened spheres in dark blue-grey (sole and heel, 0.05 thick) read as a boot print at once.
- **A prop that "floats" next to the hand or its hole:** its pivot was the middle of its box, and the wires stuck out far to one side. Work out where the part you mean lies from the pivot, and place that point.
- **Bots stood at the open tunnel and died.** A task with `urgent = true` is the way out: they run for the nearest one, unless he is in between.

## Tested on 25 Dec 2026, on one PC, with bots
Six bots against a hunting bot: 11 charges in 159 seconds, two tunnels open at 222, two got out. **Bots don't prove that it is fair for people.** **Untested:** several people, phones, controllers, by ear.

## Finisher, second version (28 Dec 2026, Brady: "his finisher looks bad")
- **What was wrong:** he held them in front of his belly, so in first person they saw the underside of his chin for three seconds.
- **Now** he lifts them up to his face: from 0.2 until they fall his whole face is in the picture, 1.7 to 2.7 studs from eye to eye. Grab 0.22, sniffs 0.70 and 0.85, first squeeze 1.05, second with the roar 1.50, lets go 2.10, on their back 2.60, end 3.0. `PACE.Yeti` in `Shared/Moves` slows it to 4 seconds.
- **The light on his face:** see "His face in the kill was black" further down. The kill camera has more light too (`BRIGHT` in `Client/KillCam`).
- **He borrows moves from Bigfoot as Bigfoot was before his rework.** Those two files lie in `art/source/yeti/bigfoot_then/`, or every change to Bigfoot would change the Yeti.

## What Studio showed, 28 Dec 2026 (branch `yeti-polish`, bots only)
- **Lunge against walking** (`DevTools/PaceCheck`): flat 0.54, straight down a slope about 0.8. He never travels faster by striking.
- **Storm:** he makes out a house at about 90 studs, survivors lose people beyond about 40.
- **Burning juniper** burned the whole screen white for him: pale smoke with a lamp in it, on snow. The smoke is dark now and its ember weak (`Client/Charms`).
- **Blasts threw grey blocks** on this map: the stones have a `MaterialVariant` and no `SurfaceAppearance`, and `On.Blast` only looked for the second.
- **Test trap:** put a player into the ground and they fall out of the map and the round is lost. Ask the ground's height first.

- **Rounds, one each, bots against bots:** 7 survivors 179 s, four got out; 4 survivors 172 s, two got out; 2 survivors 180 s, both dead. Bots never search, so this says nothing about how long people need.
- **One more on the last version** (stooping through doors in, 11:35 ET): 5 survivors, 194 s, two got out, 3 hits, no script errors. Dragging out tried again at hides 2, 9 and 31.
- **His ending:** a new light shows only about two seconds after the camera has jumped across the map. It popped on in the tunnel. Now its strength grows from 1.4 s on.
- **More tasks** (28 Dec, evening): 8, 14 and 16 for 2, 4 and 7 survivors, then the way out. Bots: 2 survivors 138 and 197 s (nobody away, 4 and 5 of 8 tasks), 4: 223 s (nobody, 10 of 14), 7: 257 s (all 16 done after 132 s, three of seven away). The rests of `Few` were in for 4 and 7 only.
- **`Few` in `Shared/Config`:** his abilities rest 1.6 times as long against two, 1.2 times against four.
- **A task done by a bot's hand:** a slide 15 seconds with 3 or 4 slips, a wire 8.
- **Phone, 844 x 390:** the hunt screens of both sides were looked at, nothing overlaps.

## Dragging somebody out of a hiding place (28 Dec 2026)
`Acts.Pull` for everything he can stand at, `Acts.PullLow` for beds, chests, hay, logs and snow. Times as in `Shared/Drag`: free hand on the thing 0.20, grip 0.46, let go 0.92. He leans on the frame with one paw, takes the shoulder with the other and pulls with the hips first, the back after. Made by a helper Claude on extra effort in `art/source/yeti/moves.py` and `view.py`. Seen in a playtest at closet, bed, chest, latrine, snow, hay and log, from the side and through his eyes.
**Not perfect:** when he comes from more than 1.5 studs away one leg jumps for one frame at 0.58, the bed is mended (28 Dec, evening, `hiding-rules.md`).

## His face in the kill was black
A spotlight at the camera showed nothing of it, at 6 or at 15. A point light of 3 between the victim's eyes shows all of it (`FACE` in `Client/Eyes`). The light is always there, nearly off, because a new light takes a while to be drawn.

## Still open
- Two real people, and somebody who has never seen him: is the ridge understood without a word?
- How long a round takes with people (goal 7 minutes with 2 to 13 with 7).
- The line about the wires in his film has words on the screen but no voice of the narrator.
- Gamepad.
