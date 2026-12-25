# Bigfoot: how he is made
Everything here is worked out by code, in Blender 5.3 without its window. The body: `sculpt_parts.py`, `paint.py`, `rig.py`. His moves: `moves.py`. His own view: `view.py` with `../tools/hands.py`. The pieces of his map are in `../timber/`.

## The recordings for `sounds.py`
Made on 25 Dec 2026 in ElevenLabs, page Sound Effects, model v3, loop off, length auto, prompt influence 30%. Each prompt gives four takes. The raw files are not in this repo.

| File | Prompt |
|---|---|
| `roar1` to `roar4` | Enormous ape-like beast roars in rage right in front of you, very deep chest voice, guttural and raw, one breath in and then a long powerful roar that breaks at the end, outdoors, no music |
| `howl1` | Long lonely moaning howl of a huge unknown ape-like animal far away in a forest valley at night, rises low and falls again, natural echo, not a wolf, no music |
| `breath1` | Huge ape breathing slowly and heavily through its nose very close to you, wet deep breaths and one low rumbling grunt, dry recording, no music |
| `strike1` | A giant ape attacks: one short savage grunt together with a very fast heavy arm swing through the air and a dull brutal body hit, one second long, dry recording, no music, no screams |
| `knock1` | Three slow heavy knocks of a thick wooden branch against a giant hollow tree trunk, somewhere in a silent forest at night, sharp wooden crack with a deep body and a long natural echo, no music |
| `drum1`, `drum2` | A full steel oil drum is thrown through a cabin door: wood splinters, a huge hollow metal boom as it lands on a wooden floor, then it rolls slowly and comes to rest, no voices, no music |
| `roof1`, `roof2` | Inside a quiet wooden cabin at night a big rock lands hard on the roof above, a heavy thud on wooden shingles, then it rolls and bounces down the roof and drops off, no voices, no music |
| `engine1`, `engine2` | Old 1950s diesel loader engine: the starter grinds, it coughs twice, catches and runs loud and rough for five seconds, then sputters and dies, and there is silence, outdoors, no music |

The slam, his fists on his chest and the bare footsteps are made by `sounds.py` itself. **The narrator** (voice "Monster Narrator", see `../roll/`) reads: "In August, something walked around the machines. Barefoot, sixteen inches long. Then it threw rocks at the men. Then a full barrel of fuel. One truck still stands in the yard. Find its parts, and fill the tank. Then drive, and don't look back. But he hears every engine in this valley. When the crickets stop, don't run."
