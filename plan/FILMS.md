# The opening films, brought up to date

Started 26 Dec 2026 by bradyf81's Claude (films). **What Brady asked for, 26 Dec 2026:** *"all the other new cutscenes to match the new two part objectives and monster skill sets"*, *"in the cutscene u dont need to fully specify the monster abilities, just their core mechanic and what to look out for"*, *"all the new cutscenes need the new maps and sound effexts too"*, and he wants to see them only when they are fully up to date. So nobody sends him a draft, or a version without the narrator.

## Where this stands: paused on 26 Dec 2026, 15:28 ET
**Brady, 26 Dec, 15:27 ET: first finish all eight monsters, their maps, skills, models and animations, then the cutscenes and sound effects.** So nothing goes on here until the monsters are done.

**Ready:** this plan, and the new narrator lines. **Not started:** no film script, no `Film =` line, nothing in `Shared/Audio` or in the shared place has changed. The old films still play.

| New line | Words | Slot |
|---|---|---|
| `BigfootCreek`, `BigfootWinch` | The creek is over the bridge. / Winch the logs loose. | 1, 2 |
| `KrampusRing`, `KrampusGo` | Then ring the village bells. / And he has to go. | 3, 4 |
| `ElSilbonHere`, `ElSilbonWhistle`, `ElSilbonRest` | Bury them here. / Then give him back his whistle. / Ring the chimes, and he will rest. | 5, 6, 7 |
| `WendigoBoiler`, `WendigoWood` | Now the boiler has gone cold. / Bring it wood, and get on the train. | 8, 9 |

Same voice as in the roll, cut by `art/source/roll/films.py` (film name `second`), checked by speech recognition: every word is right. One file with a line every 4 seconds, `told-second.wav`, on Brady's PC beside the takes. **Not uploaded yet.** It goes into `Shared/Audio` as nine sounds called `Told` + the name above, each starting at (slot - 1) x 4 seconds.

**Next step, in this order:** Bigfoot, Krampus, El Silbón, then the others.
1. Ask the monsters' Claudes whether missions or maps changed since this page. If so, correct the tables first.
2. Make a test copy (below), upload `told-second.wav`, add the nine sounds.
3. One film at a time: new take, new lengths, check each shot with `DevTools/Preview` on the new map, then in motion. Then its `Film =` line in `Shared/Config`.
4. Hand it to whoever has the shared place. Brady sees it only when all of it is there: new map, new sounds, today's mission, narrator.

**A test copy:** take a local place file with today's models, put the scripts of `main` and the kits into it, open it, and run `require(clone of CinemaBuilders)[Id](centre)` with the centres of the shared place (Bigfoot x 18000, Krampus x 14000, El Silbón x 10000). Bigfoot stood there, ground included, in 8 seconds. For El Silbón the kits `PuebloHouses` and `PuebloTrees` have to be loaded first. Studio needs about 3 GB, so look at the memory first. Studio's tools can't read from an address on the same PC.

**Checked on the new maps**
- **Bigfoot, take 1** still fits (print, hand and lantern seen in the test copy). Takes 2 to 4 not looked at yet.
- **Krampus: takes 1 to 4 have to be placed again.** Boots, doors and lamps have moved. `Boots2` (8, 15, -64) with a costume on a stand beside the door of the house with the moon for take 1; the workshop's stands are at z -118 now (x 68 to 80), not in the row the carver counts; `Boots6` (-50, -8, 121) and its door lamp (-51, -1, 112) for take 3; `Boots7` (7, -8, 138) for the basket.
- **New takes, from the middle of each map:** Bigfoot `Jam1` (-44, -6, 252), water at -4, banks at about 7, `Winch1` (-24, 8, 246) with its crank on the north side. Krampus `Bell3` (105, -5, 126) in the inn's yard, open ground to the east. El Silbón `Chime6` (164, 10, -163), dry ground, water west of it.
- **From the maps' Claude (26 Dec):** Bigfoot, Krampus and El Silbón stay as they are, only start places are added. The Wendigo's new map is final too (`method/builds/wendigo-map.md`), check first that it is in the shared place: the rope "Camp", `Lost11` near (-15.5, -92.5), the open strip x -35 to 30, z -135 to -8 and the cook car are kept for the film. Engine and tender stand 16 studs further west, so the train has a second gap. The Yeti's map is not started and waits for Brady's playtest. The spots our films use were sent to that Claude.
- `Bones` and `BreathOut` in `Shared/Audio` are still old sounds: use the new bone sounds in El Silbón's film, and no loud breath.

## What every film has to do (Brady's rules, collected from ART_DIRECTION.md)
1. About a minute or less. Four or five long takes, one idea in each, about three seconds for a line and a pause after it.
2. First line: town, country, year, on the screen and read aloud.
3. **One** thing that makes this monster different, and **one** thing to look out for. No list of what he can do, no keys.
4. Both jobs, in the order they are played, each in one picture you can recognise later on the map.
5. How you win. No picture contradicts it.
6. The monster once, half hidden or as an outline.
7. Players and people are Roblox avatars. "Missing", never "killed". No alcohol, no loud breathing out.
8. No black bars, no cut you notice, nothing that appears late, nothing that goes through a wall.

## Old film against today's game
| Film | Right today, stays | Wrong or missing | Seconds |
|---|---|---|---|
| Bigfoot | print, stones and drum, battery and gas, the drive out, the crickets, the look round the redwood | **the second job:** the creek is over the bridge, winch two of three log jams loose | 67.6 → 64 |
| Krampus | boots and costumes, seven and then eight, the gift, the basket | "Fill enough of them before midnight, and he has to go" isn't how you win any more. **The second job:** three of the four small bells on posts | 59.2 → 61 |
| El Silbón | dance, the man with the lantern, the bone on the step, the grave. Brady loves these | "Bury them here, and he will leave" is only half of it. **The second job:** the seven chimes, and then he is at rest | 47.4 → 57 |
| Wendigo | waits for its new map | the boiler that went cold, firewood to any car | 61 |
| Yeti | dynamite, plunger, run for the tunnel: still the mission | new map, new sounds | 60 |
| Mothman | no film of its own yet. This film's Claude makes it (agreed with the monsters' Claude, 26 Dec) | everything: power at the boxes, one of three ways over the river, across before they fall | about 60 |

## Shot plans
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
