# The Loch Ness Monster: "Front Page"
Loch Ness, Scotland, October 1934. **Brady chose this monster. The rest is proposed, not approved.**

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
- **Size:** 27 studs from nose to tail, the real 25 feet. Its back is 5 studs high, and the raised head reaches 13.
- **Materials:** wet slate-blue skin, pale speckled belly, a few strands of green weed. **It shines, because it is wet,** and it is the only one of ours that does.
- **Real animal first:** a seal's weight on land, a swan's neck in the water. Wrong part: the neck bends where it shouldn't.
- **Eyes:** small and brown. They shine pale green in a flashlight.
- **Rig:** its own skeleton, because it has no arms or legs. `Root`, `Spine1`–`Spine3`, `Neck1`–`Neck8`, `Head`, `Jaw`, two bones per flipper, `Tail1`–`Tail5`. This needs new movement code.
- **Change from the sheet:** turn the red scratches into old pale scars. **Avoid** looking like a dinosaur film: no roar. It hisses, clicks and breathes.

## Animation
| Clip | Beat by beat |
|---|---|
| **Swim** | Front flippers beat down, back ones follow. Above water you see one smooth hump and a V of ripples. |
| **Breathe** | Every 25 seconds the hump must come up: one long wet breath, mist, gone |
| **Haul out** | Neck first, testing the air. Then the chest slides up the stones and water pours off it. |
| **Move on land** | A bull seal's bound: front flippers plant, back rolls in a wave, belly slaps down. Heavy, and **quicker than you expect.** The head stays still while the body heaves. |
| **Attack** | The neck draws back into an S like a heron's (0.45 s), then one straight snap. If it misses, the head skids along the ground. |
| **Long Neck** | The head slides through a window without touching the frame, turns, looks, and only then strikes |
| **Stunned** | Rears up, thrashes its neck, and falls across its own flipper |
| **Kill, 2 s: "The Deep"** | **0–0.3** jaws close on the back of your coat and you're off your feet. **0.3–1.2** you're dragged backwards down the shingle, reaching for the pier lamp as it gets smaller. Then the head comes round to look at you. The flare saves you here. **1.2–2.0** black water closes from the bottom of your view to the top. The lamp is a small gold coin, then nothing. |
| **What the others see** | A long line dragged through the stones into the water, and one hat, floating |
| **Reel jumpscare** | **Still:** black water fills the bay halfway. **Loom:** a smooth hump turns over. **Lunge:** it sinks. A drop falls from **above,** and the head is already behind the glass at the top. |

## Abilities
| | What it does | How you know | What you do |
|---|---|---|---|
| **Sense: Ripples** | Anyone touching water or wet planks sends out rings that it sees from 90 studs. A camera flash shows you for 3 s. | The water round your feet trembles | Stay on stone and grass. Walk on the pier, don't run. |
| **Ability: Long Neck** | Reaches 14 studs through a window or door and round a corner. 14 s wait. A miss leaves its head stuck for 1.6 s. | **Water drips on the sill,** and the window goes dark | Step back from openings, or close the shutters |
| **Speed** | Land 14, water 24 | Heartbeat from 60 studs, stones rattling | Go uphill, away from the shore |

## Map: the north shore (made up)
A strip of shore with the loch on one side and a steep wood on the other. About 420 x 360 studs.
```text
                 NORTH (steep wood, footpath)
     sheep pens ---- hill path ---- hotel (darkroom)
          |                             |
     ruined tower ----- SHORE ROAD ----- garage (press car)
          |                             |
     shingle beach ---- long pier ---- canal and swing bridge
          |            (one lamp)       |
     ~~~~~~~~~~~~~~~~ LOCH NESS ~~~~~~~~~~~~~~~~
                     SOUTH
```
- **Landmark:** one lamp at the end of a long pier, with its reflection.
- **Mood:** thick morning-grey mist, no wind, water like black glass. **The quietest map.** You hear drips.
- **Two ways round everything:** the shore road (quick, near the water) or the hill path (safe, slow). The ruin is an invented one, not Urquhart Castle.

## Objectives: get the story out
1. **Find.** The camera, a box of flash bulbs, and glass plates, spread between the hotel, pier and garage. Flash bulbs [existed by the 1930s](https://collection.sciencemuseumgroup.org.uk/objects/co16945/sashalite-photoflash-bulb-flash-bulb).
2. **Fix.** Take **three pictures** and develop each one in the darkroom, 15 seconds in red light with one window. Its head, its back and its tracks all count. Closer is better.
3. **Finish.** Load the car. The canal bridge is open, so somebody cranks it shut, over the water. More hands are faster. Then drive.

**It exploits:** to win, someone has to stand still and look at it. **Choice under pressure:** a safe, blurry shot of a hump, or one more step for the front page? The flash dazzles it for a second, and tells it exactly where you are. **Alone:** tracks alone are enough, and the bridge turns with one person, slowly.

**If the monster hides all round:** it still has to come up to breathe, and it always leaves tracks. So nobody can stall the game.

## Opening, about 18 seconds
A pier lamp in the mist. A tripod stands at the end, its camera gone. Hats and coats hang in a hotel hall, more than there are guests. Rings spread on flat water, coming towards the shore.
> "Loch Ness. October, 1934. Every newspaper wants the monster. The last photographer got close enough. Find his camera, take three pictures, and get them across the bridge. Stay off the wet boards. It feels every step."

**Ending, last detail:** the front page rolls off the press with your photograph on it. The camera moves in. Behind the monster in the picture there is a second neck.

## Before modelling
- Build the neck strike and the land movement **with plain blocks first.** If they aren't fun, change them before making the body.
- Read Rupert Gould's *The Loch Ness Monster and Others* (1934) for the early witnesses.
- Never use real witnesses' names or the real newspaper photographs.
- Check cameras and cars of 1934.
