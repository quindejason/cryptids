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
| Wendigo task: pump the handcar | 27 Dec, own view and outside, 0.3 s apart | | **the lever stands still for the whole 9 s, from both sides. It is one mesh with the deck (`art/source/siding/props.py` Handcar: the box with `X(9)` and the two bars after it). To do: a mesh of its own, `Lever`, turned about its middle by the swing of the mini-game (`Client/Work`, a new kind like `lift`)** | the ride away in a whole round |
| El Silbón's task: bury the bone | 27 Dec, own view and outside, about 1 s apart | | nothing in the grave showed that a bone lies there: a mound of earth stays over each one now, up to three side by side (version 548). The grave stays open on purpose, any bone may go into any grave | | |
| El Silbón's task: ring the chime | 27 Dec, own view and outside, first 1 s, then 0.2 s apart | it hung still while you strike it (missed at 1 s apart): it swings with every strike now (version 552) | | |
| El Silbón's task: the tune in the chapel | 27 Dec, chapel and school, own view and outside, 1 s and 0.2 s apart; the ending follows on it | the seven bells hung still: each note swings the next one, the largest first (version 552) | | |
| Wendigo task: coal for the engine | 27 Dec, own view and outside, 0.15 s apart | lumps came out of bare snow and vanished in the air: a heap of coal lies beside the cab now (`CinemaBuilders/CoalHeap`) and goes in between cab and tender (version 551) | | |
| Survivor moves close up | | | | all |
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
