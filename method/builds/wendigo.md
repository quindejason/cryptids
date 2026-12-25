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
| The film, four long takes, 53.2 s | `Cinema/Films/Wendigo` |
| Nine sounds, made from numbers, no samples | `art/source/wendigo/sounds.py` on `art/source/tools/synth.py`. Ids in `Shared/Audio` |
| Case photo | `art/ui/photo_Wendigo.png`. It stands behind the birch |

## The film
**Second version, 53.2 seconds, 24 Dec 2026.** Brady on the first: "pretty bad rn", "a bit janky in places", "shows his silhouette too much and at random times". Four long takes, one thought in each, and **you see it exactly once.** Pictures: `art/films/wendigo-v2.jpg`.
1. **0–19.6** Along the lit train to the locked store. Hungry people queue with empty bowls, you play the harmonica until your breath is gone. Something cracks in the woods, and frost touches the edge of the picture. Nothing is to be seen.
2. **19.6–32.6** A man carries more than he needs. He hears a twig and stops. Antlers look round the birch behind him, claws close around the trunk, and it steps out, slowly. His lantern gasps and dies just as it has come into view.
3. **32.6–43** She calls "Where are you?", and her friend answers and comes to her. Then his voice answers again, out of the trees, while he stands beside her.
4. **43–53.2** Everybody passes the food along to the cook car. The voice calls once more from behind the camera, they all turn to look at us, and the frost closes in.

The friend speaks with the voice of the player who plays him (`Voices.of`).

## The kill
One motion, 2 seconds: `Moves/Wendigo`, `Effects` (`Blows.Wendigo`, `iceUp`), `Lens` (the frost, three pictures from `art/source/wendigo/frost.py`). It hits at 0.13 s, slams at 0.72 s, roars at 1.2 s, and the screen is closed at 1.9 s. The HUD is hidden for the victim. From the victim's eyes, filmed 17:50: their own head, hands and light stood in the picture, and the monster was a black shape. `Eyes` now hides the victim's own body from the victim while they are being killed (every monster), takes a small cold light along with the camera, and the blue skin of ice is only drawn for the others. A flare that saves somebody takes the ice away.

## The passengers and the voices
**For the rescue, 25 Dec 2026.** Picture: `art/our-four/wendigo-passengers.jpg`.
- **`ReplicatedStorage.Passengers`:** 12 lost people and the conductor as whole avatars with a Humanoid, made by `CinemaBuilders/Passengers` from the looks in `Cinema/People`. Each wears one colour that stands out in a storm. The films use the same looks.
- **Voices:** 19 recordings, one for each person, `art/source/wendigo/VOICES.md`. Which line plays when: `plan/our-four/1-wendigo.md`.
- **`Sounds.voice`** takes the high notes away with distance and snow, and lowers and hollows the Wendigo's copies.
- **Measured in a clip from the game:** voices stand 10 to 20 dB above the storm up to about 50 studs. A gust hides the Wendigo completely at 40 studs, a lull shows it clearly.
- **What failed:** shadowed scarves and long coats that came out black, because their picture is dark. `plain` (one colour, no picture) instead of `dye` (tint). Skirts are short on avatars, so the legs wear the colour of the skirt.

## Things to hook objectives onto
**The rescue uses `Lost1` to `16`, `Hide1` to `28`, `Fire1` to `3`, `Safe` and `Points.Ropes`: see the plan. The list below is from the first idea.**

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

- **Black in front of black.** Even in front of dark blue woods its antlers couldn't be read. The second film gives that one shot its own air (`look`): denser and pale, so the woods turn into a light wall behind it.
- **Every birch on the map has its own size,** so a copy scaled by a fixed number once hung in the air. Measure it, and scale to a height.

## Checked
**24 Dec 2026, evening:** the second film from start to finish, the kill in a real round and from the side, and walking, running and galloping on a test track. No script errors.

In the game's place, on one computer: the whole roll, the film, two hunts against it with bots, being caught, and playing as it: walking, calling, swinging, being blinded by a flare, a kill. No script errors. El Silbón's film still runs after the shared camera rail was taken out of it.

**Not checked:** a phone, a controller, several players, reduced motion, every door as the monster, frame time in numbers, and how anything sounds.
