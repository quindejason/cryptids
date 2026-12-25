# The Loch Ness Monster: a body without legs, a village on the water, a film with a flash
- **Made by, and when:** bradyf81's Claude, 25 Dec 2026
- **Status:** **in the game and can be rolled.** Brady has seen pictures and clips of the model, the map and the film. No verdict yet. Its objective, its ability and its numbers are stand-ins for quindejason's side
- **Goal and references:** `plan/our-four/4-loch-ness-monster.md`, `art/our-four/loch-ness-monster-sheet.png`
- **Pictures:** `art/our-four/loch-ness-in-the-game.jpg`, `art/ui/photo_LochNess.png` (its case photo, taken out of the film)
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, weed, skeleton | `art/source/loch-ness/body.py`, `rig.py`, uploaded as 95796391999648. Measured off Brady's sheet, 50 pixels a stud |
| How it moves | `Client/Serpent` (the code) and `Cinema/Moves/LochNess` (the numbers). Not `Client/Motion`: that one is for legs |
| Its own view | `Cinema/Views/LochNess` with a `Ride` table: the camera sits on its head. `Cinema/Hands` (`ride`) |
| The village, 85 pieces | `art/source/lochside/`, uploaded as 129192357121179 and 119780462654815 |
| The map, 3,477 parts, at (16000, 0, 0) | `CinemaBuilders/LochNess`. `require(copy)(Vector3.new(16000, 0, 0))` builds it again in about 2 seconds |
| The film, four long takes, 59.2 s | `Cinema/Films/LochNess` |
| Sounds: 13 of our own | `art/source/loch-ness/sounds.py`. Ids in `Shared/Audio` |

## How a body without legs works
- **A line of points, not a set of joints.** The back and the tail follow the way it has gone, like a train on its track (`bend` says how sharp each piece may turn). The neck is worked out from the chest to where the head should be. So it can look, strike and turn without a clip for each.
- **It walks on the bed of the loch.** `Client/Serpent` draws it at the surface. Distances to it are measured from the root part, which is up to 5 studs lower.
- **In a small space** (the roll, a cage) set the attribute `Coil` on it before it starts: degrees a joint. In the roll it is also 0.72 of its size (`Cinema/Roll`).
- **At a cut in a film** it takes its pose at once. Everywhere else poses ease in.

## What failed, and what fixed it
- **Terrain water held it back** to 5 studs a second. Its root part has a density of 20 now. Measured on 25 Dec: 24 in the water, 14 on land.
- **In the roll it was a black post:** seen from the front, a neck is only a line. Now the head is turned and the shape is an S. **And it came in lying flat,** stretched over two bays: it had been moved 300 studs straight up, and `Client/Serpent` only noticed moves to the side. Any jump of more than 9 studs starts the body fresh now.
- **It stood in the first shot of its own film.** The players and the monster of the round arrive a little after the film has started, and only cuts hid them. They are hidden all the time now. This could happen in every film.
- **The flash showed an empty sky:** the pose was still easing in when the flash was over (0.62 s).
- **A flash is not a light.** A light in front of the camera made a white circle. The shot's field `flash` brightens the whole picture instead (`Client/Film`, `Client/Night`).
- **Rust in stripes on ironwork:** the picture was stretched over long thin pieces. The pier lamp is plain black metal now. The bridge, the bollards and the capstan still have it.

## Tested on 25 Dec 2026, on one PC
A whole round as it in first person: swimming, land, strikes, three kills, "The Loch Ness Monster won", the case file with its photo. A round against it: in 75 seconds it hunted over the whole map and hit once, 18 of those seconds it stood still. The flare pose. The roll, landing on it. The film three times in real rounds. **Untested:** Ripples and Long Neck (don't exist yet), getting into hiding places (no code yet), phones, controllers, several players. No person has listened to its sounds yet.
