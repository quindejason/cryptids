# The Chupacabra: "Pozo Seco"
Pozo Seco (a made-up village: "dry well"), northern Mexico, 1940. A year without rain, and something kills at night.

**State, 27 Dec 2026, 04:55 ET: the body is sculpted from Brady's sheet, not painted yet, nothing in the game.** Brady's sheet: [`../../art/other-four/chupacabra-sheet.png`](../../art/other-four/chupacabra-sheet.png). Skills and a first mission are in the code, never played. Map, moves and films are to be made.

**Carry on here** (`art/source/chupacabra`, on branch `mothman`):
1. `sculpt_parts.py OUT` (one skin, 100 s), `low.py OUT split`, `low.py OUT low`, then `tools/lowpoly.py chupacabra OUT bake|shade Face|Skin`. `compare.py OUT all face face3` holds it beside the sheet. After `low`, look at the triangles of each part: they should be close to BUDGET in `spec.py` (the first try gave far too few, the cause is fixed but not seen yet).
2. `paint.py OUT Face`, `paint.py OUT Skin`: written, never run.
3. `rig.py` is not written. Pattern: `art/source/double/rig.py` (dog's legs, on all fours). Head, Torso, Eyes and Mouth in `low.blend` are left halves: mirror them, join everything into one skin, take the normals from there, then weigh and cut it, so that no seams show. The jaw is sculpted wide open: bone `Jaw` at `body.HINGE` closes it by about 50 degrees. Ears can have bones `LeftEar` and `RightEar`: Client/Motion moves those already.
4. `moves.py` (pattern: `art/source/double/moves.py`), a finisher of his own, then map, mission, films.
The symbols for goat and sluice are drawn: `art/ui/icons_town.png` (not uploaded).

**Brady, 26 Dec:** *"the chupacabra doesnt eat the goats the goats should just be somehting you need to collect and save or smth. the chupacabras goal should still be to kill the players."* So "Drain" goes, with everything that belongs to it.

**In one line:** free the goats, let the water run, open the dam, and it can never come back.

## The plot
It hasn't rained for a year, so the ditches round the village are dry. That is why it can get in: it won't cross water. Every night it takes what it finds, and tonight the herd ran off and is caught in the thorns, all over the valley. So: cut the goats loose, open the sluices so that the ditches can fill, then let the water in at the dam or at the old mission's cistern. It runs all the way round, and it has to go back into the desert. Everybody who is still alive has won.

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

## The mission, shape of [`../TASKS-ANYWHERE.md`](../TASKS-ANYWHERE.md)
| | What you do | How it feels | When it is done |
|---|---|---|---|
| **Task 1: goats in the thorns,** by ear | Hold `E` (3.5 s) and pull the branches off it | You hear it bleat and its bell before you see it | It runs home by itself to the nearest pen. **Nobody leads or carries anything** (Brady: no bringing things back to one place) |
| **Task 2: sluices,** by eye | `E`, four presses in the light, a quarter turn of the wheel each (5 s) | A dry ditch leads there | That stretch of ditch gets wet at the bottom |
| **Last: let the water in,** exactly two places, about 300 studs apart | The dam's gate or the cistern of the ruined mission, 10 s | Loud, heard in the whole valley | The water runs all the way round, the bell rings, it is driven out |
| **Then** | | | Closing film: the water closes the ring in front of its feet, it hisses and hops away over the hills |

`need` of each by lobby size (2 to 5), one spare of each. The map has 13 goat places and 10 sluices.

**Against a clever one:** all have spares and lie apart. It gains nothing from a goat, so it has no reason to guard one. The last work stays done when somebody is chased off.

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
