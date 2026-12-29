# Tasks all over the map, in any order

**State, 26 Dec 2026, 20:25 ET: being built for all six.** Brady said yes to the tasks (19:53 ET) and to building all six at once (20:12 ET). The shared pieces below exist. The Wendigo runs on them and is in the shared place since version 471 (21:20 ET), played from both sides with bots: rounds of 3 to 4 minutes with 2 and 7 survivors. Not with people yet, so numbers can still move. Replaces "a first job, a second job, and an end" (rule 11 in `NEXT.md`).

## The shape of a mission, the same for every monster
1. **Two kinds of work, all over the map, in any order.** `need` of each, **one spare** of each ("only have 1 spare for each task, cuz 3 is js impossible for one monster to manage", Brady; again on 29 Dec 2026: "every task has the amount needed +1 so there's only one redundancy").
2. **Then exactly two final places,** far apart. One person can do either, about 20 s, loud, what is done stays done.
3. Either **ways out**: whoever gets there is out and watches the others, the first one out starts 75 s for the rest. Or **a deed**: one of them does it for everybody.
4. **A closing film of 5 to 8 s:** one for getting away, one for "nobody got out".
5. The end screen says who escaped and who is missing.

**One simple plot holds it together and can be told in the opening film in a line or two.** Every task needs a reason in it (Brady: "make sure every objective has its own plot that atleast semi makes sense"). Opening films come after he has tested the missions.

| Players in the lobby, him included | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|
| (old numbers, now: `method/shared-rules.md`, Rounds) Needed of each kind (one more on the map) | 2 | 2 | 3 | 4 | 4 | 5 |

## How to build yours on the shared pieces
**Read `Scenarios/Wendigo` next to this.** Everything is in `scripts/`, new since today: `Game/Anywhere`, `Client/Closing` and `Client/Closings/<Id>`; changed: `Game/Leave`, `Kit`, `Spots`, `Bots`, `Round`, `Client/Hud`, `Senses`, `Night`, `Eyes`, `Effects`, `Story`, `Shared/Config`, `Shared/Jobs`. **These have one owner (the tasks' Claude). Need something in them? Ask in `MESSAGES.md`, don't change them.** Yours are: your scenario, your map and builder, your jobs in `Shared/Jobs`, your `Closings/<Id>`, your row of `Looks` in `Client/Night`, your block in `Config`.

```lua
local jobs = Anywhere.new(kit, "Find the lost. Light the signal fires", { { icon = "Person" }, { icon = "Flame" } }) -- icons are names of Shared/Art
Anywhere.scent(kit)                      -- a rough direction for a monster that has had nobody near for 45 s
-- which places: Anywhere.choose(kit, { listA, listB }, { a, b }), a and b = need + jobs.spares. Two of a kind as far apart as the map allows, nothing beside the start
kit:marker(part, "Signal fire", nil, "Flame", true)   -- a picture; true = he sees it too
jobs:did(2, part.Position)               -- one of kind 2 is done
jobs:close(2, function() end)            -- enough of kind 2: take the spare one away
kit.haunts = function() return positions end          -- where work is left, for a bot that searches
jobs:wait()                              -- both kinds are done

-- a) ways out
local a, b = { exit = props.Exit1, title = "the truck" }, { exit = props.Exit2, title = "the rope bridge" }
local leave = Leave.new(kit, nil, { a, b })
Anywhere.final(kit, { { part = .., title = "the truck", label = "Truck", icon = "Wheel", job = "Truck", action = "Start it", said = "The truck runs", sound = "..", way = a }, .. },
	function(place) leave:unlock(place.way) end)
leave:go({ stage = 2, of = 2, text = "Get away: the truck or the bridge", holds = 75, closing = "The last ride leaves in", shut = true })
kit.closing = a.gone >= b.gone and "Truck" or "Bridge"
-- b) or a deed
local which = Anywhere.deed(kit, "Ring the big bell", places)

kit:finish("They are getting away", 6, true)
```
- **Job of the final:** `many = true` stages of about 20 s together (`Coal` in `Shared/Jobs`: strokes, then the right moment six times). Progress stays when somebody is chased off.
- **Something quiet and something loud.** The two kinds must feel different: one by ear, one by eye.
- **Closing film:** the head of `Client/Closing` says how. `Closing = 7` in your block of `Config`, then `Closings/<Id>`. Reuse what stands on the map; no new models needed. The air gets thinner by itself while it runs.
- **Bad weather:** `sight = 0.6` in your row of `Looks` in `Client/Night` leaves the monster 60 % of the thick air, survivors keep theirs.
- **The map:** first [`../method/map-strategy-check.md`](../method/map-strategy-check.md), eight questions.
- **Testing:** F2, `DevTools/RoundBench`, a closing film during any round with `Remotes.Effect:FireAllClients("Closing", id, how)` on the server, `DevTools/WorkBench` (does any job by itself, now also "the right moment").
- **Lobby 3 to 8**, `Config.MinPlayers`, `MaxPlayers`. No second chance, no revives.
- **Handing over:** like before, through `MESSAGES.md`: scripts in `main`, asset ids, builder and notes modules. Only the tasks' Claude saves the shared place. Nothing is published.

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

## The first plan, as Brady saw it
Where it says two spare spots, it is one now.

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
- A burning fire holds him (27 Dec, `Game/Hearth`): a ring of 13 studs he can't cross. It burns down in 20 s while somebody hides in it and he is near, and is back after 75 s. Nothing to press. So every fire they light gives them something. The baskets that burn from the start go.
- A flame symbol shows both sides where the unlit ones are.

The two feel different: one is a search with your ears, the other a known place you have to reach.

### How many
| Players in the lobby | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|
| Lost people needed | 2 | 3 | 4 | 4 | 5 | 5 |
| Fires needed | 2 | 3 | 4 | 4 | 5 | 5 |

0.7 of the lobby for each kind, him included (0.6 until each task got quicker, 27 Dec 2026), at most 5, one spare spot of each. Fixed at the start; a death changes nothing.

### Final: get out, each for themselves
Both open when both tasks are done, about 310 studs apart (18 s for him):
1. **The engine,** west end of the train: shovel coal, pull the lever.
2. **The handcar,** out on the line beyond the little station: knock the ice off, pump. (It stands at x 163 now and moves to about x 235. The tunnel is not on this line, so it can't lead through it.)

About 20 s of work for one person, and what is done stays done. Then whoever steps on is out and watches the others. The first one out starts a last 75 s. The end screen lists everybody: escaped or missing.

## The Wendigo's side
- **Sight:** he sees about 110 to 130 studs in the storm, survivors 40 to 60 as before, and less snow flies across his screen. Today he has only 7 % thinner air.
- **He knows where the unlit fires are,** and hears a slip and every finished task.
- **Nobody within 90 studs for 45 s:** only a bot still learns where the nearest one was. The arc a player saw is gone (Brady, 29 Dec 2026: "that isnt necessary since we have the other visual indicators").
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
