# The Chupacabra: "Pozo Seco"
Pozo Seco (a made-up village: "dry well"), northern Mexico, 1940. A year without rain, and something kills at night.

**State: nothing new built yet.** The old body, map and mission are quindejason's first version, only reachable through F2. Brady's sheet: [`../../art/other-four/chupacabra-sheet.png`](../../art/other-four/chupacabra-sheet.png).

**Brady, 26 Dec:** *"the chupacabra doesnt eat the goats the goats should just be somehting you need to collect and save or smth. the chupacabras goal should still be to kill the players."* So "Drain" goes, with everything that belongs to it.

**In one line:** bring the goats in, let the water run round the village, and he can't come back.

## The legend
| What the sources say | What we do with it |
|---|---|
| [1995, Puerto Rico: hops like a kangaroo, three small punctures](https://en.wikipedia.org/wiki/Chupacabra) | The hop. His bite |
| 2000s, Texas and northern Mexico: hairless "blue dogs", in truth coyotes with mange | His body: a sick, hairless coyote |
| [Water keeps it away, in some tellings](https://folklore.usc.edu/chupacabra-7/) | What he can't stand, his drawback, and the end of the mission: one idea three times |

**Honest about the year:** nobody spoke of a chupacabra before 1995. 1940 and the village are ours, and the case file may say "they had no name for it yet".

## His budget
| | |
|---|---|
| **Attack** | Quick bites, the shortest reach of all (about 7), and the shortest rest after a miss |
| **Ability: the hop** | Three leaps in a row, each where he looks, over fences and low walls. **He can't bite in the air,** and needs a moment after the last. Sign: he folds down, and the ground scratches (0.6 s). Answer: step aside between two leaps, or put a wall higher than a fence between you |
| **Passive** | He smells whoever is hurt, as a trail that fades / he never enters water, and slows down on wet ground |
| **Can't stand** | A bucket of water, thrown like the others. No fill-up, no second use |

## The mission
1. **Bring in any N goats.** They stand all over the valley, at least 60 studs apart, two or three more than needed. Catching one is a job with your hands (slip the rope over it as it turns its head). Then it follows you, bleats now and then, and you can't sprint. Whoever lets go can run, and the goat waits there. **Three pens,** far apart: any will do, so he can't sit at one.
2. **Open any 3 of 5 sluices.** Turn the wheel, and that stretch of the ditch fills up.
3. **The end: the water runs all the way round.** The church bell rings, he is caught on the wrong side, and runs off into the desert. Nobody has to leave.

**Against a clever one:** goats, pens and sluices all have spares and lie apart. Waiting at a pen shows him to everybody after a while, like the ways out in `Game/Leave`. He gains nothing from a goat, so he has no reason to guard one.

## What the map needs
| Name | How many | What it is |
|---|---|---|
| `Points.Goats` | 14 | Where a goat can stand. Open ground, more than 60 studs apart |
| `Pen1..3` | 3, at least 150 apart | An invisible zone inside a fence, about 24 x 10 x 24, front = its gate |
| `Sluice1..5` | 5, at least 90 apart | A part of 1 x 5 x 1 with a wheel model `Lever` in it, like Bigfoot's `Winch1` |
| `Ditch1..5` | 5 | A model of the stretch behind each sluice, with parts called `Water` that are invisible until it is open. 5 wide, knee deep: survivors wade, he stops |
| `Bell` | 1 | The church bell |

He is the only small one (2.6 wide, 6 high), so **he gets into far more buildings than the others.** What stops him is water, closed gates, and what is higher than 9 studs: roofs, a water tower, a windmill's platform. Give every part of the village one such place, with two ways down. For chases the same as everywhere: something to pull down, jump or hide in every 60 to 70 studs.

**What it should feel like:** heat, dust and crickets under a huge moon, and then the sound of water, which means you are safe.
