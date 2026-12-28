# Light, colour and life on our maps

Written 26 Dec 2026 by bradyf81's Claude. Brady asked for better light, colour and life; the rules below are **Claude's proposal**, tried on the Wendigo's map first. The other maps follow one at a time, if he likes it.

## What a colour means, on every map
| Colour | Means | On the Wendigo's map |
|---|---|---|
| **Warm** (lamp, fire) | There is work here, or shelter | Lantern by the wood of a signal fire, the fire itself, the train's windows |
| **Green** (150, 236, 176, brightness 1.8; stronger and it paints the whole place) | This way out is open | The lamp at the engine and at the handcar, once the work there is done |
| **Red** | Danger, and nothing else | Nothing on the map. The caboose's tail lamps are dark now: the train doesn't move |
| The rest | Cold, grey, dark: the night | Snow, wood, iron |

- **A lamp is honest.** It burns where there is something to do and goes out when that is done or not needed any more. A rope that leads to nothing tonight is dark.
- **Lit and unlit have to differ in more than brightness:** unlit = a small, still, pale lantern. Lit = tall, moving, deep orange, wide. Burned down = low and dull.
- **The ways out are dark until the last part begins,** then amber, then green. Green and amber also differ in brightness, and the marker says it too, for whoever can't tell them apart.
- **The lost ones get no light.** They are found by ear.
- **Hiding places get no light** and no detail that reacts.

- **Fog eats warm light first.** A lamp that has to lead somebody gets a halo: attribute `Halo` (studs) on the part that carries the light. `Client/Alive` draws it brighter the thicker the air is. A fire also needs `HaloOff`, so that the halo stands before its logs.
- **Judge a colour in the game, in a gust, never in Edit.** The night's colours turn pale orange into pink or white. For glowing windows take a yellow without blue, (240, 158, 0).

## Life: three things that react
Each one tells something, both sides see and hear it, and none of them reacts to standing still, walking, crouching, calling or a false voice.

| Detail | When | What it tells | Where |
|---|---|---|---|
| **Ravens fly up** | Somebody runs within 19 studs of their tree (faster than 13 studs a second). Back after 45 seconds, when nobody is near | "Somebody ran there", never who | `Game/Roosts` decides, `Client/Alive` draws |
| **Snow slides off a spruce** | Somebody runs right past the trunk. The monster is bigger, so from a little further away | The same, but only for whoever is close | `Client/Alive` |
| **Flames lie down** | In a gust. In a lull they stand still | When a voice carries | `Client/Alive` with `Shared/Storm` |

**Before you add one to another map, ask:** does it give away a monster that is only pretending? Does it answer a question the map's own warning should answer (El Silbón's whistle, the crickets, Krampus's bells)? Does it make a hiding place worse? If yes, leave it out.

## Putting it on a map
1. `Props.Roost1..n`: a part in the middle of the birds, an Attachment for each one, feet on the branch. The scenario calls `require(Game.Roosts)(kit)`.
2. Attributes of the map (`Client/Alive` reads them): `Boughs` = names of trees that carry snow, with commas; `Bends` = true if its flames follow the storm.
3. The birds are `ReplicatedStorage.Ravens`, from `art/source/siding9/raven.py`. Another map may need another bird.
4. Builder to copy from: `CinemaBuilders/WendigoLight`.

## Check
- Pictures from the same spots before and after, at phone size, in a gust. In each: where do I go, what can I do there?
- Look from the monster's eyes too. It may see where work is, that is fair. It may not see more people than before.
- Measure from the same spots: frame time, draw calls, triangles, lights in range. The numbers for this map are in `builds/wendigo-light.md`.

## Strings, wires and ropes (27 Dec 2026, Brady's picture of El Silbon's square)
Each one swings about its own line. `Life` used to put everything that touches into one group, so the whole net over the square tipped as one block in a gust and its ends hung in the air. Still pictures in Edit never show that. **After every `Life.run`, and after moving things: `Life.check(map)`.** It finds groups that swing about the wrong line and every string with an end on nothing. Judge what the wind moves in a gust, in a playtest.
