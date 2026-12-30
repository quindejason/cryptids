# The Skinwalker (`Double` in code)
- **Made by, and when:** bradyf81's Claude, 26 Dec 2026
- **Status:** second body (Appalachian Skinwalker), paint, hair, skeleton and moves made in Blender. **In a test copy in Studio, played with bots (see the end of this page). Brady has the pictures and hasn't answered yet.** The first body (The Fetch, with an empty skin over its back) is in git, commit 2cb453e, pictures `art/our-four/fetch-old-*.jpg`
- **What our users said about it:** Brady, 26 Dec: "Add to the list of monsters skinwalker, who's ability is to mimic one of the players characters or smth along those lines"
- **Goal and references:** no sheet. Modern pictures of the "Appalachian skinwalker" (image searches, none kept here) and `plan/our-four/5-the-double.md`. Ours: `art/our-four/skinwalker-body.jpg`, `-face`, `-moves`, `-scream`
- **Source files:** `art/source/double/`. Everything is made by scripts, so there is no .blend to keep
- **Tools and steps:** `blender -b --factory-startup -P <script> -- <arguments>`, OUT = any empty folder outside the repo
  1. `sculpt_parts.py OUT Head Jaw Torso LeftArm LeftLeg` (split it over several runs), then `clay.py OUT` to look
  2. `tools/lowpoly.py double OUT low`, then `bake Face`, `bake Skin`, `shade Face`, `shade Skin` side by side
  3. `paint.py OUT Face`, `Skin` and `Fur` (draws the hair)
  4. `rig.py OUT` grows the hair and writes `rigged.blend` and `Double.glb`. Then `haired.py OUT studio` and `night` for pictures
  5. `tools/pose.py double OUT ...` for pictures, `selfclip.py OUT .10` for clipping, `tools/moves_out.py double OUT` for the game's table
- **Numbers:** 34,700 triangles, about 12,700 of them hair. The biggest piece is the head with 7,200 (teeth and jaw). Textures 1024 for the face, 2048 for the skin, one for the hair. Root 4.15 studs up, about 7 high as it stands. `Double.glb` 7.9 MB
- **How it plugs in:** `Cinema/Moves/Double` has the moves. Run = `gallop` from 11 studs/s after half a second. Extra bones: `Jaw` (opens 48 degrees), and `ManeBack`, `LeftMane`, `RightMane`, `HeadMane` through `hang`. Acts: `Swing` (the hook, counts at 0.70 s on its way back), `Crack` (its call), `Fold`, `Unfold`, `Squeeze` (crawl holes, never windows). Pose `Reel` for pulling somebody in
- **Finisher:** 0 to 2.0 s are in `Kill`: hands round the head, face to face, then it folds. At about 1.7 s the game has to swap it for the copy, which walks off. The held person kneels (`kneel` in the move's `Victim`)
- **Checked:** `selfclip.py`, 156 moments of every walk, run, pose, act and the kill: no arm, leg or head more than 0.10 studs inside another part or the floor. Run again on the new body with the jaw open: 0 found. **Not checked:** the hair against arms and legs, anything in Roblox, the held person against its hands
- **What failed or looked wrong:** the first face was a cartoon with a nose and a ball for a brow, now everything on it is a push of a few hundredths of a stud. Wrinkles from `Along` jump where two lines meet: use one line through all joints, or plain x, y and z. Big shoulder creases looked like puffed sleeves. Two renders at once need their own file names
- **First-person view:** `view.py`, exported with `tools/hands.py double OUT lua` to `Cinema/Views/Double`. Swing, scream, folding and unfolding have their own arms. `Gallop` is its run on all fours, for its own player: it has to fit `gallop` in `Cinema/Moves/Double` (same speed, same order of the hands). Run and swing seen in Studio, the others in pictures
- **Next:** the houses of the hollow in `art/source/fair/houses.py`, then `CinemaBuilders/Double.luau`, then the hooks on branch `double`
- **Learned on the second body:** head and jaw are the same mass cut along one line (lips, then slanting to under the ear), or a gap shows. Paint the skin almost black where hair grows, then no bald patch shows. Hair over the eyes takes the fright away: nearly none grows on the brow. A dark mouth needs its teeth painted one by one, the sculpted ones melt when triangles are saved
- **Different from the method because:** there is no sheet, so `paint.py` mixes the colours itself instead of taking them from a picture

## Third body: the first one back, on the second one's bones, 29 Dec 02:40 ET
**Why:** Brady, 29 Dec 01:15 ET, wants players to see the Skinwalker "with the hair and stuff" ("urs"). It becomes the free look. quindejason's hairless body stays as it is, for paid looks and as the way back.
- **State:** finished in Blender, picture and clip sent to Brady at 02:26 ET, Brady approved the look at 03:00. **Uploaded 29 Dec 03:47 ET: model 74151800100957** (Brady: "yes u can do anything u need"), run in Roblox 05:56 ET, see the finisher below.
- **One skeleton:** exactly the joints, root (4.72), hull and height of the hairless body (`art/source/skinwalker`). So `Cinema/Moves/Double`, `Shared/Swings`, the own view, pulls and films fit without refitting, and looks can be swapped freely. A look brings its own meshes, tint, eye points and jaw point. Extra bones: `ManeBack`, `LeftMane`, `RightMane`, `HeadMane`. The game skips them when a look has no hair (`Motion:bend`).
- **Files, `art/source/double/`:** `body.py` (sculpt), `onto.py` (puts the sculpt on the other body's joints: head lower and forward, chest turned 31 degrees, legs a third longer), `rig.py` (skeleton, hair, `Double.glb`), `paint.py`, `moves.py` (loads `../skinwalker/moves.py`, adds the hair and turns the head down 34 degrees in `Lunge` and `Burst`), `haired.py` (pictures), `moves_look.py` (sheets of moves), `clip.py` (the film for Brady, about 95 s of drawing with two Blenders), `selfclip.py`.
- **Numbers:** 35,360 triangles, 9.49 studs high (the live one 9.4). Eyes from the root: (0.15, 4.23, -1.48) and (-0.16, 4.17, -1.50). Jaw point (0, 3.89, -1.20).
- **The head in the leap:** with the old angles he sprang at people with his face to the sky. The hairless one looks up there too (seen side by side), so the new angles are good for both.
- **Checked:** `selfclip.py`, 239 moments of every walk, run, pose, act and kill: no limb inside another one, not even .03 deep. (An arm pushed into the chest on purpose is found.) Floor: at most .26 in the leap, .17 for the claws in the gallop. The live body goes .53 into it in the same leap. Hair goes 1.1 under the floor in `PullLow`, where nobody sees it.
- **Own view:** eleven moments as pictures (`arms.py`, then `tools/hands.py double OUT/arms look ...`), two of them upright like a phone: rest, run, hook, leap, bursting out, folding, finisher. All fit with the numbers of the hairless body, only `Keep` for the hair on the arms is new. **The shed skin** gets two flat pieces of hair (`HEAP` in `Client/Disguise`, branch, not run).
- **Not checked:** hair against arms and legs except by eye in about 30 poses, phone size in the game, four skins beside lamps, disguise and shed skin, films, anything in Roblox.
- **Learned:** when triangles are saved, some fold over in the picture (UV) and show as black shards: `mend()` gives them a neighbour's place. Hair on the right side has to be a mirrored copy, or the maps of the left arm pull it away. Draw clips with Eevee: 30 s where Cycles on the processor took over half an hour.
- **Next:** Brady's yes, upload, put the number into the builder, test copy (`Body.build`), own view in the game, disguise, finisher, roll, films, then hand over through `MESSAGES.md`.

## Map, state on 26 Dec, about 7:15 AM ET
Map of the Skinwalker (Sallow Fork), first version runs in Blender: `scripts/ServerStorage/CinemaBuilders/Double.luau`. New models: `art/source/fair/small.py` (kit HollowThings), `fair/trees.py` (kit BareTrees, also for Mothman). `fair/see.py` shows a map with its ground: first export hollow.py, rides.py, trees.py, small.py, fork/houses.py, fork/wood.py and fork/gear.py into one folder, then `blender -b -P fair/see.py -- <folder> "church:-30,7,92>-100,14,42"`. About 2 minutes.
**Fixed 08:30 ET:** the missing forest was a bug in `tools/luau.py`, not in the map (see MESSAGES). 20 mirrors now, eight of them outside on easels. **Next:** a place of its own in Studio, uploads, all map checks, then the scripts on branch `double`.
**Not tested:** anything in Roblox, rooms, routes, walking, flicker of HollowThings read only as far as the tool printed.
**In Roblox since 07:40 ET:** kits uploaded for the game's group: BareTrees 98237710857708, FairRides 88999368344752, HollowThings 102044763226804, HollowHouses 90486198397200 (first version, church too grey). The map builds in Studio in 6 seconds in a local test place, not in the shared one.
**Map in Roblox, state 26 Dec 08:15 ET.** Current uploads: BareTrees 98237710857708, FairRides 123756688015462 (since 09:24 ET, before 129656319988710), HollowThings 95869100466486, HollowHouses 85774824978373, builder and notes as scripts 97763273163748, map checks 119710800266410. Older ids above are replaced.
- **Night look (goes into `Client/Night` as `Looks.Double`):** clock 1.2, moon 2, ambient 18 21 28, outdoor 62 72 90, density 0.47, haze 5, fog 72 80 96, cover 0.66, cloud 92 102 124, saturation -0.22, tint 240 244 255, contrast 0.12, exposure 1.1, diffuse 0.3, specular 0.4.
- **Blue door frames = it can't go in** (Store, School, Mill, two miners' houses). This monster is small enough for every door, so the size of a door doesn't keep it out as it does the others. The builder writes `Keep` and `KeepSize` on those houses; `Scenarios/Double` must put a `Ward.wall` there. Also a way to test a friend: ask them to step inside.
- **Checks run:** Rooms (all twelve, one closet blocked the mill's loft: moved), Walk (people 89 of 97 on the first round, the rest was the mill's door, now wider, and walkers that rubbed on a corner; monster-sized walker 13 of 13), `fair/fit.py` = boards + settle + clash for this map: from 135 to 95, what is left are tree crowns in tree crowns, sheets on their mirrors and things under 0.35 deep. **Not run:** Routes (stops at line 49 of the tool: the first spawn or `At` isn't what it expects), MapAudit 3, calm, flat after the last change.

## The round in a test copy, 26 Dec 09:00 ET
**Seen working, played as one person with bots:** learning a face, folding, the copy of a real avatar with the lamp on the wrong side, turning back; the finisher; the blow (bench 14 of 14); as survivor: sheet, carrying, holding the mirror up at it, hanging, turning, the generator with its push, the lit path, out, results. As monster: mirrors pulled out twice (then no more), 12 studs/s and shown to everybody in the light, five blue-door houses stop it 0.9 studs before the wall, the attack does nothing in disguise, and the light takes its face away at once. Both sides have won a round.
- **Uploads:** body 101535813695087. The kits are listed above.
- **The shed hair** is three of its own hair meshes, pressed flat on the ground (`Client/Disguise`, `shed`).
- **Learned:** a blow that only shoots forward misses whoever stands half left or right, make the arm sweep. Beams look like white tape without a soft texture (`Art.Shaft`). `Client/Beat` takes `y` now, because at 0.7 it covers the prompt you are holding.
- **Not tested:** two real clients (what the others see of the copy, "Say it again"), a mirror or a flare on it in disguise, choosing between faces, 75 seconds for the rest, gamepad, touch, memory with ten people.
- **Not built:** silence in voice chat, own sounds and voice lines, film, an icon of its own. The photo for its case file is made and uploaded (139432272326538), not seen on the card yet.

## Opening film, sounds and the open grave, 26 Dec 09:20 ET
- **Film:** `Cinema/Films/Double`, four takes, 67 s, shot plan with all words in `plan/our-four/5-the-double.md`. A rough version without a narrator. **Watched as still pictures at about ten moments (09:35 ET), not yet as moving film.**
- **The mirror in the film** is a second person behind the frame: `Seen` is a clone of the friend's body that stands as far behind the glass as the friend stands before it, with the lamp in the other hand. Whatever would show below the frame is hidden. `Twin` is a clone of whoever watches.
- **Its own sounds** (`art/source/sfx/THIRD-SET.md`) are in the scripts on this branch: `DoubleFold`, `DoubleUnfold`, `DoubleTell`, `DoubleKill`, `StepDouble`, `SheetPull`, `MirrorHang`, `MirrorTurn`, `MirrorSet`, `MirrorFall`, `ArcLamp`, and `FairOrgan` on a part `Organ` at the merry-go-round. The stand-in line at the end of `Shared/Audio` is gone. **In a round (09:35 ET) these were loaded and playing:** fold, unfold, tell, sheet, mirror hang, turn and set, organ. Read by a program, not judged by ear. Not caught in that minute: kill, steps, mirror fall, arc lamp.
- **The open grave:** `OpenGrave` in `fair/small.py`. The map had only a cross there. One sheet of earth is pit, rim and thrown-out earth together. The builder digs the ground away under it: 10 studs in the two cells of the hole, 0.7 in the cells around it, so that the rim lies on top. Its front end is a slope, rays say people can walk out.
- **New upload of the kit HollowThings: 95869100466486** (replaces 102044763226804).
- **The name:** a normal web search found no real Sallow Fork in Kentucky. The official list of place names (GNIS) hasn't been searched.

## What watching the film changed, 26 Dec 09:35 ET
- **A mirror you can see through:** `TallMirror` had a silver plate inside the mesh of the golden frame, so the person behind the glass could never show. The plate is gone from `fair/rides.py` (the `Glass` part covers that place in the game), and the film hides the thin wooden back.
- **A clone of an avatar climbs up itself:** its Humanoid makes the body solid again every frame, so the ray that looks for the ground hits the clone. `CanQuery = false` is not enough, and neither is `EvaluateStateMachine = false`. Turn `CanCollide` off every frame, right before `People.stand`.
- **Take 3:** the mirror stands at (-14, 100) now, because a leaning dead tree stood in the picture on the other side.
- **Take 4:** the copy holds its lamp far out to the left, or its own body hides it exactly when the words speak of it.
- **Still open:** the friend's white shirt burns out in take 4, although his lamp is down to 0.05. The tree before the church in take 1 covers a window.

## New mission: blue doors, nests, three roads, 26 Dec 13:45 ET
The mirrors, their stands and the generators are out of the mission (Brady: too complicated, and nothing may keep everybody in one area). Older sections above that speak of them are history.
- **Kits:** `HollowHouses` 85267913024420 (plain doors; its school still has seven desks, `HollowHousesSchool3` 99759657237819 is the school alone with three, `CinemaBuilders/ClearHouses` puts it in), `BluePaint` 114329538312408 (can, brush, strokes, nest). Source `art/source/fair/hollow.py` and `paint.py`. `CinemaBuilders/PaintKit` puts the can and the brush into the WorkKit.
- **Doors:** the builder makes `Door1..11` with `House`, `Keep` and `KeepSize`. The blue lies 0.16 in front of the trim (`SKIN`), or it can't be seen on walls with a core. Barn, stock barn and tipple have no walls to measure: their sizes are written down (`THIN`).
- **Nests:** `Nest1..10`, `NestAt1..10` (the prompt), `NestFire1..10` (`Forge:fire`, off until it burns). The scenario takes away the ones this round doesn't use.
- **`Client/Work`:** a stroke stage can have `lit = true`: the flame burns already when the stage begins and moves with the tool.
- **`Game/Disguise`:** `c.burnt` = seconds that every later disguise is shorter, never under `LEAST` = 12.
- **Seen working in the test copy, one person with bots:** painting (5.7 s), a blue door stops it, clawing the paint off, painted while it is inside; six doors in 153 s with four bots; burning a nest by hand (2.6 s played by a program with two holds, it has three now); a nest burned while it was disguised: it turned back at once and was seen by everybody; after four nests a face lasted 16 s instead of 40; roads open, results, survivors won, twice.
- **Learned:** a hat that lies flat in the hair looked like an egg. It leans on the rim now.
- **Error that isn't ours:** `Client/Motion:84 attempt to index nil with 'Attachment0'`, once at the start of a round, when the monster's body hasn't fully arrived. It tries again and works.
- **Not tested:** two real clients, the third hold of the match by hand, touch and gamepad for both jobs, painting at 844x390, the film in motion, map tools (Routes, MapAudit, clipping) after the last changes, memory with ten people, a monster that really hunts during both jobs.
- **Not built:** silence in voice chat, new voice lines, narrator, an icon of its own.

## Film without mirrors, the bag of salt, shared exits, 26 Dec 14:50 ET
- **Film:** the covered mirror is out of the supper, and a take at a nest is new (`People.Poses.Kneel`, a copy of `HandMatch`, a small glowing ball as its flame, `NestAt3` and its fire borrowed for the film; if a round has taken nest 3 away, the first one that is there). Seen as stills at 9 moments. **Not seen in motion.**
- **Learned: light on a bare head.** Every lamp of the film was fine for walls and far too bright for skin. The school's own lamp hangs right over the painter, so the film borrows it down to 0.3 of its power.
- **Bag of salt:** `CharmSalt` in `art/source/timber/charms.py`, kit CharmKit now 112915801315082 (all seven things), icons 126841863893607 (`art/ui/icons2.png`, eleventh cell). `Config.Charms.Double`, `Use.Double` in `Client/Charms`, an entry in the items of `Game/Kit` (without it the round doesn't start), and `Charms:hits` takes a borrowed face away through `Combat.unmask`.
- **Salt on the ground** is smoke lying flat. White with a flashlight on it was a hole in the picture: it is grey now, and lets the ground through.
- **Exits:** the three roads use `Game/Leave` now. Bots fall for a borrowed face (`Game/Bots`).
- **Seen working:** a bot threw the salt at a monster in disguise, the disguise broke at once and the monster read "Salt! It burns". The button, its icon and the hint show.
- **`TestPeace` freezes the monster:** no ability works then. It isn't an error.
- **A whole round after the merge (14:55 ET, three bots and one person, the monster stood still):** six doors in 123 s, three nests by 173 s, out by the roads, the 75 seconds ran and the survivors won. No errors.
- **Second chance:** caught, the copy stood up and walked off, the victim came to somewhere else with the whole body to be seen. One catch, with a bot.
- **Not tested:** two real clients, touch and gamepad, the film in motion, a monster that hunts through a whole round.

## Finished film, two real clients, a hunted round, 26 Dec 15:59 ET
- **Film:** words cut to ten lines (Brady: only the core and what to look out for), supper lamps at 0.24, match flame in orange, the new sounds, narrator. Lines `ToldDouble...` 83112226228628, name 95007951689223. Checked by speech recognition: all lines right in the cut file. In the mixed film "blue" was heard as "Lou", the brush lies near it. Recorded in four pieces, joined with `tools/film_video.py`. The recording skipped the first half second of the door scene and showed the ground without its floor for a few frames right after the jump. That was seen in one recording only.
- **Two real clients** (`StudioTestService:ExecuteMultiplayerTestAsync(2, {})` from Edit; the server and both clients then appear in the list of Studios as nameless entries, try Server and Client on each): learning the face, turning into the other player, turning back, two hits and the finisher. Looked at from both screens. No script errors on the server. The one who was caught could watch the others.
- **Clawing** the paint off a door as a real client: works, `DoorClaw` and `PaintOff` play.
- **Fixed:** main's own hands in first person (`Client/Arms`) put its claws over the borrowed lamp. `Client/Night` leaves them out while `Masked`. Only the script was changed, not looked at again.
- **One whole round, bots against bots** (`RoundBench.versus`, six survivors): 725 s, five missing at 113, 218, 319, 370 and 655 s, the last one lived until first light. They were at nests, 2 of 4. The seven doors took over six minutes with it hunting. In the first ten minutes 14 chases, 10 s on average, 6 got away. **One round of bots proves nothing, so no number was changed.** To watch when people play: are seven doors too long for six people?
- **Not tested:** `DoorBump` and `SaltHiss` by ear, touch and gamepad, memory with ten people, the map tools after the last changes.

## New mission: doors and nests in any order, then a gate, 26 Dec, evening
Design and all numbers: `plan/our-four/5-the-double.md`. **Not in the shared place yet.** It replaces the two parts in a row and the three open roads.

| Piece | Where |
|---|---|
| The round | `Scenarios/Double`, with `Game/Anywhere` for the places and `Game/Leave` for the ways out |
| Jobs | `Paint` (13 s), `Burn` (12 s), `RoadGate` (21 s: chain, then pushes) in `Shared/Jobs` |
| Gate, chain, gate lamp | `art/source/fair/gate.py`, uploaded as 75633539780539, sorted into `ForgeKit.HollowGate` (19 parts) |
| Brush, can, chain in the hand | `CinemaBuilders/PaintKit` makes `HandBrush`, `PaintCan`, `HandChain` in `WorkKit` |
| Map | `CinemaBuilders/Double`: `Gate1..3`, `GateAt1..3`, `GateLamp1..3`, `Slide1..3` (one road a round lies under rocks), more hiding places and things to push over near the work, five starts for the monster 270 to 310 studs from the survivors and out of their sight |
| Closing films | `Client/Closings/Double`: `Road1..3`, `Out` (first light), `Lost`. 7 s |

**Tested, on one PC:** every job by hand; a blue door stops it, clawing the paint off, a nest tells everybody where it is; the disguise from both sides, also during the closing film; salt on it with and without a borrowed face; all films; the end screen. No script errors.

| Survivors | Work done | Over | Got away |
|---|---|---|---|
| 2 (before the longer jobs) | | 199 s and 211 s | 1 of 2, twice |
| 7 | 147 to 168 s | 260 s and 278 s | 6 of 7, 4 of 7 |

The longest time without anybody near the monster was 39 to 56 s.
Every job at the size of an iPhone 13 in Studio's simulator: circles, bar and words are clear of the buttons.
**Not tested:** real people, a real phone, gamepad, sounds by ear, a whole round with a person as the Skinwalker, `Lost` at the end of a real round, three players after the last change of the numbers.

**Learned**
- **Never let a bot disguise itself in the middle of a chase.** It ran as a slow person all round and never hit anybody. It borrows a face only 30 to 50 studs away and 6 s after a chase, and turns back under 12 or over 65.
- **A film with copies of players must not run while something counts players by `Role`.** One name stood twice on the end screen.
- **A closing film looks different to the monster's own player:** its night eyes and brighter picture burned every face white. `Client/Night` switches them off while a film runs.
- **A shaft of light over an exit burns whoever walks through it** in the film. Take it away first.

### Putting it into a place that has the old map
1. Back up `Maps.Double`. All scripts named in `MESSAGES.md`, 26 Dec, late evening.
2. In Edit: `require(ServerStorage.CinemaBuilders.Forge:Clone()).sort(game:GetObjects("rbxassetid://75633539780539")[1], "HollowGate")`.
3. `require(ServerStorage.CinemaBuilders:Clone().Double)(Vector3.new(22000, 0, 0))`. It builds the whole map again and makes the tools in `WorkKit`. No missing models, no bad places.
4. Every wood pile flickered (bark and split wood in one plane). `Forge` lifts the bark by 0.06 now, so each map heals when it is built again. Seen: 17 piles before, none after.
5. **Don't let MapAudit repair this map by itself** (`A.clean`): five rounds went in circles. Read its list instead. Left on the list and looked through for the fair, yards and gates: lamps on strings that "float", collision blocks inside stalls, chain links in each other, flicker of 0.5 square studs and less on the wheel, latrines and stalls.

## The new finisher, 29 Dec 2026 (Brady: "make the skinwalker kill better"), waits for Brady's opinion on the clip
- **What was weak:** he stood at arm's length, his hands hung over the head without touching it, nothing moved from .5 to 1.4 s, no weight and no blow.
- **Now** (`art/source/skinwalker/kill.py`, clip seconds): .15 both hands shut round the upper arms; .30 to .63 lifted 4 studs to his face; .74 dead still, his neck ticks over at .835 and 1.135; .92 the right hand lets go and rises; 1.34 it shuts over their face; 1.52 torn away, he lets go; 1.745 on their knees; 2.14 over on their side, while he presses the hand on his own face and folds up. `Copy` 2.06 (was 1.85): then the borrowed body stands there. With `PACE` 3.55 s in the game.
- The held one moves by an act of its own (`Caught`), so `kneel` is gone from `Client/Bodies`. The head keeps its own direction whatever the chest does: whoever puts hands on his face has to use `turned` and `own` in `kill.py`.
- **Checked in Blender:** every .03 s against a whole jointed player, on both bodies. Left: hands .47 deep in the arms (the grip), .34 in the head at the tear, their foot .29 and hand .18 in the ground as they topple, his forearm .15 in their hand at 1.47. His own hand at most .07 to .1 in his face.
- **Tools:** `kill_look.py` (`sheet`, `clip`, `scan`), `selfclip.py` with `ONLY=kill`.
- **Run in Roblox, 29 Dec, 05:36 to 05:56 ET** (own copy, version 706's scripts, bots, one PC): in the open from the monster's side, twice next to walls (he turns away or steps back, nobody goes through a wall), on a phone size, and through the caught one's eyes (his face fills the picture, very good). 3.54 s. No script errors in the last run.
- **Found and fixed there:** the caught one stood still the whole time, because an act without a rim made `Bodies.struggle` stop with an error that shows only in the console. His skin was chalk white under lamps: `tint` in `Specs.Double` of `CinemaBuilders/Body`, all five extra looks checked beside a lamp.
- **Disguise turning:** Roblox turns only the Humanoid the camera hangs on, and in disguise that is the borrowed body's. `RotationType` alone did nothing. `turn` in `Client/Eyes` now turns his own root with an `AlignOrientation`. Measured: view and body the same standing and walking sideways, and it is gone again when he turns back.
- **Crowd, one minute measured:** ten people, .7 walking on average, never more than two, 7.6 studs a second, no jumps.
- **Test trap:** with `TestPeace` on, his ability does nothing and says nothing.
- **Still open:** Brady's opinion on the clip, the sound by ear, sizes .9 and 1.1 in Roblox (Blender: at 1.1 the foot goes .54 into the ground), films and opening roll with the new body, a whole bot round, gamepad, two real players. The camera of the kill belongs to the films: at 68 degrees it cuts off his head and the raised hand.

## Not the free look any more (29 Dec 2026, 14:07 ET)
Brady: quindejason's hairless body is the Skinwalker everybody sees, from step 3 on. This one stays: asset 74151800100957, `art/source/double/`, and `ServerStorage/Backup_2026-12-29_DoubleHaired` in the place. What was made for it (kill, own view, disguise, moves) fits the hairless one without a change, because both have the same joints; played 29 Dec. The film never shows the creature, and the case file's picture shows two townspeople, so both stay.
