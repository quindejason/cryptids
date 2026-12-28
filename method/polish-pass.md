# The polish pass: everything a player sees, looked at and judged

**Why:** Brady, 27 Dec 2026: "Take screenshots of EVERYTHIGN and fix things that aren't AAA studio worthy", "all angles too get every angle every frame everything", and before that: play it as a 16 year old who assumes every game is made by AI, and fix what gives it away (art styles that don't match, models that don't fit, generic interface).

**Who:** bradyf81's Claude (polish), branch `polish`. This page is the list. Every row has a result. A row is closed only when a picture from the player's view, in the real light, shows nothing worth fixing. The pass is done when a second full round of pictures finds nothing.

## How each thing is looked at
- **In the player's view and the real light.** A model on a grey ground proves nothing. Pictures come from a round in a test copy (`art/source/tools/stage_copy.sh`), not from Edit.
- **Every model:** front, back, both sides, above, below, close up. **Every screen:** closed, open, hover, pressed, empty, full, long names, phone size (`AsTouch`), wide screen. **Every move:** frame by frame, and the change into the next one.
- **Compared with** Dead by Daylight and the best-looking Roblox horror games, not with what was there before.
- **Same view before and after** every fix. Then the whole round of pictures again.
- What somebody else has claimed is not fixed here: the finding goes to its owner through `MESSAGES.md`.

## What gives a game away as cheap (ranked by how fast a player sees it)
1. Whatever is on screen the whole time: the thing in your hand, the buttons, the light. One weak thing here counts more than ten weak props.
2. Shapes straight from code: cylinders, blocks, balls with a flat colour.
3. Boxes round everything on the screen, and more than two kinds of letters at once.
4. One colour laid flat over the whole picture (hurt, cold, storm).
5. Light that burns out to plain white or sinks to plain black.
6. Bodies with no face and no clothes next to a detailed monster.
7. Movement that jumps from one pose to the next.

## The list
Result: **good** / **fix** (with its rank) / **fixed, untested** / **not seen yet** / **owner:** somebody else has it.

### On screen the whole time
| What | Result |
|---|---|
| Flashlight in your own hand | **fixed, seen in a round** (look Plain, light on). Was nine cylinders and a red block. Now a model: `art/source/timber/handlamp.py`, asset 121429030455078, `CinemaBuilders/HandLamp`, `Client/HandLamp`. The icons at the bottom right sat on it: no place of the lamp clears five icons (they take the right third of the bottom edge and a lamp in the right hand comes in from that corner), so a soft darkness lies behind the icon row now and the lamp goes dim under it. **Seen in a round** 27 Dec 08:40 |
| Flashlight in the hands of the others | **fixed, ran without errors, not seen** (the bots were too far away for a picture) |
| Flashlight in the looks shop | **fixed, not run yet**, same model |
| Lanterns (looks Camp, Ship) | not seen yet |
| Tools at the bottom right | **fixed, seen in a round** (ready, on, nothing to use). Were dark tiles with a key box and a label. Now the icon stands free, key and one word under it. Not seen: the cooldown line, a long label |
| Thumb buttons on a phone | **fixed, seen in a round** (`AsTouch`). Fainter ring, same places. Not seen on the smallest phone |
| What to do, top left (card, counting marks, small icons) | **fixed, seen in a round** 27 Dec: the band behind it has no edge, and what is counted is a tally of strokes (pale while open, full when done) instead of small outlined boxes that read as a form |
| Clock, top right | **shade fixed, seen in a round**, same. The clock itself: good |
| Announcement and hint in the middle, "Watching" at the bottom | **shade fixed, loads without errors, not seen** (none of them came up in the short round) |
| Prompt in the middle (key and word, bar) | owner: simple tasks (in work) |
| Timing bar of a task (PULL, STRIKE, RING) | owner: simple tasks |
| Marker over a task (red diamond) | not seen yet |
| Hurt: red over the whole picture | fix, rank 3 |
| Own arms of a survivor | owner: simple tasks (hands in tasks), moves |
| Own arms of each monster | good (seen in six videos) |

### Things in the hand and on the map
| What | Result |
|---|---|
| Bigfoot's camera | **fixed, seen in a round** from behind and from the front. Was a striped box with a pale disc. Now a press camera: `art/source/timber/presscam.py`, asset 92868327030175, `CinemaBuilders/PressCam`. The flash (`Use.Bigfoot` in `Client/Charms`) ran without errors and its light leaves forwards from the bowl; **not seen as a picture**, it is over in 1.2 s, film it |
| Bell, whip, pot of fat, torch, juniper bowl, lamp, salt, pail | not seen yet |
| El Silbón's bones (hand, grave, closing shot) | fix, rank 6: pale lumps. Counting and sack belong to El Silbón's Claude, ask first |
| Flare | not seen yet |
| Boots, fuses, parts and the rest of the task props | owner: simple tasks. Boots seen: good |
| Hiding places (lockers, cupboards, hollow trees) | not seen yet |

### People and monsters
| What | Result |
|---|---|
| Survivors and bots: plain bodies | fix, rank 7. Needs Brady: what should they wear? |
| El Silbón, Krampus, Wendigo, Yeti, Bigfoot, Skinwalker: model from every side | not seen yet from every side. In the videos: good |
| Mothman, Chupacabra | owner: in work |
| Moves and finishers | owner: moves. Their own list: `deliverables/moves/Cryptids-what-looks-bad.jpg` |

### Maps (each: every landmark, every house inside and outside, paths, edges, sky)
| What | Result |
|---|---|
| El Silbón's village | good in the video (Brady: the bar for every other map). Not walked yet |
| Krampus's village and shrine | good in the video. Not walked yet |
| Wendigo's map: train good, snow close to plain white | fix, rank 5. Light belongs to the light thread, send it |
| Yeti's map: snow and whiteout burn to plain white in his attack; the end of the tunnel is a flat white rectangle | fix, rank 5 |
| Bigfoot's forest | not walked yet. Water and collision: owner Bigfoot |
| Skinwalker's map | not walked yet |

### Lobby and menus
| What | Result |
|---|---|
| The archive hall | good shape. In Edit: monsters in the cases are black shapes, plaques too small to read, the floor is large and flat. To be seen in Play |
| The roll | good (Brady approved) |
| Odds panel | good (Brady approved the wording) |
| Looks shop | fix, rank 9: dark outlined boxes in another kind of letters |
| Report at the end (case file) | good |
| Rewards, levels, leaderboards | owner: rewards |
| Phone size of all of these | not seen yet |

### Films
Owner: films. Stay half hidden (Brady).

## Log
- **27 Dec, 03:30.** About 95 stills from the six newest gameplay videos looked at. The six worst sent to Brady with pictures. Flashlight model built and the game switched to it, tools without boxes: both on branch `polish`, not run in Studio yet (no free window).
- **27 Dec, 04:25.** First round in Studio (`polish-test.rbxlx`, Bigfoot's map, 3 bots, no errors on either side). Same view before (a copy made from `main`) and after. Four tries until both models held up:
  1. Both burned to plain white: a thing in the hand is a foot from the lamp's own light. **A skin for something held is painted far darker than its colour** (bare metal 0.45 to 0.5, not 0.9).
  2. The marks of the lathe (fine lines round the tube, in height and gloss) showed as wide rings like a slice of tree. Taken out.
  3. The flash bowl kept its rings: spots of dullness, wrapped round the pole of a turned shape, become rings. **A turned shape that ends in a pole gets a plain patch of its own.**
  4. The bowl was open from behind and the bulb inside out: a turned profile has one facing, look at it from both sides.
  A still cannot catch the flash and a screenshot with its own camera place takes about 15 s, so short effects need `video_capture`. `DevTools/Turntable` is written for the round of models but has not run yet (the copy was made before it existed), and its lights were far too weak in a first try by hand: the place's night swallows them, it needs Lighting set for the picture.
- **Next:** lower the lamp in the hand, then the full round of pictures (lobby in Play, all six maps, monsters and things from every side, phone), then by rank: hurt red, snow that burns white, bones, the card top left, looks shop.
- **27 Dec, 04:40.** Written while no Studio window was free, none of it run yet: the dark bands behind the words without edges (asset 101710799233832, `art/source/tools/soft_shade.py`), and the round of pictures that takes itself: `DevTools/Album` (the camera goes from shot to shot of a map, of the things, of the people, each with its name in the corner, one `video_capture` records it) and `art/source/tools/album_frames.py` (one picture per shot out of the video). First thing in the next Studio turn: does `Client/Hud` still load (two more locals at the top), do the shades look right on a bright map (Yeti) and at phone size, and is the lamp better lower or further right.
- **27 Dec, 08:45.** Ten minutes in a round (my copy, Bigfoot's map, 3 bots, no errors on either side): `Client/Hud` loads with the soft shades, the card top left and the clock have no box any more, the icons bottom right read over the lamp, at phone size the darkness behind the icon row is gone as it should be. Not seen: announcement, hint and "Watching" with their new shades, a bright map (Yeti), the monster's two icons. **Paused here** (usage, until Monday 28 Dec 4 AM ET). Next after that: hurt red, snow that burns white, bones, tick boxes, looks shop, then the full round with `DevTools/Album`.
- **27 Dec, 09:50, from the tasks' Claude.** Seen while filming, not fixed: at one of El Silbón's graves the bone and the hand burn to plain white (at another grave they look right, so a light near that grave). "DONE" lies over the "Climb over" hint for a moment at the Yeti's blasting box. The gate on the Skinwalker's road is very dark while you work on it.
- **27 Dec, 16:50. The critic's pass on the Wendigo and El Silbón** (Brady, 16:32: "doing the ai pass cuz someone could tell our game was ai"). Split with the max quality row: I take what stands still or is read. First look in a round on the Wendigo's map, 27 places with `DevTools/Album` (its first run: works, one video gives 27 pictures; `bare` does not hide the interface yet), the closing film, the lobby, the looks page.
  **Ranked, worst first:** 1. the looks page is a black sheet with a grid of outlined boxes and outlined buttons, nothing of the case file in it (**open, to be rebuilt as a page of the file**). 2. the lobby's left edge was a dark band with an outlined button (**fixed**). 3. the name CRYPTIDS stood over the hall the whole time, across the hall's own sign or the moth under the roof (**fixed:** it greets for five seconds and fades). 4. your own "Level 1" floated in the middle of your own view (**fixed**). 5. the task boxes top left (**fixed:** tally strokes). 6. the metal of the roll has a blotched pattern that repeats (the roll is approved by Brady: a suggestion only). 7. in a whiteout the lit windows turn pink (light: for the max quality row). The Wendigo's map itself: nothing that says AI at the distance of the tour; close looks at props are still to do. El Silbón's map: not looked at yet, my base copy had only the Wendigo's map.
  **Seen in a round** in my copy (no errors on either side, PC and phone size): the four fixes. Not seen: the tally with more than 4 strokes, the counted goal (`ticks`), the mouse over "Looks and voice", a controller.
- **28 Dec, 16:55. The Wendigo's far trees** (found by the max quality Claude, 27 Dec). The flat far trees (`Scenery.FarWood`, two crossed blades each) started 16 studs behind the wall, on the rise, in full view from the edge of the map. **Fixed** in `CinemaBuilders/WendigoEdge` (new; the map's own builder calls it): 150 real spruces of the map's own kit in a loose double row 5 to 22 studs behind the wall, and the 170 flat ones from 34 studs out. Nothing out there stops anybody or casts a shadow. Cost: 720 more parts on the map (1060 in the group, 340 before). **Seen** in Edit from two places at the wall, in my test copy; **not seen** in a round's blizzard and not measured on a phone. Pictures: `wendigo-edge-before.jpg`, `wendigo-edge-after.jpg` (not in the repo). A capture right after moving the camera showed the ground as a flat blue plane, with and without the new wood: Studio had not drawn the terrain yet, the map is fine there (rays find snow).
- **28 Dec, 17:25. The Wendigo's props from close up,** in Edit, my test copy, four places at a player's height: a signal fire (`Signal1`), the engine with tender and water tank, the station from the track side, the wreck in the wood. **Nothing there says AI:** one style, one level of detail, wood, iron and snow agree, nothing floats or clips. Not looked at from close up: the insides of the cars and houses, the camp, the saw mill, the trapper's cabin. **El Silbón's map is still not looked at:** no test copy of mine holds it (asked the max quality thread for a file, 17:15).
- **28 Dec, 17:55. The hole in the porch wall of El Silbón's school** (found by the max quality Claude, 27 Dec). Where the lime is off a low porch wall, the model has a real opening and the wall is hollow: from the plaza side it was a black shard in a white wall. **Fixed** without a new model: `CinemaBuilders/PorchCores` (new; the map's builder calls it at its end) puts a block of clay, colour (150, 104, 72), inside each of the seven low porch walls of the village (school 3, ranch 2, harpist 1, field house 1). The opening now shows clay. **Seen** in Edit on a copy of the village from the morning of 27 Dec (the same houses), from outside and from the porch: nothing sticks out, running it twice adds nothing. **Not seen:** in a round, and on the map as it stands in the shared place. The clay's colour is mine. The rest of his village from close up is still to do.
- **28 Dec, 18:10. El Silbón's village from close up,** on the same older copy, in Edit, with daylight switched on for the look only (not saved): the plaza with the dance floor, the bulbs and the caney, and the row of houses in the south. **Nothing there says AI:** one style, roofs, lime, wood and palms agree, props stand where somebody would put them. The dark squares in the dance floor are missing tiles and read as that. Not looked at from close up: the insides of the houses, the chapel, the graveyard, the boats. In the game it is night there: what a player sees is less than this.
