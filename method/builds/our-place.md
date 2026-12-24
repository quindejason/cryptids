# The new roll, El Silbón's village, body, film and sounds
- **Made by, and when:** bradyf81's Claude, 23 and 24 Dec 2026
- **Status:** rough. **Since 24 Dec 2026 the film, the village and the vote to skip are in the game's place.** El Silbón is not in `Config.Order`, so nobody can roll him yet. Not approved by anybody yet
- **What Brady said about the first film (24 Dec 2026):** see Cutscenes in `ART_DIRECTION.md`. The film was rebuilt from that
- **Goal and references:** `plan/our-four/2-el-silbon.md`, `method/CINEMATICS.md`, `art/our-four/el-silbon-sheet.png`

## What there is
| Piece | Where | How far |
|---|---|---|
| The opening film | `Cinema/Films/ElSilbon`, started by `Client/Films/ElSilbon` | **In the place.** 4 long takes, 47.4 s. Runs in a real round, from the roll to the title. Pictures: `art/films/el-silbon-v2-*.jpg` |
| The vote to skip | `Game/Skip`, `Client/Skip`, `Config.Skip`, `Remotes.SkipVote`, `Inputs.Film` | **In the place,** for every film. 90% of the players in the round. Tried with one player |
| The village | `workspace.Maps.ElSilbon`, built by `CinemaBuilders/ElSilbon` on `CinemaBuilders/MapKit` | **In the place,** at (10000, 0, 0). 10,915 parts, with stand-ins for trees, thatch, instruments and chairs |
| Rain | `Cinema/Rain`, switched on by `rain` in a night of `Client/Night` | **In the place.** Follows the camera, stops under every roof |
| Avatars as actors | `Cinema/People` | **In the place.** Villagers dressed from the catalogue, plus the players' own avatars |
| The roll as a row of glass bays | `Cinema/Reel`, `CinemaBuilders/ReelHall`, switch in `Cinema/Roll` | In the place but switched off, until quindejason says yes. Works with grey stand-in bodies |
| The monster's own view | `Cinema/Hands`, `Cinema/Views/ElSilbon`, made by `art/source/el-silbon/hands.py` | In the place but switched off. **Works in a real hunt** with Mothman's body standing in: walking, swinging, grabbing and killing |
| Goals on screen | `Cinema/Card` | Done, not used now |
| Trees, thatch, zinc, instruments, chair, canoe, bell, bust | `art/source/village/` (Blender scripts), sorted into the place by `CinemaBuilders/VillageKit` | Made, **not uploaded yet**. They replace the stand-ins and cut the number of parts a lot |
| How he moves | `Cinema/Moves/ElSilbon`, written by `art/source/el-silbon/moves_out.py`, played by `Client/Motion` | **In the place.** He hunted, chased and killed in three test hunts as a figure made of boxes. Picture: `art/our-four/el-silbon-moves.jpg` |
| Body, paint, skeleton | `art/source/el-silbon/` (Blender scripts) | Made, **not uploaded yet**. Picture: `art/our-four/el-silbon-our-model.png` |
| Sounds | `art/source/el-silbon/sounds.py` | Made from numbers, no samples. **Not uploaded yet, and no person has listened to them** |

## How it plugs in
- **Film:** `Client/Films/ElSilbon` returns `Cinema/Films/ElSilbon`, and leaves out every sound that `Shared/Audio` doesn't have yet (`SilbonLoud`, `SilbonSoft`, `Joropo`, `JoropoEnd`). They play as soon as they are in the list.
- **New in `Client/Film`,** all optional: `says` (several lines in one take), and `dark`, `bed` and `loops` may be functions of the time. A light in a carried lamp can say what colour its glass has.
- **Players in the film:** `People.players(f, 10)` takes everybody except `State.MonsterUserId`, plus the bots, and fills up with villagers. It doesn't need roles, because `Film.ready` runs during the roll. `Player1` is always the person watching.
- **The vote:** `Round` calls `Skip.wait(seconds)` where it called `task.wait(seconds)`. Real players only, the monster too, and somebody who left no longer counts. **With fewer than ten players 90% means everybody.** It is offered from 1.5 s in until 1 s before the title, and never when there is no film.
- **Things to hook objectives onto,** all in `Maps.ElSilbon.Props`: `Doorstep1` to `Doorstep7` (attribute `House`) and `Grave`. `Altar` and `Niche1` to `Niche7` are still there but not needed any more. `Points` has the usual names.
- **Moves:** `Shared/Moves` picks up every script in `Cinema/Moves` under its own name. Change `moves.py`, run `moves_out.py`, and paste the result; never edit the table by hand.
- **New in `Client/Motion`,** each one off unless a cryptid's table asks for it: `rock` (sways while standing), `wade` (lifts its feet like a wading bird, less so in a run), `carry` (a hand that keeps hold of something on its own back), `trim` (lips, hat, sack, loose cloth), and in a pose `LeftStep`, `RightStep`, `Knees`, `Carry`. The top of the script explains them.
- **The kill:** he takes the collar with his left hand, bends down until his face is a hand's width away, stops whistling, and lets go. No blood. The right hand never leaves the sack.
- **Before he can be rolled he needs,** from quindejason's side: a scenario; `Speed`, `Reach`, `Ability` and `Camera` in `Config` (without them `Client/Hud` line 437 and `Client/Eyes` line 43 stop with an error); his ability in `Game/Combat`; his icon in `Art.Cells`; his kill in `Blows` in `Client/Effects` (line 73; our wish: `{ 0.27, "BodyFall", 0.4, 1.4 }, { 1.8, "Bones", 1.2, 0.9 }`); and his voice in `Client/Roll` (line 185). From ours: his body.
- **First person:** one line in `Client/Start`, after the modules are loaded: `require(ReplicatedStorage.Cinema.Hands).start(View, Bodies)`. It only acts for a cryptid with a table in `Cinema/Views`. It reads `Stunned`, `Killing`, `BeingKilled` and `Bodies.play`, and needs no change in the camera script. Waiting for quindejason's yes.
- **Roll:** the switch replaces the whole source of `Client/Roll`. It stays off until quindejason says yes.

## What failed, and what fixed it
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

**Not checked:** first person with his own body, on a phone and with several players, the vote with several real players, a phone (text sizes are only worked out), a controller, reduced motion, sound in Roblox, and whether a tall monster reaches the item behind the bar in the caney.

- **His feet jumped up to 7 studs when he stopped running.** The share of a step that a foot spends on the ground grows as he slows down, so a foot in the air suddenly counted as standing. For him a step that has begun is now finished in its own time (`late` in `Motion:feetStep`). The jump is down to 1.3 studs in the harshest stop. **quindejason's four still have it** (Mothman: 5.8 studs), because their movement was left alone: see `MESSAGES.md`.
- **In a run his feet darted.** The wading step holds the foot up and then hurries. At full speed only a third of it is left.
- **His hat cut through the face of the person he held.** Bend less at the end, and measure the brim against the head for every key of the kill, not by eye.
