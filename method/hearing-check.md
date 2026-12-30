# Checking every noise by script

Brady, 30 Dec 2026, 14:22 ET: *"double check that every sound is working properly at its distance, with directional audio, real noises taht scale in volume, and visual indicators"*, and 14:19: tasks at least 27.5 m in the open, loud ones 37.5 m (98 and 134 studs, `Config.Noise.Work` times `Ear`; on the Wendigo's and Bigfoot's maps 1.2 times that).

**How to run it.** A local test copy with the scripts of this branch (`tools/test_place.py`), Play, then:

1. Server: `require(game.ServerStorage.DevTools.RoundBench:Clone()).server()` and `return require(game.ServerStorage.DevTools.HearCheck:Clone()).server()`
2. Client: `local R = require(game.ReplicatedStorage:WaitForChild("RoundBench")) return R.H.round("ElSilbon", "Cryptid", 2, true)` (you are the monster, two bots, peace)
3. Client: `local K = require(game.ReplicatedStorage:WaitForChild("HearCheck"))`, then `K.open()` once, and one of:
   - `K.once(1, 12)`, `K.once(13, 40)`: every piece of every job of all six maps, misses, finished jobs, exit jobs, going into hiding. About 8 s a line, so in parts
   - `K.feet()`: running, tired, walking, creeping, climbing, breath, by a stand-in
   - `K.tasks(2)`: real bots at the two kinds of task of tonight's map. Do it on each map
   - `K.listen(40)`: what is told meanwhile in a round **or a bot hunt**
4. Lines that begin with `!!` are wrong, the reason stands at their end. Several calls: results stay in `K.rows` as long as Play runs.

**Six cases a line:** close, half way on the left, right and behind, just inside and just outside the range. Level: rms of the loudest 0.3 s at the monster's ear, L and R apart.

**Can't be shown by it:** how it sounds to a person, headphones or a phone's speaker, two real players.

**Results:** none yet.
