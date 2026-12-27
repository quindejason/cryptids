# Current state

**As of 2026-12-27 16:20 ET.** This page says what is true now. Rewrite it instead of adding to it, and keep it under 200 lines.

## Read this first
- **All six missions are being rebuilt at the same time** (Brady, 26 Dec, evening): tasks all over the map in any order, two final places, a closing film. Shape, shared pieces and how to use them: [`plan/TASKS-ANYWHERE.md`](plan/TASKS-ANYWHERE.md). One Claude per monster in its own test copy, handed over through `MESSAGES.md`. **The Wendigo's, Bigfoot's, Krampus's and El Silbón's are in the shared place, live since 27 Dec, with the Skinwalker's.** His older notes on firewood, the baskets and the walk back to the train no longer hold.
- **All tasks are simple now** (27 Dec, on `main`, not in the shared place yet): hold E, or one of three small mini-games in one dial, view always free, nothing hovers on slopes. Brady approved the mini-games. Bots and one tester only. `method/hands-on-tasks.md`.
- **The work is split (quindejason, 24 Dec 2026: "Yes, split it").** Brady's side: maps, creatures, animations, opening films, the roll, look and light. quindejason's side: rounds, objectives, hunting, abilities, bots, controls, and making it run well.
- **quindejason's verdict on the first version:** "this looks absoluetly trash", "really laggy", "scrap all of the unnecessary changes". Work in small pieces and show each one.
- **The game is built in a Roblox Studio place that quindejason has open.** This repo has the notes, a copy of the scripts (`scripts/`) and the pictures (`art/`). The maps, props, creature models and remotes exist only in that place, so a Claude without it can read and change the code but can't run the game.
- **The goal and next steps are in `plan/`,** added by Brady on 23 Dec 2026. **Brady's design decisions count for both owners since 24 Dec 2026** (Brady: "Jason agrees with me"). Publishing, spending and deleting still need a yes.
- **Carrying on? Read [`plan/NEXT.md`](plan/NEXT.md) first** (26 Dec 2026): Brady's notes from the first playtest, what is done, what is open and in which order.
- **The Skinwalker is in the shared place with his new mission and in the draw** (27 Dec; `Double` in code), map at (22000, 0, 0): blue doors and nests in any order, then a gate on one of two roads, closing films. Whole bot rounds with 3 and 7 survivors, no errors. **On `main`, not in the place yet:** it picks from a row of faces that shows who is dead or out (`Client/Faces`), and its own arms run on all fours. Design `plan/our-four/5-the-double.md`, body, tests and uploads in `method/builds/double.md`.
- **A second monster for one round (299 Robux) and choosing your monster:** unfinished on branch `extra-monsters`, paused on 26 Dec, not in the shared place, nothing for sale. `plan/ROBUX-ITEMS.md` there.
- **Rewards are in the shared place and live** (27 Dec): Evidence, levels, looks and three lists on the lobby's wall. Played with bots only; saving on a real server hasn't been watched. `plan/REWARDS.md`.
- **Brady's four monsters are chosen:** Wendigo, El Silbón, Krampus and the Loch Ness Monster. Reference sheets are in `art/our-four/`, designs in `plan/our-four/`. Order of work: El Silbón, Wendigo, Krampus, Loch Ness Monster (all four done), then new bodies, maps and films for Bigfoot, Yeti, Mothman and Chupacabra.
- **The Wendigo's rescue is built** (25 Dec, 20:10 ET): calls, digging, the walk home, false voices, the train. `method/builds/wendigo.md`, "The rescue, as built".
- **El Silbón is in and can be rolled.** His own body, village, sounds, opening film and first-person view. Brady approved the model and loves the film. **Stand-ins for quindejason's side to replace:** his ability and his numbers. How it plugs in: `method/builds/our-place.md`. **New since Brady's notes:** he is silent and whistles every 8 seconds, without a direction.
- **The Wendigo is in and can be rolled,** with its own body, map, storm, sounds, first-person view, objective and ability.
- **Krampus is in and can be rolled,** with body, village, sounds, a 59 s film, a chain, and a kill that ends in his basket. His ability is a stand-in too. **His new mission is in and live:** fill the boots, light the shrines of Saint Nicholas, then ring the big bell at the church or at the mine. Bots only so far. `method/builds/krampus.md`, "His mission since 26 Dec".
- **The Loch Ness Monster is in and can be rolled** (25 Dec), with body, village, sounds, a 61 s film, and a kill in which it swallows you. **New objective since 25 Dec, 13:40 ET** (Brady: no pictures, the monster can't go afk, players can win): light the harbour lamps, catch the last steamer. A first version can be played and won. Its ability is a first version too. **Brady approved the neck, and the flippers are now jointed limbs** (25 Dec, 15:20 ET). It swims in the loch and the canal at 24 studs a second. `method/builds/loch-ness.md`.
- **Bigfoot is new from the ground up and can be rolled** (25 Dec): a gorilla's face, his own map Widow Fork, sounds, a 67.6 s film, a kill in which he lifts, roars and slams, and crickets that stop when he is near. **His new mission is in and live:** winch log jams loose and mend pumps in any order, the flood falls with each, then the truck or the rope bridge, everybody for themselves. His map is bigger, he gets out of breath, and floodlights stop him from camping. His opening film still tells the old mission, so it is off with the new one (`Film = 0`). `plan/other-four/1-bigfoot.md`, `method/builds/bigfoot.md`.
- **The Wendigo's new light is in the shared place** (27 Dec): warm lamps with halos, a lantern at each unlit fire, exit lamps amber then green, ravens that fly up when somebody runs. Brady sees it for the first time in tonight's playtest. `method/builds/wendigo-light.md`. If Brady likes it, the other maps follow one at a time.
- **Hits can be felt** (27 Dec, in the shared place, not live): whoever is hit jolts away from the blow and stumbles, the view is thrown the same way, both stop for an instant, and a miss pulls the monster off balance. Drawn only, the escape is unchanged. Tried with bots, Brady has not judged it. Seven scripts, `method/hits.md`.
- **Bodies keep apart, and no monster goes into water** (27 Dec, on `main`, not in the shared place, not live): all six, bots only, two real players still open. Brady has the video. `method/builds/bump-and-water.md`.
- **Finishers are slower and their camera glides, and moves flow into each other** (27 Dec, in the shared place, not live): all six, looked at in frames from both sides, bots only. Brady has the video, no answer yet. `method/finishers.md`.
- **Every monster moves with weight now** (`heft` and `gallop` in `Shared/Moves`). The older four got it too, but nobody has looked at them closely since.
- **Brady likes Mothman's body** and wants changes to the other three: `method/README.md`.
- **LIVE since 27 Dec 2026, 01:01 ET: version 492**, published for Brady's playtest (Brady: "go ahead n publish what u have", "Jason gave permission"). In the draw (`Config.Ready`): Bigfoot, El Silbón, the Wendigo, Krampus, the Skinwalker and the Yeti, each with the new mission. **Not in:** Mothman, Chupacabra (no new mission yet). **For sale:** Boost Odds and 2x Odds (`Config.Odds.Selling = true`), the lobby shows them from 3 people on. Before it: 489 (the freeze fixed), 488 (the first one, 00:15). To go back: File > Version History in Studio, the published version before 488.
- **The shared place is ahead of the live game: version 529, saved, not published** (27 Dec, 17:21 ET). It is the build for tonight's publish (Brady: "Atleast let me be able to play both when u publish"; quindejason agreed, passed on by Brady). **In its draw are only the Wendigo and El Silbón** (`Config.OnlyPlaytest = true`, `Config.Playtest`): the other cases in the lobby are sealed, their missions stay as they were. Brady: quality over quantity, the next monster only when Brady says so. New since 492 for every player: the survivor's new moves, voice lines and a voice of your own choice, simple tasks, hits you can feel, small hops and vaulting instead of jumps, no monster sees more than about a third better through storm and rain, bodies and water, slower finishers. New for the two: both opening films (they show both jobs), five better closing films, living maps (wind, cloth, plants, lamps), El Silbón's sack with weight and his count while he walks, the Wendigo's light and signal fires. What was checked and what wasn't: `CHANGELOG.md`, 27 Dec, 16:20 ET.
- **Fewer than 3 people start a round** from the F2 menu (phone: DEV): SURVIVORS 4, Fill with bots, START IT NOW. `Config.MinPlayers` is 3.
- **Opening films switched off** because they tell the old missions: Bigfoot, Krampus, Yeti (`Film = 0`, the old length stands beside it). On: El Silbón, the Wendigo (both new, 27 Dec, in the shared place), the Skinwalker.
- The game itself was made on 23 Dec 2026 by quindejason's Claude.

## What exists in the Studio place
| Part | State |
|---|---|
| Round: lobby, random pick, roll, opening, hunt, results | Built. Bots have played rounds with the cryptid awake on all four maps, before the new openings went in. |
| Who becomes the monster: a chance that rises until you are picked, a pass for twice the turns, boosts that stack | **Both items on sale since 27 Dec 2026** (29 and 399). The lobby shows the offers since version 492, from 3 people on. Server size is 8. `plan/MONSTER-ODDS.md` |
| Four maps and four scenarios | Stand-ins until Brady's are ready. The newest house pass is taken out. Bots have won Chupacabra again; the other three have not been won again since the rebuild. |
| Two hits | **New,** for all monsters: the first hurts, the second starts the kill. Seen in bot rounds with El Silbón and the Chupacabra, and played as El Silbón. |
| El Silbón's mission | **In and live:** bones into any of six graves, chimes, then his tune at the chapel or the school; his sack bursts and he is dust. Sack swing without ducking: sprint out of it. Played from both sides with bots. `plan/our-four/2-el-silbon.md`. **His sack is one sack with weight on `main` (27 Dec), not in the shared place yet:** it needs `NewSack` run once, see `MESSAGES.md` of 27 Dec 10:50 and `method/builds/el-silbon-sack.md` |
| Lobby: the archive, new since 26 Dec (Mothman under the glass roof, six cases) | In the shared place, version 368, not published. No round played over it yet |
| Screens: old case file look, 15 pictures | Built and polished. Not checked on a phone. |
| The polish pass: everything a player sees, judged and fixed (Brady, 27 Dec) | **In work: the critic's pass on the Wendigo and El Silbón** ("someone could tell our game was ai"), ranked list and a result for every row: `method/polish-pass.md`. On `main`: a real flashlight, tools without tiles, Bigfoot's press camera, the darkness behind the words without edges, and since 27 Dec 16:50 the lobby's left edge without boxes, the name over the lobby (WHO'S HUNTING YOU TONIGHT? since 17:12, Brady's word; it greets and fades), no own level tag, tally strokes top left (`MESSAGES.md`, same time: scripts only). All seen in a round in a test copy. **Open, worst first:** the looks page as a page of the case file, El Silbón's map (porch wall at the school), close looks at props on both maps. `DevTools/Album` + `art/source/tools/album_frames.py` take a round of pictures by themselves (ran once) |
| Sound: 208 recordings, one mixer | Built. Levels measured by program; Claude can't hear it. |
| The roll | **Approved by Brady** ("the roll is perfect"). A row of glass bays with a black shape in each, `Cinema/Reel`. It lands, stays 1 s, then goes in: the name fills the screen, the narrator says it, and the opening film follows. 9.3 s. |
| Cryptid models and animation | Built: four sculpted, furred bodies with real eyes, teeth and jaws, every move, and four different kills. See `method/builds/creatures.md` and the pictures in `art/creatures/`. |
| Opening films | **Told by the narrator of the roll: all four of ours** (25 Dec). Each starts with town, country and year. Bigfoot has his since 25 Dec. **Taken out for the Yeti, Mothman and the Chupacabra:** a round shows only the title. The old films are in `ServerStorage.Shelf`. **El Silbón's is in,** 47 s, and Brady loves it: it sets the style for the other seven. **They don't show the second jobs yet. New versions are planned in `plan/FILMS.md`, paused until all eight monsters are done (Brady, 26 Dec).** |
| Vote to skip a film | **New.** 90% of the players in the round. Tried with one player. |
| El Silbón | **New.** Body, moves, first-person view, kill, whistles. Played as the monster and as a survivor with bots. |
| El Silbón's village | **Map new since 26 Dec.** `workspace.Maps.ElSilbon` at (10000, 0, 0), 6,328 parts, 524 studs across: a village on the flooded plain of Venezuela. He gets into Baker, Midwife, RadioShop, Chapel, School, Ranch and under the dance hall's roof, everything else is for people only. 37 hiding places, 14 things to search, 11 things to push over, seven chimes; nine chimes and six graves once the new mission is in. Old one: `ServerStorage.Backup_2026-12-26_ElSilbonMap`. |
| Krampus's village | **Map new since 26 Dec (version 440).** **The map in `main` is newer than the one in the shared place:** 13 pairs of boots, 13 shrines, a belfry at the mine, no hand bells (`method/builds/krampus-map.md`). The rest of this row is the shared place. `workspace.Maps.Krampus` at (14000, 0, 0), 10,325 parts, 504 studs across: a Tyrolean village on four terraces under a mine, the night before St Nicholas 1987. He gets into Workshop, Inn, Church, the barn half of both farms, the hay barns and the mine, everything else is for people only. 56 hiding places, 21 things to search, 40 item spots, 14 things to push over, boots at 18 places, four hand bells `Bell1..4` for the second job, three start places for each side (attribute `Starts`). The three roads out are shut by snow. Old one: `ServerStorage.Backup_2026-12-26_KrampusMap`. |
| The Loch Ness Monster and Inverdhu | **New since 25 Dec.** `ReplicatedStorage.Cryptids.LochNess`, `workspace.Maps.LochNess`, 3,629 parts: a village between loch, canal and burn, and a moor, 86 hiding places. Played as it and against it, with bots. |
| Bigfoot and Widow Fork | **Map new since 26 Dec.** `ReplicatedStorage.Cryptids.Bigfoot`, `workspace.Maps.Bigfoot` at (18000, 0, 0), 8,190 parts, 690 studs across: 14 houses of single boards (he gets into Barn, Cookhouse, Bunkhouse2, LumberShed and OldCamp), 48 hiding places, 20 things to search, 77 item spots, 14 trees to push over, 3 log jams with winches. Its models are in `ServerStorage.ForgeKit`, its materials in `MaterialService` (`Fork...`), its ground in terrain slots 40 and up. The map before it is in `ServerStorage.Backup_2026-12-26_BigfootMap` with its builders and its ground, the first body and map in `Backup_2026-12-25_Bigfoot`. |
| The Wendigo and the train in the snow | **Map new since 26 Dec (version 458).** `ReplicatedStorage.Cryptids.Wendigo`, `workspace.Maps.Wendigo` at (12000, 0, 0), 12,448 parts: a supply train stuck at Siding Nine, Ontario, 1913. How to build it: `method/builds/wendigo-map.md`. `ReplicatedStorage.Passengers`: the lost people and the conductor as avatars. Played from both sides with bots, film watched to its end. |
| Voices | `Shared/Voices`: 12 lost people, 6 voices for players, the conductor, and a guess from the avatar. `Sounds.voice` makes them dull with distance and snow. Players call with a wheel (`Client/Calls`). **The same twelve lines for every map, six on the wheel, chosen in the lobby:** on the branch `claude/project-thread-gqlnz1`, not in the shared place, never run in Studio. How to install and test: `CHANGELOG.md`, 27 Dec, "voice lines" |
| Speed | About 60 frames a second on all four maps, on one MacBook (M3) with 10 characters. It was about 31 on Mothman. |
| Goats | Two sculpted animals. They crashed the whole Chupacabra scenario until 24 Dec 2026; fixed, and bots penned them in a real round. |
| Eyes that shine back | **Taken out** of the hunt. `Client/Glint` is still there, because the roll uses it. |
| Bots | In Studio, and on a live server when a developer asks for them, so one person can try a whole round |
| Dev menu | **New since 25 Dec.** F2, for the admin rank of Zesty Bacon Studios. `method/DEV-MENU.md` |
| Tools for whoever works in Studio | **New.** `ServerStorage.DevTools.Preview`: look at any moment of a film while editing, export scripts, and more |

`GAME_GUIDE.md` says how each part works and what every script is for.

## Next
1. Sound effects: Brady approved all sets (26 Dec), nothing to redo. **To be put in with the next save:** the eight names for the Skinwalker's new mission, end of `art/source/sfx/THIRD-SET.md`. The balance during real play is open. **New on 27 Dec, not heard by Brady yet:** El Silbón's bones, `art/source/sfx/BONES.md`, with a list of other sounds that are too alike. Also new and not heard: `WendigoIdle`, `YetiSniff`, `DoubleAttack`, and no wolves on Bigfoot's map.
2. Play each cryptid as a person, and fix what is wrong with hunting.
3. Bots win Mothman, Bigfoot and Yeti once more.
4. **Done:** two hits and El Silbón's bones. Next: real objectives for the Wendigo and Krampus, once their proposals are settled.

**The maps are being remade** (since 26 Dec, Bigfoot first): a new way to build, in `method/MAPS-REMAKE.md`. All of it is saved, nothing is published. **Done: Bigfoot, the lobby, El Silbón** (`method/builds/el-silbon-map.md`), **Krampus** (`method/builds/krampus-map.md`, its film's camera spots still have to be looked at). Bigfoot also has a gorge with a rope bridge as his second way out (`Exit1`, `Bar1`, `ExitLamp1`) and 28 dead trees to push over, the lobby an oak wall with `BoardCaught`, `BoardJobs`, `BoardSurvived`. **The Wendigo's new map is finished and waits to be put into the shared place** (`method/builds/wendigo-map.md`, "Building it"). **The Yeti's new map is finished too and waits for the shared place** (`method/builds/khangri-map.md`). Mothman's and the Chupacabra's belong to their own Claudes. **No alcohol on any map** (Roblox can rate the game 18+ for it).

**Brady's side:** new versions of quindejason's four, one at a time: Bigfoot is done, next Yeti, Mothman, Chupacabra.

`scripts/` matched the place exactly at 01:21 ET (63 scripts compared). Every script changed since then was written in the repo and copied into the place.

## Not tested
- A person playing the cryptid: with El Silbón, walking, grabbing, killing and whistling were tried by a Claude with mouse and keyboard. The older four not beyond walking.
- A teammate saving someone with a flare, since the kills were redone.
- How the roll, his whistles and the village sound, inside a real round.
- The vote to skip with several real players.
- **How the narrator, the calls, the ice and the new roll sound.** A speech recognizer understood 29 of the 32 calls.
- The older four since they got weight in their steps.
- The Wendigo: how it sounds, every door as the monster.
- Speed on a phone or a weak computer. Memory. (On an M3 Mac with 10 characters the lobby, the roll, El Silbón, the Wendigo and Krampus run at about 60, see `CHANGELOG.md`, 24 Dec.) Phone and controller layout, a real match with 10 people.
- The bridge falling and the landslide clearing, since the maps were rebuilt.

## Known problems
- The old `Cutscene` camera points are still in the maps and their builders. Nothing uses them any more.
- Building doors don't open. The creaks are ambience only.
- **The bot monster knows where everybody is within 95 studs, through walls, and never loses a chase.** So bots still die in nearly every long round. That says little about people. Next step: let it lose sight of them.
- **Solved: white skins.** Bigfoot, Mothman and some props were plain white in a Studio window that had been open for about 11 hours. All 14 pieces tested came up painted in a freshly started Studio. Nobody has looked at them on another device yet.

## Things only quindejason can do
- Save the Studio place (File > Save). Claude does not publish it.
- Before release, consider Server Authority and `Workspace.PlayerScriptsUseInputActionSystem` in Studio.
- Answer the open questions in `GAME_GUIDE.md`, `ART_DIRECTION.md` and `plan/COMPARISON.md`.

## Watch out for
- This repo is public.
- Nothing syncs by itself. Pull before you work, and push after every working change.
