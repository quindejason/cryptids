# El Silbón's bones (2026-12-27 03:42 ET)
Brady, 27 Dec 2026: "make the counting bone sound effect different from the picking up bone sound effect, same with the sack bones rattling." All three were two dry bones knocking together. Now each is another movement and another material. **Brady has not heard these yet.** Checked by a program, not by ear.

| Name | What you hear | Where |
|---|---|---|
| `BoneCount` (7) | One bone struck on another, once. Hollow, with a clear note, rings for a second in the dark. Seven notes up, like his whistle | every bone he counts, one each 1.6 s, everybody hears it |
| `BoneDrop` (3) | A dull drop onto the other bones, 0.5 s | the bone goes back in, about 1.3 s into each count. Quiet, close by only |
| `BonePick` (5) | A gritty scrape out of the earth and a sleeve. No knock | a bone is picked up, 0.7 at 45 studs |
| `BoneSet` (3) | Pressed into earth, dull and short | a bone is laid down or buried |
| `SackSoft` (5) | A few bones shift deep in thick cloth, 0.6 s | a step, a turn |
| `SackMid` (4) | More bones and some weight, 0.85 s | landing, stopping from a run, back over his shoulder |
| `SackHard` (3) | All of them at once with a deep thud, 1.15 s | the end of the swing |
| `SackLift` (3) | The bones tumble at once as it leaves his shoulder, 0.6 s | the warning before the swing. The clearest of the sack sounds, on purpose |
| `SackHit` (3), `SackDrag` (2), `SackOpen` (3), `SackShut` (2) | The same bones, muffled | as before |
| `Bones` (3) | A heap of loose bones pours out, bright and fast | the sack is emptied, something is knocked over. **Not for one bone** |

- `ElSilbonIdle` plays `SackMid` until the new sack makes its own knocks.
- A fuller sack: speed 0.92 to 1. Lower than 0.85 sounds like stones.
- **The rule:** counting is the only sound with a clear note, the only one that rings, and the only one that comes alone. Keep it that way.
- **Check:** a program sorted old and new sounds to their action, close by and dulled as if from far away. All 27 new ones landed right, the old ones too, but there counting and picking up were much more alike (0.50, now 0.12; 1 is the same sound). Counting and the sack were 0.30 and are 0.39 now, because both have more body, but the sack never has a note.
- Cost: 4 prompts. **5,087 credits are left, 5,000 must stay: no new recordings before Brady decides about credits.**

## Other sounds that are too alike for different things
Found by the same program over 147 of 267 names. Loops, steps, voices, the Loch Ness Monster and most of the Krampus and train sounds weren't compared.
| Pair | Why it matters | Idea |
|---|---|---|
| ~~`BigfootHowl` and `Wolf`~~ done | Both play far away on Bigfoot's map. The howl should tell you it is him | Take `Wolf` off his map (`Client/Score`), costs nothing |
| ~~`WendigoIdle` and `WendigoRoar`, `WendigoScream`~~ done | "It is near" sounds like "it has seen you" | Idle: only cold breath and creaking ice |
| ~~`YetiAttack` and `YetiSniff`~~ done | Sniffing somebody out sounds like a blow | Sniff: two short wet breaths in, no growl |
| `DoubleIdle`, `DoubleAttack`, `DoubleFold`, better | Joints crack in all three | Attack: more cloth and claw, fewer joints |
| `KrampusAttack` and `KrampusRoar`, `BigfootAttack` and `BigfootRoar` | Milder: the blow is a short roar | Attack: a grunt and the swing |
| `Pickup` and `BodyFall` | Both are a thud in cloth | Pickup: a small hand sound, no thud |
| `Twig` and `Crackle` | A twig breaking is a sign of a monster, the fire makes the same sound | Twig: one thicker branch |
The finishers share sounds with the roar of the same monster. That is meant so.

### Done from that list (2026-12-27 03:58 ET)
Remixed from takes we already have, no credits used. **Brady has not heard these yet.** How alike, measured by program (1 is the same sound), old then new:
| Name | Now | Alike with | Old | New |
|---|---|---|---|---|
| `WendigoIdle` (4) | A quiet, held-back sob, lower than a person, then a swallow. The roar is the same crying, let out | `WendigoRoar` | 0.62 | 0.39 |
| `YetiSniff` (3) | Two short pulls through a big nose, then a long one, 1.45 s | `YetiAttack` | 0.71 | 0.30 |
| `DoubleAttack` (3) | A long arm whips past, claws tear, a breath in. The blow is still at 0.60 s | `DoubleIdle` | 0.66 | 0.58 |

- `Wolf` is off Bigfoot's map (`Far` in `Client/Score`). It stays on the Wendigo's.
- `DoubleAttack` and `DoubleFold` are still fairly alike (0.69, was 0.75). Both carry its breath in, which is its mark.
- `YetiSniff` alone could be any big animal, the program doesn't recognise the Yeti in it. On his map there is nobody else.
- Still open: `KrampusAttack`, `BigfootAttack`, `Pickup` and `BodyFall`, `Twig` and `Crackle`.
