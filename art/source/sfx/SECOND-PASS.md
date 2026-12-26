# Sounds, second pass (26 Dec 2026)

Brady heard all 49 pairs of the first video. Doors, interactions (9 of 10) and ambience (8) stay as they are. What he wanted different is here. Finished lines: `SecondPass.luau`. **He has not heard these yet.**

| What | His note, as passed on to me | What it is now | What to change in the game |
|---|---|---|---|
| Chupacabra | "frightened animal", more aggression and snarling | Fast hard throat clicks, then snarling teeth. **The only monster that clicks** | same names. `ChupacabraKill` (new, 3.4 s) instead of Attack plus Roar in `On.KillStart` |
| Mothman | "ordinary bird screech", insect-like undertones | The power hum stutters, then a huge insect: wings, a scraped metallic shriek. No clicks | same names. `MothmanKill` (new, 3.2 s), as above |
| Krampus | "too generic and short", goat, guttural breath, chains | An old goat, a deep chest, iron chains. Close up a rattling breath. His bells stay | same names. `KrampusKill` (new, 3.6 s): replaces Attack, keep the breath in your face. `KrampusIdle` (bells) stays |
| Wendigo | "distant howling", distorted human voices | Somebody crying whose voice isn't theirs any more. No words, close, hardly any echo | same names. `WendigoScream` is new too, loudest at 0.16 s |
| Bigfoot | not named. A program confused him with the Yeti | He knocks on a tree, then roars | new id, same starts and stops. `S.hit` with a lead skips the knocks, `Sounds.at` plays them |
| Yeti | not named, see above | Ice cracks when he roars, creaks when he breathes | new id, same starts and stops |
| Screams | "theatrical, unintentionally funny" | Six men, six women, short, more breath and choke | same names |
| Seeing the monster | prefers the old bass, together with the new sting | `Spotted` stays, `SpottedLow` is the old hit | wherever `Spotted` plays (Score, Warn), also play `SpottedLow` at the same volume so that it lands on the sting: `Spotted[4]` minus `SpottedLow[4]` seconds later |
| Snow, ice, metal | "crushing packaging", "breaking glass", "too loud and hollow" | Soft and dull snow, dull taps on ice, muted steel. A sixth to a third quieter | same names (Step, Run, Creep) |
| Pickups | "slightly lacking weight" | Cloth, and a soft low thump under it | same names |
| Impacts | "could use more depth" | A falling low tone and a long dark tail under LowHit, HorrorHit, BigHit, Boom, Shock. Its overtones are there for phones | same names. They last 4.4 s now |
| Out of breath | "annoying when repeated" | Two calm loops | after 4 s fall to 45 % of the volume, and start again only 12 s after the last one ended |

## The mix in real play: not done
Needs somebody in the game, best with a recording of a round: hiding, searching, chase, kill.
1. Order: the monster and the player's own warnings, then steps and voices, ambience last.
2. Turn down only the background loops when the monster is within 60 studs or a warning plays (Score, where `hushed` is). `Sounds.hush` would turn the monster down too.
3. Fewer at once before anything is added: the "cut or make rarer" list in `SWAP.md`.

## How it was made
Layers from separate ElevenLabs takes (38 prompts, 2,546 credits), mixed by program: body, a lower copy for size, one mark for each monster. The electric hum and the low tones are computed. Checked by a sound-text model, because Claude can't hear: it named the right monster for 6 of 30 old sounds and 39 of 42 new ones, and Bigfoot and the Yeti went from 4 to 14 of 14 told apart.
