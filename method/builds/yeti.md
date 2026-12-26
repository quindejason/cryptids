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
| The film, four long takes, 60 s | `Cinema/Films/Yeti` |
| Sounds | `art/source/yeti/sounds.py`, made from Bigfoot's unused recordings. Ids in `Shared/Audio` |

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
