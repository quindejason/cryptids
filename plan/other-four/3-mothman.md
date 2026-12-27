# Mothman: "Mercer Landing"
Mercer Landing (a made-up town), West Virginia, December 1966. The power is out, nobody has been warned, and before morning the bridges over the river fall.

**State, 27 Dec 2026, 03:00 ET: being finished** (Brady: all of the first eight). There since 26 Dec: body, dive, claw, kill, storm lamp. New now: the mission below, his map, closing film, then the opening film. Brady's sheet: [`../../art/other-four/mothman-sheet.png`](../../art/other-four/mothman-sheet.png). He is Brady's favourite.

**Where it stands, 27 Dec 2026, 04:55 ET, all on branch `mothman`, nothing played in Studio:** town, mission, three closing films, new finisher and moves, ten sounds and four symbols are made. Next, in order:
1. Look at the 24 pictures of the town (rooms from the inside, power back on) and fix what they show. Lamps: 353 at the last count, wanted 150 to 225.
2. Luau check on `CinemaBuilders/Mothman.luau` and `Scenarios/Mothman.luau`: **not run since their last change.** Walk check, flicker check, the questions of `method/map-strategy-check.md`.
3. Upload the symbols (`art/ui/icons_town.png`: PowerBox, Phone, Goat, Sluice, 128 pixels each) and the sounds, add their rows to `Shared/Art` and `Shared/Audio`.
4. In Studio: kits and surfaces, `CinemaBuilders/MercerHands` once in Edit, films, finisher, telephone in the hand, bots at 3 and 8 players.
5. Opening film, then hand over.

**In one line:** lights on, answer the phones, let down a bridge, get across before it falls. And keep out of the open sky.

## The plot
He is only seen where something terrible is about to happen. Tonight it is the bridges. The power is out, so nobody sees the cracks and nobody can let the bridges down, and the town is asleep. So: put the power back on street by street, pick up the ringing phones so that the operator's warning gets through to every street, then lower one of the two bridges and get over before it goes.

## The legend
| What the sources say | What we do with it |
|---|---|
| [First seen on 15 November 1966 by an abandoned wartime explosives plant outside Point Pleasant](https://www.legendsofamerica.com/west-virginia-mothman/) | Year and season. The plant's grassy bunkers are the best landmark there is |
| Grey, wings, straight up, as fast as a car, eyes that shine red in a light | The dive. The claw from under the wing |
| Seen as a warning: [the Silver Bridge fell on 15 December 1967. 46 people died](https://en.wikipedia.org/wiki/Mothman) | The whole plot. **A real disaster, so with respect:** our town, our bridges, nobody dies on them, no names, no copy of the Silver Bridge |
| Radios, televisions and telephones that buzz and squeal are part of the later tellings (Keel's book). We haven't checked it against a source of 1966 | The phones: they ring clean, and squeal when he is close. A warning for whoever listens |

## The mission (`Scenarios/Mothman`), shape of [`../TASKS-ANYWHERE.md`](../TASKS-ANYWHERE.md)
| | What you do | How it feels | When it is done |
|---|---|---|---|
| **Task 1: power boxes,** by eye | `E`, then three presses in the light: a fuse each (4 s) | A pole with a grey box, a dead lamp over it | The lamps and windows of that street come on, one after the other |
| **Task 2: ringing phones,** by ear | Hold `E` (4 s) | Booths, a wall phone on a porch, one in the gas station. You hear it before you see it | It stops ringing, the houses round it light up, a car drives off |
| **Last: lower a bridge,** exactly two, 300 studs apart | Hold `E` at the switch (10 s). Red lamps flash, a bell rings, the bridge comes down as long as you hold | Needs the power, so it makes sense that it comes last | You walk over. Once the first is over, the others have 60 s |
| **Then** | The bridges fall, behind whoever got over | | Closing film: the bridge goes down, he rises out of the dust and is gone |

Tasks: `need` of each by lobby size (2 to 5), one spare of each. 14 power boxes and 12 phones on the map, tonight's are chosen near the start in a small lobby.

**Against a clever one:** two bridges 300 studs apart, what is lowered stays lowered, whoever waits at one is shown (`Game/Leave`). He can't dive at anybody under a roof, and every task has a roof within 25 studs.

## His budget
| | |
|---|---|
| **Attack** | One claw from under the wing, short reach (8.5) |
| **Ability: the dive** | He rises, picks somebody under the open sky, and comes down on a circle. The circle follows you, then stops: run out of it |
| **Passive** | He sees whoever stands in the light of a lamp under the open sky / the same light holds his eyes, and a roof stops him |
| **Can't stand** | A storm lamp, thrown: for nine seconds he has to go to it |

So every box you finish helps you see and helps him see you. That is the choice of this map.

**Below: the first plan of the map (26 Dec). Where it differs from the above, the above counts:** two ways instead of three.

## What the map needs
All of it in `Props`. Fronts are the part's front face (-Z).

| Name | How many | What it is |
|---|---|---|
| `Power1..n` | At least 14. The mission never asks for more than two fewer than there are | A part, 3.4 x 3 x 0.8, front out of the wall, middle 4.4 above the ground. Somebody working covers 3.7 x 2.8 of it. **At least 60 studs apart,** all over the town, none on the far bank. The box on it is ours (`Client/Work`): put only the pipe and the meter around it |
| Parts called `Bulb`, with a light | Everywhere | Street lamps, windows, signs. Off at the start. Each belongs to the nearest box, so spread them evenly. **Not every place gets one:** he sees people in the light |
| `Way1..3` | 3, far apart (120 studs or more) | A model with the attribute `Title` in small letters: "the rail bridge", "the road bridge", "the ferry steps". Inside: the rows below |
| `Lever` | One each | A part of 1 x 5 x 1, on the town side beside the barrier, with the crank model `Lever` in it, like `Winch1` at Bigfoot's |
| `Bar` | One each | The barrier, as wide as the way. Attribute `Gone`: the CFrame where it stands when it is open |
| `Exit` | One each | The zone on the far bank, 16 x 14 x 8, invisible, front away from the river, attribute `Seats` = true. Ten people have to stand there and see all of their bridge |
| `Lamp` | One each | A part `Flame` and a light, on the town side. Goes on when the way opens |
| `Falls` | One each | What comes down: 14 to 30 pieces, each a model or a part of its own, in order from bank to bank |

**Rules for this map**
- **The river can only be crossed at the three ways.** On the old map bots waded through. Deep, with banks too steep to climb, or a wall that can't be seen. Whoever falls in has to get out on the town side.
- **The bridges are high enough** that the fall can be seen: about 20 studs over the water.
- **Roofs are cover.** He can't dive at anybody under one. So between two roofs never more than about 60 studs: porches, sheds, gas station, bunkers, trees that count as a roof. And real open places, or he can't hunt.
- **He never goes into water.** No box, crank or start place that he can't reach on foot.
- **Which buildings:** big doors (7 x 12.5) for him at the gas station, warehouse and church. Small doors at the houses. The same as in Caño Callado.
- **For chases:** something to pull down, jump over or hide in every 60 to 70 studs (`Topple`, `Hide`, `Box`).
- **Starts:** three groups `SurvivorSpawns`, `B`, `C` on the town side, each with `Starts` = the dens it goes with (`CryptidSpawn`, `CryptidSpawn2`, ..).

**What it should feel like:** a dark town that gets lighter with every box, and something big that crosses the sky whenever you leave a roof.

## The new map, ready to build (26 Dec, stopped at Brady's wish: he plays the first five before the rest is made)

Not started in Studio. Worked out so that whoever goes on only has to write `CinemaBuilders/Mothman.luau`, with MapKit and Forge like `CinemaBuilders/Bigfoot.luau`:
- **Size:** `Half` 280, `Edge` 230, level ground at y 3, terrain slots of Bigfoot (40 to 51) and 61 for asphalt (52 to 60 belong to the Skinwalker since version 455).
- **River** along x at z -158, 55 wide from bank to bank, water at -4. Everything is south of it, only the ways out are north. A wall nobody sees on both banks, open at the three ways.
- **Ways** (town end z -131, far end z -186): rail bridge x -150 (9 wide), road bridge x 0 (16 wide, two towers with chains), footbridge x 150 (5 wide). Pieces of 6 studs for `Falls`. `Winch` and `BridgeBar` from PineGear for crank and barrier, a LampPost for `Lamp`.
- **Main Street** along z 15: shops of the old builder (Hardware -122, Diner -80, Post Office -38, Gas 42, Theater 86, one more 128) on its north side; Office -186, Cabin -108, Shack -64, Cabin -24, Shack 36, Cabin 80, Cookhouse as church hall 180 on its south side (z about 52, yaw 0). These come from PineHouses with their hides, boxes and lamps.
- **By the river:** LumberShed as freight shed (-112, -78, yaw 90), Barn as warehouse (-46, -76, 180, he gets in), brick power station (62, -76), FishHut (96, -106), FuelShed (130, -70), Lookout (-196, -70).
- **South:** road z 120; BunkStilts farm (-60, 152), Barn (-196 to -117, 145 to 192), radio station (60, 150) with Mast, two bunkers (150, 165) and (190, 150), OldCamp (30, 196).
- **18 power boxes** on LinePoles at (-196,-112) (-84,-116) (28,-112) (204,-112) (-136,-36) (-20,-38) (96,-36) (200,-26) (-206,30) (58,32) (-130,104) (-10,104) (110,106) (206,112) (-205,200) (-96,190) (84,190) (206,205).
- **Lamps:** after building, every lamp and lit window that isn't an oil lantern becomes a dark `Bulb`; the scenario has to look for them in the whole map, not only in Props.
- **Starts:** survivors at (-30,92), (170,-20), (-176,-16); dens at (196,208), (-206,170), (28,-118).
