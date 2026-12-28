# Picture check: the Wendigo and El Silbón

Brady, 27 Dec 2026: "I think u should do as much frame by frame screenshot checking and fixing as u can before usage runs out, going from high to low priority."
**Rule: nothing is called checked unless it stands in this list.** "Looked at" = recorded in a playtest in Studio and looked at frame by frame (contact sheet with
`art/source/tools/video_sheet.py`, large with `video_close.py`). Bots only, PC picture, no real players.

| What | Looked at | Found and fixed | Seen, left as it is | Not looked at |
|---|---|---|---|---|
| El Silbón: counting, own view | 27 Dec, in maize and at the lagoon | the bones stood on end and looked like potatoes: they lie across each other; maize right before his eyes thins out | | among reeds after the change |
| El Silbón: swing, own view | 27 Dec, in the open and at 7 places: banana leaves, bank up and down, chapel, two trunks, palm | trunks and ground close to a monster were black: a faint light at its own eyes (`Client/Night`, NightNear; all six monsters, looked at with these two) | leaves fill the view when he stands inside a banana plant | the swing at props after the light |
| El Silbón: swing, from outside | 27 Dec, in the open | | | next to props, walls, slopes |
| El Silbón: finisher, own view | 27 Dec | the camera flew through the hollow sack on its way back | | at a wall, on a slope |
| El Silbón: caught, victim's view | 27 Dec, on the plaza | | about 2 s of black inside the sack before the words | elsewhere |
| Wendigo: swing, finisher, own view and outside | 27 Dec, in the open | the mark of the last blow hung on his own back | he stands in the body afterwards | from outside next to props, walls, slopes |
| Wendigo: swing at things, own view | 27 Dec, 8 places: bank up and down, wall, fir, logs, snowy rock, hollow trunk | | right against a wall or rock his hands are inside it and the wall fills the picture | |
| Wendigo: the stolen voice, own view | 27 Dec | | | from outside |
| Wendigo: caught, victim's view | 27 Dec, at the caboose | snow caps on the rope posts were open from below; the lower jaw came off the skull when it opened (`Moves/Wendigo`, jaw) | | elsewhere |
| Attacks at walls, banks, wood, a drift | numbers only (no lift, no passing through) | see CHANGELOG 27 Dec 19:42 | | pictures |
| El Silbón's opening film | 27 Dec, a picture about every second of the recording from version 529, 20 of them large | | | every frame; the sound |
| The Wendigo's opening film | 27 Dec, a picture every 1.3 s of the recording from version 529, 20 of them large; the digging again every 0.4 s | the digger's hat went through the old woman's face as it came free (`Films/Wendigo`, dig); the last shot: CHANGELOG 27 Dec | | every frame; the sound |
| El Silbón's ending "Out" | 27 Dec, 0.4 s apart | rebuilt (Brady: "it's not cinematic enough like he js pops and disppears"), see below | | the sound; at the end of a whole round |
| The Wendigo's endings | 27 Dec: train, cart, "Lost", 0.7 s apart | train: see CHANGELOG 27 Dec ; the cart: riders stood inside each other and the rails ran into the hill at the edge of the map: seen from ahead now, one rider on each side of the deck | the pumping is only a rocking of the whole body | the sound; at the end of a whole round |
| El Silbón's "Lost" | 27 Dec, about 1 s apart | the bone on the step lay in the dark; he was gone long before the end: he stands at the door for 2.4 s first | | the sound; at the end of a whole round |
| Wendigo tasks: dig out, signal fire | 27 Dec, own view and outside, about 1 s apart | | nothing. No digging hand in your own view is on purpose: Brady wanted tasks simple, with your view free (27 Dec, `Client/Work` line 2, `method/hands-on-tasks.md`). Don't add one | |
| Wendigo task: pump the handcar | 27 Dec, own view and outside, 0.4 s and 0.15 s apart, and the cart ending, 0.15 s apart | the lever stood still: it is a model of its own now and rocks with every stroke, in the task and in the ending (version 554) | in the task the hands are a bit below the bar; in the ending the front one's feet lift off the edge for a moment | |
| El Silbón's task: bury the bone | 27 Dec, own view and outside, about 1 s apart | | nothing in the grave showed that a bone lies there: a mound of earth stays over each one now, up to three side by side (version 548). The grave stays open on purpose, any bone may go into any grave | | |
| El Silbón's task: ring the chime | 27 Dec, own view and outside, first 1 s, then 0.2 s apart | it hung still while you strike it (missed at 1 s apart): it swings with every strike now (version 552) | | |
| El Silbón's task: the tune in the chapel | 27 Dec, chapel and school, own view and outside, 1 s and 0.2 s apart; the ending follows on it | the seven bells hung still: each note swings the next one, the largest first (version 552) | | |
| Wendigo task: coal for the engine | 27 Dec, own view and outside, 0.15 s apart | lumps came out of bare snow and vanished in the air: a heap of coal lies beside the cab now (`CinemaBuilders/CoalHeap`) and goes in between cab and tender (version 551) | | |
| Survivor: stand, walk, sprint, stop, turn, crouch, get up | 27 Dec, from the side, 0.3 s apart, sprint and creep 0.1 s apart; sideways steps from behind | nothing | | hurt; other bodies than Brady's; hop in the air (measured: 0.9 studs) |
| Survivor: climbing over things | 27 Dec, the Wendigo's map: log (standing), fence (walking, sprinting), crate (sprinting), 0.07 to 0.3 s apart, log and fence from the own view too | nothing | | windows; tired; El Silbón's map |
| The snow bank that closes half the Wendigo's map (3 or 4 players) | 27 Dec, walked into it at 6 places of the part North: you stop in front of it, feet on the snow | nothing | | the part South |
| Survivor hit, limping, caught by the Wendigo, from outside | 27 Dec, one whole sequence with a bot as the Wendigo, 0.5 s apart, blow and finisher 0.1 s apart | nothing | | the same with El Silbón from the survivor's side; next to a wall |
| Survivor: hiding, all 8 kinds of places on the Wendigo's map (closet, log, hut, snow, outhouse, roots, hay, bed) | 27 Dec, going in, inside, from outside, getting out, 0.4 s apart | the six logs let nobody in from their open end | the prompt sits at the opening, a log has one at each end (556) | El Silbón's 37 places |
| Survivor: noticed in a log and dragged out by the Wendigo, from the side | 27 Dec, a bot as the Wendigo, 0.45 s apart, the pull 0.09 s apart | nothing broken; the pull itself is over in a tenth of a second | gets a move of its own with the new rules, `hiding-rules.md` | own view; other kinds of places |
| Survivor: flashlight, items, flare | | | | all |
| Wendigo's map | 27 places by the polish thread (method/polish-pass.md); 27 Dec 32 more from the height of a player, light turned up | nothing new | cabin corner, pink windows | inside the houses; everything between these places |
| El Silbón's map | 27 Dec, 34 places from the height of a player with the light turned up, 46 at normal light (too dark to judge faults) | nothing | | inside the houses; everything between these places |
| Lobby and screens, PC and phone | | | | all |

## El Silbón's new ending (built 27 Dec, in version 540)

`scripts/ReplicatedStorage/Client/Closings/ElSilbon.luau`, `Films.Out`, 10.5 s (`Closing` in `Config`). He counts, hears his own tune (1.4 s), his hand stops and he looks up (2.5 s), 13 bones roll
out of the sack (3.3 s), he comes apart from the hands inward (from 4.4 s, table `LEAVES`), the hat sways down onto the bones (7.3 s), the camera sinks towards them.
Lessons: the hat with physics sank into the ground, so its way down is calculated; the inside of the sack goes before its outside or it stands there as a black lens; bones at full thickness look like
popcorn in a heap. Played by itself in a playtest (no script errors), looked at 0.4 s apart. Not yet: at the end of a whole round, on a phone, with sound.
**To test a script without leaving the shared window half done:** keep the old `Source` in `_G`, install the pack, start the playtest, put the old `Source` back in Edit at once. The playtest keeps the new one.

## Order for the rest
Survivor moves and tasks close up; attacks from outside next to things; lobby and screens on PC and phone; both maps inside the houses.

## How to film a survivor from outside (learned 27 Dec)
- Your own body turns to where the camera looks, and `Client/Vault` goes by where the camera looks. A camera that is simply put to the side makes both wrong: the body shows its back, a climb becomes a hop. So keep the game's own view: at render priority 2999 save `cam.CFrame`, at 3001 set the outside view, at priority 1 of the next frame put the saved one back.
- The body's direction: `Humanoid.AutoRotate = false` and an `AlignOrientation` on the root part. Writing the root's CFrame every frame stops the body dead.
- `Humanoid.Jump = true` is taken back by the controls now and then. For a hop or a climb press the real Space (`user_keyboard_input`), and let the run start from a key too, so that both fit in time.
- With 3 bots only half of the Wendigo's map is open. `ServerScriptService.Game` attribute `TestMap` = "Full" before the round, or you stand behind the closed part and see faults no player can see.
