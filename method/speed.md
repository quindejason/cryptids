# Speed on older phones and slow computers

Started 29 Dec 2026 (Brady: "optimization for older slower devices"). Rule for all of it: **the game keeps its look, and nobody gets an advantage.** Cover, hiding places and fog look and block the same on every device.

**No real phone has been tested yet.** Every number below is from Studio on Brady's PC. Studio numbers compare one setting with another on the same PC, nothing more.

## How to measure
1. Make test copies that time every module: copy `scripts/`, run `python3 tools/speed/bench_patch.py <copy>`, build with `tools/test_place.py`. Never put the patched Start into the game.
2. A copy opened from a file has streaming off: set `workspace.StreamingEnabled = true` in Edit before Play, as the real place has it.
3. In Play, paste `tools/speed/measure.luau` into the Client. It returns frame times, memory, triangles and draw calls of the view, sound memory and the slowest modules.
4. `SceneAnalysisService` only answers in Play. Its numbers sit in `.Sizes` of each node.
5. A Studio window that is not in front draws slowly (about 4 steps a frame): frame times from it are worth nothing, the measure script prints the steps per frame so you see it.

## What is known (29 Dec 2026)
- A client holds the lobby and one map, never all nine: the server keeps maps in ServerStorage and puts tonight's into workspace as `ActiveMap`.
- **Sound: 199 MB loaded on every map,** 195 MB of it parked in `SoundService.SoundRack` (137 recordings: the twelve lost people of the Wendigo 5.8 MB each, the conductor, the film narrators 33 MB). Long sheets are streamed and cost about 0.1 MB.
  - `Client/Parked` now parks only what can be heard: film recordings during the roll and the film of tonight's monster, the lost only in a Wendigo round and only the ones the server named. Expected: about 87 MB outside Wendigo rounds. **Not run in Studio yet.** To prove: sound memory before and after, that a destroyed AudioPlayer gives its memory back, that no first line comes late.
- One view of El Silbón's map on the PC at full quality: 764,000 triangles, 626 draw calls. Script memory 15 MB. 96 instances without a parent after one round.
- Parts per map: Wendigo 14,061, Krampus 9,580, Bigfoot 8,856, Double 8,138, Mothman 6,875, El Silbón 6,621, Yeti 5,881, Chupacabra 4,404, Loch Ness 3,943, lobby 1,838.
- The client runs about 57 module steps a frame (`Client/Start`). Which are slow is what the bench copies tell: not measured yet.
- The setting "Low" (`Client/Prefs`) turns the sky's shadows and the glow off. **To check:** does somebody hiding in a shadow show better with it? If so it is an advantage and has to go another way.

## Open, in order
1. Run the bench copies on all six maps, the lobby and a film, at quality 1 and 10. Fix what is largest.
2. Several rounds in a row: does memory grow?
3. Joining and loading time, network traffic.
4. A real phone.

## Code review, 29 Dec 2026 (read, not played)
Read in full: `Game/` Round, Combat, Save, Shop, Kit (checks), Purse (asks), Choice, Hall, Odds, Calls, Teach, Skip, Vote, Tally, Hides, Breath, Leave, Dev (who may), and everything that changed between version 722 and the update of 29 Dec. The server checks what clients send (types, NaN, how often), a purchase is granted only once it is written down, and a record is never written back whole. Nothing found that crashes, loses a save or a purchase, or breaks a round.

Fixed on this branch (none run in Studio yet):
- `Actions.Vault` told everybody about every request, as often as a client sent it. Now at most one every 0.15 s.
- `Hides:hears` threw for a hiding place without `In` (only Loch Ness has such), ten times a second, and that stopped `kit:step`.
- The roll preloaded every monster body, also the ones that can't be drawn. Now only tonight's pool.

For somebody to decide:
1. **Where a player stands is whatever their own device says.** The server checks blows and tasks against it, but not how fast somebody moves: a cheat can run faster or jump across the map. A check of speed on the server (pull back who moves more than a body can) is possible, and risky: vaults, the truck, being dragged and falls all move a body fast. Not before it is tested with seven people.
2. Done on this branch (not run): `Asks.Prefs` writes at most every 1.5 s for each player. `Asks.Wear` is still one every 0.2 s: a cheat who owns looks could use up the server's writes with it.
3. Done on this branch (not run): `Shop.owns` asked Roblox every 5 s for every player and pass. Now it asks at once when a pass is bought in the game (the signal alone is never believed, a client can fake it), and otherwise every 30 s (every 5 min for an owner).
4. The place holds about twenty old copies of maps in ServerStorage (`Backup_2026-12-..`), 223,711 things in all. Every live server loads them. Clients don't. They are backups, so nobody deletes them without quindejason: moving them into a place of their own would make servers start faster and use less memory.
5. `Low` in the settings turns the sky's shadows off. To be looked at in Play: whether that shows somebody who hides in a shadow.
6. `workspace.DescendantAdded` in `Client/Prompts` and `Client/Controls` runs for every one of the 6,000 to 14,000 things of a map as it arrives. Cheap each time, to be measured as a whole when a map comes in.
7. Every module's work per frame hangs on one chain in `Client/Start` (about 45 calls in `CryptidsSees`). One error in one of them stops all that come after it, every frame: no Hud, no prompts, no sounds. `Client/Bodies` already guards each body (`safely`). The same guard around each call there would cost next to nothing and keep one fault from taking the screen with it. It touches every line of that list, so it wants a quiet moment when no other branch changes `Start`.

## Read and found in order (no change needed)
- `Client/Sway` (what the wind moves): only near the camera, at most 150 things, at most 2 ms a frame, one `BulkMoveTo`.
- `Client/Prompts`, `Far`, `Unseen`, `Seen`: a handful of people each, a few times a second.
- Maps share their pictures: 3 to 9 pictures for a whole map (Krampus 9, El Silbón 3, Bigfoot 4, Double 7, Yeti 9, Wendigo 6). The lobby has 67, the nine monster bodies 101, and those come in at every roll.
- No table that is keyed by a body or a part was found that is never emptied. Whether memory grows over many rounds still has to be measured in Play.
