# The Wendigo's map: colour, light, life

27 Dec 2026, bradyf81's Claude, in its own test copy. **Not in the shared place, not published, not judged by Brady yet.** Pictures: `art/light/wendigo-before-after.jpg`. The rules behind it: [`../light-and-life.md`](../light-and-life.md).

## What was wrong
In the storm every lamp and window came out grey, white or pink. Reasons, found by switching things live:
1. `Client/Night` took 0.4 of the colour away, and a **leftover `Lighting.ColorCorrection` in the place** (saturation -0.3, a greenish tint) takes away more. It works on all maps, and all of them were tuned with it. I left it alone.
2. Fog swallows a lamp after about 40 studs. A glow made of particles or a neon ball is swallowed too.
3. An orange of (255, 190, 128) turns white or pink here. Windows need yellow with no blue in it: **(240, 158, 0)**, seen as warm yellow near by and pale orange far away.

## What was done
| Piece | Values |
|---|---|
| `Client/Night`, his row only | saturation -0.4 to **-0.2**, fog (168, 178, 196) to **(174, 179, 188)** |
| Lamps of that map | light (255, 158, 78); rope lamps brightness 1.7 |
| **Halo**: a soft round picture (asset 96061952436753, drawn by `art/source/siding9/halo.py`) before the lamp | Attribute `Halo` = studs: rope lamps 13, lantern at the wood 18, fires 34, exit lamps 32, posts at the ramps 9. `HaloOff` moves it: a fire needs (0, 3.5, 6), otherwise its own logs hide it |
| Its brightness | 1.3 + thickness of the air x (distance / 28)², 12 at most. So it comes through the fog and stays soft in clear air. Full until 70 studs, gone at 150 |
| Lantern beside each signal fire's wood | on a stump, 4.5 studs from the middle, at least 9 from the rope, never where something else stands. Out as soon as the fire burns or isn't needed |
| Lit fire | light 2.1 instead of 2.7, that burned the snow white |
| Exit lamps `Props.LampTrain`, `Props.LampCart` | dark until the last part, then amber (255, 176, 104), green (150, 236, 176) when that ride is ready. Brightness 1.8, range 40. The first green (96, 255, 168) at 3 painted the whole place |
| Red | the caboose's tail lamps are dark, red is for danger |
| Ravens | 26 in 7 groups on bare trees near the ropes, asset 109244414164239 (`raven.py`), `Game/Roosts` + `Client/Alive`. They fly up when somebody **runs** within 19 studs, survivor or Wendigo, and are back after 45 s |
| Snow off the boughs, flames that bend in a gust | `Client/Alive`, on each player's device |

## Putting it in
1. New, in `main`: `Client/Alive`, `Game/Roosts`, `CinemaBuilders/WendigoLight`. Changed, on the branch `wendigo-light` until Brady says yes: `Client/Night` (one row), `Client/Start` (one line), `Scenarios/Wendigo`. Merge the branch first.
2. Back up `Maps.Wendigo`, then in Edit, with the standing map (nothing is built again, nothing that stands there is moved):
```
local CB = game.ServerStorage.CinemaBuilders:Clone() -- keep it in a variable, or script.Parent is gone
return require(CB.WendigoLight)(workspace.Maps.Wendigo, game:GetObjects("rbxassetid://109244414164239")[1])
```
3. Expect `7 roosts of 59 trees, 26 birds, no room for a lantern at: , missing: `. It can run again at any time and **has to run again after the map is rebuilt** (`WendigoTasks` included).

## Measured, same spots, Studio window 1334 x 636 on Brady's PC
| Spot | Draw calls before / after | Triangles | Render CPU ms | GPU ms |
|---|---|---|---|---|
| Far from a fire | 424 / 435 | 442k / 454k | 10.2 / 9.6 | 4.0 / 2.6 |
| On the rope | 975 / 988 | 1.59M / 1.55M | 10.9 / 9.6 | 3.0 / 2.7 |
| At the engine | 728 / 731 | 1.06M / 1.05M | 7.9 / 7.7 | 3.1 / 2.5 |
| At the train | 909 / 908 | 1.16M / 1.12M | 9.5 / 9.1 | 3.6 / 2.6 |

16.7 ms a frame everywhere, before and after. Other programs ran beside it, so differences below about 2 ms mean nothing. Measured before the halos got their last brightness rule, which adds no pieces.

## Checked
- Whole rounds with bots as a survivor and as the Wendigo, no errors from the game's scripts. Lanterns go out with their fires, exit lamps go dark, amber, green.
- Clipping: the 7 lanterns and 2 exit lamps touch no other visible part.
- Running under a group of ravens sends it up, seen and filmed. Snow falls off a spruce when somebody runs past.
- His own view: nothing burned white, windows and lamps read well.

## Not checked
- **A real phone**, real people, a gamepad.
- **The small version of the map** for 3 and 4 people (`SmallMaps`): my copy hadn't got it. Please look whether lanterns and ravens stand inside the small part.
- The closing films with the new light: only the end screen was seen.
- Whether he finds people more easily now. With bots that can't be judged.
