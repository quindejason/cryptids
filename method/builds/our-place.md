# The new roll, El Silbón's village, body, film and sounds
- **Made by, and when:** bradyf81's Claude, 23 and 24 Dec 2026
- **Status:** **in the game since 24 Dec 2026, and he can be rolled.** Brady approved his model and loves the film. His real objective is built (24 Dec 2026). His ability and numbers are stand-ins for quindejason's side to replace
- **What Brady said about the first film (24 Dec 2026):** see Cutscenes in `ART_DIRECTION.md`. The film was rebuilt from that
- **Goal and references:** `plan/our-four/2-el-silbon.md`, `method/CINEMATICS.md`, `art/our-four/el-silbon-sheet.png`

## What there is
| Piece | Where | How far |
|---|---|---|
| The opening film | `Cinema/Films/ElSilbon`, started by `Client/Films/ElSilbon` | **In the place.** 4 long takes, 47.4 s. Runs in a real round, from the roll to the title. Pictures: `art/films/el-silbon-v2-*.jpg` |
| The vote to skip | `Game/Skip`, `Client/Skip`, `Config.Skip`, `Remotes.SkipVote`, `Inputs.Film` | **In the place,** for every film. 90% of the players in the round. Tried with one player |
| The village | `workspace.Maps.ElSilbon`, built by `CinemaBuilders/ElSilbon` on `CinemaBuilders/MapKit` | **In the place,** at (10000, 0, 0). 5,053 parts, 672 of them our own meshes. The map with stand-ins is kept as `ServerStorage.ElSilbon_before` |
| Rain | `Cinema/Rain`, switched on by `rain` in a night of `Client/Night` | **In the place.** Follows the camera, stops under every roof |
| Avatars as actors | `Cinema/People` | **In the place.** Villagers dressed from the catalogue, plus the players' own avatars |
| The roll as a row of glass bays | `Cinema/Reel`, `Cinema/Roll`, the model `ReplicatedStorage.ReelHall` (from `CinemaBuilders/ReelHall`). `Client/Roll` only hands over to it | **On.** Runs with all five bodies |
| The monster's own view | `Cinema/Hands`, `Cinema/Views/ElSilbon`, made by `art/source/el-silbon/hands.py` | **On, for him.** Walking, grabbing, killing, whistling and being blinded tried with his own body. A cryptid without a table in `Cinema/Views` keeps the camera behind it |
| Goals on screen | `Cinema/Card` | Done, not used now |
| Trees, thatch, zinc, instruments, chair, canoe, bell, bust | `art/source/village/` (Blender scripts), uploaded as 82902592410307, sorted into `ServerStorage.CinemaKit` by `CinemaBuilders/VillageKit` | **In the place** |
| Ranch, field, water and graveyard pieces | `art/source/llanos/props.py` (Blender, uses the village's pictures), uploaded as 127927579379885, sorted by `CinemaBuilders/LlanosKitPieces` with the skins of `Canoe` and `Reeds` | **In the place** |
| Mine, mill, bridge, barns, straw figures, bus (for Krampus) | `art/source/alm/props.py` (Blender, uses the pictures of `alpine/`), uploaded as 87329246074839, sorted by `CinemaBuilders/AlmKitPieces` with the skins of `Cabin` and `Garland`, collision boxes in `AlmKitNotes` | **In the place** |
| How he moves | `Cinema/Moves/ElSilbon`, written by `art/source/el-silbon/moves_out.py`, played by `Client/Motion` | **In the place.** He hunted, chased and killed in three test hunts as a figure made of boxes. Picture: `art/our-four/el-silbon-moves.jpg` |
| Body, paint, skeleton | `art/source/el-silbon/` (Blender scripts), uploaded as 96255187288903, turned into `ReplicatedStorage.Cryptids.ElSilbon` by `CinemaBuilders/Body` | **In the place.** Picture: `art/our-four/el-silbon-our-model.png` |
| Sounds | `art/source/el-silbon/sounds.py`: two whistles, the band, its last note, the wet night. Ids in `Shared/Audio` | **In the place.** Made from numbers, no samples. No person has listened to them yet |
| His whistle for survivors | `Cinema/Whistle`, called by `Client/Score` every 16 to 30 seconds, and when he uses his ability | **In the place.** Loud = far, faint = near, with no direction |
| Case photo | `art/ui/photo_ElSilbon.png`, made from a screenshot by `art/source/tools/old_photo.py` | **In the place.** He is in the picture |

## How it plugs in
- **Film:** `Client/Films/ElSilbon` returns `Cinema/Films/ElSilbon`, and leaves out every sound that `Shared/Audio` doesn't have yet (`SilbonLoud`, `SilbonSoft`, `Joropo`, `JoropoEnd`). They play as soon as they are in the list.
- **New in `Client/Film`,** all optional: `says` (several lines in one take), and `dark`, `bed` and `loops` may be functions of the time. A light in a carried lamp can say what colour its glass has.
- **Players in the film:** `People.players(f, 10)` takes everybody except `State.MonsterUserId`, plus the bots, and fills up with villagers. It doesn't need roles, because `Film.ready` runs during the roll. `Player1` is always the person watching.
- **The vote:** `Round` calls `Skip.wait(seconds)` where it called `task.wait(seconds)`. Real players only, the monster too, and somebody who left no longer counts. **With fewer than ten players 90% means everybody.** It is offered from 1.5 s in until 1 s before the title, and never when there is no film.
- **Things to hook objectives onto,** all in `Maps.ElSilbon.Props`: `Doorstep1` to `Doorstep7` (attribute `House`) and `Grave`. `Altar` and `Niche1` to `Niche7` are still there but not needed any more. `Points` has the usual names.
- **Moves:** `Shared/Moves` picks up every script in `Cinema/Moves` under its own name. Change `moves.py`, run `moves_out.py`, and paste the result; never edit the table by hand.
- **New in `Client/Motion`,** each one off unless a cryptid's table asks for it: `rock` (sways while standing), `wade` (lifts its feet like a wading bird, less so in a run), `carry` (a hand that keeps hold of something on its own back), `trim` (lips, hat, sack, loose cloth), and in a pose `LeftStep`, `RightStep`, `Knees`, `Carry`. The top of the script explains them.
- **The kill:** he takes the collar with his left hand, bends down until his face is a hand's width away, stops whistling, and lets go. No blood. The right hand never leaves the sack.
- **Stand-ins that wait for quindejason's side:** his ability in `Game/Combat` (longer steps for 7 s, no grabbing for 8 s), and `Speed`, `Reach`, `Camera` in `Shared/Config`. Change all of them freely.
- **A new monster in the place, in this order:** upload the file from `rig.py` as a Model, insert it, `require(ServerStorage.CinemaBuilders.Body:Clone())("<Id>", model)` (add its measurements to `Specs`), moves in `Cinema/Moves/<Id>`, `Config.Order` and `Config.Cryptids.<Id>`, `Art.Photos` and `Art.Cells`, `<Id>Attack`, `<Id>Idle` and `<Id>Roar` in `Shared/Audio`, its kill in `Blows` (`Client/Effects`), its weight in `Client/Steps`, its bed in `Client/Score`, a scenario, an ability, a view in `Cinema/Views`, a film in `Cinema/Films`, its night in `Client/Night`, how its eyes shine in `Kinds` (`Client/Glint`, or the roll stops with an error), and its pose in the bay in `Call` (`Cinema/Roll`).
- **Shared by every film:** `Cinema/Rail`, a camera path through points with times. `People.Looks` has eight kinds of clothes.
- **Shared by every map:** `CinemaBuilders/Kit` sorts an uploaded kit into `ServerStorage.CinemaKit` by a list like `SidingKitPieces`. A thing in `Props` with the attributes `Loop`, `Volume` and `Range` keeps making that sound (`Client/Score`).
- **`CinemaBuilders/Sync`** writes a packed set of scripts into their places, and leaves alone what somebody changed in Studio since the last time.
- **`Note`** in `Config.Cryptids.<Id>`: a small line at the foot of the case file, for whose story it is.
- **`Called`** in `Config.Cryptids.<Id>`: how it is called in a sentence. Without it a name gets "The " in front ("The Mothman won").
- **First person:** one line in `Client/Start`, after the modules are loaded: `require(ReplicatedStorage.Cinema.Hands).start(View, Bodies)`. It reads `Stunned`, `Killing`, `BeingKilled` and `Bodies.play`, and needs no change in the camera script.
- **Roll:** to go back to the corridor, put the source of `Roll` from `ServerStorage.Backup_2026-12-24_Rollable` back into `Client/Roll`.

## What failed, and what fixed it
- **The first six seconds of the roll were black.** The lamps were on, but with Soft lighting the light takes seconds to reach a place far from the camera. The hall now stands right under the lobby and is built during the countdown.
- **Bodies stood there plain white for up to seven seconds.** Their pictures were still loading. They are preloaded during the countdown, and the bodies are made one each frame. That also took the stutter from 63 slow frames to 14.
- **A body from a file is wider than it looks on the sheet.** Lay a render over the sheet and measure: his trousers were 11% too wide.
- **As a shadow his real body still looked broad,** because of the loose shirt and the sack. The film uses a figure of plain dark parts instead, `Cinema.Figures.ElSilbon`, narrower than he is.
- **The film looked wrong in the game's place,** because that place has Soft lighting and ours had Realistic. White shirts glowed, puddles turned into black holes and shadows were gone. Test with the lighting of the game from the start. The lamps now have about a third of their power, puddles are thin glass, and his shadow on the door is drawn.
- **A drawn shadow:** a `ViewportFrame` full of black parts, six of them a little larger each time for a soft edge. It only shows from `PlayerGui` with an `Adornee`, not inside the world.
- **The title broke on the "ó".** It cut the name into bytes. Now it goes by letters, and capitals with accents have their own list.
- **Avatars' clothes hung beside the body.** Keep every joint, wait until the clothes have settled (over a second), then anchor only the limbs. Hats and clothes stay unanchored.
- **Setting an anchored avatar's parts with `BulkMoveTo` leaves hats and hair behind.** Set each limb's `CFrame` instead.
- **Rain fell inside houses.** One big sheet can't know about roofs. 36 tiles that each check for a roof can.
- **`ParticleEmitter:FastForward` can't be called by game scripts.** Emit from a tall volume instead, so a new shot has rain at once.
- **A test without a character shows no ground,** because nothing streams in. Set `ReplicationFocus`, as `Round` does.
- **Scripts moved between two places by copying are easy to get wrong.** A private model made with `AssetService:CreateAssetAsync` works. An update of it (`CreateAssetVersionAsync`) is served late, so load it by its newest version number.

- **The view jumped by almost a stud under a low roof.** Now the eye looks ahead in the walking direction and ducks early.
- **The outline that shows survivors through walls was drawn over the hand that holds one.** It is switched off for the one who is caught.

## Checked
In the game's place, on one computer, in two whole test rounds (Mothman's body and scenario stood in for his): pick, roll, film, title, head start. About 58 frames a second during the film, worst frame 30 ms. The film's own errors: none. Pressing X ends the film in under a second and the hunt starts. Everything the film made is gone afterwards. A normal Mothman round still runs, without a vote.

First person, in a real Mothman hunt as the monster: 16.7 ms a frame, the mouse view doesn't drift, the hand meets the neck within 0.4 s, the picture goes black at the end of the kill, and the own body stays hidden.

With his own body, on 24 Dec 2026, 06:20 to 06:45 ET: whole rounds as the monster and as a survivor. Roll, film, first person, a grab, a kill, the whistle, being blinded by a flare, and the results page. 60 frames a second in the hunt, worst frame 31 ms.

**Not checked:** a phone, several players, the vote with several real players, a controller, reduced motion, how it all sounds, and whether a tall monster reaches the item behind the bar in the caney.

- **His feet jumped up to 7 studs when he stopped running.** The share of a step that a foot spends on the ground grows as he slows down, so a foot in the air suddenly counted as standing. For him a step that has begun is now finished in its own time (`late` in `Motion:feetStep`). The jump is down to 1.3 studs in the harshest stop. **quindejason's four still have it** (Mothman: 5.8 studs), because their movement was left alone: see `MESSAGES.md`.
- **In a run his feet darted.** The wading step holds the foot up and then hurries. At full speed only a third of it is left.
- **His hat cut through the face of the person he held.** Bend less at the end, and measure the brim against the head for every key of the kill, not by eye.
