# The Wendigo: body, siding, film and sounds
- **Made by, and when:** bradyf81's Claude, 24 Dec 2026
- **Status:** **in the game and can be rolled since 24 Dec 2026, 12:05 ET.** Brady has the clip but hasn't said anything about it yet. Its objective, ability and numbers are stand-ins for quindejason's side
- **Goal and references:** `plan/our-four/1-wendigo.md`, `art/our-four/wendigo-sheet.png`
- **Pictures:** `art/our-four/wendigo-in-the-game.jpg`, `art/films/wendigo-rescue.jpg`
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, paint, fur, rig, moves, first-person view | `art/source/wendigo/`, uploaded as 101040504983539 |
| The kit for its map: birches with antler branches, train, stoves, crates, tools | `art/source/siding/`, uploaded as 80551491091246 |
| The map, 4,867 parts, at (12000, 0, 0) | `CinemaBuilders/Wendigo` |
| The film, four long takes, 58 s | `Cinema/Films/Wendigo` |
| Nine sounds, made from numbers, no samples | `art/source/wendigo/sounds.py` on `art/source/tools/synth.py`. Ids in `Shared/Audio` |
| Case photo | `art/ui/photo_Wendigo.png`. It stands behind the birch |

## The film
**Third version, 58 seconds, 25 Dec 2026: the rescue.** Brady on the second one, about food: "scrap and redo most of what u have", "he clips thru the tree when he comes out and he comes out too far before it fades out". Four long takes, one thought in each, told by the narrator of the roll, and **you see it exactly once.** Pictures: `art/films/wendigo-rescue.jpg`.
1. **0-17** Black, "Siding Nine, Canada, 1913". The storm thins out and there is the train, a dead tree like antlers, a lantern somebody dropped. "The train stopped in the night." "Some of them went to look for help." "None of them came back." The conductor counts heads, calls "Bring them back to the train!", and you all walk past the camera into the dark.
2. **17-30.6** Along the rope. "Call for them." You call, and nobody answers. "And when the wind drops... listen." The wind drops. A muffled voice: "I'm under the snow!" The camera has passed you and shows what you can't see yet: a mitten sticking out of the snow.
3. **30.6-43.6** "Dig them out." Two of you dig, a face, a hand, she's on her feet and thanks you. "The rope will lead them home", and she walks off along it, toward the lit windows.
4. **43.6-58** Somebody else, alone, hears "I'm over here!" and follows. "But not every voice out there... is a person." The voice says it again in exactly the same way. Antlers come around a birch far away, a claw on the bark, one step. The lantern gasps and dies, frost at the edges, black. Then the voice once more, right behind you.

**How it plugs in:** `gust` in a shot is the film's own storm (0 a lull, 1 full, or a function of the time), so everybody sees the wind drop at the same moment. A cue with `voice = true` is a person out in the snow: it goes through `Sounds.voice`, with `under` (muffled) and `wrong` (the copy). The narrator's lines are `Told<Film><Line>` in `Shared/Audio`, cut by `art/source/roll/films.py`.

**Before that:** the second film (24 Dec, about food, `art/films/wendigo-v2.jpg`) is in git, commit `2cc194c`.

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

- **Black in front of black.** Even in front of dark blue woods its antlers couldn't be read. That one shot has its own air (`look`): denser and pale, so the woods turn into a light wall behind it. The dark firs behind it are borrowed away as well.
- **Every birch on the map has its own size,** so a copy scaled by a fixed number once hung in the air. Measure it, and scale to a height.

- **It came out through the tree** (Brady saw it in the second film). Its path now runs around the trunk: work out the trunk's radius plus half its width, and check a picture of every half second. Its head reaches 2 studs forward, so it has to start further back than its feet suggest.
- **Two people walked through each other** on the way to the rope. `along(s)` in the film is a curved path that leaves room for the ones who stand there.
- **A tuft of grass right in front of the camera** looks like a black pole. Look at the last half second of a camera move too.
- **`_G.film` showed an old version of a film.** Studio remembers what it has required. `Client/Films/<Id>` now takes the film from the `Cinema` folder next to it, and `DevTools.Preview` copies that folder too, so it always shows the newest.

## Checked
**25 Dec 2026:** the rescue film from the roll to its title, three times, about 60 frames a second, no script errors. Every line measured louder than the wind. Nobody has listened to it yet, and nobody has seen it with several players or on a phone.

**24 Dec 2026, evening:** the second film from start to finish, the kill in a real round and from the side, and walking, running and galloping on a test track. No script errors.

In the game's place, on one computer: the whole roll, the film, two hunts against it with bots, being caught, and playing as it: walking, calling, swinging, being blinded by a flare, a kill. No script errors. El Silbón's film still runs after the shared camera rail was taken out of it.

**Not checked:** a phone, a controller, several players, reduced motion, every door as the monster, frame time in numbers, and how anything sounds.
