# How loud things are

Brady, 25 Dec 2026: *"it looks like the rain is a bit too loud"* and, about the hit when a hunt starts, *"way way too loud"*. So sounds are set by measuring, not by guessing. No single sound may jump out of the night.

| What | Level (loudest 0.3 s, rms at the ear) |
|---|---|
| The narrator, and the name in the roll | 0.25 to 0.33 |
| Anything with a sign, for the monster (29 Dec, 14:50 ET) | **0.15 beside it, 0.06 to 0.08 halfway, 0.026 to 0.03 at the end of its range.** Every stretch of the way takes the same share (`falls` in `Client/Sounds`), distance takes the high notes away, and the weather steps back by up to half while it plays (`dip`). Brady about 0.06 at the end: *"I dont notice much of a change in volume make it a bit fainter at the furthest distance and scale everything accordingly, also make sure sounds r directional fs"* |
| People calling | the same way: 0.2 beside you, 0.034 at the end of the range |
| The last jobs, from the far end of a map | 0.03 at 412 studs, 0.08 at 190, 0.16 at 9 (Krampus) |
| Work, misses, finished jobs, for survivors | 0.11 at most beside it, gone 40 studs away |
| Other survivors running | 28 studs, the nearest two at a time. At the start of a round with seven 0.036, before 0.232 |
| A sting or a sign (Spotted, LowHit, HorrorHit) | 0.05 to 0.1 |
| Your own blow lands, for the monster's player (29 Dec) | **0.11 to 0.19.** Bigfoot and the Yeti 0.17 to 0.19, claws 0.15 to 0.17, the sack 0.16 to 0.19, the birch 0.11 to 0.14. Over after 0.35 to 0.65 s |
| Your own blow catches somebody | 0.21 to 0.25, over after 0.7 s |
| A roar, a blast or a kill right beside you | 0.3 at most |
| Weather and other beds, all of a map together | **0.02 to 0.035 (until 28 Dec: 0.04 to 0.1).** It carries on for minutes, so it sits under everything. See "Background" |

## Background stays background
Brady, 29 Dec 2026, 00:22 ET: *"background noise for the most part should be pretty quiet too, never more than BACKGROUND, unless its smth like yetis blizzard, or environmental stuff that serves a real gameplay purpose or makes it more suspenseful or sacry"*.

Measured with an `AudioAnalyzer`, 25 s of each recording. **Ear** = its spectrum weighted the way an ear does it (A curve), times a thousand: that is what competes with a step or a breath. A deep hum has a high rms and is hardly heard, wind and crickets are heard at once. Nobody has listened to it yet, these are numbers.

| Map | Before | Now | |
|---|---|---|---|
| Lobby | 22 | 14 | drone, piano, wind. The fire a third quieter too |
| Wendigo, between two gusts | 25 | 10 | the wind loop almost goes away |
| Wendigo, the worst of a gust | 63 | 33 | rises over 4 s and goes down again: the storm hides voices. This was the rumble that grew while somebody dug |
| Yeti | 46 | 12 | |
| Yeti, in the whiteout | 125 | 117 | **left at full strength on purpose** (Brady names it), only while the ability lasts |
| Krampus | 25 | 13 | in heavy snowfall 37, now 17 |
| Bigfoot | 54 | 18 | crickets above wind, because they stop when he comes near. In rain 46, now 16 |
| Skinwalker | 40 | 15 | |
| El Silbón | 19 | 12 | dust storm 42, now 15. Clear 26, now 13 |

**What sits above it, same scale, loudest moment, close by:** your own step 25 on grass, 14 on snow (was 9, under the wind: `SOFT` in `Client/Steps`). A dig 50. A slip 84. El Silbón's whistle 59 at its faintest, 330 at its loudest. A spotted sting 40.

**Single sounds out in the dark** (`Far` in `Client/Score`): owls, creaks, ice and eerie wind are at 55% of before, so 20 to 25 at the ear. What scares or tells something, 75%: wolf, tree knocks, the howl, the Yeti far off, bells.
**Things that hum:** the train's boiler 35%, radios 60%, lamps about half, pumps and the water wheel 60%, the fair organ 80%.
**While he whistles close by** the night still steps back (`sung`), by half instead of 70%, because it starts lower: the faint whistle keeps its lead of about 13 dB.
**Films keep their own mix** (`Filmed` in `Client/Score`): they were made with the old levels and seen by Brady.
**Rule for new maps:** beds together 10 to 18 on this scale. More only for an ability, a gust or a scare, and it has to go down again.

**Left and right:** everything that happens somewhere plays from an `AudioEmitter` there. Beside your ear one side has 0.107 and the other 0.018, and it changes over when you turn (measured in a recording, both channels).

**How to get the number.** Level = the recording's own level x the gain in `Shared/Audio` x the volume where it is played.
1. **One recording:** in a playtest, `AudioPlayer` -> `Wire` -> `AudioAnalyzer`, and smooth `RmsLevel` squared over 0.3 s.
2. **A whole round:** an analyzer on the limiter in `SoundService.SoundRack`. Write down every moment above 0.17 with the names of what plays. That finds what a list doesn't: the storm wind on the Yeti's and the Wendigo's map was as loud as the rain that Brady noticed.

**Measuring in Edit, without a sound:** `AudioPlayer` -> `Wire` -> `AudioAnalyzer` and nothing else. It plays in Edit and nobody hears it, so it works while somebody else uses the PC. Several players into one analyzer give the level of a mix (how the hit sounds of 29 Dec were set, three recordings of each).

**The limiter** (`Sounds.output`) only stops crackling. It doesn't make a loud sound fine: everything else ducks under it.

**The two sliders** (29 Dec 2026): in front of the limiter are two faders in `SoundRack`, `Sound` and `Music`. All numbers here are with both at 100%. Set both to 100 before you measure.

**Checking a voice effect without ears:** `art/source/tools/voice_spectrum.py` draws a recording as a picture. A person is a stack of clean curves. A broken voice is smeared, lower, and full of small steps.

**Monsters' steps, 30 Dec 2026 (version 779):** aim at 0.2 at the ear when near and about 0.1 at 40 to 60 studs (a house is about 20), measured as the loudest 0.3 s; the night bed is 0.012 to 0.03. They fall evenly (`Sounds.tread`), numbers per monster in `Weight`, `Client/Steps`. Before that Bigfoot was at a fifth by 60 studs, under the wind.
