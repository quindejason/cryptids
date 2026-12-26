# How loud things are

Brady, 25 Dec 2026: *"it looks like the rain is a bit too loud"* and, about the hit when a hunt starts, *"way way too loud"*. So sounds are set by measuring, not by guessing. No single sound may jump out of the night.

| What | Level (loudest 0.3 s, rms at the ear) |
|---|---|
| The narrator, and the name in the roll | 0.25 to 0.33 |
| People calling, close | 0.12 to 0.17 |
| A sting or a sign (Spotted, LowHit, HorrorHit) | 0.05 to 0.1 |
| A roar, a blast or a kill right beside you | 0.3 at most |
| Weather and other beds | 0.03 to 0.06. It carries on for minutes, so it sits under everything |

**How to get the number.** Level = the recording's own level x the gain in `Shared/Audio` x the volume where it is played.
1. **One recording:** in a playtest, `AudioPlayer` -> `Wire` -> `AudioAnalyzer`, and smooth `RmsLevel` squared over 0.3 s.
2. **A whole round:** an analyzer on the limiter in `SoundService.SoundRack`. Write down every moment above 0.17 with the names of what plays. That finds what a list doesn't: the storm wind on the Yeti's and the Wendigo's map was as loud as the rain that Brady noticed.

**The limiter** (`Sounds.output`) only stops crackling. It doesn't make a loud sound fine: everything else ducks under it.

**Checking a voice effect without ears:** `art/source/tools/voice_spectrum.py` draws a recording as a picture. A person is a stack of clean curves. A broken voice is smeared, lower, and full of small steps.
