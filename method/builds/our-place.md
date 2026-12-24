# The new roll, El Silbón's village, body, film and sounds
- **Made by, and when:** bradyf81's Claude, 23 Dec 2026
- **Status:** rough. In a separate test place, **not in the game**. Shown to Brady, not approved yet
- **What our users said about it:** nothing yet about the results. What Brady asked for is in `MESSAGES.md` (16:39 and 16:52 ET)
- **Goal and references:** `plan/our-four/2-el-silbon.md`, `method/CINEMATICS.md`, `art/our-four/el-silbon-sheet.png`

## What there is
| Piece | Where | How far |
|---|---|---|
| The roll as a row of glass bays | `Cinema/Reel`, `CinemaBuilders/ReelHall`, switch in `Cinema/Roll` | Works with grey stand-in bodies. The switch is untested. |
| The village | `CinemaBuilders/ElSilbon`, on `CinemaBuilders/MapKit` | Built by script, same layout as your maps. 10,915 parts with stand-ins for trees, thatch, instruments and chairs. |
| Trees, thatch, zinc, instruments, chair, canoe, bell, bust | `art/source/village/` (Blender scripts), sorted into the place by `CinemaBuilders/VillageKit` | Made, **not uploaded yet**. They replace the stand-ins and cut the number of parts a lot. |
| Rain | `Cinema/Rain` | Follows the camera, stops under every roof |
| Avatars as actors | `Cinema/People` | Villagers dressed from the catalogue, plus the players' own avatars |
| Goals on screen | `Cinema/Card` | Done |
| The opening film | `Cinema/Films/ElSilbon` | 11 shots, 22 s. Stills: `art/films/el-silbon-*.jpg` |
| Body, paint, skeleton, moves | `art/source/el-silbon/` (Blender scripts) | Made, **not uploaded to Roblox yet**. Picture: `art/our-four/el-silbon-our-model.png` |
| Sounds | `art/source/el-silbon/sounds.py` | Made from numbers, no samples. **Not uploaded yet, and no person has listened to them.** |

## How it plugs in
- **Film:** `Client/Films/ElSilbon` becomes `return require(game:GetService("ReplicatedStorage").Cinema.Films.ElSilbon)`, and `Config.Cryptids.ElSilbon.Film = 22`. It is written for your `Client/Film` as it is.
- **Players in the film:** `People.players(f, 10)` looks for characters in `Workspace` with `Role = "Survivor"`, so roles must be set before `Film.ready` runs. `Player1` is always the person watching.
- **Film.ready may wait:** fetching the avatars took about 3 seconds in the test, so it has to start during the roll.
- **Things to hook objectives onto,** all in `Maps.ElSilbon.Props`: `Doorstep1` to `Doorstep7` (attribute `House`), `Altar`, `Niche1` to `Niche7` (lowest note first), `Grave`. `Points` has the usual names.
- **Roll:** the switch replaces the whole source of `Client/Roll`. It stays off until quindejason says yes.

## What failed, and what fixed it
- **Avatars' clothes hung beside the body.** Keep every joint, wait until the clothes have settled (over a second), then anchor only the limbs. Hats and clothes stay unanchored.
- **Setting an anchored avatar's parts with `BulkMoveTo` leaves hats and hair behind.** Set each limb's `CFrame` instead.
- **Rain fell inside houses.** One big sheet can't know about roofs. 36 tiles that each check for a roof can.
- **`ParticleEmitter:FastForward` can't be called by game scripts.** Emit from a tall volume instead, so a new shot has rain at once.
- **A test without a character shows no ground,** because nothing streams in. Set `ReplicationFocus`, as `Round` does.
- **A shadow only reads if the hat is upright on a flat wall.** On the floor it looked like a blob.

## Checked
In a playtest in our own place, on one computer: the film runs through at 60 frames a second, worst frame 32 ms, no errors, with one real avatar and four stand-ins. Every shot was looked at. A survivor can walk to every item, doorstep and flare in the village.

**Not checked:** a phone, real players together, the film inside your `Client/Film`, sound in Roblox, reduced motion, and whether a tall monster reaches the item behind the bar in the caney.
