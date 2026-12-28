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
| The Wendigo's opening film | only its last shot | see CHANGELOG 27 Dec | | all other shots |
| Closing films | the train ending; El Silbón's "Out" | train: see CHANGELOG 27 Dec | **El Silbón's "Out" is not good enough (Brady: "it's not cinematic enough like he js pops and disppears"): to be redone, plan below** | both "Lost", the cart |
| Survivor moves, tasks close up | | | | all |
| Wendigo's map | 27 places, by the polish thread | see method/polish-pass.md | cabin corner, pink windows | area by area after that |
| El Silbón's map | | | | all |
| Lobby and screens, PC and phone | | | | all |

## Next: a new end for El Silbón (planned, nothing built yet)

`scripts/ReplicatedStorage/Client/Closings/ElSilbon.luau`, `Films.Out`. Today: he kneels and counts for 3.5 s, 26 bones fly out at once, `Bodies.crumble` takes him from the feet up in 1.2 s,
then nothing happens for 4 s. The picture is nearly black below his chest. Told to Brady, no answer yet: he hears his own tune, lets the sack down, comes apart slowly from the hands inward, the hat
falls last, then only the bones are left.
1. **0 to 2.5 s:** he counts. The first notes of his tune (`SilbonSoft`), his head comes up (`LookAt` past the camera).
2. **2.5 to 4.5 s:** `Counting` ends, the sack sinks to the ground and tips over; bones roll out of it, they do not fly.
3. **4.5 to 8 s:** hands, lower arms, upper arms, then legs, trunk and head fade one after the other (parts `LeftHand` .. `Head`, `Shirt`, `Hull`; not by height), the grains start at the part that goes.
4. **8 to 10 s:** `Hat` falls as a loose part, turns once and lies on the bones. The camera stays low and moves in slowly; no more black: a low warm light like the candles on the causeway.
`Closing = 8` in `Config` has to become about 10.5. The round waits that long (`Round.luau` line 455). After it: film it from version 539 on, look at it frame by frame, only then save.
Also seen in the old recording: "Count the bones" stands in the picture during the last two seconds.

## Order for the rest
Attacks from outside next to things; the Wendigo's opening film; closing films; survivor moves and tasks; El Silbón's map, then the Wendigo's; lobby and screens on PC and phone.
