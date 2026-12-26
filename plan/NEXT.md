# What to do next, in order
**Written 25 Dec 2026, 15:40 ET, by bradyf81's Claude, for whoever carries on.** Brady's newest feedback, what is done, half done and not started, and exactly how to build each open thing. When something here is finished, change its state in the same push. When all of it is done, move this file to `archive/`.

Brady speaks for both owners. **Never publish.** Brady's words are quoted, everything else is our proposal or a measured fact.

## The rules behind everything below (Brady, 25 Dec 2026)
1. **A real player is the hunter.** "when its a real player hunting them the game is gna be a lot harder, thats why we need a bigger map, more nerfs for the monster, and a straightforward mission that cant be easily camped by the monster"
2. **Objective first, film second.** "before u make cutscenes run the objective by me." He has already said yes to the two objectives below, so their films may be made once the missions work.
3. **The job grows with the lobby.** "if u have like 4 players in wendigo one u only need to save like 6 ppl, but if u have 8 players u need to save 12. And in big foot if u have 4 players u only need like 6 parts for the car, and if u have 8 u need 12". So **one and a half times the players in the lobby, the monster counted, plus spares.** In a scenario: `local need = math.round(1.5 * (kit.n + 1))`, because `kit.n` counts only the survivors. 4 need 6, 6 need 9, 8 need 12, 10 need 15. Spares: about a third more, at least 2.
4. **In films the monster is barely seen.** "Make the Loch Ness less visible, like in the other ones how u barely get to see the monster"
5. **Sounds:** "make sure all sounds r very good and refined, if u can use elevenlabs to make them that'd be great"
6. **Every monster is a real player.** "no bruh how are u gonna bury a moving player controlled target ... with each of these ur thinking too much as if the creature is controlled by a bot" (25 Dec, about a Yeti buried by an avalanche). No step may need the monster to stand somewhere, be fooled, or act like a bot. More places to work than needed. Think through every step against somebody who camps, who follows one survivor, or who waits at the exit, and give them something to do that is fun at every step. A round won by bots proves that it works, not that it is fair: say so when reporting.
7. **A film only says what is true and useful.** "dont you win once u get in the truck? why does it say he hears every engine in the valley, and why does it say if the crickets stop dont run?" The lines say how to win, what the monster notices, and how you know it is close, in plain words, and the pictures agree with them. **The narrator reads the place and the year out loud** ("make sure the cryptids narrator narrates the name of the place and year"): `ToldPlaces<Id>`, all eight are recorded.
8. **The Chupacabra never touches the goats.** "the chupacabra doesnt eat the goats the goats should just be somehting you need to collect and save or smth. the chupacabras goal should still be to kill the players"

## Where everything stands
| # | What | State |
|---|---|---|
| 1 | Loch Ness Monster: neck | **Done, approved.** "The lockness neck is good" |
| 2 | Loch Ness Monster: fins that bend like limbs | **Done,** in the game and pushed. Brady has the clip, no verdict yet |
| 3 | Loch Ness Monster: it swam on top of the water | **Done,** in the game and pushed. Only the neck and a strip of its back are out of the water now |
| 4 | Loch Ness Monster: opening film | **Done, 15:55 ET,** pushed, played twice without errors. Brady has the clip, no verdict yet |
| 5 | Loch Ness Monster: map with the water in the middle | **Done, 25 Dec, 19:00 ET.** Of the ground you can walk on, 33% is within 15 studs of water, 46% within 20 and 52% within 25 (the goal was half within 15). 18 lamps. Played to the win screen with bots. Whoever is ashore when the steamer leaves is "left behind" on the case file (also with the truck and the train). No verdict from Brady yet |
| 6 | Bigfoot: fix the truck | **Done, 25 Dec, 17:50 ET,** in the place and pushed. Played from the first part to the drive out. No verdict from Brady yet |
| 7 | Bigfoot: bigger map, nerfs | **Done, 25 Dec, 17:50 ET,** 690 x 690 studs, eight new places. No verdict from Brady yet |
| 8 | Bigfoot: film to match the truck | **Done, 25 Dec, 18:35 ET.** Takes 3 and 4 are at the truck, with new narrator lines. Watched in recordings. No verdict from Brady yet |
| 9 | Krampus: fill the boots | **Done, 25 Dec, 19:55 ET.** Presents, 18 pairs of boots, the church bell, sweets, the tower clock. No verdict from Brady yet |
| 10 | Krampus: is the map big enough, film to match | **Done, 25 Dec, 19:55 ET.** The size stayed, he got slower after a chase. With 5 survivors 3 lived, with 9 survivors 5 (bots). Film takes 3 and 4 are about the boots |
| 11 | One and a half times the lobby, for every monster | **Bigfoot, Loch Ness, Krampus, El Silbón and the Wendigo have it.** The last three get it with their new missions |
| 12 | El Silbón: counting his bones as his ability | **Done, 25 Dec, 19:55 ET.** Tested as him and against him |
| 13 | Wendigo: the rescue | **Done, 25 Dec, 20:10 ET.** Played from both sides with bots. How it works: `../method/builds/wendigo.md`, "The rescue, as built". **The most is 11 people needed of 12,** because 12 have a voice: from 7 players on the rule would ask for more. No verdict from Brady yet |
| 14 | All sounds, once more, with ElevenLabs | **Made and uploaded (26 Dec), not in the game yet:** `art/source/sfx/SWAP.md`. Four loops are being redone, and Brady still has to listen |
| 15 | Yeti, Mothman, Chupacabra from the ground up | **The Yeti is done, 25 Dec, 23:05 ET:** `other-four/2-yeti.md`. **Mothman is next.** Objectives that Brady approved: section 15 |
| 16 | Signs that say what an ability does to you | **Done, 25 Dec, 23:05 ET.** Brady: "make sure its clear to players when el silbon pops his ability that 1. they shouldnt move and 2. when they move if they get marked, that they are marked". `Client/Warn`: DON'T MOVE, MARKED, SAFE, SLOWED, WHITEOUT. A new ability with a rule for survivors gets its sign there |

| 16 | **Dev menu on F2** for the admins of Zesty Bacon Studios | **Done, 25 Dec, 18:10 ET.** How to use it: `../method/DEV-MENU.md`. No verdict from Brady yet |
| 17 | **Ready for playtesters** once the first eight monsters are fully done | Brady, same message: *"as soon as the first 8 that we are working on are fully done, make sure its ready to be published to play testers and be playtested on roblox"*. Publishing itself still needs his yes |

Suggested order: 8, 5, 9, 10, 11, 12, 14, 13, 15, 17. (It was 6, 7, 9, 11, 5, 8, 10, 12, 13, 14, 15.) Small ones that Brady will notice first, then the two missions he has just approved.

## 4. The Loch Ness film: done
Brady: *"in the cutscene the Loch Ness is very glitchy and the breaths out is sound dumb. Make the Loch Ness less visible, like in the other ones how u barely get to see the monster do it with this."* What it is now: `../method/builds/loch-ness.md`, "The film, third version". Change it only if he says so.

## 5. The Loch Ness map: `CinemaBuilders/LochNess`
Brady: *"try to make the map water centered so the Koch ness isn't forced to be on land the most of the time, like if the players gotta be on land 50% of the time and on or near water the rest that seems good."*
- **Now:** water is 28% of the ground, in the south, with a canal in the east. The village is in the middle, so the monster has to crawl (14 studs a second, 24 in the water).
- **Proposal:** a harbour basin in the middle, joined to the loch and the canal. The village stands round it. Quays, two piers, a breakwater, an islet with the ruin, a lock, a causeway and boardwalks run over and beside the water. No place where a lamp or an oil can lies is more than about 15 studs from water for half of them, and the other half are properly inland. Bridges connect everything, so nobody has to swim.
- **Measure it:** put a grid over the map and count how much of the walkable ground is within 15 studs of water. Aim for half.
- **Depth:** the bed is 3.4 studs under the surface, and its body is about 4 high, so make the new water 6 to 8 deep. Check afterwards that it still moves 24 studs a second: today its feet stand on the bed.
- **The low landing stage** at the east end of the pier stops it at the surface. Raise it by a stud or leave it as a shelter on purpose.
- Keep every name that `Scenarios/LochNess` and the film use. With row 11 the lamps grow with the lobby, so 12 to 20 lamps have to exist, or a lamp needs more than one can.

## 6. Bigfoot: "Fix the truck": done
**How it is built and what was learned: `../method/builds/bigfoot.md`, "The truck".** What follows is the plan it was built from.

Brady: *"its cooler if you have to find parts to repair the truck or something to escape, and once you find all the parts and the gas and repair the car and get in, u win"*. He also saw our write-up and said *"I like it"* and *"I think u need more parts"*.
1. **One truck in the yard** of the camp. It shows what is missing: hood open, no wheel, no battery.
2. **Parts, in this order of importance:** battery, wheel, fan belt, gas can, wheel, gas can (6, for 4 players), then radiator, spark plugs, wheel, gas can, wheel, gas can (12, for 8), then headlight, headlight, gas can (15, for 10). Every part counts one, whatever it is. One part per person at a time.
3. **Spares:** a second one of a third of the parts, so that no last part can be guarded. All of them on random `Points.Items`, never two of the same kind close together, none within 60 studs of the truck.
4. **When everything is in:** hold for 5 seconds to start the engine (loud, everybody hears it). Then everybody gets in. Who is inside is safe. It leaves when all living survivors are in, or 40 seconds after the first one got in. Then it drives off along the road and they win.
5. **He can't camp the truck:** it stands under the floodlights of the yard. If he stays within 45 studs for 8 seconds, the light blinds him (the hand over his eyes exists: `Stunned`), and all survivors see him for 5 seconds. Not again for 15 seconds. The same idea works in `Scenarios/LochNess` with the steamer's searchlight: copy that.
6. **Code to start from:** `Scenarios/LochNess.luau` has all of it already: things to carry, places to bring them to, a vehicle that comes and goes, `a.aboard` (nobody aboard can be hit), `kit.safe` for the bots, the blinding light. New things to carry go in `Items` and `Noises` in `Game/Kit`. We told Brady first that there would be two trucks, then changed it to one, because with 12 parts two trucks split everybody up. He knows.
7. **What goes:** the landslide (`Landslide`, it blocks the way out), the loader's fuel, the cable boxes and the radio as steps. The things themselves may stay as scenery.
8. **Texts:** `Case` and `Win` in `Shared/Config`.

## 7. Bigfoot: bigger map and nerfs: done
**What it is now: `../method/builds/bigfoot.md`, "The bigger map".** What follows is the plan.

- **Map (`CinemaBuilders/Bigfoot`):** now 520 x 520 studs to walk on (`b.Half, b.Edge = 320, 262`). Aim for about 700 x 700: a ring of new places round the old map, not empty forest. For example a water tower, a burnt clearing, a second landing, a fishing hut at the creek, a wrecked car on the old road, a fire crew's camp. Each gets hiding places and item points. More than about 4,500 parts is too many, see "Speed" in `STATE.md`.
- **Nerfs, as first numbers to test:** after 9 seconds of chasing at full speed he is winded and drops from 17 to 13 for 4 seconds. His steps are heard from 90 studs. Ground slam waits 30 seconds instead of 20, and works within 32 studs instead of 42. Numbers are in `Shared/Config` and `Combat.Abilities.Bigfoot`.
- **Test it as a player:** a round as him against bots, and a round against him. Are most survivors still alive when half of the parts are in?

## 8. Bigfoot's film: `Cinema/Films/Bigfoot`, 67.6 s
**Done, see `../method/builds/bigfoot.md`:** takes 3 and 4 are at the truck, it drives out and they win. Nothing in the film may say that the engine dies or that you must not run.

## 9. Krampus: "Fill the boots": done
**How it is built: `../method/builds/krampus.md`, "Fill the boots".** What follows is the plan.

Brady said *"I like it, as long as the map is big enough that ppl can actually do this without getting all killed."* This is what he read:
> On December 5th the kids of the village leave their boots at the door for Saint Nicholas. You grab a present, run it to any house with boots outside, and drop it in. Fill enough houses before midnight, the church bell rings, Krampus has to leave, and you win.
1. **Presents** lie in three or four places at once (the tipped sleigh, the inn, the mill, the hut on the pasture), never all in one, and there are always more than needed. One per person at a time.
2. **Houses:** any present fits any house. A lantern by the door means "still empty"; it goes on brightly when the boots are full. For 10 players 15 houses are needed, plus spares, so either about 20 doors with boots, or two pairs of boots at some of them. `Door1` to `Door8` and `Lamp1` to `Lamp8` exist. The signs over the doors don't matter any more.
3. **The end:** the last boots ring the church bell by themselves (`Bell`), and he is chased off. Nobody has to run anywhere, so there is no last place to camp.
4. **The clock on the tower** is the round's timer (`ClockHour1` to `4`, `ClockMinute1` to `4`).
5. **Sweets,** as the one risk to choose: a burst of speed, but he sees you for 5 seconds. This replaces the naughty list with its three marks.
6. **His ability stays:** the chain, 22 studs, pulls you 12, 15 seconds, all bells stop before it.

## 10. Krampus: map and film: done
- The village is about 500 x 500 studs to walk on. Play a round against him as soon as row 9 works. If people die before half of the boots are full, make it bigger the way row 7 describes, and slow him down.
- **Film (`Cinema/Films/Krampus`, 59.2 s):** the third take is about parcels and doors with signs (`Gifts`, `Door`), the last about midnight (`Midnight`). Show one person dropping a present into boots, and the lantern going on. New lines only where the old ones speak of signs or ringing the bell.

## 11. The size of the job for the others
| Scenario | Now | With the rule |
|---|---|---|
| `Wendigo` | done, up to 11 of 12 | 12 have a voice |
| `Yeti` | done, 3 to 15 | |
| `Chupacabra`, `Mothman` | half of the survivors plus one, 2 to 6 | Change it when they are rebuilt |

If the rounds get too long (a hunt lasts 720 seconds), shorten the time per thing, not the number: Brady chose the number.

## 12. El Silbón counts his bones: done
What it is: `our-four/2-el-silbon.md`, "Abilities". Numbers at the top of `Combat.Abilities.ElSilbon`.

## 14. Sounds
Go through every monster, map and film with your ears or with the loudness tools, and replace what is weak with ElevenLabs sound effects (four versions per try, choose one). quindejason said on 24 Dec that the sound effects are "just terrible", and Brady called the breath in the Loch Ness film dumb. **Start with:** breaths of all monsters, footsteps, the library sounds that are still in use (`Pour`, `FireWhoosh`, `StepWood`, `BreathIn`, `BreathOut`), doors, kills. The narrator, the names in the roll and the roll itself are approved: don't touch them.

## 15. The last three
**The objectives, as Brady was told them on 25 Dec.** He asked to keep going until all eight are done, so build them, and change them if he objects.
- **Yeti: done.** Three blocked tunnels, dynamite opens them.
- **Mothman (approved by Brady, 25 Dec):** restore the power at boxes around the town, the bridge opens, cross it before it falls. He gets tired after a glide.
- **Chupacabra (approved, with a change):** find the goats and bring them to safety. **He never eats, drains or touches them,** he hunts the players. His second ability is open. Proposed to Brady, no answer yet: he smells whoever is hurt or leading a goat nearby.

Bodies: the Yeti moves like a bear standing up. Mothman has a moth's wings and an owl's stillness, and Brady likes the look of quindejason's. The Chupacabra is a sick, hairless coyote. For each: objective, body, moves, kill, map, sounds, roll, and the film last. The order for plugging a monster in is in `../method/builds/our-place.md`.
