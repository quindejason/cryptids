# The roll: its sounds
`sounds.py` makes the ride, the hit and the narrator. Uploaded ids are in `scripts/ReplicatedStorage/Shared/Audio.luau`.

- The narrator's lines are Roblox's own text to speech, called in Studio (`AudioTextToSpeech`) and shaped by `../tools/voice.py`: lower, longer, and the names sung out. It is one of the American male voices, because the one called "Host" measured much too high.
- Nothing is taken from the reference video. We only measured it: rumble under everything, a dry tick for every bay, near silence before the hit, then 55 Hz and a crack together.
- `../wendigo/calls.py` makes the players' calls the same way.
