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
