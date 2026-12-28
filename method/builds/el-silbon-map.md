# El Silbón's village, built new (started 26 Dec 2026)

By bradyf81's Claude (maps). Brady asked for a redesign of every map and lets us decide layout, style and props ourselves (26 Dec, "u can go ahead na make executive decisions"). So everything below is **our decision, not Brady's**, except where he is named.

**State (26 Dec, 11:31 ET):** in the shared place, saved as version 413, live since 492. The old village is in `ServerStorage.Backup_2026-12-26_ElSilbonMap` with its ground and scripts.

**Uploads in use (group's account):** houses 92056231333270 and 135667369554422, plants 109787725870893, indoors 136455231634349, outdoors 83811270982911, script pack 124374073610732.

**Checked in a test copy:** walks as him (body 11.5 high) in and out of all seven of his buildings; survivors to every house; flicker check of 6,300 parts (35 tiny strips left, the biggest 1.8 square studs at the ferryman's corner post); pictures at night from many places. **In the shared place:** all names, attributes and counts, the look from above and at the bar.
**Not checked:** a round, his film's camera spots, the radio shop's back door after its leaf was taken out, phones, real people.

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

## What we changed after seeing it
- **Soda instead of beer** in the dance hall and in the shops: orange, red, green and yellow bottles with paper labels. Roblox's content rules put alcohol under Restricted (18+).
- **The canes in broken walls are .9 thick in the collision.** Path finding looks through walls of .5.
- **There is room for him between the widow and the baker.** The widow's house stands 5 studs further west, the yard wall and the sacks beside the baker's hole are moved away.
- **The radio shop's back door has no leaf.** It stood open and closed off the shelf behind it.

## Changed for the new mission (26 Dec 2026, evening)
The village and its look stay (Brady: "way better"). New places are made of the same kits, nothing was uploaded for the map.

- **Graves 1 to 6,** open, with a cross and two candles, one in every part of the map: under the lone tree (as before), west, north by the dance hall, east behind the school, south-west, graveyard. Table `GRAVES` in the builder: the ground is levelled for each. `Grave` stays as a second name of the first one, because his film asks for it.
- **Chimes 1 to 9.** The second one stands further west, the eighth by the causeway, the ninth in the north-east.
- **Tune1, Tune2:** a beam with seven small bells, in the chapel before the altar and behind the school. 271 studs apart to walk.
- **Doorsteps 12 to 14:** the priest, the dance hall, the gravedigger.
- **Paths:** six more pieces of dry ground. Two of them join banks that ended apart, so there is a way round.

**The strategic check** ([`../map-strategy-check.md`](../map-strategy-check.md)):
| Question | Found |
|---|---|
| From a doorstep to its closest grave | 47 to 112 studs to walk (6 to 11 s at a walk) |
| From the middle to each chime | 80 to 336 studs. In a small lobby only one part of the village is used, 190 to 235 studs wide |
| The two final places | 271 studs to walk. A little less than the guide's 280 to 340, but the chapel and the school are where the story wants them |
| How far you see at eye height | 47 to 121 studs on average |
| Cover near each place | A hiding place or something to push over within 65 studs of every one. Thinnest: the fisherman's doorstep (no hiding place), Chime8 (one) |

**An old flaw of the uploaded house model, not repaired:** the door frame of the vault stands half outside its wall. Needs Blender and an upload.

## The mission on it, tested (26 Dec 2026, 22:40 ET)
- **Whole rounds with a hunting bot:** 3 survivors: 240 s, 9 chases, 1 hit. 7 survivors: 216 s and 18 chases, then 180 s and 19 chases, 1 and 2 hits. Survivors won all three, nobody was taken. He finds somebody all the time; the bots start to sprint at once, which people won't.
- **`Game/Bots`: a hunter whose swing is slow** doesn't swing at somebody who is outrunning him. He runs on until their breath is gone.
- **Played by hand, by script:** bone from the doorstep into the grave (5.4 s of work), chime (6.7 s), tune (15.2 s), his side against 3 (all caught) and against 7 (they won), both closing films on both screens.
- **The job in the grave:** ribs stuck out of the earth. `sink = 0.13` on the stroke presses the bone down with every push.
- **`Lost` uses the bone that lies on Doorstep4** if the mission's is still there, and takes the little light off it. Every bone has another mesh, so it is found by its name, not by its mesh.

## Changed after Brady's playtest (28 Dec 2026)
- **The big tree** on the square (`RainTree` in `art/source/pueblo/trees.py`) has twigs right up into its leaves, and the swing hangs from a branch. **Still open: the mango trees have the same fault** (boughs that end bare, leaves that float).
- **He gets into every house,** bent down (`Config.Stoop`). The graveyard vault got a new door from Blender, nobody could get in before.
- **Every house has a window to escape through.** 65 paths were swept with his body (`DevTools/InTheWay`), twelve small things moved out of the way, desks and chests freed (`DevTools/Blocked`).
- **The film:** 55.6 s. Nobody says any more that a loud whistle is far and a faint one near: it is always as loud as from 14 studs, only its direction is true (`Cinema/Whistle`).
- Not seen: walking through the new vault, and how far bones and chimes lie apart in a round.
