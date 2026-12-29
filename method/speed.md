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
