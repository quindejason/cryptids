# The roll: its sounds
`sounds.py` makes the ride, the hit and the narrator. Uploaded ids are in `scripts/ReplicatedStorage/Shared/Audio.luau`.

- The narrator's lines are Roblox's own text to speech, called in Studio (`AudioTextToSpeech`) and shaped by `../tools/voice.py`: lower, longer, and the names sung out. It is one of the American male voices, because the one called "Host" measured much too high.
- Nothing is taken from the reference video. We only measured it: rumble under everything, a dry tick for every bay, near silence before the hit, then 55 Hz and a crack together.
- `../wendigo/calls.py` makes the players' calls the same way.
- **Next narrator** (Brady, 24 Dec 2026, a lead, not tested yet): the spin videos use whispering or raspy creepy voices from ElevenLabs or Fish Audio, the name spelled out long ("KRAM-PUUUUSSSS", "WEN-DI-GOOOOO"), and Stability turned down so that it sounds breathy and unhinged. ElevenLabs' own guide confirms the whisper tag and that low Stability gives more expression; the two voices named, "The Whispering Shadows" and "Creepy Whisper", did not turn up in a search. Make the names in three or four of the creepy voices and in a deep one, and let Brady choose by ear.

## The narrator (25 Dec 2026)
`films.py` cuts what he says in the opening films into one file per film, a line every 4 seconds. `told()` in `Shared/Audio` turns them into sounds called `Told<Film><Line>`.

`narrator.py` cuts the takes and shapes the names. The takes themselves (mp3) are on Brady's PC, not here.
- **Voice:** ElevenLabs Voice Design, saved as "Monster Narrator", model Eleven v4, stability 44%. Made from Brady's description: late 30s to early 40s, deep baritone, slight European accent, gravelly and breathy, calm, "restrained dread".
- **Opening:** "One of these monsters has escaped. Let's see who takes you tonight." It starts 0.6 s in.
- **Names:** typed as one stretched word each, such as "[same deep voice, drawn out, gently rising] El Seeeeeel-bohhhhhhn...". Then `tools/glide.py` changes only the melody: held at 90 Hz, up about 3 semitones on the last part. The shape of his voice isn't touched, so he stays the same man.
- **Don't** record the low and the high half apart, and don't ask for "high, thin, sing-song": it comes out as another person.
