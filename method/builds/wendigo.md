# The Wendigo: body, siding, film and sounds
- **Made by, and when:** bradyf81's Claude, 24 Dec 2026
- **Status:** **in the game and can be rolled since 24 Dec 2026, 12:05 ET.** Brady has the clip but hasn't said anything about it yet. Its objective, ability and numbers are stand-ins for quindejason's side
- **Goal and references:** `plan/our-four/1-wendigo.md`, `art/our-four/wendigo-sheet.png`
- **Pictures:** `art/our-four/wendigo-in-the-game.jpg`, `art/films/wendigo-opening.jpg`
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, paint, fur, rig, moves, first-person view | `art/source/wendigo/`, uploaded as 101040504983539 |
| The kit for its map: birches with antler branches, train, stoves, crates, tools | `art/source/siding/`, uploaded as 80551491091246 |
| The map, 4,867 parts, at (12000, 0, 0) | `CinemaBuilders/Wendigo` |
| The film, four long takes, 49.8 s | `Cinema/Films/Wendigo` |
| Nine sounds, made from numbers, no samples | `art/source/wendigo/sounds.py` on `art/source/tools/synth.py`. Ids in `Shared/Audio` |
| Case photo | `art/ui/photo_Wendigo.png`. It stands behind the birch |

## The film
The rule for all our films since Brady's notes on El Silbón: few long takes, one thought at a time, a dark blink between places. **It is only ever an outline or a pair of eyes.**
1. Along the lit train to the locked store. Hungry people queue with empty bowls, you play the harmonica until your breath is gone. A man walks past the camera, and the tree behind you is no longer there.
2. A man carries more than he needs. It walks when he walks, and stops one step after he does.
3. A voice calls from the trees. The friend it belongs to is standing next to you.
4. Everybody passes the food along to the cook car. The bare tree in front turns its head.

## Things to hook objectives onto
In `Maps.Wendigo.Props`: `Food1` to `Food6`, `CookPot`, `Bowl1` to `Bowl3`, `Crew1` to `Crew3`, `WoodBlock`, `Pump`, `Brake1` to `Brake3`, `StoreDoor`, `DinnerBell`, `Whistle`. `Boiler` and `CookStove` only make sound. The stand-in is `Game/Scenarios/Wendigo` ("Stay alive until the train leaves"). Its ability is `Abilities.Wendigo` in `Game/Combat`: it stands still for 1.2 s and a voice says "hello" or "I'm here".

## Kept out on purpose
No tribal symbols, clothes, feathers, masks or ceremonies, no "curse", no real nation, person or case. The hair at its hips is its own fur. The case file says whose stories these are (`Note` in `Config.Cryptids.Wendigo`), and the stamp keeps clear of that line. It copies the game's own call lines and never anybody's voice chat. **Still to do: pay an Ojibwe or Cree reader before release.**

## What failed, and what fixed it
- **The Creator Store has no far human call without music or other voices in it.** The calls are made by a small voice synthesizer. "Over here" couldn't be understood, "hello" and "I'm here" can: checked with an offline speech recognizer, not yet by a person.
- **Avatars in shirts looked like summer.** A shirt and an open coat, both layered clothes, with the coat last in `wear`.
- **It vanished in front of dark woods.** Put something light behind it: a cold lamp on the snow, a white birch, the lit train. In the last take it moved four studs so that its antlers stand against the bright roof.
- **A man with crates hid it completely.** What two things hide depends on the line from the camera, so work out where that line goes and then place the second one.
- **A dead tree grew right in front of the chain of hands.** The film borrows it for that take (`f:borrow`), the map stays as it is.
- **The flashlight burnt the snow white.** `torch` in a night of `Client/Night` turns it down for one map.

## Checked
In the game's place, on one computer: the whole roll, the film, two hunts against it with bots, being caught, and playing as it: walking, calling, swinging, being blinded by a flare, a kill. No script errors. El Silbón's film still runs after the shared camera rail was taken out of it.

**Not checked:** a phone, a controller, several players, reduced motion, every door as the monster, frame time in numbers, and how anything sounds.
