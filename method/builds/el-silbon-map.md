# El Silbón's village, built new (started 26 Dec 2026)

By bradyf81's Claude (maps). Brady asked for a redesign of every map and lets us decide layout, style and props ourselves (26 Dec, "u can go ahead na make executive decisions"). So everything below is **our decision, not Brady's**, except where he is named.

**State:** plan written, first models in work. The old map stands untouched in the place. Nothing here is in the game yet.

## The idea in one line
The only warm map we have: coloured bulbs over an empty dance floor, a radio still playing, and black water all round it.

## What stays
The village keeps its shape and its coordinates (524 across; chapel west, school east, five houses south, causeway north to the grave, ranch, field, palms, graveyard, herons outside). People who know the map still know it. All names the scripts use stay: `Doorstep1..11`, `Hide1..36`, `Niche1..7`, `Altar`, `Grave`, `Kennel`, `Radio`, `Bell`, `SchoolBell`, `Barge`, every `Flame` and `Bulb` with its light inside.

## What gets new
Every house, tree and prop. The old ones were blocks with a picture on them.

| Place | What it is now | Can he get in? |
|---|---|---|
| Widow's house (1), harpist's (3), ranch hand's (5) | Low, 10.5 high, lime over clay and cane, deep porch, doors for people | **No** |
| Baker's (2), midwife's (4) | Higher; the rain has taken a whole wall, the canes stick out | **Yes**, through the hole, 8 wide |
| Radio shop | Flat front, shop shutter half torn off | **Yes**, through the shop front |
| Chapel | White, with a bell gable, doors two storeys high | **Yes**, through the big doors. Sacristy door and a window only for people |
| School | One long room, a corner fallen in | **Yes**, through the corner |
| Ranch | Tiled roof, long gallery, hall open to both sides | **Yes**, through the hall |
| Ferryman's hut, cheese house, field house, fisherman's hut on stilts | Cane walls, palm roofs | **No** |
| Caney, plaza, dance floor | Open on all sides | Everybody |

Every house has two ways out, one of them a window to jump through, on another side than his entrance.

## Rules for this map
- **Sizes:** El Silbón is 11.5 high and 3.6 wide. His openings are 8 wide and 12.6 high. Doors for people 4.5 x 7.5, porches 7.6 high at the edge.
- **Something to jump every 40 to 60 studs:** yard walls of clay 2.8 high, feed troughs, boats, the barrier of the dance floor. Dead palms to push over (`Topple1..12`).
- **Finding the way at night:** every place has its own light. Bulbs = plaza. White lantern high up = chapel. Blue-green tube = radio shop. Row of candles in tins = the causeway to the grave. A bare ceiba stands over the grave, black in front of the moon.
- **Inside walls** no darker than rgb(90, 74, 60), better lime: a flashlight has to show something.
- **Brady's wishes from the old map** (26 Dec): puddles you can't see through like glass; no brick lines that glow green in the flashlight; the bench not sunk into the ground; roots that don't look like sawn logs; porches to hide under; doorsteps every avatar can climb.
- **Room for the second objective:** `Chime1..7`, chimes of bone and cane, one at each of seven places far apart.

## How it is made
`art/source/pueblo/`: `clay.py` (walls of clay and cane, roofs of palm and tile), `houses.py`, `trees.py`, `goods.py` (indoors), `outside.py` (outdoors). Finished with `tools/forge.py`, notes read by `CinemaBuilders/Forge`. The map is `CinemaBuilders/ElSilbon.luau` (the old one moves to `archive/` when the new one is in).

- **Walls:** the lime is a skin of its own with real holes. Under it lies clay, and canes across it. So a wall can lose its lime, and a fallen wall has an edge you believe.
- **Surfaces** (Poly Haven, CC0): Thatch, PalmBark, RedMud, Pasture, OldBrick.
