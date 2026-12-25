# The roll: its sounds
`sounds.py` makes the ride, the hit and the narrator. Uploaded ids are in `scripts/ReplicatedStorage/Shared/Audio.luau`.

- The narrator's lines are Roblox's own text to speech, called in Studio (`AudioTextToSpeech`) and shaped by `../tools/voice.py`: lower, longer, and the names sung out. It is one of the American male voices, because the one called "Host" measured much too high.
- Nothing is taken from the reference video. We only measured it: rumble under everything, a dry tick for every bay, near silence before the hit, then 55 Hz and a crack together.
- `../wendigo/calls.py` makes the players' calls the same way.
- **Next narrator** (Brady, 24 Dec 2026, a lead, not tested yet): the spin videos use whispering or raspy creepy voices from ElevenLabs or Fish Audio, the name spelled out long ("KRAM-PUUUUSSSS", "WEN-DI-GOOOOO"), and Stability turned down so that it sounds breathy and unhinged. ElevenLabs' own guide confirms the whisper tag and that low Stability gives more expression; the two voices named, "The Whispering Shadows" and "Creepy Whisper", did not turn up in a search. Make the names in three or four of the creepy voices and in a deep one, and let Brady choose by ear.
