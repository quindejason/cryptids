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
- **What makes it fair:** the ridge is big, throws snow, hums and shakes the ground within 34 studs. After the burst he stands for 0.45 s and can't grab for 1 s. A flare on the ridge brings him up stunned. Cooldown 32 s, the storm not before 8 s after it.
- **For survivors the ridge is 1.6 times as big as for him, with a plume of snow over it** (`BIG` in `Client/Burrow`). At its real size it was hardly to be seen from 40 studs at night, and then the ability is not fair. From 60 studs away it takes 2.7 s to reach somebody.
- **The model kit** is `YetiBurrow`, asset **76546599714023**, made by `art/source/yeti/burrow.py`. In Edit: into `ReplicatedStorage.YetiBurrow`, the parts renamed without `_Snow0`, children cleared, `Forge.wear(p, "Snow")`, anchored, no collide, query or touch, CFrame at the origin.
- **Test tool:** `DevTools/BurrowBench`.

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

## Where it stands, 28 Dec 2026, 05:25 ET (branch `yeti-polish`, not on `main` yet)
**Written and checked outside Studio only. Nothing on this list has run in Studio yet.**
- Snow Burrow (`Game/Burrow`, `Client/Burrow`) hangs on the shared slot (`Combat.Second.Yeti`), key R. Icon: third cell of `art/ui/icons_khangri.png`, uploaded and in `Shared/Art`.
- New moves, view and finisher from `art/source/yeti/moves.py`, `view.py`; ridge, crater and clods from `burrow.py`. `Winded` is gone.
- Opening film 47 s. The line about the wires has text but no narrator voice.
- Map: tasks spread, chests near the three starts, drifts only on free ground. Scanned in Blender: at (-115, 18, -39) and (-68, 18, -45) a chest and its lid cut 0.3 to 0.6 studs into a `Pyramid`. Not fixed yet.

**Next, in this order:**
1. Take the slot in the Studio line, open the test copy, upload the houses kit, the burrow kit and the icon, build the map (steps in `khangri-map.md`).
2. Does the terrain in slots 32 and 33 answer a ray as Snow? If not, he can never dive (`snow` in `Game/Burrow`).
3. Snow Burrow from both sides: slopes, props, walls, tunnels, houses, coming up inside something, the second after it. Then his lunge against walking for 20 s: flat, downhill, deep snow.
4. Film shot by shot, three closing films, night, storm sight, every room, task, chest and hiding place, phone 844x390.
5. Bots with 2, 4 and 7 survivors: length and who wins.
6. Merge into `main`, Edit steps into `MESSAGES.md`, `STATE.md`, release the claim.
