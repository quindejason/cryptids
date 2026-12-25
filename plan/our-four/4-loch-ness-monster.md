# The Loch Ness Monster: "Front Page"
Inverdhu (a made-up village) on Loch Ness, Scotland, October 1934. **Brady chose this monster. The rest is proposed, not approved.**

**In the game since 25 Dec 2026 and can be rolled:** body, moves, kill, map, sounds, first-person view and opening film. How it was made: `method/builds/loch-ness.md`. **Still to build (quindejason's side): the objective and the abilities below.** What stands there now is a stand-in.

![In the roll, its film, and the darkroom](../../art/our-four/loch-ness-in-the-game.jpg)

![Brady's reference sheet](../../art/our-four/loch-ness-monster-sheet.png)

**In one line:** in every other case you run from the monster. Here you have to take its picture.

## The legend
| What the sources say | Status | What we do with it |
|---|---|---|
| Spring 1933: a hotel manager and her husband see something [roll and plunge like a whale](https://www.inverness-courier.co.uk/news/explained-what-sparked-the-mystery-of-the-loch-ness-monster-309671). The *Inverness Courier* prints the word "monster". | Attested | We are newspaper people |
| July 1933: the Spicers see it [cross the road](https://en.wikipedia.org/wiki/Loch_Ness_Monster) in front of their car: about 25 feet long, 4 feet high, with a long, waving neck | Attested | Size, and **it hunts on land** |
| January 1934, about 1 a.m.: a motorcyclist nearly hits it. [Small head, long neck](https://www.historic-uk.com/HistoryUK/HistoryofScotland/Loch-Ness-Monster-Sightings-On-Land/), flippers, large oval eyes. | Attested, and [perhaps an otter or a seal](https://en.wikipedia.org/wiki/Loch_Ness_Monster) | Model |
| Summer 1934: twenty men with cameras [watch the loch for five weeks](https://en.wikipedia.org/wiki/Loch_Ness_Monster). None of their 21 photographs proves anything. | Attested | Our job |
| The famous 1934 "Surgeon's Photograph" was [a model on a toy submarine](https://www.nationalgeographic.com/history/article/loch-ness-monster-legend) | Hoax | A rival's fake picture as a joke on the map. Don't copy the real one. |
| Up to [754 feet deep](https://en.wikipedia.org/wiki/Loch_Ness), and black with peat | Fact | You can't see it under water |
| A sixth-century saint [drives off a beast](https://www.nationalgeographic.com/history/article/loch-ness-monster-legend) in the River Ness | Attested, written down about a century later | One carved stone |

**We invented:** that it hunts people, the pier, the ruin, the bridge, and every number. A [2018 DNA survey](https://en.wikipedia.org/wiki/Loch_Ness_Monster) found no reptile, only a great deal of eel.

## Why it is fun
- **Everybody on Earth knows it,** and nobody expects it to come out of the water.
- **Your photograph becomes the front page.** At the end the game shows the real shot a player took, with their name under it. People will post that.

## Solving the three hard parts
| Problem | Answer |
|---|---|
| It lives in water | The whole map is shore. Survivors never go deeper than the waist. Water is its fast lane, not theirs. |
| Boats are hard to build | There are none to ride. You leave by car. |
| It is huge | The body stays outside. **The neck comes in,** through doors and windows. |

## Model: match the sheet
- **Outline:** small head, long curved neck, round back, four long flippers, thin tail. The shape everyone draws.
- **Size: as built, 36 studs** from nose to tail. The resting head is 11 to 12 studs up, it can reach 14. (The plan said 27, the real 25 feet. On the sheet the neck and tail are much longer than that.)
- **Materials:** wet slate-blue skin, pale speckled belly, a few strands of green weed. **It shines, because it is wet,** and it is the only one of ours that does.
- **Real animal first:** a seal's weight on land, a swan's neck in the water. Wrong part: the neck bends where it shouldn't.
- **Eyes:** small and brown. They shine pale green in a flashlight.
- **Rig:** its own skeleton, because it has no arms or legs. `Root`, `Spine1`–`Spine3`, `Neck1`–`Neck8`, `Head`, `Jaw`, two bones per flipper, `Tail1`–`Tail5`. This needs new movement code.
- **Change from the sheet:** turn the red scratches into old pale scars. **Avoid** looking like a dinosaur film: no roar. It hisses, clicks and breathes.

## Animation, as built (25 Dec)
Its closest real animals: **a sea turtle's flippers, a swan's neck, a heron's strike.** Small movements, nothing exaggerated.
| Clip | What happens |
|---|---|
| **Swim** | Front flippers beat, back ones follow late. The neck stands out of the water, the back just shows. |
| **Move on land** | Both front flippers reach and pull, the chest drops onto the ground after every pull, the tail drags. The head stays still while the body heaves. |
| **Attack** | The neck folds back like a heron's, then one straight snap as long as the neck. Reach 13.4 studs, so it comes through doors and windows. |
| **Stunned** | The neck falls to the ground, the jaw hangs open |
| **Kill** | It takes you by the middle, lifts you high, shakes you, throws you up and swallows you head first, as a heron does with a fish. Your own view goes up with you, then into the dark. |
| **In the roll** | Curled in its bay with its head in profile. Then it raises its neck and opens its jaw. No roar: it hisses. |

## Abilities (for quindejason to build)
**What is there now, in `Combat.luau` (`Abilities.LochNess`), is only a first version of Black Water.** Everything else in this table is a proposal.
| | What it does | How survivors know | What they can do |
|---|---|---|---|
| **Sense: Ripples** | Anybody who touches the water, or **runs** on wet planks, sends out rings that it feels from 90 studs: a ring on its screen at that spot for 2 s, not a picture of the person. A camera flash shows the photographer for 3 s. | The water round your feet trembles | Stay on stone and grass. Walk on the pier, don't run. |
| **Ability: Black Water** | In the water it sinks completely out of sight for 7 s and swims 8 studs a second faster. 18 s wait. It can strike straight out of it, once. On land it only hisses. | A line of bubbles runs ahead of it. The bubbles are the fair part, so don't leave them out. | Get 14 studs from any water |
| **Second ability, if one is wanted: Long Neck** | On land, near a door or a window, its head goes 14 studs in and round one corner. 14 s wait. If it misses, the head is stuck for 1.6 s. | **Water drips on the sill,** and the window goes dark. The film teaches this: "If it drips on you, don't look up." | Step back from openings. A flare at the head sends it out. |
| **Speed** | Land 14, water 24. A survivor runs 18. So it loses every chase on land and wins every one in the water. | Stones rattling, wet slaps | Go uphill, away from the shore |

**How loud it is:** nearly silent in the water, loud on land. That is its trade: fast and quiet, or on land and heard.

## Map: Inverdhu, as built (25 Dec)
About 524 x 524 studs, 3,477 parts, 109 lights. **Water is its road:** the loch along the south, a canal from the east and a burn from the west, so nobody is ever far from it. The uplands in the north are the safe, slow way round.
```text
                      NORTH (moor, pines, sheep, peat)
     croft ------ hill path ------ kirk ------ peat bank ------ croft
       |                             |                           |
     burn ---- houses ---- shop ---- HOTEL (darkroom) ---- GARAGE (press car)
       |                             |                           |
     ruined tower --- boathouse --- quay --- LONG PIER --- canal and swing bridge --- way out
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~ LOCH NESS ~~~~~~~~~~~~~~~~~~~~~~~~~~~
```
- **86 hiding places,** `Props.Hide1` to `Hide86`, built like those on our other three maps (`Kind`, `Out`, doors with `Shut` and `Open`). 26 kinds. **The ones that belong to this map:** reeds, upturned boats, box beds, drying nets, the darkroom, a tent, a police box, a wrecked boat. A path leads to every one.
- **It should get to some of them:** its neck fits through every door and window. Boats, reeds and nets by the water are the quick and risky ones, the uplands are safe and far.
- **All names for the objective** are at the top of `CinemaBuilders/LochNess.luau`: 2 cameras, 5 boxes of flash bulbs, 7 cases of plates, the darkroom, 5 empty prints that can show a picture, the car, the swing bridge, the capstan, and where its tracks and its breath are.
- **The bridge:** `Props.SwingBridge` has the attributes `Open` (as it stands) and `Shut`. Both are CFrames for `PivotTo`. The bars of the capstan turn round their pivot.
- **Landmark:** one lamp at the end of a long pier. **Mood:** mist, no wind, water like black glass. The ruin is an invented one, not Urquhart Castle.

## Objectives: get the story out
1. **Find.** The camera, a box of flash bulbs, and glass plates, spread between the hotel, pier and garage. Flash bulbs [existed by the 1930s](https://collection.sciencemuseumgroup.org.uk/objects/co16945/sashalite-photoflash-bulb-flash-bulb).
2. **Fix.** Take **three pictures** and develop each one in the darkroom, 15 seconds in red light with one window. Its head, its back and its tracks all count. Closer is better.
3. **Finish.** Load the car. The canal bridge is open, so somebody cranks it shut, over the water. More hands are faster. Then drive.

**It exploits:** to win, someone has to stand still and look at it. **Choice under pressure:** a safe, blurry shot of a hump, or one more step for the front page? The flash dazzles it for a second, and tells it exactly where you are. **Alone:** tracks alone are enough, and the bridge turns with one person, slowly.

**If the monster hides all round:** it still has to come up to breathe, and it always leaves tracks. So nobody can stall the game.

## Opening film, as built: 59 seconds, told by the narrator
1. **The pier.** "Inverdhu, Scotland, 1934". A photographer screws in a bulb and walks to the end. Rings on the water. *"Every newspaper wants a picture of it. It feels every step."*
2. **Behind the photographer.** One flash: nothing. A second flash: it stands over them. Dark. A hat and a camera on the boards. *"The last photographer got close enough."*
3. **The darkroom.** That picture comes up in the tray, in your hands. Something passes the window. *"You need three more pictures. Stay away from the window."*
4. **From the water.** The bridge turns, you stand on the quay with a lamp. A drop falls on you. You look up. *"Then get them over the bridge. If it drips on you, don't look up."*

**Ending, last detail:** the front page rolls off the press with your photograph on it. The camera moves in. Behind the monster in the picture there is a second neck.

## Respect and facts
- Never use real witnesses' names or the real newspaper photographs. The case photo and the picture in the film are our own.
- No dinosaur film: no roar, and no attack that looks like one.
