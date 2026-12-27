# Tasks all over the map, in any order

**State: a plan, nothing built (26 Dec 2026, evening).** Brady asked to see all new tasks first. The Wendigo is the test; the other missions stay as they are until he has played him.
This is meant to replace "a first job, a second job, and an end" (rule 11 in `NEXT.md`).

## What Brady said (26 Dec 2026)
- "make each objective a lore related copy of flee the facility", "make like 2 types of tasks that are scattered across the map that need to be completed a certain amount of each, and then there's a final task and there's 2 or 3 places where u can do it, and any player can do it, it doesn't rlly require teamwork".
- "u can go do them in any order or at any time". One after the other only where it makes sense.
- "there should never be ONE area the players need to return to to complete their task". "Searching for parts to jus bring back to the same place kind of sucks."
- "ringing the bell or the final thing might take some time so they can die while trying to do it".
- "escape at this area and then u spectate and ... it says who is missing, who escaped/survived".
- As the Wendigo: "I felt lost", "felt like the map was too large". "the monster shouldn't have too hard of a time FINDING ppl or luring them ... the difficulty in killing ppl should come from the counter play". "give monsters better vision in poor weather conditions".
- "lower max lobby size to 8, and lower minimum to 3". Tasks: "slightly less than flee the facility would have". "the tasks have to feel different and be lore related".
- Second chance: "keep it off and try to balance it without".

Everything below is Claude's proposal.

## What other games do
| | Source | What we take |
|---|---|---|
| Flee the Facility: about one computer per player in the lobby, two exit doors, opening one takes time (one guide says 12 s) | Fan guides, and they disagree on the count | Count by lobby size, two ways out |
| Dead by Daylight: 7 generators, 5 needed | [Wiki](https://deadbydaylight.wiki.gg/wiki/Generators) | Two spare spots |
| The killer is shown unfinished generators | [Wiki](https://deadbydaylight.wiki.gg/wiki/Auras) | He is shown the unlit fires. That is the cure for "I felt lost" |
| Three generators close together at the end can all be guarded by one killer | [Explained](https://www.ginx.tv/en/3-gen-how-to-counter) | Fires at least 140 studs apart |

## The Wendigo
### Task 1: find the lost (you go by ear)
Call, listen, dig them out or talk them out. They walk by themselves to the **nearest house he can't enter** (trapper's cabin, cookery, bunkhouses, tank house, section house, station) and count at its door. Its window lights up. He can frighten them, not hurt them.

### Task 2: light the signal fires (you go by eye)
**Seven ropes leave the train, and a signal fire stands at the end of each.** Whoever is lost follows a rope outwards. Work: stack the wood, strike a match. Slip, and he hears it.
- Ends of the ropes: Camp (-10,-186), Cars (178,-160), Station (177,15), Tunnel (148,184), Landing (4,192), Pond (-180,126), Cabin (-206,-134). Neighbours are 144 to 261 studs apart.
- Ropes without a fire tonight have dark lamps.
- A burning fire can be stirred, as today: he stays 15 studs away for 20 s, then it is out for 90 s. So every fire they light gives them something. The baskets that burn from the start go.
- A flame symbol shows both sides where the unlit ones are.

The two feel different: one is a search with your ears, the other a known place you have to reach.

### How many
| Players in the lobby | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|
| Lost people needed | 2 | 2 | 3 | 4 | 4 | 5 |
| Fires needed | 2 | 2 | 3 | 4 | 4 | 5 |

0.6 of the lobby for each kind, two spare spots of each. Fixed at the start; a death changes nothing.

### Final: get out, each for themselves
Both open when both tasks are done, about 310 studs apart (18 s for him):
1. **The engine,** west end of the train: shovel coal, pull the lever.
2. **The handcar,** out on the line beyond the little station: knock the ice off, pump. (It stands at x 163 now and moves to about x 235. The tunnel is not on this line, so it can't lead through it.)

About 20 s of work for one person, and what is done stays done. Then whoever steps on is out and watches the others. The first one out starts a last 75 s. The end screen lists everybody: escaped or missing.

## The Wendigo's side
- **Sight:** he sees about 110 to 130 studs in the storm, survivors 40 to 60 as before, and less snow flies across his screen. Today he has only 7 % thinner air.
- **He knows where the unlit fires are,** and hears a slip and every finished task.
- **Nobody within 90 studs for 45 s:** the wind brings a scent, a wide soft arc at the edge of his screen towards the nearest survivor who isn't hiding. No distance, no exact spot. Again every 20 s until somebody is near.
- **Voices** work from the start to the end of task 1. Two spare people stay lost, so a voice can always be real.

## The map: not smaller, but less of it in small lobbies
With 3 or 4 players the four fires are neighbours along the edge, and the lost lie in the same part. From 5 players on more of the map is in play, at 7 or 8 all of it. No rebuild, no walls. If he still feels lost after that, tighten the map.

## Tried against a real player who plays mean
| He | Answer |
|---|---|
| camps a fire | Two spares, 140 studs away or more. Voices go on elsewhere |
| camps one way out | The other gets opened. Waiting shows everybody where he is (`Game/Leave`) |
| runs between both ways out | 18 s each way against 20 s of work that stays done. With two alive one gets through |
| follows one survivor all night | The others work undisturbed. Flares, windows, hiding places and his loss of breath stay |
| kills one of two | First light in 120 s for the last one (`Game/Last`, exists) |
| survivors sit in a house | Nothing gets done and he wins on time |

**To measure, not known yet:** how long a round takes with 2 and with 7 survivors. Two survivors have the most work each (2 tasks), seven have 1.4.

## Fire instead of hot fat
A **pine torch**, thrown, with the same fire on the ground. Fire against its heart of ice is in the old stories (`../method/things-they-hate.md`), and nobody has to have it explained. The hot fat stays in the files; one line in `Config.Charms` switches back.

## Built as pieces the others can use
- Tasks in any order: a list of kinds, each with places, needed number, symbol and work. Shows progress of every kind at once.
- The final: `Game/Leave`, plus work that opens a way. For missions that end with one person's deed (a bell), the same work without the leaving.
- End screen: escaped or missing for each.
- The scent, with its own words for each monster.

## What it costs
- Wood, a match, a lever and strokes exist in `Shared/Jobs`. New models: the signal fire and the torch.
- Some recorded lines are wrong now ("Bring them back to the train!"). They are left out, "That's one safe" and "Get on board!" stay. No new recordings.
- His opening film teaches calling, listening, digging and the ropes, which all stays true. It doesn't show the fires.
- Limits 8 and 3 count for every monster. The size of the public servers is a setting of the game itself and has to be changed when it is published.

## Order of work after his yes
Back up in the place, shared pieces, mission, sight and scent, end screen, then whole rounds from both sides with 3 and 8 players. Save, don't publish, a short video for his phone.
