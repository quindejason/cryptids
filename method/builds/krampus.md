# Krampus: body, village, costumes, film and sounds
- **Made by, and when:** bradyf81's Claude, 24 and 25 Dec 2026
- **Status:** **in the game and can be rolled.** Brady had his kill changed on 24 Dec ("he picks them up and throws them in his basket"). No verdict yet on the bigger map or on his film with the narrator. Since 25 Dec, 19:55 ET with his own mission, "Fill the boots"
- **Goal and references:** `plan/our-four/3-krampus.md`, `art/our-four/krampus-sheet.png`
- **Pictures:** `art/our-four/krampus-map.jpg`, `art/ui/photo_Krampus.png` (his case photo: a row of costumes, and the last one has feet)
- **How things plug in:** `method/builds/our-place.md`. Only what is different here is below

## What there is
| Piece | Where |
|---|---|
| Body, coat, gear (basket, chains, bells, birch), rig, moves, first-person view | `art/source/krampus/`, uploaded as 96202903339798 (before the bigger basket: 139755488022676, that body is in `ServerStorage.Backup_2026-12-26_KrampusBody`) |
| The costumes on their stands | `art/source/krampus/costumes.py`, made from his own body, uploaded as 104203315909003 |
| The village's houses and props | `art/source/alpine/`, uploaded as 76298265802471 |
| Mine, mill, bridge, barns, straw figures, bus | `art/source/alm/props.py`, uploaded as 87329246074839 |
| The map, 4,751 parts, at (14000, 0, 0) | `CinemaBuilders/Krampus`. `require(copy)(Vector3.new(14000, 0, 0))` builds it again in about 2 seconds |
| The film, four long takes, 59 s | `Cinema/Films/Krampus`, told by the narrator of the roll |
| Sounds: bells that ring with his steps and stop, birch, chain, roar | `art/source/krampus/sounds.py`. Ids in `Shared/Audio` |
| Signs of the doors and on the gifts | `art/ui/signs.png`, `Art.Signs`, `Cinema/Tag` |

## His mission since 26 Dec 2026, evening: Saint Nicholas isn't coming
`Game/Scenarios/Krampus` on the shared pieces (`plan/TASKS-ANYWHERE.md`). Brady chose the two kinds of work, the bells and that there is no way out for each of them; the rest is our own default.
**Plot in one line:** Krampus may take somebody from every house the saint hasn't been to, so the players do the saint's work and then call him.
- **Boots** (`Props.Boots1..13`, one pair a house): empty at the start, a present lies 12 to 21 studs away (`Points.Presents`, names `<pair>_<1..3>`). Any present fits any boots, a lost one lies there again after 7 seconds. Six gifts into six boots, 11 s.
- **Shrines** (`Props.Shrine1..13`, flames `ShrineLight<n>_<1..3>`): strike a match, hold it to a candle, three times, because the wind takes every match. 12 s. Every candle burns at once for everybody.
- **One rule for the eyes: what is dark needs you, what burns is done.** Places that are not needed tonight are done already and burn dimly, so nobody walks to one for nothing.
- **Which places tonight** (28 Dec 2026, for Brady's playtest): 150 studs between two of a kind, 60 between the kinds, none within 95 of where they start. The signs over boots, shrines and presents show only after you have seen the thing with your own eyes (`kit:marker`, `seen`). `builds/krampus-polish.md` has all decisions of that day.
- **The big bell** (`BellSpot1` church, `BellSpot2` belfry at the mine): fourteen pulls, about 19 s, one person, every pull is heard in the whole valley, what is done stays done.
- **The end:** he bends down, he is driven out, then a film of 7 s (`Client/Closings/Krampus`): he is dragged off, the basket stays, the saint comes up the lane. If everybody is missing: he stands among the costumes behind empty boots.
- **The two bells are 246 studs apart,** a bit under our rule of 280 to 340. The mouth of the mine has rails, a lamp and a clear way, every place further off had none of them. Look at this first if he can guard both.
- **Bots only, tasks 10 to 12 s:** see the log in `CHANGELOG.md`, 26 Dec.

## What makes him him
- **The limp:** the hoof comes down like a hammer, the clawed foot is dragged after it. Both make their own sound. Brady: like the closest animal, and subtle. The animal is a goat on its hind legs.
- **The bells:** everything he wears swings on after he has stopped. When he stands still among the costumes, all of them are silent.
- **The kill, 2.6 s:** by the collar, a shake, over the shoulder, into the basket. The victim's own screen goes dark in there. Since 26 Dec the basket is big enough for a grown person (3.0 wide, 3.9 high, 2.6 deep). His fur is black on white snow: `Client/KillCam` hangs its lamp right in front of him (`CLOSE`), or only the snow gets lit.
- **The lash (26 Dec):** straight down in front of him, the twigs count. It lands 0.28 s after the click and reaches 11 studs; 4 studs beside him it misses. Numbers in `Shared/Swings`, read with `DevTools/ArmPath`. Checked with `DevTools/SwingBench`, 14 of 14.
- **The joke of the map:** every costume stands on a post. One of them has feet. The film, the case photo and the hiding place `Costume` all use it.

## What failed, and what fixed it
- **His film was black in a real round:** a game script may not read a `SurfaceAppearance`'s maps. It goes by the names of the parts now.
- **The ground of a map with a mountain:** `MapKit` was made for flat maps. It has `Rows` (height), `Skin` (how deep the snow lies on the rock), `Dry` (no water, so that low ground still finds its floor) and `under` as a function (a tunnel).
- **Snow on the ceiling of the mine:** the surface material went 9 studs deep. 5 is enough.
- **The path finder says "no path" for the first seconds of a round.** Ask again later before you change the map.
- **In Edit, far ground is drawn coarsely:** the bus looked buried and the sleigh was gone. In play both stand where they should. Judge a map in play.
- **A flashlight follows a filming camera slowly.** After a cut, wait about a second before the shot begins.
- **Branches in front of hiding places:** the builder now plants no tree where somebody has to stand.

## Tested on 25 Dec 2026, on one PC
A whole round as him on the bigger map, in first person: hunting, blinded by a flare, first hit, three kills, "Krampus won", the case file. Being caught by him as a survivor. About 60 frames a second. **Untested:** his chain on the new map, phones, controllers, several players. No person has listened to his sounds yet.
