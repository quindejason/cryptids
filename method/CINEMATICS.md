# Cinematics: the reel, the opening, the reveal and the endings

Brady wants both Claudes to build these the same way, from [this reference video](https://www.tiktok.com/@nullnuclearbr/video/7712187195389431073) (94 seconds, upright). The plan is in `../plan/originals/START-HERE.md`. **Where the video and the written plan differ, follow the written plan.**

bradyf81's Claude went through the picture frame by frame and measured cuts and loudness on 23 Dec 2026. It can't hear, so notes on sound cover loudness only.

**We copy the rhythm and the grammar, never the content:** no Krampus, no names, no story, no lettering, no sounds from the video. Its people are cartoons. Ours are realistic.

## What the video does
| Seconds | On screen |
|---|---|
| 0–3.0 | A row of lit glass tubes slides left past a fixed thin gold line, one creature in each. About four pass per second, slowing to two. Some tubes are dark, with only glowing eyes. Red room, red title on top, white floor light. |
| 3.0 | The winner reaches the line, and the row is almost stopped |
| 3.0–4.3 | It creeps **past** the winner. The next tube is dark with red eyes and seems about to win. |
| 4.3–4.5 | It snaps **back** to the winner |
| 4.7 | One white flash |
| 4.9–6.6 | The winner fills the frame, lit from above, with its name in huge letters, half white and half red |
| 6.7 | Hard cut to a wide, quiet, blue landscape with one warm window. Date, then a clock with the time. |
| 7–30 | Ordinary life in a warm room, then one detail that is wrong |
| 37–45 | A rules card builds up at the top, one line as each rule is spoken |
| 46–77 | A rule is broken and the light turns cold. Sounds outside. A familiar voice that shouldn't be there. |
| 78–88 | **False dawn:** the window glows gold and all seems safe, until the clock says five |
| 88.6 | The glow was never the sun. Hard cut to the face filling the window. |
| 89–92 | Quiet proof: only two pairs of shoes left |
| 92.6–94 | One white flash, everything red, the creature in the doorway. It ends there. |

**Measured**
- After the reel there are roughly 70 changes of picture in 87 seconds: about **one a second**, and none held longer than about 3.
- Captions are **two to four words at a time**, bold white capitals, about 70% of the way down. Only the threatening word is red.
- Loudness stays level throughout. The reveal is the loudest moment, and the face at the window and the final hit come next. The scares are only a little louder than the voice: **they work by surprise, not volume.**
- Warm light means safe, blue means outside, red means it has you.

## Rules for all our cinematics
1. **One clock.** Work out every frame from the server's time, so all players see the same thing. No chains of waits.
2. **Every shot has one event.** If nothing happens in it, cut it.
3. **Hard cuts between shots.** Slow moves inside them. No drifting fly-overs.
4. **One strong light per shot.** Warm for safe, cold for outside. Keep red for the lock, danger and death.
5. **Voice, caption and picture say the same thing at the same moment.** The key word is red.
6. **Go quiet before a scare,** then land the sound's loudest moment on the exact frame with `Sounds.hit`.
7. **The whole screen, no black bars, no HUD** (Brady, 24 Dec 2026). Everything important sits in the middle, so it works on a phone held either way.
8. **Actors and camera paths come from Blender.** Studio does the light, fog, sound and text.
9. **Comfort:** one flash at a time and never closer than 0.34 s. Reduced motion swaps slides and flashes for stills and fades, with the same length and information. Captions always available.
10. **Load everything first.** If something is missing, show a still picture instead of an empty shot.

## 1. The reel (9.6 seconds, then cut)
The exact timing table and curve are in `../plan/originals/START-HERE.md`, under "Signature sequence". It is slower than the video on purpose. Build the curve from that table. These four moments decide whether it works:

| Moment | Plan | Video | Must feel like |
|---|---|---|---|
| Slowing onto the winner | 2.55–4.55 s | by 3.0 s | "That's the one" |
| Creeping past it | 4.55–6.30 s, 0.72 of a bay | 3.0–4.3 s | "Oh no, it's the next one" |
| Snap back and latch | 6.30–6.58 s | about 0.2 s | A punch |
| Dead still, side bays black, face lit | 6.85–8.65 s | 4.9–6.6 s | The reveal |

**As built, with Brady's notes of 24 Dec 2026:** the bays run until 4.55 s, creep past, and latch at 6.58 s. **Then nothing moves until 8.0 s.** One flash, half a second of zoom, and the name alone in huge letters while the narrator calls it. Cut to black at 11.2 s. Every body is a black shape in front of a lit pane, and only the winner gets light on it, with the flash. No claw mark, no place and year in the picture. The numbers are at the top of `Cinema/Reel`.

- **Look:** heavy glass and steel bays in the archive's stone cellar, cold light from above, condensation, a wet floor. Three bays on a wide screen, one and two halves on a tall one. A thin gold line in the middle that never moves.
- **Some bays are dark, with only eyes.** Put one next to the winner, so the false stop is the scariest bay.
- **Sound:** one tick each time a bay crosses the line, the motor dying, only air, then one heavy latch.
- **Name card:** creature name large, place and year small. **Never the player's name.** Only the chosen player is told, privately.
- **The cut out:** its call becomes a sound in the map. Bigfoot's latch becomes a camper engine failing to start.
- Only show creatures that are finished. Others are sealed bays with no name.

**This replaces the corridor roll.** quindejason asked for that one to be frightening, so carry over what worked: the dark, the eyes, the silence before the face. Keep `Client/Roll` as a saved original, and ask quindejason before switching.

## 2. The opening (16 to 22 seconds)
Four beats, always in this order. Use **8 to 11 shots of 1.5 to 2.5 seconds**: slower than the video, because players need to learn where they are.

| Beat | Length | Shows |
|---|---|---|
| Where | 3 s | Black with sound only, then a wide landmark. Place, month and year. |
| Who you are | 5 s | Ordinary work, interrupted. Warm light. |
| What's wrong | 5 s | A close-up of one unsettling thing. Light turns cold. |
| What to do | 6 s | The goal, a noise that answers, and a last shot looking at the first objective |

- **Voice:** calm, quiet, says "you". **35 to 45 words in total.** It never explains the monster.
- **Never show the creature, its spawn or the player who is it.** A sound, a shadow or damage is enough. The old plan to end on the new model is replaced by this.
- **Card:** at the end, two or three short rules or goals, added one at a time as they are spoken. Players can open it again during the hunt.
- The creature's player sees the same film, then their own controls in the last shot.
- The last frame matches the survivor's first view, so play starts without a jump.
- The Bigfoot script, with times and voice lines, is in `../plan/originals/CASEBOOK.md`. Build it first and match the others to it.

## 3. The kill
See [CREATURES.md](CREATURES.md). Two seconds, one idea, black before contact.

## 4. The ending (8 seconds, then results)
| Seconds | Shows |
|---|---|
| 0–2 | What really happened: who got out, or an empty place |
| 2–5 | **The false dawn idea:** a moment that looks safe, in the light and sound of that case |
| 5–6.5 | One detail that says it isn't over: one coat too many, a light going out, a print on the inside |
| 6.5–8 | Black, then the player who was the creature is named |

- **When the monster wins it stays in the picture from the first frame to the results** (Brady, 29 Dec 2026). The six scenes and what went wrong with them: `method/builds/endings.md`.
- **An opening film ends with how you get out, both ways named** (Brady, 29 Dec 2026: "it should say lik eget out with the rope bridge or the truck").
- One ending each for: everyone escaped, some escaped, nobody escaped, and time ran out. Same places and cameras, different details.
- Use real numbers and names from the round. Never show someone alive who died.
- A new last detail for each case. Don't repeat the window face from the video.

## How it is built
- **Data, not code:** each film is a list of shots: start time, camera path, actors and clip, light set-up, caption words with times, sounds with times. One player module runs every film. This grows out of `Shots` in `Shared/Config` and `Client/Story`.
- **In Blender:** block out the set at real size, animate actors and camera together, then export both. A low-quality video from Blender is enough to agree on the timing before any detail work.
- **Voice:** who records or generates it isn't decided. Until then, build with captions timed as if spoken, at about 2.3 words a second.

## Done when
- [ ] Key frames set side by side with the reference frames at the same moments
- [ ] Watched at normal speed with sound off, and the story still makes sense
- [ ] Two players see the lock on the same frame
- [ ] Reduced motion, captions, a phone upright and sideways, and a slow connection all checked
- [ ] A person listened to the mix, because Claude can't
- [ ] Every sound and picture is ours or licensed, and logged in `builds/`
