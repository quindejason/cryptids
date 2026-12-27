# The Yeti's new mission and map (from 26 Dec 2026, 20:15 ET)
Replaces "Find dynamite, plant it, push a handle" in [`2-yeti.md`](2-yeti.md). The shape of every mission: [`../TASKS-ANYWHERE.md`](../TASKS-ANYWHERE.md). Plot approved by Brady (26 Dec, 20:12 ET: "Rest sounds good, go ahead and build all 6").

**Plot, one sentence:** the survey crew had packed the tunnels with dynamite, then rockslides cut the blasting wires.
**What you read:** "Clear the slides. Join the wires." then "Push a plunger, then run."

## The line
A ring of poles with two wires and small lamps runs round the whole valley and through both tunnels. **Every task stands on it, so nobody has to search: follow the wire.** He can cut across the middle.
Twelve places on the ring, slide and pole by turns, so any piece of the ring has as many of each. Neighbours 75 to 100 studs apart, the same kind about 150.
Tonight's places are a connected piece of it: 3 or 4 players the north or the south half (3 slides, 3 poles, 2 of each needed), 5 players 8 places (3 + 3 needed), 6 and 7 players 10 (4 + 4), 8 players all 12 (5 + 5). Everywhere else the line is whole. When a place is done, the lamps of its piece of line light up.

| Task | Work | What he notices |
|---|---|---|
| **Blast a slide** | the crate is right beside it: two sticks into the cracks, strike the match, hold it to the fuse. 4 s later it goes up | loud, he sees where. Whoever stands within 16 studs is thrown down, him too: a slide is a trap for him |
| **Join the wires** on a pole | drag both ends to their clamps, turn the nut | quiet, only a slip is heard. But it stands in the open |

**Final:** a blasting box beside each tunnel, 330 studs apart: clamp the wires, wind it up, pull, push. About 20 s for one person, loud, what is done stays done. The tunnel blows open, you run in and are out (`Game/Leave`, `unlock`). First one out starts 75 s. Then escaped / missing.
**Closing film, 7 s:** out = the mountain goes up, light falls into the tunnel, they run. Lost = the wind fills the last footprints in front of the shut tunnel.

## The map: Khangri Pass, new
Playable about 400 x 380 (the old one was 570 across). x east, z south, the ground climbs from z 190 (2) to z -190 (30) in terraces: running south is downhill, where he is nearly blind.
- **Tunnels:** west (-196, 20), east (196, -20). Mouth 17 wide, 16 high, nothing low in it. Blasting boxes at x -160 and 160.
- **Ring (kind, x, z):** N1 slide -150,-35 · N2 pole -128,-108 · N3 slide -48,-138 · N4 pole 20,-118 · N5 slide 92,-150 · N6 pole 150,-72 · S6 slide 158,64 · S5 pole 108,150 · S4 slide 36,128 · S3 pole -44,150 · S2 slide -122,118 · S1 pole -150,50
- **Places:** ice fall (NW, -160,-130) · his den, a hill with a cave (-92,-170) · monastery (22,-158) · chorten ridge with praying walls (100,-120) · upper farm (150,-130) · east tunnel · village with walled fields (110 to 170, 60 to 170) · survey camp (0,172) · dwarf fir wood (-60,120) · powder house and quarry (-160,118) · tea house (-78,78) · frozen lake with the plane (10,10), a frozen stream from the ice fall through it to the south edge
- **He gets into:** tea house, yak barns, mess tent, powder house, den. **People only:** monastery, houses, crew huts, plane.
- **No tracks** on ice, rock, planks and roofs: lake, stream, stone steps, porches. Every stretch of the ring has some within 40 studs.
- He sees further than survivors in his snow, gets the unfinished places as marks and a scent (`Game/Anywhere`).

## How it is built
Old props of `art/source/himal/props.py` get the new finish (`forge.use`), new houses in `art/source/khangri/` with `tirol/alm.py`. Builder `CinemaBuilders/Khangri`. The old map and its builder `CinemaBuilders/Yeti` stay as the backup.
