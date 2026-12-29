# Three more lamps for a survivor's hand
- **Made by, and when:** bradyf81's Claude (polish thread), 28 Dec 2026
- **Asked for by Brady:** playtest rules of 28 Dec 2026, section 8: "Cosmetics, flashlights for example, need more work." Until now four of the six lights were the same flashlight in another colour.
- **Status:** modelled, uploaded, written into the game. **Not run in Studio yet.** Nothing of it is in the shared place.

## What there is
| Key (saved with the player) | Name | Model | How you get it | Beam |
|---|---|---|---|---|
| `Service` | Service light | `AngleLamp`: a round olive body with ribs, the head at a right angle on top, a clip at the back. Held by its body | 220 Evidence | 38 degrees, a pale warm white. Narrow |
| `Watchman` | Watchman's lantern | `BoxLamp`: a red enamelled box for a six volt battery, a wide chromed head on its front, a wire handle with a turned wooden grip. Carried by the handle | 300 Evidence | 56 degrees, white. Wide |
| `Carbide` | Carbide lamp | `CarbideLamp`: a miner's lamp of brass, two pots screwed together, a small flame before a polished dish, a hook at the back. Carried by a wire handle | level 15 | 50 degrees, amber, and it flickers a little |

- **No lamp gives more light.** The rule of `Shared/Looks` stays: nobody buys an advantage. Every beam reaches 60 studs as before. A wider beam is as much dimmer on each spot as its circle is larger (`Looks.shape`: 46 degrees is the plain one, the factor is (46 / cone) squared), and every colour is turned up to be as bright to the eye as the plain one (`Looks.beam`, as before). So the three differ in how the light looks and lies, not in how much there is.
- **The prices and levels are the polish pass's own**, above the dearest so far (160 Evidence, level 20 for the last lantern stays the top). Brady sees them with the pictures.

## How it is built
- `art/source/archive/lamps.py`, with the hall's tools (`words.py`): turned and boxed pieces in the kit's shared surfaces (Paint, Brass, Walnut, Glow for the glass and the flame). Run it as the other kits: `... -P archive/lamps.py -- OUT look` for pictures, without `look` for `HandLamps.glb`.
- Uploaded as the model **123642204831879**. Into a place, once, in Edit: `game:GetObjects("rbxassetid://123642204831879")`, then `Forge.sort(model, "HandLamps")` ([`method/MAPS-REMAKE.md`](../MAPS-REMAKE.md)). They then lie in `ServerStorage.ForgeKit.HandLamps`.
- `Game/Purse.start` copies every look's model to `ReplicatedStorage.Lamps`, now also out of `ForgeKit.HandLamps` (one line).
- `Client/HandLamp.kit(look, parent)` builds such a lamp of several pieces: one part nobody sees, as large as the whole lamp and `look.long` tall, with every piece welded to it. So whoever moves that one part moves the lamp, and `Client/Night` treats it like the two older lanterns, which are one piece each and go the old way.
- `Client/Night`: the beam's angle from `Looks.shape` when the look changes, the factor for a wider beam and the flame's flicker where the strength is set, and `hold` for a lamp that is held by its body and not hung from the hand. `Client/Purse` shows the model on the looks page.
- New fields of a light in `Shared/Looks`: `hold` (0 to 1, how far under its top the hand is), `cone`, `flame`.

## Three more, for Robux (28 Dec 2026, 21:45 ET)
| Key | Name | The model | Held |
|---|---|---|---|
| `Fireflies` | Jar of fireflies | `FireflyJar`: a preserving jar, holes punched in its tin lid, a wire handle, a twig and grass, eight lights | by the handle, 58 degrees, green-yellow |
| `Grave` | Grave lantern | `WispLantern`: wrought iron, four pointed arches, a steep roof, a pale blue flame that touches nothing | by the ring, 54 degrees, flickers |
| `Specimen` | The specimen | `Specimen`: a small tube with steel caps, three rods, a ring lamp at each end, something curled up inside with two lit eyes | by its body, 44 degrees, pale green |

- **The glass isn't modelled.** A look's `glass = { radius, lower edge, upper edge }` makes `Client/HandLamp.kit` set a clear tube there (transparency 0.82).
- A nearly flat cap of a `lathe` came out with holes in it: give it a slope of about 1 in 8.
- `ENGINE=CYCLES` in front of a `look` renders on a computer without a screen (`tools/forge.py`).
- **Kit:** the whole `HandLamps.glb` (six lamps now) has to go up again and be sorted as `HandLamps`. No more light than the plain one, as for all of them.
