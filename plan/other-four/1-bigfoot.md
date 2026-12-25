# Bigfoot: "Widow Fork"
Widow Fork (a made-up logging camp) among the redwoods of northern California, USA, August 1958.

**In the game since 25 Dec 2026 and can be rolled:** a new body, moves, kill, map, sounds, first-person view and opening film. How it was made: `method/builds/bigfoot.md`. **quindejason's and unchanged:** the scenario, the ground slam, the rings that show him noise. **Proposals for quindejason** are marked below.

**Brady on the first Bigfoot, 23 Dec:** *"yeti and big foot dont look like how i would imagine them like bigfoot should have a more monkey face ig? or gorilla or smth."* **On his kill, 24 Dec:** *"i want big foot to lift someone up in the air and roar and then slam them into the ground."* On the new body, map and film there is no verdict yet.

![Bigfoot in the game](../../art/other-four/bigfoot-in-the-game.jpg)

![The film: the print, the bunkhouse, the loader, the redwood](../../art/other-four/bigfoot-film.jpg)

**In one line:** everything that gets you out is loud, and he hears it. When the crickets stop, he is near.

## The legend
| What the sources say | Status | What we do with it |
|---|---|---|
| August 1958, Bluff Creek, California: road builders find [bare footprints, 16 inches long, round their bulldozer](https://www.smithsonianmag.com/history/surprising-origins-bigfoot-legend-180970045/). A newspaper prints the word "Bigfoot". | Attested. In 2002 a family said that their father had made the prints [with carved wooden feet](https://hoaxes.org/archive/permalink/how_bigfoot_got_his_name) | Year, place, the first scene of the film |
| The same summer: a full fuel drum and a 700-pound tyre were [picked up and thrown](https://www.mentalfloss.com/posts/bigfoot-word-origin-hoax), the men said | A story of the time | He throws a barrel. Drums and tyres lie on the map |
| July 1924, near Mount St Helens: miners say that "apemen" [threw rocks at their cabin all night](https://en.wikipedia.org/wiki/Ape_Canyon) | Attested as a newspaper story. Doubters blame young people from a camp | Rocks on the bunkhouse roof |
| Knocks on trees and long howls at night | Told by people who look for him today | How you know he is about |
| A gorilla can walk upright for a short way, [knees bent, trunk rolling](https://www.nczoo.org/blog/origins-walking) | Fact, zoo studies | How he walks |

**We invented:** Widow Fork, the company, the landslide, that he hunts people, and every number. **Don't:** real witnesses' names, one single origin for the different traditions of Native nations, magic, antlers, glowing eyes.

## Model: match the sheet
9 studs tall, a living gorilla's face with a shut mouth and a pointed crest, arms down to the knees, thick clumped brown fur, grey leather hands and feet. Eyes small and dark under the brow; they shine a dull amber in the roll. Never darker than about 40 of 255, or he turns into a black shape.

## Animation, as built
His closest real animal is **a gorilla on its hind legs.** Small movements, great weight.
| Clip | What happens |
|---|---|
| **Walk and run** | Knees never straight, the trunk rolls over the foot that carries it, the long arms hang and swing late, the head hardly moves |
| **Attack** (`Swing`) | One arm swings round like a club. Hits after 0.4 s |
| **Ground slam** (`Slam`) | Both fists go up and come down after 0.7 s, the same moment as `Abilities.Bigfoot` |
| **Blinded** | One hand over his eyes |
| **Kill** | He lifts you in the air with both hands, roars in your face, slams you into the ground, then beats his chest |
| **In the roll** | He beats his chest while the name stands on the screen |
| **Made, but nothing plays them yet** | `Hurl` (picks something up and throws it, lets go after 1.34 s), poses `Listen` (down on his knuckles, head turned) and `Peek` (leans out from behind a tree) |

## His sense and his abilities (for quindejason)
| | What it does | How survivors know | What they can do |
|---|---|---|---|
| **Sense: ears** (exists, quindejason's) | A ring on the ground wherever somebody runs or an engine works | | Walk. Make noise somewhere else |
| **The crickets** (exists, ours, `Client/Score`) | Survivors only: crickets get quieter from 95 studs and stop at 55. No direction | It is the warning, and the film explains it | Stop running, hide |
| **Ability: ground slam** (exists, quindejason's) | Slows everybody within 42 studs for 3.5 s, 20 s wait | Fists go up 0.7 s before | Get away in that time |
| **Proposal: listen** | Whoever stands still for 1.5 s goes down on his knuckles (`Listen`) and also hears people who **walk** within 60 studs, and doors and wardrobes. Rings fade after 2 s | He is silent then, and the crickets come back as if he had gone | Stand still too |
| **Proposal: throw** | Near a `Drum` or a `Tyre` he picks it up and throws it up to 70 studs (`Hurl`). It doesn't hurt anybody. Within 12 studs it knocks people down for 1.2 s, **and a running engine stalls.** 25 s wait | He has to stand still for 1.34 s, and a roar comes first | Leave the engine, start it again |
| **Proposal: tree knocks** | At a `Knock` tree he knocks three times, and three knocks answer from the tree furthest away. 30 s wait | They hear both and don't know which one was him | The crickets tell the truth |

**How loud he is:** bare feet on soft ground, heard from about 110 studs when he runs. His breathing from 45 studs only, so that the crickets go first.

## Map: Widow Fork, as built
About 520 x 520 studs, 3,588 parts, 44 lights. A creek and its two arms cut the valley in three.
```text
                 NORTH: old forest, fallen giants
     line cabin ---- his den ---- tongue ---- lookout tower
         |                          |              |
     landing (yarder, logs) --- log bridge --- behind the cookhouse
         |                          |              |
     ==== road ==== bridge ==== CAMP: sawshop, cookhouse, office, fuel shed ==== LOADER ==== landslide ====
                                    |
                 SOUTH: two bunkhouses, the boss's shack, slash, woods
```
- **97 hiding places,** `Props.Hide1` to `Hide97`, built like those on the other maps (`Kind`, `Out`, doors with `Shut` and `Open`), 24 kinds. **The ones that belong here:** hollow redwoods, stumps, under the log deck, the cab of a truck, the latrine, slash heaps, the water tank.
- **Six lures,** `Props.Lure1` to `Lure6`: the cook's triangle, a whistle, a truck horn, a chainsaw, a gramophone, an alarm clock. Nothing happens there yet.
- **All names** are at the top of `CinemaBuilders/Bigfoot.luau`.
- **Landmark:** the yellow loader with its boom, and the lookout tower on the hill. **Mood:** warm lamps in the camp, blue fog in the trees, crickets.

## Objective: dig your way out (quindejason's scenario, unchanged)
1. **Fill the loader.** Find fuel cans. One more lies about than is needed.
2. **Mend the line.** Splice the cable boxes, then call for help on the camp radio.
3. **Dig.** The engine runs for 15 s, then somebody has to start it again, until the landslide is cleared (60 s of running). It is the loudest thing in the valley.

The film promises exactly these steps, so please keep them.

### Proposals, so that he can't just stand at one place (Brady's rule for all monsters)
- **Two of the three cable boxes are enough.** Now all three are needed, so he can wait at the last one.
- **Lures against camping.** While the engine runs he knows where everybody is going. With a lure (hold for 2 s, then it makes noise for 12 s, 45 s wait at each) a friend can call him away. For him the ring looks **the same as an engine's**, only he can't tell which it is.
- **The engine should run for longer the more is cleared:** 15 s, 20 s, 25 s. So the end is a sprint and not a siege.
- **Alone:** two cans, two boxes, 45 s of digging instead of 60.
- **If he goes afk** the players win: nothing here needs him to show himself.

## Opening film, as built: 67.6 seconds, told by the narrator
1. **The print.** "Widow Fork, USA, 1958". You kneel beside the bulldozer and lay your hand into a footprint. The camera follows the prints into the trees. *"In August, something walked around the machines. Barefoot... sixteen inches long."*
2. **The bunkhouse.** Rocks land on the roof, one after another, nearer and nearer to the door. Then a full barrel comes through it, and the lantern goes out. Nobody stands outside. *"Then it threw rocks at the men. Then a full barrel of fuel."*
3. **What you have to do.** The road is buried. You fill the loader, a friend mends the line. *"Now the road is buried, and the radio is dead. Fill the loader, and mend the line."*
4. **The crickets.** The engine runs, coughs and dies. Crickets. Then they stop. Far off, once, he leans out from behind a redwood. Black, and three knocks. *"Then dig your way out. But he hears every engine in this valley. When the crickets stop... don't run."*
