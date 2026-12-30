# A film as a video, for ads

How the El Silbón and Wendigo videos of 2026-12-25 were made. Widescreen 1920 x 1080 and vertical 1080 x 1920, 30 frames a second, with the game's own sound.

1. **Record in Studio** with `video_capture`. One recording ends after 30 seconds, so a film needs two to four. It records the game's sound too.
2. **Picture size.** Make the Studio window so big that the game picture is 1600 x 912. At 2079 x 1147 the recording drops to about 22 frames a second, at 1600 x 912 it holds 25 to 30. Never minimize the window, it draws grey then.
3. **Join only in the black between two shots.** Rain and snow fall differently in every run, so a join inside a shot jumps. Start each recording about two seconds before the black. A recording begins one to two seconds after the call.
4. **Off the screen:** the skip button, the dev menu, the hud, the calls, the mouse. The player's own avatar plays the first extra in a film. For an ad, set `State.MonsterUserId` on the client to the player, then everyone wears the clothes of the time.
5. **Vertical is not a crop.** Lay the camera on its side (`CFrame * Angles(0, 0, -pi/2)`), so the long side of the picture stands up, and turn the video a quarter to the right afterwards. Then the whole 1600 points are used. Per film a small table says where the camera looks at each second and how far it zooms out, so the monster and the action stay in the frame. Captions and the title turn with it, 1.85 times the size, two short lines, above the buttons Instagram puts over the bottom.
6. **Cut:** `film_dark.py` prints how bright each frame is, that shows the exact black frame of every cut. `film_video.py` joins the pieces, turns the vertical ones, blends the sound over ten frames and fades out at the end. Both run in Blender without a window, how is written in their first lines.
7. **Check** stills from every shot and the loudness of every second before anybody gets it. The place caption and the title card must both be there in full.

## Gameplay videos, for looking at a monster on a phone
Made for Brady on 26 Dec 2026: 45 to 60 seconds per monster, both sides, a caption over each part.
1. Studio window 1900 x 1130, playtest, `DevTools/RoundBench` on the server, `DevTools/Reel` as a clone in ReplicatedStorage.
2. `Reel.hunt` plays the monster and `Reel.run` a survivor who flees and looks back. `Hand.ask("victim", distance)` puts somebody in front of the monster, `Hand.ask("monster", CFrame, distance, false)` puts it behind you. With `TestPeace` on it can't walk or use its ability.
3. Record at most 27 seconds at a time. Look at a sheet of small stills before the next take, it shows faults no test finds: a third-person view, a white shirt, a beam in a doorway.
4. Cut with `art/source/tools/reel_video.py` (Blender, 1280 x 644, 2200 kbit, under 20 MB).
5. Say what is a bot, and give two or three things to judge.
6. **Markers over the world are missing in every recording and screenshot.** `Reel.marks(true)` draws a copy of them.
7. **Give the video the shape of the recording** (2400 x 1120 becomes 1260 x 588). In another shape `reel_video.py` cuts the sides off, and with them the clock and the tasks.

## Gameplay videos for TikTok that look like somebody's own recording
Brady, 27 Dec 2026: "record fake gameplay that LOOKS real that shows the cool aspects of one of the monsters that we can use for tik toks", and "Make videos from monster perspective too". Played by a program with bots, so never write that it is a real match, and use made-up names only (Kit is you, Juno, Theo, Milo).
1. **A copy to film in:** `art/source/tools/stage_copy.sh source.rbxlx Monster out.rbxlx`. The draw always picks this monster, and bots do what they are told. Never the shared place.
2. **Directing:** `DevTools/Handheld` moves the view like a hand on a mouse (a flick, a little too far, a correction) and walks like W, A, S and D. `DevTools/Scenes` has one function per video, second by second. `S.start("ElSilbon", 5)` is the survivor, `S.start("ElSilbon", 5, "Cryptid")` the monster. How a take goes is in the first lines of `Scenes`.
3. **Tall picture:** `M.tall` lays camera and interface on their side, `film_video.py` with `vertical` turns the video back. For the monster's own arms set `workspace.Shape = 0.58`.
4. **One story per video, 20 to 30 seconds:** the danger or the joke in the first two seconds, one rule of the monster, a strong last picture. Words in the first four seconds, in the upper third. TikTok covers the lowest fifth, the right edge and the top strip.
5. **The game goes on by its own rules:** whistle, storm and waits run on the server's clock, so a take starts at a fixed second of them (`S.Clock`).
6. **Look before you cut:** `video_sheet.py` puts a picture for every 0.8 seconds on one sheet and prints the loudness. Look at the finished video the same way, from start to end.
7. **Learned:** a kill in a narrow alley gives a messy kill camera, move it into the open. Set the next `look` while the kill is still running, or the view stays on the ground. Bots in the clothes of 1960 look like bots, dress them (`dress`), with darker skin tones, light ones burn white in a flashlight. Names in announcements come from the server: `bid name "=Juno"`.
8. **Files:** 1080 x 1920, one with words, one clean, each under 20 MB to send (about 5 Mbit at 28 seconds).

## The Instagram reel, 28 Dec 2026
quindejason: "make it cool", "emphasize that its a horror and multiplayer game to play with friends". 31 seconds, 1080 x 1920: second version. **The first one opened and closed with a made-up group chat: "get rid of this corny ahh intro and outro shit is supposed to be scary".** Now only pictures of the game: a dark wood, the lamp fails three times and he is closer each time, silence, he is in your face. Then roll, both sides of a chase, a catch. The title hangs over his black shape, the lamp comes on, he jumps. Overview: `art/reel-ad/overview.jpg`. He hasn't said yet what he thinks of this one.
- **Make it again:** `art/source/reel-ad/reel_ad.py REC OUT`. The cut, the words and the chat are tables at the top. About a minute. The six recordings are not in the repo (40 MB each).
- **Recorded in the shared place, in a playtest, nothing changed:** `FilmRecord.upright(true)` for the roll, `Handheld.tall(true)` with `Reel.hunt` and `Reel.run` for the hunts. The Studio picture was only 1076 x 589 points and the recording still came out 1920 x 1040.
- **Best trick:** `H.ask("monster", behind me, 22 to 26, false)` 1.5 s after `Reel.run` starts, with `back = 4`: looking back shows him right behind you.
- **Bots play everybody,** so don't call it a real match. Sound was measured, not heard.
- **The dark shot:** a round with peace on, level ground in the wood with 38 free studs ahead and no lamp near. All screens off. On the client only, during the playtest: `Lighting.ExposureCompensation` -0.25 and a `ColorCorrectionEffect` (contrast .12, saturation -.35). Lamp off, `H.ask("monster", CFrame.lookAlong(eye, d), studs, true)` with 27, 17, 9.5, 5.5 and 4, look at his face, lamp on.
- **Old body in every local copy:** in the first cut the sack was missing in the kill and in his own view (Brady saw it). The local El Silbón copies made from `.rbxlx` files still had the body from before 27 Dec, without the bones that open the sack; the live game has the right one. In a copy, in Edit, before filming or testing him: `require(game.ServerStorage.CinemaBuilders.NewSack:Clone())(70641648399503)`. It is right when `UpperTorso` holds 24 bones, `RimA0` among them.
- **Learned:** -1.25 was so dark that only the snow showed. The scream is loud because half a second before it there is nothing at all.

## Ten more reels, 28 Dec 2026
quindejason: "make 10 more videos and include el silbon and skinwalker". 10 to 18 seconds each, one idea each: three El Silbón, five Skinwalker, one Wendigo, one with all three. Overview: `art/reel-ad/ten.jpg`. He hasn't said yet what he thinks.
- **Make them again:** `art/source/reel-ad/ten.py REC OUT all` (or names, `check` for stills). The table `REELS` holds pictures, words and sounds. Three and a half minutes together.
- **Own camera in a playtest:** a render step after `Last` + 50 sets `CFrame` and lays it on its side, a lamp of its own hangs under it. Monster and townspeople are put in place by a RemoteFunction made on the server, anchored. `View.away = 1` shows your own disguised body, `MonsterHands` have to be hidden by hand.
- **The Skinwalker needs peace off** to fold and to burst out, and rounds end by themselves then: turn it off as late as possible. With `View.away` set the attack key does nothing, send `Action:FireServer("Attack", false)`.
- **Get your character anew after every round,** old ones linger in functions and nothing works any more.
- **Sounds:** the monsters' own, played alone in a playtest and recorded, crickets taken out by `clean()`.
- **The whistle reel says "if it sounds close, he is far away".** True, and it stays true (Brady, 28 Dec 2026).

## Ten kinds of video, 28 Dec 2026
quindejason on the ten above: "make them all different and of the highest quality". They shared shots, letters and ending. Now each is its own kind: a home movie of 1962, a lineup with a countdown, a camcorder tape, a split screen, photos on a table, one long take with candles, a dark one for headphones, security cameras, a trail camera, a trailer. Overview: `art/reel-ad/styles.jpg`. He hasn't said yet what he thinks.
- **Make them again:** `art/source/reel-ad/styles.py REC OUT all` or a name. One function for each. Ten minutes for all.
- **To film:** `stage_server.luau` and `stage_client.luau` in the same folder, pasted into a running playtest. `A.cam`, `A.ask("mon" | "bot" | "walk", ...)`, `A.become` (the Skinwalker's disguise), `A.find` (a free place on the map).
- **Best shots:** the candle path in the graveyard of El Silbón's map (eye 10010, 5, -74), where every candle goes out as he passes it. The Wendigo behind somebody's head in the light of a trail camera.
- **What makes them different:** its own place, camera, letters, sound and last picture for each. No shot is used in two of them, except in the trailer and the last photo of the trail camera.
- **Headphones** has the same whistle rule, which stays.

## The video for the game's page, 30 Dec 2026
Brady, 03:14 ET: the roll lands on El Silbón; he counts, somebody moves and he sees them through the wall beside him, a chase starts; the player's eyes: a flare at him, over a low wall, away; his eyes: right behind them, the chilling whistle, the sack, until it is back over his shoulder. "DONT SHOW ANYTHIGN SAYING BOT", "neither one of them should move like a bot", 4 to 6 seconds a clip.
- **State, 30 Dec 13:10 ET: second cut, 26.8 s, 1920 x 1080. Brady said yes and it was uploaded at 13:17 ET:** it is under review by Roblox (up to 48 hours). The new description is on the page (`method/PUBLISHING.md`). The film lies on the PC in `cryptids-pagevideo/` (`cryptids-page-video.mp4`, `cut.sh`, `rec/`).
- **Roblox's rules** (create.roblox.com, Thumbnails, read 30 Dec): own video, free, 3 uploads a month, a rejected one counts. At most 30 seconds (help page). 16:9, 1920 x 1080 as for pictures, no size is given for videos. Every video is reviewed. No voice-over or narration, so the roll without the narrator (`FilmRecord`, `R.clean(true)`). Real gameplay, no better graphics than in the game, no advertising words. Their list for thumbnails also names violent contact and horrifying characters, so the ending may be turned down. Creator Dashboard > the game > Configurations > Places > the place > Videos. It comes first on the page, before the pictures.
- **Copy to film in:** from the live version, `EXTRA=art/source/page-video/patch.py art/source/tools/stage_copy.sh SOURCE.rbxlx ElSilbon OUT.rbxlx`. The patch takes the name "Bot" away, lets a directed bot sprint by the real rules and gives the film script the jump key.
- **Directing:** `DevTools/PageVideo`, how in its first lines. `P.Spots` and the times are those of the finished takes. count = the house beside the road, flare = past the chapel and over YardWallLow at z -55, sack = the road along the houses towards the plaza.
- **Learned:** a take that starts more than 9 studs behind the victim misses with the sack; a flare from more than 26 studs says "The flare missed"; the server only walks a staged Cryptid when it owns his body; `R.clean(true)` did not silence the narrator of the roll, now it does. The card before the roll shows the account's real name, so the cut begins with the first tube.
- **Order:** count and sack in one round as the Cryptid, flare in one as a survivor, the roll last (`FilmRecord` hides the hud for good). Check for the account's own name on the screen.
- **Cut:** the whole roll (8.65 s), count 5.7, flare 4.4, sack 8. Straight cuts, only the loudness of the clips brought together, nothing added.

## The second, longer page video and one for TikTok (Brady, 30 Dec 2026, 15:21 ET) - IN WORK
Brady: *"make the vid longer ... show more chasing from the monsters perspective in the counting clip, in the playeds perspective show them vaulting running inside and then hiding, and them watching monster walk past their hiding spot, and then cut to the monster hearing the player get out of their hiding spot behind them and turning around and chasing the player ..., during this chase el silbon user chilling whistle and kills him"*. On the sound: *"the whistle from el silbon being chosen cuts abruptly into the whistle in the chasing clip"*. All of it today. The old rules stay: nothing that says bot, nobody moves like one.
- **Results:** page, wide, at most 30 s, the roll cut short. TikTok, tall, 45 to 60 s, starts in the chase. The same wide and clean, for editing. Game sound only. **Nothing goes to Roblox before Brady's yes** (2 uploads left until 29 Jan 2027).
- **Copy:** `EXTRA=art/source/page-video/patch.py stage_copy.sh SOURCE ElSilbon OUT` with the scripts of `main` (version 786), then his new body (`NewSack`, see above). Tool: `DevTools/PageVideo`.
- **Takes** (`P.go`): `spot` = he counts, sees her behind the wall, chases her down the road. `hide` (start as Survivor) = over the fence x -8, through the back window of the house at x 5..24 / z 70..88, into the closet `Hide5`, he comes in by the front door, stands before it, goes. `hear` = he walks east along the road, the closet creaks, she runs out by the front door and west, he turns, whistle, sack. Let 30 s pass between two whistles. `P.M.tall(true)` = the same lying on its side, for TikTok (turn the video a quarter).
- **Page, planned:** roll 4.5 s, `spot` 7.5, `hide` 9, `hear` 9.
- **Sound:** the roll's whistle fades out over the cut, `spot` has none, the next one is the attack in `hear`.
- **State:** the takes are written from the floor plan, not played yet. The roll is kept from the first video.

**State, 30 Dec 2026, 17:05 ET: filmed, cut, shown to Brady. Nothing uploaded, waits for a yes in the video thread.**
- Files on the PC, `cryptids-pagevideo/`: `page2.mp4` (30.0 s, full quality), `cryptids-page-video-new.mp4` (the same under 10 MB, for the upload), `tiktok.mp4` (33 s, upright), `clean.mp4` (45 s, wide). Takes in `rec/`, cut with `cut2.sh`.
- After the yes: dashboard, remove the first video, upload `cryptids-page-video-new.mp4`, keep the tab in front until it says uploaded (`method/PUBLISHING.md`). The review starts anew, 1 of 3 uploads is left then.
- The cut of the page video, file and seconds: roll2 7.3-11.4 (whistle fades 1.5 s, the name has to be seen), spot1 6.35-13.2, hide5 2.75-6.9 and 8.1-11.5, hear8 9.6-21.0.
- The takes in `DevTools/PageVideo` hold the values that worked. After writing them into the file they were checked with the Luau check only, not played again.
- Learned: a copy made from somebody else's test copy brings their test scripts along (`ServerScriptService.T2` had switched the bots' minds off, they ran backwards). Look into ServerScriptService and StarterPlayerScripts first, and clear every `Test...` attribute on `Game`.
- The whistle in `hear` hits by the luck of the hand. Film it in a loop and stop at the first clean catch; give it 22 s between two tries.
- Upright: `P.M.tall(true, { hud = 0.86, words = 1.35 })` after `P.start`, turn the recording a quarter afterwards (`transpose=1`).

**Not approved yet: Brady's changes, 30 Dec 2026, 17:03 ET. In work.** "At the end of the first scene the player js stops … for the start of the vid show El Silbón starting his counting ability, then the chase lasting around 7S and then before the survivor is about to vault it cuts to the survivor perspective and continues from there, no weird cuts or stops that show it's bot gameplay."
1. The roll stays, Brady 17:04 ET: "the roulette is one of the most important parts". Page video (30 s): starts halfway through it, every clip as short as needed. TikTok and wide (up to 60 s): most of it, landing on El Silbón. Then his count from the first moment of the ability.
2. One chase of about 7 s in his view, nobody ever stops. The runner's path goes on well past the cut.
3. The cut to her view is just before the fence at x -8, z 100: same place, direction, speed and distance. So his chase has to END where the take `hide` begins: out of the house of the count by the front door (-69.5, 64), round its west side (x about -79), then east along the back lane (z 95 to 100) to the fence. In `hide` she starts at a sprint and he at the distance he had in the last frame of his take.
4. The rest as it was: in by the window, the closet, he comes and goes, then `hear`.
5. Look at every cut and at the last second of every scene frame by frame. The same for the upright and the wide one.
Not a second is spare: page video 30 s = count and chase 11, her view 9, `hear` with the kill 10.

**State, 30 Dec 2026, 17:25 ET: filmed again and cut, posted in the video thread. Nothing uploaded, waits for Brady's yes.** Everything is on the PC in `cryptids-pagevideo/`.
- `cryptids-page-video-v3.mp4` (29.97 s, 9.4 MB, this is the one to upload), `cryptids-tiktok-v3.mp4` (38 s, upright), `cryptids-widescreen-v3.mp4` (38 s). Full quality: `page3`, `tiktok2`, `clean2`. Older ones with `-new`, `-long` and `cryptids-tiktok.mp4` are turned down.
- After the yes: as written above (remove the first video, upload, keep the tab in front, 1 of 3 uploads left then).
- Page, file and seconds: roll2 6.55-10.55, run3 2.55-12.0, her6 3.05-11.95, hear8 10.85-20.95, then all of it 8.5 % faster to fit 30 s. TikTok: rollT1 1.9-9.4, runT2 2.3-11.9, herT2 3.05-12.05, hearT1 8.3-20.08. Wide: roll2 3.65-11.4, run3 2.3-12.0, her6 3.05-12.05, hear8 9.3-20.85.
- One chase from two views: both takes run along the same line, the cut is where she is at x -25, about 1 s before the fence, so she never stops in the picture.
- Learned: a new closet refuses "so soon" after the last time, take a new round for it (`P.start`). Under a porch `put` sets him on the roof. Whoever sees her go in makes the game say FOUND.
- The final values are written into `DevTools/PageVideo` afterwards and only went through the Luau check, they were filmed with the same values typed in by hand.

**30 Dec 2026, 17:50 ET: Brady: "Video looks good."** The page video (`cryptids-page-video-v3.mp4`, without a voice) may go up. Not uploaded yet: Chrome on the PC is signed in to a Roblox account without rights to the game, Brady was asked to switch it. Then: `method/PUBLISHING.md`, "The video".
- TikTok got the narrator (`cryptids-tiktok-v4.mp4`, 37 s): "Who's hunting you ... tonight?" out of `deliverables/cryptids-outro/outro-narrator-line.wav`, the first 2.95 s (after that he says "a Roblox experience"), from 1.15 s on, the roll at 40 % meanwhile, over before the name comes.

**30 Dec 2026, 18:05 ET: the page video is up, Brady put it there himself** ("I put it on the page", 18:04 ET; which file wasn't checked on the page). That leaves 1 of 3 uploads until 29 Jan 2027. Don't upload it again.
- TikTok is now `cryptids-tiktok-v5.mp4` (38.5 s), v4 is wrong: Brady heard two voices. The upright roll (`rollT1`) had the game's narrator in it already, `R.clean(true)` had not silenced him in that recording, and the outro line lay on top. v5 has only his lines from the game ("One of these monsters has escaped. Let's see who takes you tonight." and the name), from rollT1 1.5 on, so that the first word is whole.
- Before a voice is added, compare the recording with `deliverables/Cryptids-Narrator-Roll-El-Silbon.wav` (cross-correlation: 0.7 to 0.9 when he is in it, under 0.1 when not). `roll2`, and with it the page video, has no voice.

## TikToks in the format "one creepy rule" (Brady, 30 Dec 2026, 18:30 ET: his example video, "Not the exact thing ... similar style and general format")
The format, 19 s: a rule as the hook, one short white caption at the top per shot (Bahnschrift Bold Condensed, 98 px, shadow), players from outside, then the monster's own view, he gets one, black, name of the game and ROBLOX. No interface in the picture, nothing of theirs.
- **El Silbon: done** (`cryptids-tiktok-silbon-rules-v3.mp4`), from footage we had: `art/source/page-video/rules_tiktok.sh`. His whistle alone: `Cryptids-El-Silbon-FULL-sound-only.wav`, 15.4 to 19.0 s. Narrator of the title: `outro-narrator-line.wav`, first 2.95 s.
- Interface has to be off while filming, not painted out afterwards: that cost the most time (crop 672x1194 at (224, 300) of a turned take, crosshair at (567, 1123), 60x32).

### Next: one about the whole game. ONLY NEW CLIPS, and only when the next version is ready or live
Brady, 18:41 ET: "i think it needs to be liek the whole game so its like, every match a new monster is picked, and a new person to hunt their friends". 18:43: "Make sure for the new tik tok u take new clips, and only do it after all major changes r ready bff or publish". So: copies of that version (new light, sign of the ability), nothing old. The coordinator says when. The old copy `pv4.rbxlx` is no use for it.

All upright (`P.M.tall(true)`), every ScreenGui off (`H.watch(true)` does it), today's players (`dress`), no "Bot" in any name.
| s | shot | map, camera | caption |
|---|---|---|---|
| 0 - 2.9 | four friends stand together and talk, one steps forward | lobby, knee height, 10 studs in front, slow push in | One of your friends is about to hunt you. |
| 2.9 - 6.2 | the roulette, from the middle to the landing, the name for half a second | Cinema/Reel, `R.clean(true)`; check that the narrator is really silent, or keep only him | Every match, a new monster is picked. |
| 6.2 - 9.0 | hands of the monster it landed on, three friends run away in front | El Silbon, village street, his own view, moving | And a different friend becomes it. |
| 9.0 - 13.0 | four cuts of 1 s: Krampus throws the chain, Wendigo rushes out of the snowstorm, Yeti breaks out of the snow, Skinwalker turns its head | each on its own map, survivor's height, it comes towards the camera. Not Bigfoot (out of the draw on 30 Dec) | You never know who's coming. |
| 13.0 - 15.8 | closet from inside, it walks past, stops, tears the door open | the monster of shot 3 | none |
| 15.8 - 19 | black, name, ROBLOX, narrator | title of `rules_tiktok.sh` | |

Sound: only the game, one whistle, one voice at a time. To check before it is cut: "a different friend": whether the draw keeps the last hunter out (Game/Round); otherwise "one of your friends".
One window after the other: lobby, roll, El Silbon and closet in one copy, then one copy each for the four short cuts, about 10 minutes each.
