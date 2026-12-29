# Closing scenes when the monster wins, and the kill as the caught one sees it (29 Dec 2026)
- **Status:** seen in test copies with bots, on the branch `claude/project-thread-pqyixc`. Brady hasn't seen them yet.
- **What Brady asked for:** "Also the ending when a monster wins needs to be refined rn its js a random camera angel and the model disappears or smth" and "make sure players are pulled in third person during a kill as well".

## The scenes, 5 to 8 seconds each
The monster is in the picture from the first frame to the results, and goes on breathing behind them (`stage.stays()`). Each one shows what is lost, not a pose:
| Monster | Scene |
|---|---|
| Bigfoot | beats the crew's truck dead: it starts twice under his fists, then its lamps are out and he turns to us |
| Krampus | up the lane with everybody he caught in the basket; house after house goes dark, at the last lamp he looks back |
| Wendigo | along the train, window after window goes out, then he calls with a lost woman's voice |
| Yeti | their tracks end at the shut tunnel where he stands, the wind fills them; he turns round, sees one more, and roars |
| El Silbón | counts them into his sack on a doorstep, one bone each, leaves one there, and whistles faintly: that is how close he is |
| Skinwalker | stands before everybody whose shape he has now; their lamps go on one by one, all in the left hand, then all of them look at us |

## How it works
- `Game/Round` sets how the night ended ("Lost" also when the clock ends it with people alive), `Config.closing(id, how)` how long the film is, `Client/Closing.play` gives the film its `stage`: a copy of the monster that `Client/Bodies` moves, copies of people, lamps of its own, a floor to stand on.
- **Always the same place on the map,** where something of the mission stands. So walls, corners and hiding places of the last kill can't get into the picture.
- It begins with 1.2 s of black in which only sounds are heard: lamps and bodies come to rest there.

## What went wrong, so look for it
- **A copy of somebody who died is limp and straightens itself later.** A head measured on it hung in the air beside Krampus's basket. Take the head and what is welded to it, anchor it, place it from the basket.
- **Whoever was carried off is invisible, their torch is not:** two flashlights hung in the air. The server notes what each part was (`Whole`), `Closing.copy` puts it back.
- **Screens that are hidden for the film must not all be switched on again:** the chest's menu stood in the next round (`OPENS`).
- **Light in the mist (a Beam) seen from the side is a flat wedge with a hard edge** across the monster. Off for the scene, the lamps stay.
- **The kill:** black fur fills the picture of whoever stands before Bigfoot or Krampus, so these two begin outside at once (`FACED`). Krampus lifts them over his head: 20 % farther away (`AWAY`). The Wendigo's ice stays until it is clear who lives, every black lies over it (`Lens`). No prompt while somebody is caught (`Controls`, `Hud`).

## Tools
`tools/film_lines.py` checks that no line is cut off. `DevTools/FilmWalk` walks a film's people and camera against the map: a film breaks when the map changes, so run it after every change to a map.
