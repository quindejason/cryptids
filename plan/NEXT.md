# What to do next, in order
> **Newest rules, they win over everything older here: [Brady's playtest, 28 Dec 2026](PLAYTEST-RULES-2026-12-28.md).** Where a line below disagrees, it is replaced.

**Written 26 Dec 2026, 07:03 ET, by bradyf81's Claude (monsters), for whoever carries on.** What Brady said after his first playtest, what is done, and what is open. Change a line's state in the same push that finishes it. The list before this one, with how each thing was built: [`../archive/NEXT-2026-12-25.md`](../archive/NEXT-2026-12-25.md).

Brady speaks for both owners. **Never publish** without his clear yes. Playtest feedback goes ahead of new monsters.

## The rules behind everything
1. **Every monster is a real player.** No step may need it to stand somewhere, be fooled or act like a bot. More places to work than needed. Think every step through against somebody who camps, follows one survivor, or waits at the exit.
2. **The job is one and a half times the players in the lobby, plus spares,** spread over the whole map: `kit:need()`. Brady tried 2x and took it back.
3. **Everybody stays in first person,** except for the few seconds of an execution.
4. **He says "missing", never "killed".** No finisher is gory.
5. **In every film the monster stays half hidden:** a shape, a hand, a shadow. The narrator says place and year out loud, and every line is a true, useful rule.
6. **Survivors keep their voices in every monster's round,** only to call out, never to ask for help. Other monsters don't talk. Only the Wendigo copies voices.
7. **Replaced 28 Dec: basically every building lets the monster in through every entrance** (Wendigo train cars: closed to players instead). Before: **Not every building is open to the monster** (attribute `Monster` on the building). A blow never goes through a wall. The Wendigo never gets into the train.
8. **Any ability can be taken back** with the same key.
9. **Loch Ness is archived.** No other water monster in its place.
10. Brady, 26 Dec: "u can go ahead na make executive decisions based on ur your extensive research". Decide abilities, objectives, balance and looks, write down why, tell him in the next result. Money, publishing and anything that can't be undone still go to him.
11. **Every mission: two kinds of tasks all over the map in any order, one spare of each, then one of exactly two final places, then a short closing film** (Brady, 26 Dec, evening; replaces the three parts of that morning). "There should never be ONE area the players need to return to". Every task needs a reason in one simple plot that the opening film can tell. Shared pieces and how to use them: [`TASKS-ANYWHERE.md`](TASKS-ANYWHERE.md). Being built for all six at once; opening films after his test.
12. **No job may keep everybody in one place** (Brady, 26 Dec: "objectives that keep players kind of all in one area are unfair to the players, since it makes hunting way too easy"). Spots at least 70 studs apart, always more than needed, also for the way out. And no tool that has to be explained.
13. **More skill, but nothing to learn first** (Brady, 26 Dec: "rlly rlly make this game balanced and fun for both teams, with replayability and more skill involved", "But do this without over complicating the game, so it's still fun for ppl js tryna join and play with their friends"). Depth goes into timing, moving and reading the monster. No new keys, bars or rules.
14. **Dead by Daylight is the model** (Brady, 26 Dec), each monster with its own blow, ability and passive, **and true to its legend.** If the two disagree, the legend wins. What we took and what not: [`DEAD-BY-DAYLIGHT.md`](DEAD-BY-DAYLIGHT.md).
15. **Every monster is equally complicated** (Brady, 26 Dec): one attack, ~~one ability~~ **two abilities (28 Dec)**, one passive with its price, one thing it can't stand. New things replace something. Table of who is over or under: `../method/monster-styles.md`.

How each monster is meant to play, with sources: [`../method/monster-styles.md`](../method/monster-styles.md).

## Done since the playtest (in the shared place, version 418, not published)
- **Hands-on tasks** for every job and **a second objective** for Bigfoot, El Silbón, the Wendigo and the Yeti: `../method/hands-on-tasks.md`. Whole rounds run through with bots.
- **Own blows for Bigfoot, the Yeti and the Wendigo:** `../method/attacks.md`. SwingBench all right, seen from both sides.
- Blows land where the arm goes and reach further. Hit marker, red flash. Executions in third person with their own light, tested at walls and slopes.
- Hiding places (`Game/Hides`): ten kinds on Bigfoot's map. He notices you after 9 s of looking from afar, 5 s from close up, twice as fast with your light on. Then he drags you out, and you land in front of him.
- Chests, closets and crates (`Game/Boxes`), dead trees to push over (`Game/Topples`), windows and fences to climb through (`Client/Vault`), crouching, a second wind.
- Krampus's chain, rebuilt: lock on, throw, reel in, heave free, a friend helps. Also run with real clients.
- Bigfoot's stomp is quicker and wider. Flashlights light up rooms.
- Wendigo: walks upright, own calls, "Marco Polo", random lost people, a train that can be boarded without a glitch.
- Sounds: second set in, footsteps by surface, chase music quieter. Measured with `DevTools/Ears`, **never heard by a person of ours.**
- The draw for who is the monster (`Game/Odds`, `Game/Chance`, `Game/Shop`, `Client/Odds`). **`Config.Odds.Selling` stays false** until Brady says yes.

## New on 26 Dec, afternoon (version 433, not published)
- **El Silbón's end:** since 26 Dec, evening: somebody plays his whole tune at the chapel or the school, he has to listen, then the closing film: he counts once more, the sack bursts, he is dust. Whole bot rounds and both sides played. Notes: `our-four/2-el-silbon.md`.
- **Bigfoot's slam can be jumped** (**replaced 28 Dec:** nobody jumps any more, so the slam needs another answer)**:** the dust runs outward, whoever is in the air when it passes keeps running. Six tries of six as planned. Not looked at: whether people can read the dust.
- **Mothman:** dive, claw, kill, storm lamp (`Game/Dive`, `Client/Dive`, `Shared/Flight`). Running out of the circle in time saves you, 6 of 6. **His mission is missing, so he stays out of `Config.Ready`.**
- **`Game/Leave`:** ways out for any map: `Exit1..n` (attributes Title, Seats), `Bar1..n`, `ExitLamp1..n`. Used by nobody yet. For Mothman and Bigfoot's rope bridge.
- **Numbers of every real round:** `Game/Tally`, F2 > Results. Sums for all servers since the last publish in the data store "Rounds", nothing about who played. **Tune nothing before about 20 real rounds with a monster.** Never run in a published server yet.
- **Monster odds panel:** only the percentage, pass and boost below it. Seen at 844x390. Not locked in by Brady: the old one is in `ServerStorage.Backup_2026-12-26_Odds2` and in git before the merge "simpler monster odds panel".

**Decided on 26 Dec** (Brady leaves balance to us: fair and fun for both sides, not complicated): **a second chance after the first catch** (`Game/Second`, written, not tested, can be switched off). **The Wendigo is only heard, the Skinwalker only seen:** nothing to build for the Wendigo, it never takes a shape. The Skinwalker must never call out. **Weather: later.**

**Brady's answers, 26 Dec, about 14:40 ET (in his words, shortened by the coordinator):** the second chance "only if it's necessary for balancing", so it is **switched off** (`Config.Second.On = 0`, F2 > Balance turns it on for the next hunt) until numbers show survivors need it. The Wendigo copies the lost passengers "and maybe some player voicelines": passengers first, a player's line rarely (`Voices.Friend`, once in 60 s). Weather may change, except where a mission needs one: **the Wendigo and the Yeti keep theirs.**

## New on 26 Dec, afternoon (version 444, not published)
- **Krampus's next mission is built, in `main`, and waits to go into the shared place** (26 Dec, evening): boots and shrines in any order, then one big bell of two. It replaces the line below. To watch when people play: can he guard both bells (246 studs apart), and is he too strong against two survivors (he won both bot rounds).
- **Krampus on his new village:** boots, then 3 of 4 small bells (hands-on, `Jobs.Rope`), then he is driven out and only the basket stays. Seen from both sides. His handful of sweets is off (`Config.Cryptids.Krampus.Sweets`), he had one feature too many.
- **Bigfoot's rope bridge** as a second way out once the truck runs (`Game/Leave`). The map part `Ward` lets people through and stops him. `Ward.join` is called for every map in Round now.
- **Start places:** `SurvivorSpawns`, `B`, `C` with the attribute `Starts`, never the same twice in a row.
- **El Silbón's bones:** four real models (`CinemaKit/Bone...`, built in Blender from metaballs).
- **Rewards** are in: Evidence, levels, looks, three lists in the lobby.
- **Mothman:** two more features cut back to scenery (`../method/monster-styles.md`).
- **Not seen yet:** any of it with two real people or on a phone, the second chance from the monster's side, the picture after leaving over the bridge.

## New on 26 Dec, evening (version 458, not published; 455 is the same without the Wendigo's new map): **STOPPED, waiting for Brady's playtest**
- Brady, 26 Dec: "I'd also rather have u stop with some usage leftover and let me play test the finished ones and give u feedback so u can take that input when finishing the unfinished monsters rather than wasting time on monsters I won't like". So build nothing new before his notes.
- He got one gameplay video each of Bigfoot, Krampus, El Silbon, the Wendigo, the Yeti and the Skinwalker, and how to play them himself.
- **The Skinwalker is in the shared place** (F2 only, not in `Config.Ready`). Mothman and the Chupacabra stopped at a safe point: `other-four/3-mothman.md`, the Chupacabra in `MESSAGES.md`.
- **After his notes:** four threads with two monsters each. This one: Mothman (with his map), then a pass over Bigfoot. Maps thread: Wendigo, Yeti. Skinwalker thread: Skinwalker, El Silbon. A new one: Chupacabra, Krampus. Only this thread saves the shared place.
- **Questions put to him:** do the Wendigo's antlers cover too much of his view, and is the Skinwalker's disguise fun to play against.
- Films and new sounds come after all eight monsters.
- **The Wendigo is on his new map now,** film repaired, both sides played with bots. **The Yeti's new mission and map are finished and handed over** (27 Dec, 00:40 ET), next: into the shared place, then Brady's notes, then his opening film.

## Open, in this order
0. **Mothman's mission** is written and played with stand-ins (power at boxes, ways over the river, across before they fall). It waits for his new map (maps thread, `other-four/3-mothman.md`).
1. **First batch: finished** (version 375). Still missing from it: two real clients at once over the finished batch. A client takes about 2.1 GB, so only with 8 GB free.
2. **The Skinwalker's new mission: ready for the shared place** (26 Dec, 23:55 ET, bots only). What to load: `../MESSAGES.md`. It stays out of `Config.Ready` until Brady has played it.
3. **Krampus is done as the proof for the others** (26 Dec, 08:25 ET, version 380): narrow lash, bigger basket, taking the chain back, light on the kill. Left: a second objective (6), real people.
4. **El Silbón is done as far as it goes without people** (version 395): sack, body, kneeling to count, ivory HUD for every monster (`../method/hud.md`, `../method/el-silbon-design.md`). Left: two white points for eyes, amber light on the kill. His new village is in the place (version 413), a bot round and his film are checked on it.
5. **Hands-on tasks: built** (26 Dec, 11:10 ET). Left: a real finger, a gamepad, two people at one job, and how a slip looks to a real monster.
6. **Second objectives: built** for all. El Silbón's mission is new since the evening of 26 Dec (six graves, nine chimes, the tune), handed over. The Yeti got no radio: dynamite and plunger are two jobs already. **Left: time rounds against a hunting monster, then choose the length.**
7. **Things each monster can't stand: built** (`../method/things-they-hate.md`). **The last survivor: built** (`../method/last-survivor.md`). The Yeti's weak side, hair over his eyes downhill: built. All saved in version 418. Left: real people, real sounds for the whip and the bell (stand-ins now).
8. **Balance:** measure chases (goal 20 to 40 s, half of them escape). First bots, then people. All numbers are sliders in F2 > Balance.
9. Hiding places on the other maps, in the same way as on Bigfoot's. (Hiding all round in a building he can't enter has its answer: the job doesn't get done and the time runs out for them. For the last one the clock stands still.)
10. **Bigfoot's opening film** has to tell the new mission (the flood, the pumps, two ways out). It is off until Brady has played (`Config.Cryptids.Bigfoot.Film = 0`). It also needs new camera places on the new map (cuts at most 180 studs apart, or the lamps are late: `../method/light-after-a-jump.md`), and a better repair scene. The others after their maps are rebuilt.
11. Own hands in first person (low priority). Swimming is dropped: nobody ever swims (28 Dec).
12. **Mothman,** then the **Chupacabra.** Mothman: turn the power back on at boxes around the town, the bridge comes down, cross before it falls; ~~he never enters water~~ (replaced 28 Dec); lights don't show through walls. Chupacabra: find the goats and bring them to safety. He never touches them.
13. **Rewards** ([`REWARDS.md`](REWARDS.md)): in the place. After about 20 real rounds compare what both sides earn.
14. **Last: the finishers from the old stories** (below).

## Room for the Skinwalker in the table
Eighth monster, own thread, design in [`our-four/5-the-double.md`](our-four/5-the-double.md). It wins by standing among you as one of you. When its numbers are set, its row goes into `../method/monster-styles.md`. No window climbing for it.

## Finishers from the old stories
Brady: "for coolness and definitely less important". So they come last. **All of these are our proposals.**

**Rules:** third person, about 3 seconds, own sound, nothing gory, no body part through another at any avatar size. **The monster stays in the round: it ends on the same spot, looking the same way, and can walk at once.** What leaves is the survivor.

| Monster | What happens | Where it comes from |
|---|---|---|
| Krampus | The chain lifts them into the basket on his back, one stroke with the birch, the lid slams | He carries children off in a basket |
| Wendigo | It bends over them and the snow closes the picture. When it clears it stands there alone, no fuller than before | Hunger that grows with every meal |
| Bigfoot | Lifts them over his head, slams them down, dust | Strength, thrown stones and logs |
| Yeti | Breathes on them until they are white, a wave of snow covers them | Snow and cold |
| El Silbón | Into the sack, swung over his shoulder, one count of the bones | He carries bones in a sack |
| Mothman | Shuts his wings around them, two red eyes glow through, opens them: only dust and moths. **He doesn't fly away** | The red eyes and the wings |
| Chupacabra | Holds them down at the neck, lets go, they lie still and pale | It drinks blood |
| Skinwalker | Its own thread decides | |

## What nobody has tested yet
- A real phone, a gamepad, vibration, and every sound by ear.
- Two people at one chest or one hiding place. Taking back an ability as Bigfoot, Yeti, Krampus and Wendigo. Climbing while hurt, carrying or crouched.
- 1.5x on every map with a full lobby. More than 12 lost people in the train.
- How long whole rounds take. Whether monsters win about 60 %.
- Doorsteps on every map but El Silbón's.
- "Be the monster: Off" and used-up boosts after a round.
- Pictures that fail to load, to be replaced before the release: the phone booth, fuel pump, supply pile, transformer and snow rock of the old kit.
