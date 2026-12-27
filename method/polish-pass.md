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
| Flashlight in your own hand | **fixed, untested.** Was nine cylinders and a red block. Now a model: `art/source/timber/handlamp.py`, `CinemaBuilders/HandLamp`, `Client/HandLamp`. Waits for the upload and a round |
| Flashlight in the hands of the others | **fixed, untested**, same model |
| Flashlight in the looks shop | **fixed, untested**, same model |
| Lanterns (looks Camp, Ship) | not seen yet |
| Tools at the bottom right | **fixed, untested.** Were dark tiles with a key box and a label. Now the icon stands free, key and one word under it |
| Thumb buttons on a phone | **fixed, untested.** Fainter ring, same places |
| What to do, top left (card, tick boxes, small icons) | fix, rank 8: boxes too small to read, three kinds of letters |
| Clock, top right | not seen yet |
| Prompt in the middle (key and word, bar) | owner: simple tasks (in work) |
| Timing bar of a task (PULL, STRIKE, RING) | owner: simple tasks |
| Marker over a task (red diamond) | not seen yet |
| Hurt: red over the whole picture | fix, rank 3 |
| Own arms of a survivor | owner: simple tasks (hands in tasks), moves |
| Own arms of each monster | good (seen in six videos) |

### Things in the hand and on the map
| What | Result |
|---|---|
| Bigfoot's camera | fix, rank 4: a grey box with a white ball |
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
