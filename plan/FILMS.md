# The opening films, brought up to date

Started 26 Dec 2026 by bradyf81's Claude (films). **What Brady asked for, 26 Dec 2026:** *"all the other new cutscenes to match the new two part objectives and monster skill sets"*, *"in the cutscene u dont need to fully specify the monster abilities, just their core mechanic and what to look out for"*, *"all the new cutscenes need the new maps and sound effexts too"*, and he wants to see them only when they are fully up to date. So nobody sends him a draft, or a version without the narrator.

## Where this stands: all written on branch `films`, Bigfoot's tested. PAUSED for usage until Monday 28 Dec 04:00 ET (27 Dec 2026, 10:30 ET)
Brady, 27 Dec: all six in the game, polished, then one publish. Order: El Silbón, Bigfoot, Wendigo, Krampus, Yeti, then a check of the Skinwalker's film.

**On `main`, and seen in a round with seven real avatars:** the start of El Silbón's film (band on the new stage, dancers hold hands).
**On branch `films`:** everything in this table. Bigfoot's film has been played, the others are written from the map files and never ran. It comes to `main` film by film, after its test.

**Carry on here:** 1. merge `main` into `films`, put the scripts into a copy of the newest Wendigo place, play his film. 2. The Yeti. 3. El Silbón (sound notes below) and Krampus, with the new sack and chain. 4. Look at the Skinwalker's film. A video of each for Brady.

**Bigfoot, seen in a round on 27 Dec with real avatars, no script errors, no clipping seen, video sent to Brady:** you now stand on the bank, not in the water. In the winch take the camera starts behind the two players and walks between them to the logs, so nothing hides them when they go. `Falls` takes three quarters of the water away, before it was a third and nobody saw it. When the film is over the flood stands at its full height again (measured). **Not checked:** the film skipped halfway, the map still loading. The stove's light went from 1.1 to 0.75 after the video, because white clothes burned next to it. Not looked at since.

**El Silbón's new film is in the shared place since 27 Dec, 14:45 ET** and was watched whole, with six real avatars: no errors. Fixed there: the camera in the chapel stood behind the altar, whose cloth covered the picture; the map's candles burned the shirts at the grave to white; the hand at the bells covered the face. **Watch a film in the real map before it is done, the map may have grown furniture since.**

**For El Silbón, from the sounds' Claude (27 Dec, 03:42):** the cue at `TAKE` wants `BonePick` instead of `Bones`, a buried bone `BoneSet`, and the cue at 9 s probably `SackMid`. Not changed yet.

**How to look at a film cheaply:** record it in pieces with `video_capture`, then one sheet of small pictures with `art/source/tools/video_sheet.py`. Don't hold a film still for long with `R.show`: the server goes on, and in Bigfoot's film the water is gone by then.

| Film | New in it | Seconds |
|---|---|---|
| El Silbón | grave, a chime, his seven notes on the chapel's bells | 57.6 |
| Bigfoot | the road under water, a winch pulls the logs loose, the flood falls (`Falls` in `Shared/Config`, moved by `Game/Round`), the drive out | 68.2 |
| Wendigo | signal fire, engine | 67.8 |
| Krampus | a saint's shrine, the bell in the church tower | 67.4 |
| Yeti | shut tunnel, a slide is blasted, wires on a pole, prints, plunger and run, all on the new map | 59.8 |
| Skinwalker | nothing. To check: clipping, late loading | 66.7 |

**Each test:** all takes frozen at several times, real avatars of different sizes (`FilmGuests`), the map still loading, nobody and no camera inside anything, the film skipped halfway, the seconds in `Shared/Config` are the sum of the takes.

**Narrator, recorded and in the game's sounds** (132092764883634, a line every 4 seconds, `told("", ...)` in `Shared/Audio`): BigfootCreek (not used), BigfootWinch, KrampusRing, KrampusGo, ElSilbonHere, ElSilbonWhistle, ElSilbonChimes, ElSilbonRest. Not heard inside a film yet.

**Recorded since, 27 Dec:** WendigoFires, WendigoEngine (126127954098969).

**Narrator, still to record,** after Brady has seen El Silbón's film:
| Sound | Words |
|---|---|
| `ToldBigfootDammed` | Now the creek is dammed, and the road is under water |
| `ToldBigfootPumps` | And get the pumps running |
| `ToldWendigoFires` | Light the signal fires |
| `ToldWendigoEngine` | Then get the engine running, and get out |
| `ToldKrampusShrines` | Light the saint's shrines |
| `ToldYetiSlides` | Blast the slides off the line |
| `ToldYetiWires` | Join the torn wires |

Until then a missing line only leaves a warning in the output. **The Wendigo's film is in the shared place since 27 Dec without its two lines:** the words stand on the screen, nobody reads them out. It waits for Brady's yes to the recording (about 64 credits).

## What every film has to do (Brady's rules, collected from ART_DIRECTION.md)
1. About a minute or less. Four or five long takes, one idea in each, about three seconds for a line and a pause after it.
2. First line: town, country, year, on the screen and read aloud.
3. **One** thing that makes this monster different, and **one** thing to look out for. No list of what he can do, no keys.
4. Both jobs, in the order they are played, each in one picture you can recognise later on the map.
5. How you win. No picture contradicts it.
6. The monster once, half hidden or as an outline.
7. Players and people are Roblox avatars. "Missing", never "killed". No alcohol, no loud breathing out.
8. No black bars, no cut you notice, nothing that appears late, nothing that goes through a wall.

## Old film against today's game (26 Dec, before the missions of 27 Dec. The table on top is right)
| Film | Right today, stays | Wrong or missing | Seconds |
|---|---|---|---|
| Bigfoot | print, stones and drum, battery and gas, the drive out, the crickets, the look round the redwood | **the second job:** the creek is over the bridge, winch two of three log jams loose | 67.6 → 64 |
| Krampus | boots and costumes, seven and then eight, the gift, the basket | "Fill enough of them before midnight, and he has to go" isn't how you win any more. **The second job:** three of the four small bells on posts | 59.2 → 61 |
| El Silbón | dance, the man with the lantern, the bone on the step, the grave. Brady loves these | "Bury them here, and he will leave" is only half of it. **The second job:** the seven chimes, and then he is at rest | 47.4 → 57 |
| Wendigo | waits for its new map | the boiler that went cold, firewood to any car | 61 |
| Yeti | dynamite, plunger, run for the tunnel: still the mission | new map, new sounds | 60 |
| Mothman | no film of its own yet. This film's Claude makes it (agreed with the monsters' Claude, 26 Dec) | everything: power at the boxes, one of three ways over the river, across before they fall | about 60 |

## Shot plans (26 Dec, the scripts in `Cinema/Films` are newer)
### Bigfoot: he hunts by ear. Look out for: the crickets go quiet
| Take | Picture | Narrator |
|---|---|---|
| 1, 14 s | a logger lays his hand into the print, and there are more of them | Widow Fork, California, 1958 / In August, something walked around the machines / Barefoot... sixteen inches long |
| 2, 13.6 s | stones on the roof, then a full drum comes through the door | Then it threw rocks at the men / Then a full barrel of fuel |
| 3, 11.4 s | battery and gas go into the one truck | One truck still stands in the yard / Find its parts, and fill the tank |
| 4, 9.8 s, **new** | low over black water: a heap of logs across the creek, a player turns the winch, the cable goes tight, the heap tips and the water takes it | **The creek is over the bridge / Winch the logs loose** |
| 5, 15 s | the truck passes us and is gone. The crickets stop. He leans out from behind a redwood | Get it running, get in, and you're out / But he hears the engine, and he hears you run / When the crickets go quiet, he is close |

### Krampus: he stands still among the costumes. Look out for: his bells stop
| Take | Picture | Narrator |
|---|---|---|
| 1, 14 s | boots on a doorstep, a costume being done up | Glockenau, Austria, 1987 / Tonight the whole village dresses up / as the same monster |
| 2, 19.6 s | the carver counts seven. Bells outside, then nothing. There are eight | The carver made seven / Listen for the bells / When they stop / count again |
| 3, 11.4 s | a gift goes into a pair of boots and the lantern beside them comes on | The gifts never arrived / One gift for every pair of boots |
| 4, 8.6 s, **new** | a small bell on a post in the snow. A player pulls the rope. Another one answers from the mountain, and another | **Then ring the village bells / and he has to go** |
| 5, 7.4 s | out of the basket. The lid comes down | His basket still has room |

### El Silbón: loud is far, faint is right behind you. Look out for: the faint whistle
| Take | Picture | Narrator |
|---|---|---|
| 1 to 3, 39 s | unchanged, on the new village | unchanged |
| 4, 6.6 s | the bones go into the grave | **Bury them here** |
| 5, 11.4 s, **new** | his whistle, far away. A player strikes a chime of bone and cane, and the others answer from all round the village, from the lowest to the highest. Its seventh note ends the whistle, and it is quiet | **Then give him back his whistle / Ring the chimes, and he will rest** |

### Wendigo, Yeti, Mothman
Written once their maps are final: a camera place needs a place.

## Research behind it
- **Holding the monster back** makes people look for it, so signs and what happens to others come first and the outline once: [Monster Delay](https://www.tvtropes.org/pmwiki/pmwiki.php/Main/MonsterDelay).
- **Quiet is a sound cue.** The background stops a moment before something happens, and people notice that it stopped: [sound in horror scenes](https://nofilmschool.com/horror-scenes-where-sound-created-the-scare). Our crickets and bells already are this, so nothing else may stop at the same time.
- **Tension needs rests,** small wrong details that grow, not one level of loud: [pacing](https://gamedev.net/blogs/entry/2274395-how-to-use-pacing-and-build-tension-in-a-horror-game).
- **The first picture asks a question** the film answers late: [openings that hook](https://www.finaldraft.com/blog/how-to-write-a-horror-screenplay-opening-that-hooks-readers-).
- No source with a fixed shot order for a one-minute film was found. The order above is ours.
