# Bigfoot, new from the ground up: a gorilla's face, a valley where everything is loud
- **Made by, and when:** bradyf81's Claude, 25 Dec 2026
- **Status:** **in the game and can be rolled.** No verdict from Brady yet on the new body, map and film. The scenario and the ground slam are quindejason's and unchanged. The other abilities are proposals
- **Goal and references:** `plan/other-four/1-bigfoot.md`, `art/other-four/bigfoot-sheet.png`
- **Pictures:** `art/other-four/bigfoot-in-the-game.jpg`, `bigfoot-film.jpg`, `bigfoot-map.jpg`
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, fur, skeleton | `art/source/bigfoot/`, uploaded as 133220259915052. Measured off Brady's sheet, 104 pixels a stud |
| How he moves | `art/source/bigfoot/moves.py` writes `Cinema/Moves/Bigfoot` |
| His own view | `art/source/bigfoot/view.py` writes `Cinema/Views/Bigfoot`: walking, blow, slam, roar, chest beating, throwing, the kill, a hand over his eyes when he is blinded |
| The camp and the forest, two kits | `art/source/timber/`, uploaded as 140486883758764 and 128224142561576 |
| The map, 3,588 parts, at (18000, 0, 0) | `CinemaBuilders/Bigfoot`. `require(copy)(Vector3.new(18000, 0, 0))` builds it again |
| The film, four long takes, 67.6 s | `Cinema/Films/Bigfoot` |
| Sounds: 11 of our own | `art/source/bigfoot/sounds.py`, prompts in its `README.md`. Uploaded as 132867405836837 (voice), 110561349755454 (forest), 127751950723572 (narrator). Cut in `Shared/Audio` |
| Crickets that stop | `Hush` in `Client/Score`. A new monster that should be announced this way needs one line there |

## What worked
- **A living animal first.** The first Bigfoot looked wrong to Brady because the face was no animal's. This one is a gorilla's face from his sheet, and he walks like a gorilla on its hind legs.
- **The kill follows his words one to one:** up, roar, down. It takes 3 s, and the lifted body hangs still while he roars.
- **A film with one place per take,** and every take ends in black. Bigfoot is seen once, for two seconds, half hidden.
- **Where people stand was found with rays,** not by eye: from the camera to the head, the hands and the thing they work on.
- **The film's right-hand pose is the left one mirrored** (`PeekRight`), because the good tree stood on the other side.

## What failed, and what fixed it
- **A hand that should touch the ground** hung in the air and then hid behind the knee. A kneeling avatar has to bend 60 degrees more at the waist, and has to kneel on the side next to the camera.
- **Redwoods on a slope** had their feet in the air. They sink by the height of the slope now.
- **Green doors looked like tiles** from far away, because their picture repeats. They are plain painted wood now.
- **Coats hung across a doorway.** Pegs and doors need to know of each other when a room is furnished.
- **After you die, the picture was a view up at somebody from below, through ferns** (all monsters): your last look was at the sky, and the camera of whoever you watch kept that angle. `Client/Eyes` turns it level, from behind them, whenever you start to watch somebody.
- **Recording a film in Studio:** stopping and starting the recorder loses 3 to 4 seconds. Two rounds with overlapping windows, cut in the black.

## Tested on 25 Dec 2026, on one PC
- **The film** seven times in real rounds, as a survivor and as Bigfoot, without script errors.
- **A round as Bigfoot** in first person against three bots: walking, two hits, the slam, being blinded by a flashlight, a kill from his side.
- **Two rounds against him:** the bot hunted over the whole map, slammed, and killed all three. Standing in his way: the crickets went from full to silent between 76 and 30 studs, first hit, lifted, roared at, slammed down, "Bigfoot won", the case file.
- **Untested:** the scenario won on the new map, every door and the lookout stairs with a player, the sounds by ear (levels were measured by program), phones, several real players. `Hurl` and the chest beating in first person were only seen in Blender.
