# The Loch Ness Monster: "The Last Steamer"
Inverdhu (a made-up village) on Loch Ness, Scotland, October 1934.

**In the game since 25 Dec 2026 and can be rolled:** body, moves, kill, map, sounds, first-person view, opening film, and a **first version of the objective that can be played and won.** How it was made: `method/builds/loch-ness.md`. **Still to build (quindejason's side):** the rest of the objective and the abilities below.

**Brady, 25 Dec, 13:33 ET:** the animations are "SICK". The neck had to become smooth, without sharp bends and without running into itself (done). *"i dont think the objective should be to take pictures of it cuz then it can just afk. And the players cant win so prob rework the objective and make a new cutscene off of that."* So "Front Page" with its three pictures is gone. The new objective below is Claude's proposal: Brady was told about it and has seen the new film, and has not answered yet.

![The new film: she goes past, the lamp, faster than you, too late](../../art/our-four/loch-ness-steamer-film.jpg)

![Brady's reference sheet](../../art/our-four/loch-ness-monster-sheet.png)

**In one line:** the bridge is out, and the last steamer can't find you in the mist. Light the harbour lamps, listen for her horn, and run down the pier.

## The legend
| What the sources say | Status | What we do with it |
|---|---|---|
| Spring 1933: a hotel manager and her husband see something [roll and plunge like a whale](https://www.inverness-courier.co.uk/news/explained-what-sparked-the-mystery-of-the-loch-ness-monster-309671). The *Inverness Courier* prints the word "monster". | Attested | The year and the mood |
| July 1933: the Spicers see it [cross the road](https://en.wikipedia.org/wiki/Loch_Ness_Monster) in front of their car: about 25 feet long, 4 feet high, with a long, waving neck | Attested | Size, and **it hunts on land** |
| January 1934, about 1 a.m.: a motorcyclist nearly hits it. [Small head, long neck](https://www.historic-uk.com/HistoryUK/HistoryofScotland/Loch-Ness-Monster-Sightings-On-Land/), flippers, large oval eyes. | Attested, and [perhaps an otter or a seal](https://en.wikipedia.org/wiki/Loch_Ness_Monster) | Model |
| Summer 1934: twenty men with cameras [watch the loch for five weeks](https://en.wikipedia.org/wiki/Loch_Ness_Monster). None of their 21 photographs proves anything. | Attested | Tents, cameras and a police box stand about on the map |
| The famous 1934 "Surgeon's Photograph" was [a model on a toy submarine](https://www.nationalgeographic.com/history/article/loch-ness-monster-legend) | Hoax | Don't copy the real picture anywhere |
| Up to [754 feet deep](https://en.wikipedia.org/wiki/Loch_Ness), and black with peat | Fact | You can't see it under water |
| Paddle steamers carried people and mail on Loch Ness and the Caledonian Canal [until 1939](https://en.wikipedia.org/wiki/PS_Gondolier) | Fact | The way out. Ours is invented: the *Morag* |
| Small harbours showed ships the way with paraffin lights, often [two in line](https://en.wikipedia.org/wiki/Leading_lights) | Fact | The objective |
| A sixth-century saint [drives off a beast](https://www.nationalgeographic.com/history/article/loch-ness-monster-legend) in the River Ness | Attested, written down about a century later | One carved stone |

**We invented:** that it hunts people, the pier, the ruin, the bridge, and every number. A [2018 DNA survey](https://en.wikipedia.org/wiki/Loch_Ness_Monster) found no reptile, only a great deal of eel.

## Why it is fun
- **Everybody on Earth knows it,** and nobody expects it to come out of the water.
- **You see how you are doing from anywhere:** every lamp you light glows over the whole village. The monster sees it too.
- **The last run is always the same and never the same:** her horn, a long run over planks, with black water on both sides, and it is faster than you down there.

## Solving the three hard parts
| Problem | Answer |
|---|---|
| It lives in water | The whole map is shore. Survivors never go deeper than the waist. Water is its fast lane, not theirs. |
| Boats are hard to build | Nobody steers one. The steamer comes by herself, and you only step aboard. |
| It is huge | The body stays outside. **The neck comes in,** through doors and windows. |

## Model: match the sheet
- **Outline:** small head, long curved neck, round back, four long flippers, thin tail. The shape everyone draws.
- **Size: as built, 36 studs** from nose to tail. The resting head is 11 to 12 studs up, it can reach 14. (The plan said 27, the real 25 feet. On the sheet the neck and tail are much longer than that.)
- **Materials:** wet slate-blue skin, pale speckled belly, a few strands of green weed. **It shines, because it is wet,** and it is the only one of ours that does.
- **Real animal first:** a seal's weight on land, a swan's neck in the water. Wrong part: the neck bends where it shouldn't.
- **Eyes:** small and brown. They shine pale green in a flashlight.
- **Rig:** its own skeleton, because it has no arms or legs. `Spine`, `Chest`, `Rear`, `Neck1`–`Neck9`, `Head`, `Jaw`, `Tail1`–`Tail6`. **A front flipper has a shoulder, an elbow, a wrist and a hand** (`Flipper1`–`Flipper4`), a hind one a hip, a knee and a foot (`Fin1`–`Fin3`), and each has one more bone for the flesh round its root (since 25 Dec, 15:20 ET).
- **Change from the sheet:** turn the red scratches into old pale scars. **Avoid** looking like a dinosaur film: no roar. It hisses, clicks and breathes.

## Animation, as built (25 Dec)
Its closest real animals: **a sea turtle's flippers, a swan's neck, a heron's strike.** Small movements, nothing exaggerated.
| Clip | What happens |
|---|---|
| **Swim** | Front flippers beat like wings, in a wave from shoulder to tip, and turn their edge as they go. Back ones follow late. The neck stands out of the water, the back just shows. |
| **Move on land** | Both front flippers reach, plant the whole hand and pull, then fold at the elbow on the way forward, the chest drops onto the ground after every pull, the tail drags. The head stays still while the body heaves. |
| **Attack** | The neck folds back like a heron's, then one straight snap as long as the neck. Reach 13.4 studs, so it comes through doors and windows. |
| **Stunned** | The neck falls to the ground, the jaw hangs open |
| **Kill** | It takes you by the middle, lifts you high, shakes you, throws you up and swallows you head first, as a heron does with a fish. Your own view goes up with you, then into the dark. |
| **In the roll** | Curled in its bay with its head in profile. Then it raises its neck and opens its jaw. No roar: it hisses. |

## Abilities (for quindejason to build)
**What is there now, in `Combat.luau` (`Abilities.LochNess`), is only a first version of Black Water.** Everything else in this table is a proposal.
| | What it does | How survivors know | What they can do |
|---|---|---|---|
| **Sense: Ripples** | Anybody who touches the water, or **runs** on wet planks, sends out rings that it feels from 90 studs: a ring on its screen at that spot for 2 s, not a picture of the person. **A lamp that has just been lit** shows it who stood there, for 3 s. | The water round your feet trembles | Stay on stone and grass. Walk on the pier, don't run. |
| **Ability: Black Water** | In the water it sinks completely out of sight for 7 s and swims 8 studs a second faster. 18 s wait. It can strike straight out of it, once. On land it only hisses. | A line of bubbles runs ahead of it. The bubbles are the fair part, so don't leave them out. | Get 14 studs from any water |
| **Second ability, if one is wanted: Long Neck** | On land, near a door or a window, its head goes 14 studs in and round one corner. 14 s wait. If it misses, the head is stuck for 1.6 s. | **Water drips on the sill,** and the window goes dark. | Step back from openings. A flare at the head sends it out. |
| **Speed** | Land 14, water 24. A survivor runs 18. So it loses every chase on land and wins every one in the water. | Stones rattling, wet slaps | Go uphill, away from the shore |

**How loud it is:** nearly silent in the water, loud on land. That is its trade: fast and quiet, or on land and heard.

## Map: Inverdhu, as built (25 Dec)
About 524 x 524 studs, 3,629 parts, 141 lights. **Water is its road:** the loch along the south, a canal from the east and a burn from the west, so nobody is ever far from it. The uplands in the north are the safe, slow way round.
```text
                      NORTH (moor, pines, sheep, peat)
     croft ------ hill path ------ kirk ------ peat bank ------ croft
       |                             |                           |
     burn ---- houses ---- shop ---- HOTEL ---- GARAGE
       |                             |                           |
     ruined tower --- boathouse --- quay --- LONG PIER --- canal and swing bridge (stands open)
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~ LOCH NESS ~~~~~~~~~~~~~~~~~~~~~~~~~~~
```
- **86 hiding places,** `Props.Hide1` to `Hide86`, built like those on our other three maps (`Kind`, `Out`, doors with `Shut` and `Open`). 26 kinds. **The ones that belong to this map:** reeds, upturned boats, box beds, drying nets, the darkroom, a tent, a police box, a wrecked boat. A path leads to every one.
- **It should get to some of them:** its neck fits through every door and window. Boats, reeds and nets by the water are the quick and risky ones, the uplands are safe and far.
- **All names for the objective** are at the top of `CinemaBuilders/LochNess.luau`: six harbour lamps (`Props.Beacon1` to `Beacon6`), the steamer (`Props.Steamer` with `Away`, `Turn`, `Moored`), the gang plank (`Away`, `Down`), and where oil cans can lie (`Points.Items`).
- **The canal bridge** stands open and can't be shut. Its sign says "BRIDGE OUT".
- **Landmark:** the harbour lamp at the end of a long pier. **Mood:** mist, no wind, water like black glass. The ruin is an invented one, not Urquhart Castle.

## Objective: the last steamer
**The first version is in the game** (`Scenarios/LochNess`, `Client/Steamer`). It is a stand-in of ours, so change whatever you like, quindejason. The film promises exactly these three steps, so please keep them.
1. **Find oil and light the lamps.** Cans lie all over the village, one to a person. Six harbour lamps stand at the pier, the canal mouth, the boathouse, the old tower, the kirk hill and the bridge keeper's house.
2. **Wait for her horn.** When enough lamps burn, the steamer sounds her horn and comes in out of the mist. Her searchlight sweeps up and down the pier.
3. **Run down the pier and get aboard.** She waits for a while after the first one is on her deck, then she leaves.

| Number | Now | Meant to be tuned |
|---|---|---|
| Lamps needed | 3 with up to 3 survivors, 4 with up to 7, then 5. Always out of 6 | Never all of them |
| Cans | two more than the lamps needed | A can that is dropped lies there for the next one |
| Fill and light | hold for 4 s | 4 to 6 s |
| She comes in | 45 s after the last lamp | 45 to 60 s |
| She waits | 50 s after the first one is aboard | 50 to 75 s |
| Her searchlight | blinds the monster for 2.5 s when it touches it, then not again for 9 s | It is what stops it from sitting on the pier |
| On her deck | nobody can be hurt | |

**Why the monster can't go afk** (Brady's worry): nothing here needs it to show itself. If it hides in the loch, the lamps burn after two minutes and everybody goes home. **Why it can't guard the last one:** there are always more lamps and more cans than are needed, half the lamps stand far from the water, and her light keeps it off the pier. **Why the survivors can win:** in both test rounds with bots they did (the first with a monster that stood still, the second with one that killed one of three and then stood on the pier). **How fair it is against a real player is untested.** **Why they can lose:** three lamps stand by the water, every lamp shows where people were, and the pier is over the loch. If the clock runs out, she passes, and the monster has won.

**Alone:** three lamps, one can at a time, about four minutes (an estimate, nobody has tried).

### Missing in the first version, for quindejason
- **Who is left ashore** when she leaves counts as saved now, because the round knows only one ending for all. Only the people aboard should be saved.
- **The monster can't do anything about a lamp.** Proposal: it may drown each lit lamp once (an attack at the lamp). Lighting it again takes 3 s and no oil. Then a chase for the lamps begins, and it has a reason to come on land.
- **A second call.** Proposal: whoever misses her can still reach the canal mouth, where she stops for 15 s. Then it can't wait at one place only.
- **Bots** walk to the lamps and aboard, but they don't use the time while she comes in.

## Opening film, as built: 61 seconds, told by the narrator
1. **She goes past.** "Inverdhu, Scotland, 1934". People with suitcases at the end of the pier. A horn, far out. The lights of a ship go by in the mist. *"The bridge is out. Nobody leaves by road. One last steamer is out in the mist. But she cannot see the shore."*
2. **The lamp.** You pour the oil and light it. The light goes out over the water, and something is standing there. *"Find the oil, and light the lamps. She is not the only one who sees them."*
3. **Faster than you.** A friend runs for the shore, and it swims along beside the pier. On the stones it has to stop. *"In the water, it is faster than you. On land... you have a chance."*
4. **Her horn.** The lamps burn, she comes in, everybody runs. It rises beside the planks and looks after them. Then it turns its head to you. *"When you hear her horn... run for the pier."*

## Respect and facts
- Never use real witnesses' names or the real newspaper photographs. The case photo is our own.
- **The steamer is ours:** no real ship, no real name, no real company's colours.
- No dinosaur film: no roar, and no attack that looks like one.
