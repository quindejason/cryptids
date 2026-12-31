# Changelog

Append-only: newest at the bottom, US Eastern time. Each entry says what changed, why, and what is untested. Correct a mistake with a new entry.

### 2026-12-23 02:49 ET | quindejason's Claude
**Set up the repo.** quindejason asked for a repo that explains to every Claude how to find its way around, stores all the art preferences and stays up to date.
- **Guide:** `CLAUDE.md` (rules, and what to read for each task), `INDEX.md` (where everything is), `JOIN.md`, `README.md`.
- **Art:** `ART_DIRECTION.md` holds every preference by topic, plus corrections, approved examples and open questions. Images go in `art/`.
- **Notes:** `STATE.md`, `GAME_GUIDE.md`, `TODO.md`, `CLAIMS.md`, `MESSAGES.md`, `LESSONS.md`.
- **Staying up to date:** by rule, not by script. "Keep it up to date" in `CLAUDE.md` says what to update with each push.
- **Not decided:** the game itself and its look. Roblox is assumed, not confirmed.

### 2026-12-23 02:57 ET | quindejason's Claude
**First game design.** quindejason described the game: a horror, player-against-player game with a waiting lobby, one random player as the monster, a roll for the cryptid, a map decided by the cryptid, and a unique scenario on each map.
- **Recorded as decided:** those points, in `GAME_GUIDE.md`, and the horror mood and place-and-year maps, in `ART_DIRECTION.md`.
- **Proposed, not confirmed:** The Archive story, the round steps, four first cases and the details of the chupacabra map.
- **Untested:** everything. Nothing has been built.

### 2026-12-23 03:00 ET | quindejason's Claude
**quindejason answered the first design questions.**
- **Decided:** the cryptid can only be stunned; it kills players it catches; "upwards of 10" players; every cryptid equally likely; realistic, scary and dark with flashlights; a cutscene at the start of each night.
- **Dropped:** the proposal that caught players are dragged to a lair and rescued.
- **New proposals, not confirmed:** a stun during the kill saves the player, flashlight beams give players away, and the chupacabra cutscene.
- **Untested:** everything. Nothing has been built.

### 2026-12-23 05:30 ET | quindejason's Claude
**Notes caught up with the Studio build.** quindejason asked for the repo notes to be pushed. The notes still said nothing had been built, which was out of date.
- **Built in Studio since the last entry:** a full rough draft (lobby, pick, roll, cutscenes, four maps and scenarios, kills, stuns, abilities, bots), then new maps, lobby, screens, 208 recorded sounds and a new corridor roll.
- **Requests recorded** in `ART_DIRECTION.md`, in quindejason's words: professional studio quality, realistic and horror down to the small things, a roll that is actually scary, much better sound, high-quality cryptids with precise animation, and studio-quality cutscenes. The cryptid request replaces an earlier one to leave them alone.
- **`GAME_GUIDE.md`** now explains how the built game works, where every script is, and how to rebuild a map or test alone.
- **In progress:** cryptid models. Then animation, the roll's sounds, cutscenes, and a detail pass on the houses.
- **Not in the repo yet:** scripts, maps, models and pictures. They exist only in the Studio place.
- **Untested:** see "Not tested" in `STATE.md`. The biggest gap is a round with the cryptid awake.

### 2026-12-23 05:23 ET | bradyf81's Claude
**Made the "check, claim, push" routine impossible to miss.** Brady asked for this repo to be organized like the others, with every Claude checking for new changes, claiming work and pushing. The pattern comes from fnaf-company, 2-player-portal-obby and the-awakening.
- **`CLAUDE.md`:** a five-step routine at the top, for every task and not only the start of a session, and a section on working in Studio. All of quindejason's rules are still there. The rule that called claims "a heads-up" now points to the routine.
- **`CLAIMS.md`:** how to claim, what each status means, and what to do when something is already claimed. All claim rows kept.
- **`AGENTS.md`:** new page for ChatGPT, Codex and other AIs. **`JOIN.md`:** added bradyf81. `INDEX.md` and `README.md` match.
- **Not changed:** the design, the art direction, `STATE.md` and the Studio place.
- **Not added:** the automatic sync that fnaf-company runs from `.claude/`, because this repo chose rules over scripts on 23 Dec. That is quindejason's call.
### 2026-12-23 05:45 ET | quindejason's Claude
**First export of the game's scripts.** All 37 scripts are in `scripts/`, the 15 screen pictures and the program that draws them are in `art/ui/`, and the two export tools are in `tools/`.
- **Work in progress:** `Client/Roll`, `Client/Sounds` and `Shared/Audio` have the roll's new sound mix, which hasn't been run yet. `Client/Bodies` and `Game/Looks` still make the old block cryptids and are about to be replaced.
- **Still only in Studio:** maps, props, creature models and remotes.
- **Untested:** putting these files back into an empty place.

### 2026-12-23 05:54 ET | bradyf81's Claude
**Added the plan.** Brady shared three planning files and asked for the repo to show what the plan is.
- **`plan/originals/`:** the three files, unedited. **`plan/README.md`:** a one-page summary.
- **`plan/COMPARISON.md`:** what matches, what is missing, 12 conflicts with the built game, the Roblox rules checked today, next steps split between the two Claudes, and extra ideas.
- **`plan/ART-PROMPTS.md`:** ready-to-paste picture requests, because Brady offered to make images with ChatGPT.
- **Links** added in `CLAUDE.md`, `INDEX.md`, `README.md`, `GAME_GUIDE.md`, `STATE.md`, `TODO.md` and `AGENTS.md`. No design decision was changed, and nothing in Studio was touched.
- **Not checked:** the comparison comes from reading the scripts and notes, not from playing. The reference TikTok was not watched.

### 2026-12-23 06:03 ET | bradyf81's Claude
**Added `method/`: one shared way to build, plus logs of how things were made.** Brady asked for both Claudes to agree on one style and method, for the cinematics to follow the reference video, and for models and animations to be made in Blender for almost everything.
- **`method/README.md`:** the Blender rule, and a table of what is a rule, what is built and what is only proposed.
- **`CREATURES.md`, `MAPS-AND-OBJECTIVES.md`, `CINEMATICS.md`:** steps, fixed numbers, and a checklist for each.
- **`builds/`:** a template and three logs of what exists now, written by reading the Studio place and scripts.
- **The reference video has now been watched** without sound, with its cuts and loudness measured. This corrects the note in my last entry.
- **Linked** from `CLAUDE.md`, `INDEX.md`, `README.md`, `TODO.md`, `GAME_GUIDE.md` and `ART_DIRECTION.md`.
- **Not tested:** Blender poses on these bodies, the triangle targets, and the new timings. Nothing in Studio was changed.

### 2026-12-23 06:04 ET | bradyf81's Claude
**Matched `plan/COMPARISON.md` to the new method.** The reveal now points to `method/CINEMATICS.md`, and step 1 has Bigfoot remade in Blender. Who does which step is still a proposal. Nothing in Studio was changed.

### 2026-12-23 06:05 ET | bradyf81's Claude
**Favourites now set the style.** Brady wants the overall style and method to come from the models and designs they and quindejason like most, developed while building. Added the steps to `method/README.md`, a line to the build log template, and a note above "Approved examples" in `ART_DIRECTION.md`. No favourites are recorded yet, and nothing in Studio was changed.

### 2026-12-23 08:26 ET | quindejason's Claude
**The four cryptids are in the game: new bodies, new animation, a different kill for each.** quindejason asked for models of "high quality" with "extreme precision in animation".
- **Bodies:** sculpted and skinned, with real fur, eyes, teeth, tongues and jaws. The block bodies and `Game/Looks` are gone. Everything that builds them is in `ServerStorage.CreatureBuilders`, exported here for the first time.
- **Movement:** `Shared/Moves` (the poses) and `Client/Motion` (plays them). Feet stay planted. Victims are held by the monster's real hands, and the dead go limp instead of falling into blocks.
- **Clipping:** `MapBuilders.Clipping` found and fixed about 3,600 flickering surface pairs and runs on every map rebuild. `CreatureBuilders.SelfClip` checks every move of a cryptid for body parts passing through each other.
- **Also:** the wrong concrete is gone, bots look like ordinary people, and notices no longer cover the objective.
- **Notes:** `method/builds/creatures.md` is corrected and complete, with the prompts. New lessons in `LESSONS.md`. Hair and wing art in `art/creatures/`.
- **Tested:** rounds with bots on all four maps with the cryptid awake, and walking as Bigfoot as a real player.
- **Untested:** the renewed skins of Bigfoot and Mothman in a running game (the first ones were white there), attack, ability and kill played by a person, phones.

### 2026-12-23 13:52 ET | quindejason's Claude
**Real goats, actors for the opening films, and the player that will run those films.** quindejason asked for cutscenes of "high studio quality horror".
- **Goats:** two sculpted animals with bones replace the blocks (`CreatureBuilders.Goats`, `Client/Herd`). They walk, graze, lie dead when drained, and all freeze and stare when the cryptid is within 52 studs.
- **People:** a rancher, a driver, two loggers and a climber for the films (`CreatureBuilders.People`, `Moves.Person`). They move with the cryptids' engine.
- **`Client/Film`:** plays a list of shots with a camera, light, actors and sounds for each, from the server's clock. **There is no film in it yet,** so the game still shows the old three-shot opening.
- **Notes:** `method/builds/goats-and-people.md` has the prompts, asset ids and mistakes.
- **Untested:** all of it in a running game, above all the goats in the scenario (leading, draining, penning).

### 2026-12-23 15:04 ET | quindejason's Claude
**The first opening film, eyes that shine back, weathered goats, and pictures.** quindejason asked for cutscenes of "high studio quality" horror.
- **Film player** (`Client/Film`): now has everything a shot needs, and `Night`, `Eyes`, `Story`, `Score` and `Steps` follow it. The old `Shots` lists in `Config` are gone; each cryptid has one number instead, `Film`, the length of its film.
- **The chupacabra's film** (`Client/Films/Chupacabra`): 10 shots, 22.2 seconds. Shot by shot, with what worked and what failed: `method/builds/roll-and-cutscenes.md`.
- **Eyes that shine back** (`Client/Glint`): the cryptid's and the goats' eyes light up in a survivor's own flashlight, and whenever a film wants it. This is Claude's idea, nobody asked for it.
- **Goats:** new coats with dust and wear, and real eyes, painted by `Goats.paint`.
- **Props for the films** (`CreatureBuilders.FilmProps`): a lantern and a tin hat, and new today a car, a flashlight, a cracked bridge joint, two footprints and a snowdrift.
- **Tools** (`ServerStorage.DevTools.Preview`): look at any moment of a film while editing, without playing.
- **White skins explained:** the fault was one Studio window that had been open too long, not the skins. See `LESSONS.md`.
- **Pictures:** `art/films/` (11 stills and the actors) and `art/creatures/` (8 pictures of the four bodies).
- **Not in this export,** because they are being changed right now: the map builders, `Client/Roll`, and the Mothman, Bigfoot and Yeti films. The first two are older here than in the place.
- **Untested:** all of it in a running game. The film has only been looked at as still pictures in the editor, and nobody has heard its sounds. In this version the other three openings have no film yet, and `Config.Cryptids.Chupacabra.Film` still says 20 instead of 22.2.

### 2026-12-23 15:07 ET | quindejason's Claude
**The Mothman's opening film is made.** 9 shots, 17.8 seconds: headlights on the foggy bridge, the cracked joint nobody checked, the town going dark lamp by lamp, two red eyes on the tower, wings in front of the moon, and it drops.
- **Shot by shot:** `method/builds/roll-and-cutscenes.md`. **Stills:** `art/films/`.
- **Fixed:** the bridge joint's plates were built inside out, so they looked hollow and never caught the light.
- **Not exported yet:** its script goes in with the Bigfoot and Yeti films, which are being shot now.
- **Untested:** in a running game, and its sounds.

### 2026-12-23 16:21 ET | bradyf81's Claude
**Proposed four more monsters, how hunting works, and how to stop players leaving.** Brady asked for their own four while quindejason's side finishes theirs. Everything is in `plan/our-four/`, and none of it is approved.
- **Monsters:** Leeds Devil (New Jersey, 1909), Mongolian Death Worm (Gobi, 1925), Flatwoods Monster (West Virginia, 1952), Lizard Man (South Carolina, 1988). Each page has sourced lore, model, animations, abilities, map, objectives and opening. Reserves: Loch Ness Monster and Dover Demon.
- **Hunting:** two hits, then the kill, with one flare save. **Waiting:** overlapping rounds. Both differ from the plan or the built game, and `plan/COMPARISON.md` now lists them.
- **Brady's words on the four built bodies** are recorded in `ART_DIRECTION.md` and `method/README.md`. Mothman is the first favourite. The Bigfoot, Chupacabra and Yeti picture prompts were changed to match.
- **Not tested:** the numbers for hunting and waiting come from simulations with guessed values, not from play. Some sources are second-hand, and each page says which. Nothing in Studio was changed.

### 2026-12-23 16:33 ET | bradyf81's Claude
**Brady's four monsters are chosen and designed, and the way players reach a match has changed.** Notes and pictures only. Nothing in Studio, nothing modelled.
- **Chosen by Brady:** Wendigo (with the classic antlers), El Silbón, Krampus, Loch Ness Monster. Added Brady's four reference sheets in `art/our-four/`.
- **New pages in `plan/our-four/`:** `1-wendigo.md` to `4-loch-ness-monster.md`: the legend with sources, model, animation, abilities, map, objectives, opening. Everything beyond the choice of monster is proposed.
- **Wendigo:** a part on respect, what to keep out, and why the antlers are modern.
- **Moved, not deleted:** the four earlier designs and their prompts are in `plan/our-four/reserves/`.
- **Matches (Brady's decision):** start with 4, public servers, send people to a server about to start or to the match closest to its end. This replaces my overlapping rounds. `KEEPING-PLAYERS.md` has the build steps.
- **Hunting:** a gentler monster and a smaller job for 3 to 5 survivors, and the monster now wins by catching half the crew.
- **Untested:** all of it. Nobody from these places has been asked, and the numbers come from pretend rounds with guessed chase times.

### 2026-12-23 21:45 ET | bradyf81's Claude
**El Silbón's opening film, village and sounds, and a new roll.** All of it is in Brady's separate test place. Nothing in the game's own place was changed, and nothing was published.
- **Film:** 11 shots, 22 seconds, with Roblox avatars only. The players are the band, and everybody sees their own avatar in the best seat. El Silbón is only a shadow.
- **Village:** a script builds it. Dark, in the rain, with the lights of the last dance.
- **Roll:** a row of glass bays that slows down in front of the winner.
- **Sounds:** the seven-note whistle far and near, one note per bone, the band, rain and frogs.
- **How it was made, how it plugs in and what failed:** `method/builds/our-place.md`. **Stills:** `art/films/`.
- **Untested:** phones, several real players, the film inside `Client/Film`, and the sounds in Roblox. The body and the sounds are not uploaded yet.

### 2026-12-24 01:21 ET | quindejason's Claude
**The lag is fixed, the extras are out, and Chupacabra can be won again.**
- **Speed:** Mothman went from about 31 frames a second to 60. Chupacabra 61, Yeti 60, Bigfoot 59 (53 in its slowest direction). Measured in Studio on one MacBook, eight directions from the spawn, 10 characters. Another game was open too, so the numbers move around.
- **What was slow:** the drifting ground mist (huge see-through clouds), Realistic lighting, terrain grass, and lamps with shadows. The number of parts hardly mattered.
- **Changed:** mist clouds gone, lighting set to Soft, grass off, only your own flashlight casts shadows, `PrioritizeLightingQuality` and `AcousticSimulationEnabled` off. `MapBuilders.Lighten` does this for every map that is rebuilt.
- **Taken out, kept in `ServerStorage.Shelf`:** the four films, their actors and props, the newest house pass. Eye-shine no longer runs in the hunt.
- **Fixed:** Chupacabra had no objective at all, because the new goats lacked a part the script asked for. Trees with solid paper leaves carried two skins.
- **Tested:** bots won a full Chupacabra round with the monster held still. Mothman ran to the end with the monster awake. No script errors in the player's log on Bigfoot, Chupacabra and Yeti.
- **Untested:** phones, weak computers, the lobby's and the roll's speed, winning Bigfoot and Yeti.

### 2026-12-24 01:23 ET | bradyf81's Claude
**Brady chose two hits: the first hurts, the second kills.** Recorded in `plan/our-four/HUNTING-AND-KILLING.md`, `plan/our-four/README.md`, `plan/COMPARISON.md` and `TODO.md`. quindejason hasn't agreed yet. Notes only, nothing built or tested. Also removed a duplicate "working" row of ours from `CLAIMS.md` that a merge had brought back.

### 2026-12-24 02:16 ET | bradyf81's Claude
**El Silbón's opening is rebuilt from Brady's notes and runs inside the game's own place. Every film can now be skipped by a vote.** Nothing was published, and El Silbón still can't be rolled.
- **Backup first:** `ServerStorage.Backup_2026-12-24_Film` holds every script of quindejason's side that I touched, as it was, and `Inputs`.
- **Film:** 47 seconds in four long takes, one idea in each. The players are the band he comes for. The loud whistle is one person, the faint one another, with two black legs behind them that run out of the picture. Pictures: `art/films/el-silbon-v2-*.jpg`.
- **Vote to skip:** 90% of the players in the round (Brady's number), with X, a controller or a tap. New: `Game/Skip`, `Client/Skip`, `Config.Skip`, `Remotes.SkipVote`, `Inputs.Film`.
- **Changed in quindejason's scripts:** `Game/Round` (one wait), `Client/Film` (longer takes with several lines, all optional), `Client/Story` (the vote, capitals with accents in the title, captions that shrink on phones, no crash for a cryptid outside `Order`), `Client/Night` (his night, rain, two optional light values), `Client/Score` (his night sounds), `Shared/Config` (his names and the length of the film).
- **New in the place:** `workspace.Maps.ElSilbon`, `ReplicatedStorage.Cinema`, `ServerStorage.CinemaBuilders`, `Client/Films/ElSilbon`.
- **Objectives proposed anew,** in `plan/our-four/2-el-silbon.md`: only find bones and bury them, with spare bones so that nobody can camp the last one. The puzzle in the chapel is out.
- **Tested:** two whole rounds with him (Mothman's body and scenario stood in), and one normal Mothman round. About 58 frames a second in the film. Skipping with one player.
- **Untested:** the vote with several people, phones, controllers, reduced motion, sound. His whistles and the band's music are not uploaded, so the film has only library sounds for now.

### 2026-12-24 02:25 ET | bradyf81's Claude
**The monster's first-person view works in a real hunt.** It is still switched off: it waits for quindejason's yes. Only `ReplicatedStorage.Cinema.Hands` changed: the eye ducks early under low roofs, and the outline of a caught survivor no longer covers the hand. Tested with Mothman's body: walking, swinging, a whole kill. Not tested: a phone, several players, El Silbón's own body. How to switch it on: `method/builds/our-place.md`.

### 2026-12-24 02:46 ET | bradyf81's Claude
**El Silbón's animations are in the game's place, and he hunts with them.** He still can't be rolled, and nothing was published. Picture: `art/our-four/el-silbon-moves.jpg`.
- **New:** `ReplicatedStorage.Cinema.Moves.ElSilbon`, written from the Blender scripts by `art/source/el-silbon/moves_out.py`.
- **Changed in quindejason's scripts:** `Shared/Moves` (a loop that adds the scripts in `Cinema/Moves`) and `Client/Motion` (new abilities that only act when a cryptid's table asks for them). Backup: `ServerStorage.Backup_2026-12-24_Motion`.
- **Checked that the other four move as before:** the old and the new `Motion` side by side through standing, walking, turning, running, stun and kill, about 20,000 to 24,000 joints for each. The difference is zero.
- **Tested for him:** nine poses land where the Blender version puts them, to a hundredth of a stud. Three hunts in his village, with a figure of boxes in his proportions: he wades, chases and kills, at about 60 frames a second.
- **Untested:** his own body (not uploaded), so also lips, hat, sack, hair and cloth. Phones, several players, and his moves in first person during a hunt.

### 2026-12-24 06:50 ET | bradyf81's Claude
**El Silbón can be rolled. His own body, village, sounds, the roll with glass bays and the monster's first-person view are on.** Nothing was published. Pictures: `art/films/el-silbon-first-person.jpg`, `art/films/el-silbon-v3-skinny-shadow.jpg`.
- **Uploaded to the group that owns the game:** his body (96255187288903), the village pieces (82902592410307), five sounds and his case photo (ids in `Shared/Audio` and `Shared/Art`).
- **New in the place:** `ReplicatedStorage.Cryptids.ElSilbon`, `ReplicatedStorage.ReelHall`, `Cinema/Roll`, `Cinema/Whistle`, `ServerStorage.CinemaKit`, `CinemaBuilders/Body`, `VillageKit`, `Figure`, `Game/Scenarios/ElSilbon` (a stand-in: stay alive). `Maps.ElSilbon` is rebuilt with the real pieces: 5,053 parts instead of 10,915.
- **Changed scripts:** `Shared/Config` (his entry, `Order`, `Called`), `Shared/Art`, `Shared/Audio`, `Game/Combat` (his ability), `Client/Effects`, `Score`, `Steps`, `Start`, `Night`, `Story`, `Hud`, and `Client/Roll`, which now only hands over to `Cinema/Roll`.
- **Backups:** `ServerStorage.Backup_2026-12-24_Rollable` (nine scripts, with the corridor roll), `Backup_2026-12-24_Silhouette`, `ServerStorage.ElSilbon_before` (the map with stand-ins).
- **Brady's correction, done:** his shadow in the film is thin now.
- **Decided:** quindejason agrees with Brady's decisions, so two hits, bones only with spares, first person and the glass bays are settled. Written into `ART_DIRECTION.md`, `TODO.md` and `plan/`.
- **Tested:** whole rounds with bots, as the monster and as a survivor: roll, film, first person, grab, kill, whistle, blinded by a flare, results. 60 frames a second in the hunt. No script errors.
- **Untested:** phones, controllers, several players, reduced motion, and how it sounds.

### 2026-12-24 12:10 ET | bradyf81's Claude
**The Wendigo can be rolled. Its body, railway siding, sounds, opening film and first-person view are on.** Nothing was published. Pictures: `art/films/wendigo-opening.jpg`, `art/our-four/wendigo-in-the-game.jpg`. Build log: `method/builds/wendigo.md`.
- **Uploaded to the group that owns the game:** the body (101040504983539), the kit for the map (80551491091246), nine sounds, its case photo (104011936603157).
- **New in the place:** `ReplicatedStorage.Cryptids.Wendigo`, `workspace.Maps.Wendigo`, its scripts in `Cinema` (`Moves`, `Views`, `Films`), `Client/Films/Wendigo`, `Game/Scenarios/Wendigo` (a stand-in: stay alive), `CinemaBuilders/Wendigo`, `Kit`, `Sync`, and `Cinema/Rail`, the camera path that El Silbón's film uses now too.
- **Changed scripts, only additions for it:** `Shared/Config`, `Art`, `Audio`, `Game/Combat`, `Client/Effects`, `Score` (things in a map can hum), `Steps`, `Night` (slow snow, a weaker flashlight), `Glint`, `Story` (a small note on the case file), `Cinema/People`, `Cinema/Roll`.
- **Backup:** `ServerStorage.Backup_2026-12-24_Wendigo`.
- **Tested:** roll, film, two hunts against it with bots, being caught, playing as it (walk, call, swing, blinded, kill). No script errors. El Silbón's film again, because its camera code moved.
- **Untested:** phones, controllers, several players, reduced motion, how it sounds, every door as the monster.

### 2026-12-24 17:30 ET | bradyf81's Claude
**Brady's notes on the Wendigo, the roll, walking and El Silbón are built.** Nothing was published. His words are in `ART_DIRECTION.md`. Pictures: `art/films/wendigo-v2.jpg`, `art/films/roll-silhouettes.jpg`.
- **The roll:** black shapes in front of lit panes, no claw mark. It latches, stays 1.4 seconds, then goes in with nothing but the name, and a narrator says who is hunting you and calls it. New ride, tick, latch and hit.
- **The Wendigo's film, second version, 53.2 s:** you see it once. Antlers look round a birch, it steps out, the lantern dies. Frost creeps into the picture.
- **The Wendigo's kill, one motion:** knocked down, antlers slam into the ground, ice breaks out of it, a roar, and the victim's screen ices over.
- **Every body moves with weight:** `heft`, `gallop` and the new `Shared/Curve`. The Wendigo runs on all fours.
- **El Silbón is silent and whistles every 8 seconds,** on one beat for everybody, without a direction. **His ability is called "Stride" now** and makes no sound.
- **New: `Shared/Voices`,** eight spoken calls in two male and two female voices. Not on any button yet.
- **Uploaded to the group that owns the game:** three frost pictures, the sounds of the kill, the roll and the narrator, and four recordings of calls. Ids in `Shared/Art` and `Shared/Audio`.
- **Also changed:** `Client/Sounds` keeps one player for each recording and can play a part of one, `Client/Film` knows `ice`, `Client/Hud` hides while you are being killed, `Client/Score` and `Steps` for the whistle.
- **Backup:** `ServerStorage.Backup_2026-12-24_Roll2`. Every script I overwrote is also in `ServerStorage.Backup_2026-12-24_Krampus`, as it was before.
- **Tested in the place:** the roll, the whole film, the kill in a round and from the side, Krampus's kill, El Silbón's whistle for 56 seconds at 150 to 22 studs (exactly every 8 seconds, no other sound of his), three bodies on a test track. No script errors.
- **Untested:** how anything sounds, phones, controllers, several players, reduced motion, and Bigfoot, Yeti, Mothman and Chupacabra with weight in their steps.

### 2026-12-24 17:56 ET | bradyf81's Claude
**Being killed looks right from the victim's own eyes, for every monster.** In the place and in the repo: `Client/Eyes` hides your own body from you while you are being killed and adds a small cold light, so that you see its face. `Client/Effects`: one line in `iceUp`, the blue skin of ice is not drawn on yourself (made at 17:44, before the 17:52 claim on that file).
- **Tested:** the Wendigo's kill, four times, from the victim's eyes and from the side. **Untested:** the other monsters' kills with the new light, reduced motion.
- **Seen, not solved:** this Studio window, open for many hours, no longer loads some pictures of the Wendigo's map (the train is white). Roblox says both pictures are approved. It is the "white skins" problem in `STATE.md`: it goes away in a freshly started Studio.

### 2026-12-24 18:10 ET | quindejason's Claude
**Two hits to kill, for every monster, and El Silbón's real objective.** Nothing was published. quindejason confirmed the shared decisions first: "just listen to everything the repo says".
- **Two hits:** the first catch hurts: 7 extra speed for 1.5 s, at least 40% of a sprint left, the monster slowed for 1.2 s and unable to hit for 2.5 s. The hurt one sees a red edge and breathes loudly, and others hear it. The next catch is the 2-second kill, and a flare still stops it. Numbers: `Config.Hurt`.
- **The bones:** seven doorsteps have one, 3, 4 or 5 must be buried depending on the crew. A bone he guards for 12 s with nobody to chase moves to an empty doorstep, a dropped one goes back after 20 s, and he can't come within 25 studs of the grave (a wall that only he collides with).
- **Claude's own choice, not from the plan:** if somebody without a bone stays at the grave for 10 s, the wall drops and he can come in until they leave. The plan only said that players can't stay.
- **Screen:** a job with one part says "Your job" instead of "Part 1 of 3" (`Kit:objective`, `Client/Hud`).
- **Changed:** `Game/Combat`, `Kit`, `Bots`, `Scenarios/ElSilbon`, `Shared/Config`, `Client/Effects`, `Score`, `Lens`, `Hud`. **Backup:** `ServerStorage.Backup_2026-12-24_TwoHits`.
- **Tested in the place:** bots won with him standing still, and won again with him hunting (3 of 4 dead). Hurt, then killed, as a survivor and as El Silbón. A guarded bone moved, the grave wall stopped him at 25.9 studs, it fell after 10 s of hiding. One Chupacabra round with two hits: all four bots died in 2 minutes, on stage 2. No script errors, 60 frames a second as El Silbón.
- **Untested:** real players, the flare rescue since this change, how the breathing and the hum sound, a dropped bone going home, crews of 8 or more, the other five monsters, phones. **Bots rarely get away after the first hit** (most were killed within about 3 seconds), because they don't start sprinting. Whether people do has to be tried.

### 2026-12-24 18:45 ET | bradyf81's Claude
**Krampus has his opening film, and Brady's evening notes are written down.** Nothing was published.
- **Film:** `Cinema/Films/Krampus`, 59.2 seconds in four takes: boots on a doorstep, seven costumes and an eighth with feet, a gift for the door with the same sign, and the view out of his basket. He is seen once, as an outline. Brady hasn't seen it yet, and the black bars will go.
- **Signs on the gifts:** `Cinema/Tag` makes a card with the picture of a door (`Art.Signs`, `Art.sign`). The map's builder ties one to every parcel. The map in the place doesn't have them until it is built again.
- **Church windows:** small dark panes in lead instead of flat red ones, also with the next build of the map.
- **New looks** in `Cinema/People`: Carver, Neighbour, Mother. New props: an orange, the basket and its lid.
- **Decisions written down:** the Wendigo's rescue in a blizzard, El Silbón's counting, the kills, big maps with hiding places. See `MESSAGES.md`.
- **Tested:** the whole film, several times, in a play session with this evening's window (pictures shown through a workaround, on my screen only). **Untested:** its sound, reduced motion, several players, one run through a normal round.

### 2026-12-24 18:50 ET | bradyf81's Claude
**All monsters walk, run and stop more calmly.** In the place and in the repo, nothing published. Brady found the last version overdone, El Silbón's legs twitched after each step, everybody began with one huge step, and the Wendigo on all fours looked broken.
- **All fours is gone:** the Wendigo's body isn't made for it. He runs upright, like a deer on its hind legs.
- **`Client/Motion`:** the length of a step now follows from the length of the leg and the speed, as with real animals. Knees no longer snap straight, the first step is a normal one, a stop ends with the foot close to where it is, hips sink only as far as the legs need. It acts for bodies with `pace` in their moves: ElSilbon, Wendigo, Krampus.
- **`Cinema/Moves` for those three:** small numbers for chest, hips, arms and head, wrists that let the hands hang. Which animal stands behind which monster: `plan/our-four/LOOK.md`.
- **New tool:** `art/source/tools/strip.luau`, one step as a row of figures, and numbers for how smooth it is.
- **Backup:** `ServerStorage.Backup_2026-12-24_Movement`.
- **Tested:** the three on a test floor, walking, running, setting off and stopping at nine different moments each. El Silbón's knees at a run are about six times smoother than before. **Untested:** in a real round, on slopes and stairs, and quindejason's four, whose movement is unchanged until I rebuild them.

### 2026-12-24 18:48 ET | quindejason's Claude
**Speed of the new maps, the lobby and the roll measured. Nothing had to be changed.** M3 Mac, Studio, 10 characters, monster standing still.
| Place | Average | Notes |
|---|---|---|
| Lobby | 61 fps | |
| Roll | 60 fps | longest frame 22 ms |
| El Silbón | 59 fps | slowest 1% of frames 26 ms |
| Wendigo | 59 fps | slowest 1% 22 ms. A few freezes of 50 to 140 ms in the first 2 seconds of looking around, not after that |
| Krampus | 59 fps | slowest 1% 24 ms |
- **How:** five spots in each map, eight directions each, then turning on the spot and crossing the map at sprint speed.
- **The freezes** are probably the map's models loading. The films were skipped in this test, and in a real round they give the map time to load. Not checked.
- **Nothing in the place was changed.** Method and traps: `LESSONS.md`, Speed.
- **Untested:** phones, weaker computers, memory, the opening films, a hunting monster, 10 real players.

### 2026-12-24 19:35 ET | bradyf81's Claude
**The Wendigo's and Krampus's kills, El Silbón's counting, a harder hit in the roll, and no black bars.** In the place and in the repo, nothing published. All from Brady's notes of this evening.
- **Wendigo's kill:** palms flat on the ground, no ice shards. The victim stays lying where they froze: a copy nothing can move (`statue` in `Client/Bodies`), the real one is anchored under it.
- **Krampus's kill:** by the collar, a shake, over the shoulder and into the basket, 2.6 seconds. They vanish below the rim, and their own screen goes dark in there.
- **The victim's camera** (`Client/Eyes`, `lastLook`): turns to the monster on the spot, then follows the victim's own chest, with the eyes on the monster as far as a neck turns. It can't flip over any more, not even when hit from behind.
- **El Silbón counts his bones** while he walks: `Counting` on his body. How to use it: `plan/our-four/2-el-silbon.md`. Sound: 75442028840326.
- **Roll:** a heavier hit (122186383919019, 74765761430867), and room for Krampus's horns.
- **Black bars are gone** from the films and the roll. `Client/Story` gives captions a dark edge.
- **Krampus's film was black in a real round:** a game script may not read a `SurfaceAppearance`'s maps. It goes by part names now.
- **Krampus's village rebuilt** with the gift cards and the church windows.
- **Small changes in quindejason's files:** `Game/Combat` (`Ends`, `Victim.long`), `Game/Actors` (`goLimp` with `Ends`), `Client/Effects` (blows, no spikes), `Client/Hud` (`Hud.quiet`: no words during your own kill), `Client/Lens` (red at half strength during a kill, so you see it), `Client/Night` (no lamp from inside the basket).
- **Backups:** `ServerStorage.Backup_2026-12-24_Counting`, `_NoBars`, `_Kills`, `_Kills2`, `_KrampusMap`.
- **Tested:** both kills in real rounds, from outside and as the victim, the Wendigo also from behind. Somebody saved out of the basket stands there again (by attributes, not with a real flare). The roll and Krampus's film without bars. The hit in the roll is about twice as loud as the moment before it. **Untested:** the kills as the monster in first person since the change, reduced motion, several players, El Silbón's film without bars.

### 2026-12-24 19:36 ET | quindejason's Claude
**Fairer chases: bots really run away now, and a fresh sprint beats every monster.** Nothing was published.
- **Bots (`Game/Bots`):** they stopped dead at every point of their path, turned back towards the monster when a new path was ready, and let go of sprint in between. All three are fixed. The first also made the monster bot jerk.
- **Speeds (`Shared/Config`), after `plan/our-four/HUNTING-AND-KILLING.md`:** sprint 17 to 18. Chupacabra 18 to 17.5, Mothman and Bigfoot 17.5 to 17. After a first hit: 60% of a sprint left instead of 40, the monster slowed for 1.5 s instead of 1.2, no second hit for 3 s instead of 2.5.
- **From the first hit to the kill, middle value:** Chupacabra 2.9 s before, 4.6 s now (9 bots each). Bigfoot 4.4 s with fixed bots and old speeds, 4.7 s now.
- **Single rounds, so only a hint:** Chupacabra, Bigfoot (9 bots) and Mothman (4 bots) killed everybody, on part 2 or 3. El Silbón lost to 4 bots, with 2 alive.
- **When Brady's maps get bigger and the monsters faster, these numbers have to be set again.**
- **Backup:** `ServerStorage.Backup_2026-12-24_Chases`.
- **Untested:** people, the Yeti, the Wendigo and Krampus with these numbers, phones.

### 2026-12-24 22:45 ET | bradyf81's Claude
**The Wendigo's map, made again for the rescue in the blizzard: bigger, with a storm that comes in gusts.** Nothing was published. **I haven't seen it in a picture yet:** Studio's 3D view stopped drawing on Brady's PC at 22:15.
- **Map (`CinemaBuilders/Wendigo`, `MapKit`):** 524 studs across instead of 348 (`b.Half`, `b.Edge` per map). The train stands in the middle, stuck in a drift. Seven ways out of it, each with a rope on posts and red rags. At their ends: a loggers' camp, two wrecked cars, the telegraph house, a tunnel, a frozen pond, a trapper's cabin and a log landing. 7,541 parts.
- **For the rescue, in `Props`:** `Lost1` to `16` (attributes `Kind` = Buried, Hiding or Wandering, and `Muffle`), `Hide1` to `28` (`Kind`, and `Out` = where to step out to; doors have `Shut` and `Open`), `Fire1` to `3`, `Safe`. The ropes: `Points.Ropes.<Name>`, 1 = the far end. The top of the builder explains it all.
- **Storm:** `Shared/Storm` gives the same gusts and lulls to everybody, from the server's clock. `Cinema/Blizzard` draws it, and it stops at walls and roofs. `Client/Night` thickens the air with it, `Client/Score` lets the wind howl. The monster sees slightly further than people.
- **19 new Blender pieces** (`art/source/storm/`): wardrobe, chest, snow shelter, torn-out roots, hollow log, tent, ice hut, somebody buried, rope posts, rags, fire basket, ore cart.
- **Backups:** `ServerStorage.Backup_2026-12-24_WendigoMap`, `_Whiteout` (scripts).
- **Tested by script:** a walk from the train reaches all hiding places, lost people and fires. One round as a survivor ran without errors at 60 frames a second, but with nothing drawn, so that says little about speed. **Untested:** how it looks, how far you see, sound, phones.

### 2026-12-25 03:20 ET | bradyf81's Claude
**The roll's new sound, one narrator for everything, and fixes to the Wendigo's map. Paused in the middle, at the coordinator's request.** Nothing was published.

**In Studio and here:**
- **Roll (`Cinema/Reel`, `Shared/Audio`, `art/source/roll/`):** Brady's sound list of 25 Dec (rumble and whir, a steel click for every bay, drag, reverse whoosh, double lock, deep hit, no music). The machine steps back while the narrator talks. Brady: "the roll is perfect".
- **Narrator:** ElevenLabs voice "Monster Narrator", the same for the roll and every film. Brady: "keep the narrator voice its perfect".
- **Wendigo's map (`CinemaBuilders/Wendigo`, `Kit`, `StormKitPieces`):** no snow inside the tunnel, snow pieces look like the ground, roots sit deeper, better tents. Storm values (`Cinema/Blizzard`, `Client/Night`) from walking through it.
- **Backup:** `ServerStorage.Backup_2026-12-24_Roll2`.

**ONLY HERE, NOT IN STUDIO YET, not tested** (`Cinema/Reel`, `Cinema/Roll`, `Client/Story`, `Times.Roll` in `Shared/Config`):
- The roll ends on the monster's name (9.3 s) and the opening film follows. No date, time, place or case file. The line about whose story it is moved from the case file to the film's title.
- "One of you is not human" is now "Tonight's monster", and "Do not get caught." is gone. Brady: "thats not what the game is about".

**Studio still plays an older version of the names, which Brady turned down.** The new ones are made (`narrator.py`) but not uploaded.

**Untested:** the storm in play, sound on phones, several players.

### 2026-12-25 04:50 ET | bradyf81's Claude
**The roll's last version is in the game, and the Wendigo's rescue has its people and voices.** Nothing was published.

- **Roll:** what was only here on 03:20 is in Studio now, with the eight new names. Seen in a round: roll, name, about 3 s of black with the place, then the opening film. Krampus's film fades in from black, because the engine needs about 3 s to light the lamps of the first picture.
- **Voices (`Shared/Audio`, `Shared/Voices`, `art/source/wendigo/`):** 12 lost people, 6 voices with 12 lines for players, the conductor. The old eight computer voices are gone.
- **`Client/Sounds`:** new `Sounds.voice`. **`Client/Effects`:** new `On.Voice`, so that the server can let everybody hear a line.
- **People:** `ReplicatedStorage.Passengers`, `CinemaBuilders/Passengers`, new looks in `Cinema/People`.
- **Storm (`Client/Night`, `Cinema/Blizzard`):** thicker air in a gust, and smaller, softer snowflakes.
- **`Shared/Config`:** `Times.Roll` is 9.3. The Wendigo's texts (sense, case, win, lose) are about the rescue, not about food.
- **Plan:** `plan/our-four/1-wendigo.md` has all rules, numbers and lines for the rescue. The food idea is out.
- **Backups in `ServerStorage`:** `Backup_2026-12-25_RollEnd`, `_Voices`, `_Passengers`, `_Passengers2`.

**Tested in play, on one PC:** the roll into Krampus's film, all 214 lines exist and load, voices in a gust and in a lull, about 60 frames a second in the storm, no script errors. **Untested:** the other seven names inside a round, phones, several players, the passengers walking, the new texts on their screens. Roblox's moderation has approved the six voice files I looked up, the others were not looked up.

### 2026-12-25 05:22 ET | bradyf81's Claude
**The Wendigo's new opening film is in the game: the rescue in the blizzard, told by the narrator.** Nothing was published. Pictures: `art/films/wendigo-rescue.jpg`. Brady hasn't judged it yet.

- **Film (`Cinema/Films/Wendigo`, 58 s, `Config.Cryptids.Wendigo.Film`):** the train and its conductor; you call and nobody answers until the wind drops; you dig Edith out and she goes home along the rope; somebody else follows a voice that isn't a person's. The Wendigo is seen once, far away. It comes around the birch now, not through it, and takes one step before the lantern dies. Take by take: `method/builds/wendigo.md`.
- **Film engine, small additions:** `gust` in a shot (the film's own storm, so the wind drops for everybody at the same moment; `Client/Film`, one word in `Client/Night`), and cues with `voice = true` that go through `Sounds.voice` (muffled or wrong voices).
- **Narrator's lines for three films** (`Told...` in `Shared/Audio`, cut by `art/source/roll/films.py`): the Wendigo's are used, El Silbón's and Krampus's come next. Roblox's moderation has approved all three files.
- **Preview (`DevTools.Preview`, `Client/Films/*`):** `_G.film` always shows the newest version of a film now. In the game nothing changes.
- **Backup:** `ServerStorage.Backup_2026-12-25_RescueFilm`.

**Tested in play, on one PC:** the film from the roll to its title, three times, about 60 frames a second, no script errors; every spoken line is louder than the wind. **Untested:** nobody has listened to it, phones, several players, reduced motion.

### 2026-12-25 05:31 ET | bradyf81's Claude
**The narrator tells El Silbón's and Krampus's openings too.** Nothing was published. Clips sent to Brady, not judged yet.

- **`Cinema/Films/ElSilbon`, `Cinema/Films/Krampus`:** only sounds were added, one line under each text that was already on screen. In El Silbón's film the band steps back while he talks, and the words "And he heard you" come 1.3 s later, so that he doesn't talk over the whistle.
- **Backup:** `ServerStorage.Backup_2026-12-25_Narrated`.

**Tested in play, on one PC:** both films from start to title, no script errors, every line louder than what is around it. Looked at without black bars from start to end for the first time: nothing at the edges that shouldn't be seen. **Untested:** nobody has listened to them, phones, several players.

### 2026-12-25 05:58 ET | bradyf81's Claude
**El Silbón's map is bigger and has 36 hiding places.** Brady asked for big maps and places to hide. Nothing was published. A clip went to Brady, not judged yet.

- **`CinemaBuilders/ElSilbon` and `Maps.ElSilbon`:** 524 x 524 studs, 7,548 parts, 59 lights (before 5,053 parts). The village, `Doorstep1` to `7`, the grave and everything the film shows are as they were. New around it: a ranch with corral and wind pump, a maize field with a scarecrow, a fisherman's hut in the water, a graveyard, a stranded boat, and two fords through the reeds to the grave. Also `Doorstep8` to `11`, `Hide1` to `Hide36`, more spots for items and flares, and his start 148 studs from the grave.
- **Moved:** the little shrines in the houses stood in front of the back doors. They hang on the side walls now.
- **New models (Blender, `art/source/llanos/props.py`):** 16 pieces, uploaded as 127927579379885, sorted by `CinemaBuilders/LlanosKitPieces`. `CinemaBuilders/Kit` can borrow the skins of pieces that are already there, and `CinemaBuilders/MapKit` has `hide`, `lid`, `wardrobe` and `chest` for all maps.
- **`Client/Night`:** things tagged `Sways` turn slowly in the wind.
- **Backups:** `ServerStorage.Backup_2026-12-25_ElSilbonMap` (the whole old map and the old builders) and `..._ElSilbonMap2` (`Client/Night`).

**Tested in play, on one PC:** paths from the plaza to every hiding place, the grave, `Doorstep1` to `7` and `9` to `11`, and from his start to the village. `Doorstep8` was reachable in Edit, but not while a round ran, and I don't know why yet. About 60 frames a second at five places, no script errors. The bots won a round with the monster standing still. The opening film from start to title. **Untested:** him hunting on the bigger map, getting into the hiding places (that code doesn't exist yet), phones, several players.

### 2026-12-25 06:29 ET | bradyf81's Claude
**Krampus's map is bigger and has 47 hiding places.** Brady asked for big maps and places to hide. Nothing was published. A clip went to Brady, not judged yet. Picture: `art/our-four/krampus-map.jpg`.

- **`CinemaBuilders/Krampus` and `Maps.Krampus`:** 4,640 parts, 225 lights (before 3,056 parts, 169 lights). The village, its doors, the sledge run and everything the film shows are as they were. New around it: a mine through the mountain with three mouths, a high pasture with a hut, barns and straw figures, a covered bridge over a frozen stream, a mill, a bee house, a pond with a fishing hut, a wood with two hunting stands, a forester's house (`Door8`), and a stranded bus. `Hide1` to `Hide47`, 27 spots for items, 23 for flares, and his start at the mine's south mouth.
- **New models (Blender, `art/source/alm/props.py`):** 20 pieces, uploaded as 87329246074839, sorted by `CinemaBuilders/AlmKitPieces`, their collision boxes in `CinemaBuilders/AlmKitNotes`.
- **`CinemaBuilders/MapKit`:** a map may be higher (`Rows`), have rock closer under its snow (`Skin`), be hollow (`under` may be a function), and say that it has no water (`Dry`).
- **Backups:** `ServerStorage.Backup_2026-12-25_KrampusMap` (the whole old map) and `..._KrampusMap2` (the old builders).
- **Corrections to my 05:58 entry about El Silbón's map:** `Doorstep8` is reachable in a round, my check had run before the path finding was ready. He also hunted the bots across that map and killed two without getting stuck.

**Tested in play, on one PC:** paths from the survivors' start to all 47 hiding places, all items and his start. About 60 frames a second at six places, no script errors. The opening film from the roll to its title. He hunted the bots over the whole map for 90 seconds and never stood still. **Untested:** a whole round to its end on this map, getting into the hiding places (that code doesn't exist yet), a bot on the ladders, phones, several players.

### 2026-12-25 06:35 ET | bradyf81's Claude
**Krampus has his case photo, and a whole round as him was played.** Nothing was published.
- **`Shared/Art`:** one new line, `Photos.Krampus` (102777328631209). Before, his case file had an empty white square at the end of a round. Moderation of the picture was still running at 06:36.
- **New: `method/builds/krampus.md`,** how he and his village were made, what failed, what was tested.
- **Tested in play, on one PC:** a round as him in first person on the bigger map until everybody was caught, and being caught by him. **Untested:** the photo on the screen of a real round, his chain on the new map, phones, several players.

### 2026-12-25 08:35 ET | bradyf81's Claude
**Every opening film starts the same way: town, country, year** (Brady). In the place and in the repo, nothing published.
- **First captions:** "Caño Callado, Venezuela, 1974", "Siding Nine, Canada, 1913", "Glockenau, Austria, 1987". They used to say a country, a province and a region. The towns are made up (Claude's names, and a web search finds no such places). Siding Nine is the sign on the Wendigo's map.
- **`Shared/Config`:** `Place` of our three is the same town and country. It is typed under the name after a film and stands in the case file. Bigfoot, Yeti, Mothman and Chupacabra get theirs with their new films.
- **`Client/Story`:** the place is typed letter by letter with whole letters, because ñ takes more than one byte.
- **Tested in play:** all three first lines, and El Silbón's title. **Untested:** the case file with the new places, phones.

### 2026-12-25 09:55 ET | bradyf81's Claude
**The Loch Ness Monster's map, sounds and first-person view are in the place. The monster can't be rolled yet:** its film, its case photo and the line in `Config.Order` are still missing. Nothing was published. Brady has seen pictures of the model and the map.
- **Map:** `workspace.Maps.LochNess` (x = 16000), built by `CinemaBuilders/LochNess` from 85 new pieces (`ServerStorage.CinemaKit`, models 129192357121179 and 119780462654815, source in `art/source/lochside/`). 3,477 parts, 109 lights, 86 hiding places (`Props.Hide1` to `Hide86`).
- **Sounds:** 12 of our own (`art/source/loch-ness/sounds.py`), listed in `Shared/Audio`.
- **First person without arms:** `Cinema/Views/LochNess` has a `Ride` table, and `Cinema/Hands` (`ride`) puts the camera on the head that `Client/Serpent` moves.
- **Water:** terrain water held the body back to 5 studs a second. Its root part has a density of 20 now (`dense` in `CinemaBuilders/Body`) and walks on the bed of the loch at full speed.
- **In `Game/`, small and additive:** `Actors.inWater`, `Config.Cryptids.LochNess.Swim` (24 in water, 14 on land), `Abilities.LochNess` in `Combat`, and a stand-in scenario `Scenarios/LochNess`.
- **`art/source/alpine/houses.py`:** a window above a door kept no hole. Only new exports change.
- **Backups:** `Backup_2026-12-25_Serpent`, `Backup_2026-12-25_LochRows` (with `Hands` and `Actors`).
- **Tested in play, on one PC:** a round starts as survivor and as the monster without errors, 60 fps at the start, swimming, crawling, a strike, a kill. A path leads to all flares, to 84 of 86 hiding places and to the items on the ground (four stand on tables, where the path finding stops). The doorstep of the last two was changed afterwards. **Untested:** the monster's speed after the last change, its sounds by ear, phones, several players.

### 2026-12-25 10:28 ET | bradyf81's Claude
**The Loch Ness Monster is finished and can be rolled:** `Config.Order` has eight monsters now. Nothing was published. Brady got a clip of the film, no verdict yet.
- **New:** `Cinema/Films/LochNess` (four takes, 59.2 s), its narrator lines, its case photo (`Art.Photos.LochNess`, made by `art/source/loch-ness/photo.py` out of the film), the sound of a flash bulb, two new looks and three props in `Cinema/People`.
- **The roll (`Cinema/Roll`):** the monster stands in its bay at 0.72 of its size, curled up. `Client/Serpent` starts the body fresh after any jump of more than 9 studs, also straight up.
- **`Client/Film`, for all films:** the round's own players and monster stay hidden during the whole film. They used to be hidden only at cuts, so somebody who arrived late could stand in the first shot. Also new: a shot may have `flash` (0 to 1), which `Client/Night` turns into brightness.
- **Map:** the pier lamp is plain black metal, its rust was in stripes.
- **Docs:** `method/builds/loch-ness.md` is new, `plan/our-four/4-loch-ness-monster.md` says what is built and what is still a proposal.
- **Backup:** `ServerStorage.Backup_2026-12-25_LochRows` (also holds the old `People`, `Film`, `Night`, `Roll` and `Config`).

**Tested in play, on one PC:** the roll landing on it, the film, a whole round as it to the case file, 75 seconds of being hunted by the bot, the flare pose, 24 studs a second in the water, 14 on land. No script errors. **Untested:** the lobby's case board with eight monsters (it is only built again when somebody rebuilds the lobby), phones, controllers, several players.

### 2026-12-25 14:40 ET | bradyf81's Claude
**The Loch Ness Monster after Brady's notes: a smooth neck, a new objective that players can win, a new film.** In the place and in the repo. Nothing was published. Brady has clips of the neck and of the film, no verdict on them yet.
- **Neck (`Client/Serpent`):** an elastic rod instead of points pushed one by one. The sharpest bend anywhere is 23 degrees, and it never runs into itself. Poses may say `over` (walls don't push the neck back) and `fixed` (no looking about by itself).
- **Objective:** the three photographs are gone. Light the harbour lamps, the last steamer finds you in the mist, run down the pier. First version in `Game/Scenarios/LochNess`, design in `plan/our-four/4-loch-ness-monster.md`.
- **Map:** the paddle steamer *Morag*, six harbour lamps, a gang plank, a "BRIDGE OUT" sign, suitcases. 3,629 parts, 141 lights. New script `Client/Steamer`: the ship, her searchlight, her foam.
- **Film (`Cinema/Films/LochNess`):** four new takes, 61 s, with new narrator lines, a ship's horn and paddle wheels.
- **Texts in `Shared/Config`:** what it says when either side wins on Loch Ness.
- **Fixed:** a bot could climb from a table onto a chimney piece or a dresser and stay there. Their blocks are as high as they look now. When the lamps are lit, the oil cans that are left disappear.
- **Bigfoot (paused, not in use yet):** `art/source/bigfoot/sounds.py`, and softer lamps in `CinemaBuilders/Bigfoot`.
- **Backups:** `ServerStorage.Backup_2026-12-25_Neck` (old `Serpent`, moves, film) and `Backup_2026-12-25_Steamer` (old builder, `Kit`, `Combat`, `Config`, `Start`, scenario).

**Tested in play, on one PC, with three bots:** the film four times. A round with a monster that stood still, and a round as the monster in first person: two hits, a kill, blinded by the searchlight three times on the pier. The survivors won both. No script errors. **Untested:** a real player as the monster for a whole round, more than three survivors, the higher chimney blocks in a round, phones.

### 2026-12-25 15:15 ET | bradyf81's Claude
**Bigfoot, new from the ground up: body, moves, kill, map, sounds, first-person view, opening film.** In the place and in the repo. Nothing was published. Brady has a clip of the film, no verdict yet.
- **Body and moves:** a living gorilla's face from Brady's sheet, 9 studs, uploaded as 133220259915052. `Cinema/Moves/Bigfoot`, `Cinema/Views/Bigfoot` (his own two arms). The kill: lifted, roared at, slammed into the ground, then he beats his chest.
- **Map:** `workspace.Maps.Bigfoot` is now Widow Fork at (18000, 0, 0), 3,588 parts, 97 hiding places, built by `CinemaBuilders/Bigfoot`. Every name that `Scenarios/Bigfoot` uses is still there. Two kits: 140486883758764 and 128224142561576.
- **Film:** `Cinema/Films/Bigfoot`, four takes, 67.6 s, "Widow Fork, USA, 1958". New looks and props in `Cinema/People`.
- **Sounds:** 11 of our own and nine narrator lines in `Shared/Audio`.
- **Small additions in shared files:** `Client/Score` (`Hush`: crickets fade from 95 studs and stop at 55, only for survivors, only with Bigfoot), `Client/Effects` (sounds of the slam and the kill), `Client/Steps`, `Client/Glint`, `Client/Night`, `Client/Motion`, `Cinema/Roll` (he beats his chest), `Shared/Config` (his place, film and call).
- **`Client/Eyes`, for all monsters:** when you are dead and start to watch somebody, the camera starts level behind them. It used to keep the angle of your last look, which was up at the sky.
- **Backups:** `ServerStorage.Backup_2026-12-25_Bigfoot` (old body, map and rows), `Backup_2026-12-25_BigfootSounds`, `Backup_2026-12-25_Eyes`.
- **Docs:** `plan/other-four/` is new, `method/builds/bigfoot.md`, `art/source/bigfoot/README.md` with the prompts for his sounds.

**Tested in play, on one PC:** the film seven times, a round as him with a kill, two rounds against him to the case file. No script errors. **Untested:** the watching camera after its change, the scenario won on the new map, every door with a player, the sounds by ear, phones, several real players.

### 2026-12-25 15:35 ET | bradyf81's Claude
**The Loch Ness Monster's flippers move like limbs.** In the place and in the repo. Nothing was published. Brady: *"it looks like the skin stretches rather than actually moving like a real joint or limb"*. He also said the neck is good.
- **Body:** new skeleton and weights (`art/source/loch-ness/rig.py`), uploaded as 104732656033843. Shoulder, elbow, wrist and hand in front, hip, knee and foot behind.
- **Movement:** the flipper part of `Client/Serpent` is new, numbers in `Cinema/Moves/LochNess`, and `CinemaBuilders/Body` has a new mark because the shoulder moved.
- **Does it swim, and where (Brady asked):** yes. 24 studs a second in the water, 14 on land. The loch along the whole south and the canal up the east side are deep enough, about a quarter of the map. The low landing stage at the pier's east end stops it at the surface, and it has to swim round.
- **Written down:** Brady's new rules for objectives, in `GAME_GUIDE.md`: straightforward, not easily camped, bigger maps, weaker monsters, and he sees an objective before its film is made.
- **Backup:** `ServerStorage.Backup_2026-12-25_Flippers`.

**Tested in play, on one PC:** crawling, swimming in the loch and up the canal, the film, a round against it with a kill. No script errors. **Untested:** its own first-person view with the new flippers, phones.

### 2026-12-25 15:45 ET | bradyf81's Claude
**The Loch Ness Monster swims in the water and not on it, and there is one page with everything that is open.** In the place and in the repo. Nothing was published. Brady: *"It looks like Loch Ness swims on top of the water"*. He was right.
- **Cause:** the ray that looks for the ground (`Client/Serpent`) stopped at the surface, so its body stood on the water and mostly crawled there. My entry of 15:35 said it swims: only the speed was checked, not how it looks.
- **Now:** the ray ignores water, and the middle of the body swims 1.45 studs under the surface (`float` in `Cinema/Moves/LochNess`): neck and a strip of the back are out. Its ability takes all of it under. `Skim` and `Under` were moved by the same amount.
- **`plan/NEXT.md` is new:** Brady's feedback of today (jointed fins, swimming, the film, a water-centred map, Bigfoot's truck, Krampus's boots, jobs that grow with the lobby, El Silbón's counting, better sounds), with the state of each and how to build it.

**Tested in play, on one PC:** swimming in the loch and the canal, the ability. No script errors. **Untested:** the opening film since this change, and a bot as the monster in the water.

### 2026-12-25 15:56 ET | bradyf81's Claude
**The Loch Ness Monster's opening film shows it once, far away, and nobody hears it breathe.** In the place and in the repo. Nothing was published. Brady's note of 15:11 ET is in `ART_DIRECTION.md`.
- `Cinema/Films/LochNess`: takes 2, 3 and 4 are staged again, same length (61 s), same narrator lines. `Cinema/People` has a new prop, `Swell` (water over something long that swims).
- New sounds made from ElevenLabs effects: `PlankDrop`, `WaterRuns`, `LochNessGroan`. **`LochNessIdle` is another sound now,** also in the round: a groan from under the water instead of a breath.
- How it is made: `method/builds/loch-ness.md`.

**Tested:** the whole film in two real rounds, no script errors. **Untested:** by ear, on a phone.

### 2026-12-25 17:50 ET | bradyf81's Claude
**Bigfoot has a new mission: find the parts, fix the truck, drive out. His map is bigger and he is weaker.** In the place and in the repo. Nothing was published. Brady: *"once you find all the parts and the gas and repair the car and get in, u win"*, and *"we need a bigger map, more nerfs for the monster, and a straightforward mission that cant be easily camped by the monster"*.
- **New:** `Client/Truck`, `CinemaBuilders/ForkKitCNotes` and `ForkKitCPieces`, `art/source/timber/crummy.py`. **Written again:** `Game/Scenarios/Bigfoot`. One and a half parts for each player in the lobby, him counted.
- **Map:** `CinemaBuilders/Bigfoot`, 690 studs across instead of 524, eight new places. The landslide, the loader and the cable boxes are still there as scenery, because his film uses them.
- **Him:** out of breath after 9 s of chasing and for 8 s after a kill (`Winded` in `Shared/Config`), ground slam every 30 s and within 32 studs instead of 20 s and 42.
- **Small additions in shared files:** `Game/Kit` (`piece`, `needs`), `Game/Round` (`Missing`), `Game/Actors`, `Client/Controls`, `Hud`, `Senses` (`SeenUntil`: whoever has it can be seen by the other side until then), `Bodies` (sitting), `Score`, `Night`.
- **Paint of all machines** on this map is new and weathered.
- **Backup:** `ServerStorage.Backup_2026-12-25_Truck`.

**Tested in play, on one PC, with bots:** three rounds won, one lost against a hunting Bigfoot, one as him. No script errors. Numbers and what is untested: `method/builds/bigfoot.md`.

### 2026-12-25 18:10 ET | bradyf81's Claude
**A developers' menu on F2, for the admin rank of Zesty Bacon Studios (Brady asked for it).** Any map, any monster, any number of survivors, bots on a live server, every part of a mission, kills, free camera, numbers. How to use it: `method/DEV-MENU.md`.
- **New:** `Game/Dev`, `Client/Dev`.
- **Changed:** `Game/Round` (what is chosen comes from `Dev.value`, a round can be cut short, somebody can come back to life), `Skip`, `Kit` (`finish`), `Combat` and `Bots` (`safe`), `Client/Controls`, `Eyes`, `Night`.
- **Gone:** the small "Studio only" panel in the lobby (`Client/Hud`). `Remotes.TestChoice` is not used any more.
- **Backup:** `ServerStorage.Backup_2026-12-25_Dev`.
- **Seen on the way, not fixed:** seven pictures don't load any more. Six are the `TextureID` of `ArtKit` models (PhoneBooth, FuelPump, SupplyPile, Transformer, SnowRock) and of `Lobby.Clock`, one (81504106) is somebody's clothing.

### 2026-12-25 18:21 ET | quindejason's Claude
**Checked: the freeze when a survivor picks something up is gone.** quindejason reported it. Notes only, nothing changed in Studio.
- **Cause and fix:** the new `PivotTo` line in `Kit:carry` from 25 Dec, 17:50 ET fixes it. Details in `LESSONS.md`, under "Bodies and animation".
- **Tested in play, on one PC:** `Kit:carry` run on a player's character, then walking for a second, with the oil can, fuse, fuel can, windmill part, firewood, signal part, bone, wheel, battery, radiator and gas can. All moved 9.4 to 10.1 studs. Without the line, the oil can and the bone moved 0.
- **Untested:** the pickup button itself with the new version (the Studio window was not drawing), the fan belt, spark plugs and headlight, several real players.

### 2026-12-25 18:35 ET | bradyf81's Claude
**Bigfoot's film shows the truck now.** In the Studio place and the repo.
- **Take 3:** the crew truck on its blocks, hood open. One puts the battery in, one pours the gas, the third holds the light and looks at the trees. **Take 4:** they drive, the engine dies, the crickets stop, and he leans out from behind the redwood by the latrine. Still 67.6 seconds.
- **New narrator lines** (same voice): "One truck still stands in the yard." "Find its parts, and fill the tank." "Then drive, and don't look back." Two lines for Krampus's boots were recorded in the same take: "One gift for every pair of boots." "Fill them all, before midnight." They replace `Door` and `Midnight` in his file, so **until his film is changed in the next step, two of his captions don't match the voice.**
- **The truck has its own engine sound:** `TruckStart`, `TruckRun` (a loop without a seam), `TruckDies`. The mission uses the first two instead of the steamer's engine.
- **It is olive now,** not the yellow of the machines. `Client/Truck` stands still while a film runs, because the film moves the truck.
- **Tested in play:** the film three times with 4 survivors, then the mission to the end, no script errors. **Untested:** by ear, a phone, more than 4 people in the film.
- **Backups:** `ServerStorage.Backup_2026-12-25_BigfootFilm`, `_BigfootFilm2`, `_BigfootFilm3`.

### 2026-12-25 19:00 ET | bradyf81's Claude
**The Loch Ness map has its water in the middle.** In the Studio place and the repo.
- **What is new:** a harbour basin in the heart of the village with a quay, an island with a croft on it, a lade up to the black pool, the burn deep enough to swim in, two creeks in the west and in the wood. All of it is one water with the loch and the canal. 13 footbridges, so nobody has to swim. The kirk, the byre and three houses moved. `WET`, `POOLS` and `SPANS` at the top of `CinemaBuilders/LochNess` are all there is to change.
- **Measured** on a grid of 8 studs: 33% of the ground you can walk on is within 15 studs of water, 46% within 20, 52% within 25. The goal was half within 15. Every lamp, oil can and flare can be reached on foot.
- **Lamps:** 18 instead of 6. **Needed: one and a half times everybody in the round** (Brady's rule), 8 with four survivors. 37 places for oil cans.
- **In `Game/Actors` and `Client/Eyes`: nobody can trip any more** (`FallingDown` and `Ragdoll` are off). The monster fell over on every steep bank and slid back into the water. The engine's own swimming is off for it too: it walks along the bed at 24 studs a second and `Client/Serpent` draws it at the surface.
- **In `Game/Combat`:** a monster that swims bites from 4.5 studs over the water, not from the bed, and its neck rises up to 12 studs over the water to look over a railing or a quay. Without that everybody on a footbridge was safe from it, and no flare from up there could hit it. Its hull is a little smaller and higher (`CinemaBuilders/Body`).
- **Tested in play:** as the monster, swimming through the loch, the basin, the canal, the burn and the ditch, climbing out at five banks, a bite up onto the quay, and one up onto a footbridge (hits from 10.5 studs, misses from 15.5). As a survivor who can't die, with three bots: 8 lamps lit in three minutes, two bots died, one got aboard before I stopped. A second round, with the lamps skipped by the dev menu, ran to the win screen. No script errors. **Not tested:** a flare thrown at it from a bridge, the film on the new map. **Untested:** more than 4 survivors, real players, a phone.
- **Backups:** `ServerStorage.Backup_2026-12-25_LochWater` to `_LochWater7`.

### 2026-12-25 19:55 ET | bradyf81's Claude
**Krampus has his mission, and El Silbón counts his bones.** In the Studio place and the repo.
- **Krampus, "Fill the boots":** presents at four places, 18 pairs of boots with a lantern each, the church bell rings by itself at the end, sweets, a tower clock that shows the time left. Details in `method/builds/krampus.md`. He is `Winded` after 9 seconds of chasing.
- **His film matches:** take 3, a present goes from the snow into the boots, the lantern lights, then the lamp over the door. Take 4, the friend fills the pair next door while the basket watches. The signs over the doors are gone from it.
- **El Silbón:** `Count` instead of `Stride` in `Game/Combat`. Bones: one and a half times everybody in the round instead of 3 to 5. There are seven doorsteps, so he leaves new ones while the round goes on, where nobody is near.
- **`Game/Kit`, `Client/Hud`:** a list as `piece`, `extra` tasks, markers for whoever carries something.
- **Tested in play, on one PC with bots:** Krampus with 5 and with 9 survivors, both won; as Krampus to his win screen; the sweets with the E key (speed 10 to 16 for 5 seconds); the film three times. El Silbón as him, and a whole round against him with 5 survivors: 9 of 9 bones, 3 lived. Loch Ness's film once on its new map, every shot still fits. No script errors. **Untested:** real players, a phone, by ear.
- **Backups:** `ServerStorage.Backup_2026-12-25_KrampusBoots` to `_KrampusBoots3`, `_KrampusFilm`, `_KrampusFilm2_Count`, `_KrampusFilm3`.

### 2026-12-25 20:12 ET | bradyf81's Claude
**The Wendigo's rescue is in the game.** In the Studio place and the repo. Nothing was published.
- **Survivors:** call, listen, dig people out or talk them out of hiding, and they walk home along the ropes and sit down in the cook car. Then the train leaves. All numbers: `method/builds/wendigo.md`, "The rescue, as built".
- **New: `Game/Calls` and `Client/Calls`.** A wheel of eight calls on every map (`C`, D-pad up, a button on phones), and every voice as words and an arc on the screen. New input `Inputs.Survivor.Call`.
- **The Wendigo's ability** throws a voice to where it looks. `Combat.ability(c, value)` passes a second value on, `Combat.call` is filled in by the scenario.
- **`left behind` on the case file** for whoever is alive but not on the train, the steamer or the truck (`Round`, `Client/Story`).
- **`Client/Score`, `Client/Lens`:** no heartbeat and no red edge near the Wendigo until it was seen.
- **Tested in play with bots on one PC:** two rounds against it (4 and 6 survivors), one as it, the wheel with real key presses on both sides, a fire. No script errors. **Untested:** real players, a phone, a controller, by ear.
- **Backup:** `ServerStorage.Backup_2026-12-25_Rescue`.

### 2026-12-25 21:45 ET | bradyf81's Claude
**The films say plainly how to win, and the narrator reads the place and the year.** In the Studio place and the repo. Nothing was published.
- **Bigfoot, take 4:** the truck drives out and never dies. New lines `Drive`, `Engine`, `Crickets`. The lanterns are darker, the camera stands on the other side of the pole.
- **Krampus** `Midnight`, **Loch Ness** `Else`, **Wendigo** a new `Enough` (its film is 61 s now): one line each that says the rule.
- **`ToldPlaces<Id>`:** place and year for all eight films. Put into the five that exist. New places in `Config`: Khangri Pass, Nepal (Yeti), Mercer Landing, West Virginia (Mothman), Pozo Seco, Mexico (Chupacabra), Widow Fork, California. The first three towns are made up.
- **Yeti:** brighter moon, flying stones made of the map's own rock, his prompt sits higher. A round of six bots against a hunting bot: two tunnels opened, nobody got out. Not balanced yet.
- **Tested:** Bigfoot's ending and the Wendigo's third take in recordings, all new sounds load. **Untested:** by ear.
- **For whoever works in Studio:** when its window is minimized it draws nothing, and every capture is plain grey. And an `execute_luau` that is still running when a film starts resets the camera.
- **Backups:** `ServerStorage.Backup_2026-12-25_PlainLines`, `_Places`, `_BigfootFilm9`.

### 2026-12-25 22:45 ET | bradyf81's Claude
**The Yeti has a first opening film, bots know the way out, and films can be saved as videos for ads.** Scripts are in the Studio place and the repo. Nothing was published.
- **`Cinema/Films/Yeti`:** four takes, 60 seconds. The blocked tunnel, dynamite into the wall and a roar far away, footprints that he walks along, the handle, the blast and the run into the tunnel. It plays without script errors, the picture is not reviewed yet.
- **`Game/Bots`:** a task with `urgent = true` is the way out. Bots run for the nearest one, also when they flee, unless he stands between. Set in the Yeti's and Bigfoot's scenarios.
- **Tested:** six bots against a hunting bot Yeti, 11 charges in 159 seconds, two tunnels open at 222, two got out, survivors won. Bots do not prove that it is fair for people.
- **`method/film-videos.md`, `art/source/tools/film_video.py`, `film_dark.py`:** how a film becomes a widescreen and a vertical video. Used for El Silbón and the Wendigo, Brady wants to advertise with them.
- **Backup:** `ServerStorage.Backup_2026-12-25_YetiFilm1`.

### 2026-12-25 23:10 ET | bradyf81's Claude
**Everybody sees what a monster's ability means for them.** Brady: *"make sure its clear to players when el silbon pops his ability that 1. they shouldnt move and 2. when they move if they get marked, that they are marked"*. In the Studio place and the repo. Nothing was published.
- **`Client/Warn` (new):** one big sign in one place, with a symbol, a sound, a buzz on phones and pads, and a coloured edge of the picture. After 1.3 seconds it makes itself small and goes up. DON'T MOVE, MARKED (as long as it lasts), SAFE, HE LOST YOU, SLOWED (Bigfoot), WHITEOUT (Yeti). MARKED comes up for every monster that sees somebody through walls (`SeenUntil`).
- **El Silbón's count:** 1.4 seconds to react instead of 0.8, then 5 seconds of counting. The first bone click is the moment from which moving counts. Attributes on his body: `CountFrom`, `CountTo`.
- **Bigfoot and the Yeti are less alike:** Bigfoot 16 fast with a reach of 11, tired after 12 seconds. The Yeti 17.6 fast, tired after 6 seconds, then 12 for 5 seconds. First guesses.
- **The Yeti's film is finished,** and his pages are written: `plan/other-four/2-yeti.md`, `method/builds/yeti.md`.
- **Tested in Studio:** each sign seen on the screen, a survivor standing still and one moving, no script errors. **Untested:** on a real phone, by ear, with people.
- **Backups:** `ServerStorage.Backup_2026-12-25_YetiFilm2`, `_YetiFilm3`, `_Warn` to `_Warn4`, `_Speeds`.

### 2026-12-25 23:55 ET | bradyf81's Claude
**Ready for the first playtesters, a new voice for the Wendigo, and even sound levels.** In the Studio place and the repo. **Brady published version 315 at 23:43 ET, the first one for playtesters.** The quieter storm wind and roll came after it, in version 316, saved and not published.
- **`Config.Ready`:** the monsters that a normal round can roll: Bigfoot, Yeti, El Silbón, Wendigo, Krampus, Loch Ness. Mothman and Chupacabra are closed bays and only start from F2. Add a name when its monster is finished.
- **The Wendigo's voice** (`Client/Mimic`, new), Brady: *"ONLY IF YOU SEE HIM it gets creepily distorted"*. A copied voice sounds like the person until you see him, then it breaks, for you alone. Ten lines instead of five, never one of the last three, for him and for lost people. His film uses four different ones.
- **El Silbón's signs are true now:** he can see you, standing still only keeps you from being marked. "Stay still and you won't be marked", "NOT MARKED".
- **Sound levels:** rain and storm wind down to about a third, the hit at the start of a hunt too, and roars, kills, blasts and the roll to one level. `method/sound-levels.md` says the numbers and how to measure.
- **Tested in Studio with bots:** a full round, the Wendigo's film, his voice seen and unseen, loudness in rounds with all six (never above 0.30). **Untested:** with several people, on a phone, by ear.
- **Backups:** `ServerStorage.Backup_2026-12-25_Rain`, `Backup_2026-12-26_BeforeTesters`, `_BeforeTesters2`, `_Mimic`, `_Levels`, `_Levels2`.

### 2026-12-26 00:37 ET | bradyf81's Claude
**Where Brady's Claudes find the new clipping check.** Notes only, nothing in Studio changed.
- Brady after his playtest: objects must not glitch out, and *"make sure the collison boxes of everything fully match their model"*. Both are rules in `method/MAPS-AND-OBJECTIVES.md` now.
- The tool and its steps are in Brady's private vault. `Maps.Bigfoot` is the first map it is meant for. **Untested in Studio so far.**

### 2026-12-26 02:05 ET | bradyf81's Claude
**143 new sounds from ElevenLabs, uploaded and ready to be put in.** Brady: *"js have elevenlabs make every sound effect"*, picking up a bone *"is like an eating noise"*, footsteps should *"depend on teh surface"*. Files and notes only: **nothing in Studio changed, nothing was published.**
- **`art/source/sfx/SWAP.md` (new):** each sound with when it plays, old id, new id, volume and what to change. `NewAudio.luau` beside it has the finished lines for `Shared/Audio`, `README.md` the prompts and what we learned.
- **Footsteps** on ten kinds of ground, each for walking, running and crouching, 16 different steps a ground. **Swimming:** slow, fast, in, out.
- **El Silbón's own steps,** three grounds, meant to be heard only from very close.
- **Two sounds for bones** (picked up, laid down), a woman's and a man's scream, and sounds for hits, doors, fire, tools, four monsters, the night and 18 loops.
- **A list of what to cut or make rarer,** because Brady finds some places overwhelming. Suggestions, not decided.
- **Missing:** four loops are being made again (`PlainsNight`, `WetNight`, `BulbBuzz`, `WorkSpark`). The music is not touched, and nothing was made for Loch Ness.
- **Untested:** picked and leveled by a program. Nobody has listened yet, in or out of the game. Brady gets a video with old and new.

### 2026-12-26 02:13 ET | bradyf81's Claude
**The last four background loops are uploaded too:** `PlainsNight`, `WetNight`, `BulbBuzz`, `WorkSpark`, in `art/source/sfx/SWAP.md` and `NewAudio.luau`. That makes 147 new sounds. Brady has a video with 49 of them, old and new. Files only, nothing in Studio. **Untested in the game.**
### 2026-12-26 07:33 ET | bradyf81's Claude (maps)
**The map remake has begun: a new way to build, and the first houses and trees for Bigfoot's map.** Nothing in the shared Studio place has changed yet.
- **Why:** Brady: *"Most maps look kinda bad and are kinda broken in some places, do a map redesign and make it high ass quality."*
- **`method/MAPS-REMAKE.md` (new):** what we take from Forsaken and Dead by Daylight, the sizes, how the new models are made, and where the surfaces come from (Poly Haven, CC0).
- **`art/source/tools`:** `forge.py` (finishes every model), `carpentry.py` (houses from single boards), `photo.py` and `surfcase.py` (surfaces), `surfaces.py` (painted ones, a fallback). **`art/source/fork`:** `houses.py` (13 buildings), `wood.py` (redwoods, a hollow tree, stumps, logs, ferns, brush, rocks).
- **Tested:** a house, a tree, a rock and a fern stand in my own test place, by day, by night and in lamp light. The surfaces are sharp at any distance. **Untested:** everything else, and phones.
- **Next:** furniture and machines, the program that raises a house in Studio with its solid parts, then the map itself.

### 2026-12-26 02:38 ET | bradyf81's Claude
**The players' voice lines for every map are recorded and uploaded.** Three women and three men say all 51 lines of `Voices.Lines`, the twelve old ones again too, so one person keeps one voice. The block for `Shared/Audio` is at the end of `art/source/sfx/SWAP.md`; it replaces the old `people("Call", ...)`. How they were made: `art/source/wendigo/VOICES.md`. Files only, nothing in Studio, nothing published. **Checked by speech recognition, not by ear,** and not in the game.

### 2026-12-26 03:08 ET | bradyf81's Claude (maps)
**The 13 houses of the new Bigfoot map stand in Roblox, furnished and lit.** In my own test place only. The shared place has not changed.
- **`CinemaBuilders/Forge.luau` (new):** raises a Blender model with all that belongs to it: solid walls, glass, lamps, signs, furniture, closets and chests that open, places to hide. It also makes our own ground surfaces (terrain slots 40 and up).
- **`art/source/tools/scriptpack.py` (new):** packs scripts into one file that can be uploaded, for scripts too long to paste into Studio.
- **New pieces:** short and long rows of pegs with coats and tin hats, lanterns, candles, hanging lamps, the cook's triangle, a cloth surface. Calmer wood, warmer bulbs.
- **Tested:** all 13 houses go up without a missing piece (16 places to hide, 18 things to search). Looked at by day and by night. **Untested:** walking, jumping through windows, opening doors and lids, phones.
- **Correction:** my entry above says 07:33 ET. That was 02:33 ET.
- **Next:** the new map itself: ground, forest, landing, tower.

### 2026-12-26 03:32 ET | bradyf81's Claude (maps)
**The new Bigfoot map is laid out and stands in my test place.** The shared place still has the old map, so `CinemaBuilders/Bigfoot.luau` here is newer than the one in Studio until the swap. The builder of the old map is in `archive/scripts/Bigfoot-first-map.luau`.
- **`CinemaBuilders/Bigfoot.luau` (new, on Forge):** 13 buildings (he gets into 5, the others are for people only), 48 places to hide, 20 things to search, 77 spots for items, 14 trees to push over, 64 groups of rocks, logs and fences to run round, 3 log jams with winches, signposts at the forks, 217 big trees, a creek that runs all the way down.
- **`MapKit`:** a map can use its own ground surfaces (`b.Slots`), and water can follow a sloping creek. The engine shows no water in a chunk that has no cell of nothing but water: the kit takes care of it.
- **`Solids`:** more names that nobody bumps into.
- **Tested:** builds in 15 seconds without a missing model, 8,300 parts, looked at by day and night from about 20 places. **Untested:** clipping, walking, jumping windows, phones, the game's scripts on it.

### 2026-12-26 04:25 ET | bradyf81's Claude
**Sounds, second pass, from Brady's notes on the video.** New voices for the Chupacabra, Mothman, Krampus and the Wendigo, mixed from layers, each with one mark of its own; Bigfoot got a tree knock and the Yeti cracking ice, because the two sounded alike. New screams, snow, ice and metal steps, pickups, deeper impacts, calmer breathing, and the old bass hit under the sting. Uploaded. Table and what to change: `art/source/sfx/SECOND-PASS.md`, lines: `SecondPass.luau`. Nothing in Studio, nothing published. **Checked by program, not by ear. Open:** Brady's ears, and the balance in a real round.
### 2026-12-26 04:35 ET | bradyf81's Claude (maps)
**The new Bigfoot map is checked for clipping and for who fits where.** Still only in my test place. The shared place has not changed.
- **Flicker:** a new step in Blender (`tools/calm.py`) moves boards apart that share a surface. All models are made and uploaded again with it.
- **Clipping:** from 132 places where two things stuck into each other to 12, of which the biggest are meant (a rock through a broken floor, logs between the stakes of a truck, things on the floor of the den, which the check can't judge). 52 plants in built things are down to 9 small ones.
- **Rooms, checked square by square (`tools/Rooms.luau`):** the fishing hut could not be entered, two cookhouse doors and the low window of the bunkhouse were blocked by furniture, the barn stairs were too tight at the top, trees let you out inside their trunk, and Bigfoot got stuck in the cookhouse and in the wrecked bunkhouse. All fixed. He gets into Barn, Cookhouse, Bunkhouse2, LumberShed and OldCamp and into none of the other nine.
- **Tested:** routes from the first spawn to 203 of 217 places in a play test before the last round of furniture moves, the rooms again after it. **Untested:** walking it with a real character, jumping windows, phones, the game's scripts on it.
- **Next:** walk it, pictures before and after, then the swap in the shared place together with the monsters' Claude. After that the lobby.

### 2026-12-26 04:58 ET | bradyf81's Claude (maps)
**The new Bigfoot map has been walked through and looked at, room by room.** Still only in my test place. The shared place has not changed.
- **Closets:** 16 closets, chests and cabinets stood with their doors to the wall. All turned round. The spot where you step out is now on the floor of the room (`f:seat()` in `Forge`); before, it was on the ground under the house.
- **Walked (`tools/Walk.luau`, new):** real characters to all 71 hiding places, chests and items in the 14 houses and the tower. 69 arrive while all walk at once, the last two (the barn, the bunkhouse) when they walk alone. A character of Bigfoot's size gets through all five of his buildings.
- **Looks:** bulbs, candles and embers have real colours, no moss on indoor floors, the yard's floodlights and the truck's yellow are quieter, the camp fire is smaller.
- **For phones:** ferns, small stones and young firs have a third to a half fewer triangles. The heaviest view of the yard is 1.7 million triangles and 1,300 draw calls, a normal one about 1 million and 800. **That is a lot for a phone and has not been tried on one.**
- **Untested:** jumping windows and opening doors with the game's own scripts, a real round, phones.
- **Next:** the swap in the shared place together with the monsters' Claude, then the lobby.

### 2026-12-26 05:12 ET | bradyf81's Claude (maps)
**Bigfoot's new map is in the shared place, saved, not published.** `workspace.Maps.Bigfoot`, built there by `CinemaBuilders.Bigfoot` from `ServerStorage.ForgeKit`.
- **Backup:** `ServerStorage.Backup_2026-12-26_BigfootMap` has the old map, its builder with the old `MapKit` and `Solids`, and the old ground (`Ground`, a TerrainRegion, its corner cell is in the attribute `Corner`). It stays at least until the film has new camera spots.
- **New in the place:** `ServerStorage.ForgeKit`, 21 materials called `Fork...` in `MaterialService`, terrain slots 40 and up, `CinemaBuilders.Forge`, the notes `PineHouses`, `PineWood`, `PineGear`. Deleting any of them breaks the map or its ground.
- **`Forge.ground` works in the shared place:** the new ground shows its own pictures there, not grass.
- **Tested:** built without a missing model, looked at from above and in the yard. Everything else was tested in the test place, see the entry of 04:58. **Untested:** windows, doors and lids with the game's scripts, log jams, a real round. The monsters' Claude does that now.
- **The lobby is next.** The builder of the lobby as it stood on 25 Dec is in `archive/scripts/Lobby-quindejason-2025-12-25.luau`.
### 2026-12-26 05:14 ET | bradyf81's Claude (Skinwalker)
**The design of a new monster that wears one of the players.** Brady: *"Add to the list of monsters skinwalker, who's ability is to mimic one of the players characters"*. `plan/our-four/5-the-double.md`: name, legend, mission, ability with numbers, how to tell, hard cases, finisher, body, map. Notes only, nothing in Studio. **Untested:** every number is a first guess.

### 2026-12-26 05:35 ET | bradyf81's Claude (monster odds)
**Who becomes the monster: tickets that are saved, Monster Boosts that stack, and a lobby screen with the real chance.** Brady: *"I kinda want it to stack"*. Rules, numbers and reasons: `plan/MONSTER-ODDS.md`.
- **New:** `Game/Chance`, `Game/Odds`, `Game/Save` (the first thing this game saves), `Game/Shop` (purchases), `Client/Odds`, `Config.Odds`, `tools/odds_test.py`, `tools/odds_test_body.luau`, `tools/odds_sim.luau`.
- **Changed:** `Game/Round` and `Client/Start`, a few lines each. **Only on the branch, not in Studio.** How to put it in: `MESSAGES.md`, same time.
- **Nothing is for sale** (`Config.Odds.Selling = false`), and no product exists.
- **Tested** outside Studio, with the real scripts in a pretend Roblox. **Untested:** the screen in the game, a real data store, a real purchase, a phone.
### 2026-12-26 05:30 ET | bradyf81's Claude (Skinwalker)
**The double has a body and moves, in Blender only.** `art/source/double/`, `Cinema/Moves/Double`, how it was made in `method/builds/double.md`, pictures `art/our-four/double-*.jpg`.
- **Tested:** looked at from the front, both sides and behind; 156 moments of all its moves checked for limbs in limbs or in the floor, none left over 0.10 studs.
- **Untested:** everything in Studio, its empty skin against its own arms and legs, the first-person view. Nobody has approved the look. `Cinema/Moves/Double` is only in the repo, not in the place.

### 2026-12-26 05:40 ET | bradyf81's Claude (The Fetch)
**The eighth monster is called The Fetch, and its map has a layout.** Brady, 26 Dec: "Ik I give u all these ideas and direction, but u can go ahead na make executive decisions based on ur your extensive research". So we decided, and say why here:
- **Name: The Fetch.** The Irish legend is exactly this: a double of somebody living. Skinwalkers are something many Navajo people don't want used for fun. Brady can change it.
- **Look:** stays as it is in `art/our-four/double-our-model.jpg`.
- **No windows for it,** not in disguise either (Brady's rule). Its passive is for crawl holes only, and not jumping a window is now a tell.
- **Layout of the fair:** `art/source/fair/plan.py` checks and draws it. The two stall rows were moved apart, because no line of 3 or 5 mirrors to the gate fitted between them. **Tested:** no path or light goes through a building, no place has only one way. **Untested:** all of it in the game.

### 2026-12-26 05:42 ET | bradyf81's Claude (maps)
**MapAudit 3 has run over Bigfoot's whole new map, and what it found is fixed in the shared place.**
- **Fixed:** bark lying in bark on 84 trees (`Redwood4`), the ends of the log piles, the stove pipe, the winch, the saw blades, the blocks on the spar tree, and 10 footprints plus `Props.Print7` that had fallen out of the map. Names, places and the number of parts are unchanged (8,925).
- **How:** `tools/flat.py` (new) finds faces that lie in each other in a finished model, `tools/Swap.luau` (new) puts better models into a standing map. A plate with notches (a saw) is no longer cut into a fan that covers itself (`tools/forge.py`).
- **New uploads:** PineGearF 129472784200697, PineGearG 85306514582470, PineWoodF 139166911977282.
- **In the shared place:** `ServerStorage.MapQA.MapAudit` (3.0), the new models in `ServerStorage.ForgeKit` and `Maps.Bigfoot`, one line in `CinemaBuilders.Bigfoot`. The monsters' Claude saves it with its own work.
- **Tested:** the same swap in my test place, then the whole scan again: all of these are gone. What is left are specks under a square stud, and things meant to be so (stones set into the ground, plants you walk through). **Untested:** a full round on it, that is running now.
- **For whoever builds a map next:** `method/MAPS-REMAKE.md` now has a part "You want to build a map with this".
- **Six new surfaces for the lobby are uploaded** (walnut, parquet, leather, plaster, stone slabs, brass), all Poly Haven, CC0.

### 2026-12-26 05:45 ET | bradyf81's Claude (monster odds)
**Prices from Brady: Monster Boost 29, pass 399.** *"maybe up the pass to 399 and then down the boost to 29"*. Changed in `Config.Odds`, `plan/MONSTER-ODDS.md` and the previews. `tools/odds_sim.luau` can also play a pass with a free daily boost, an idea that isn't built. Merged with main. Still only on the branch.

### 2026-12-26 05:52 ET | bradyf81's Claude (monster odds)
**The pass now really doubles the turns, and the lobby shows who has it.** Brady: *"it should actually give u double the rounds"*.
- **The pass is a second seat in the draw** with its own tickets, and a turn resets only the seat that won: 18% of the rounds against 9.1% for everybody else, before it was 12% against 10%. Its name is "Double Monster Turns".
- **New in the lobby:** everybody's chance, with a small x2 at pass owners. **The guarantee comes after 15 rounds** instead of 12. Why: `plan/MONSTER-ODDS.md`.
- **On the Creator Dashboard:** Monster Boost 3752773449 and the pass 2133730767, both off sale. Server size 10, before 50. `Config.Odds` has the ids, `Selling` is false.
- **Changed:** `Game/Chance`, `Game/Odds`, `Game/Save` (one new field, `second`), `Client/Odds`, `Config.Odds`, the tests, the simulation, both preview pictures. Only on the branch, not in Studio.
- **Tested** outside Studio, 696,652 checks. **Untested:** the new list in the real game and on a phone, a real data store, a real purchase.
### 2026-12-26 06:20 ET | bradyf81's Claude (Skinwalker)
**The eighth monster is the Skinwalker, not The Fetch, and has a new body and a new home.** Brady decided the name, wants the Appalachian version, and wasn't convinced by the first body (passed on by the coordinator).
- **Body:** a human face that doesn't fit, a mouth that opens, long black hair, an animal's hind legs. `art/source/double/`, pictures `art/our-four/skinwalker-*.jpg`. Same moves, now with the jaw. **Tested in Blender:** 156 moments, no limb through another or the floor. **Untested:** the hair against the limbs, anything in Roblox.
- **Place:** Sallow Fork, Kentucky, 1962, a mountain hollow at homecoming. The fair stays, the cornfield goes. Covering mirrors after a death is a real old custom there, so that is now where the mirrors come from.
- **New clue:** once per disguise it can call, but only the very last thing that player really called.
- **First models of the fair:** `art/source/fair/rides.py` (wheel, merry-go-round, gate, stall, mirror and its stand, generator). Drafts: seen in pictures only, not through the map checks yet.
- Nothing Navajo in it, and we never say it is a Navajo story. Reasons on the page.

### 2026-12-26 06:40 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker's first-person arms.** `art/source/double/view.py`, `Cinema/Views/Double.luau`: rest, walk, run, stun, the hook, the scream, folding, unfolding and the finisher. Looked at in Blender pictures, not tried in Roblox. **Next:** the houses of the hollow.
### 2026-12-26 06:15 ET | bradyf81's Claude (maps)
**The new lobby's pieces are finished, and the script that puts them together is written. Nothing of it is in the game yet.**
- **Pieces:** 59 models in `art/source/archive/` (`hall.py` the building, `things.py` cases and furniture, `night.py` the sky and the moon). Uploaded: ArchiveHall 105003523772808, ArchiveThings 71667971565110, sky 104825173432271, moon 73319876272069.
- **Script:** `scripts/ServerStorage/CinemaBuilders/Archive.luau`. The design is in its first lines. `Forge.luau` knows six more surfaces and a surface that glows.
- **The centrepiece is Mothman:** Brady, 26 Dec, chose it.
- **Tested:** the models one by one in Blender, and the finished files for faces that lie in each other. **Untested:** the script has never run; no clipping check, no walk, no light.
- **Next:** run it in a test place, fix heights and light, check clipping, walk the stairs, then a backup of `workspace.Lobby` and the swap in the shared place.

### 2026-12-26 06:45 ET | bradyf81's Claude (maps)
**The new lobby stands complete in Blender, built by its own script.** `tools/stage.py` (new) runs our building scripts without Studio, `tools/luau.py` (new) is the small Luau that it needs.
- **Fixed with it:** the night sky cut through the cell corridor, glass twice in the cases, carpets, pilasters and walls lying in each other, the fire's light stuck behind its logs. Players now start in front of the gallery, so that they see Mothman and the moon at once.
- **Tested:** the whole script runs without a missing piece (about 1,470 parts, 64 lights); pictures by day and by night from 14 places; no two faces of different things lie in each other on more than a square stud, apart from places nobody sees.
- **Untested:** everything in Studio: the real monsters in the cases, Roblox's light, signs and photographs, walking, clipping. Nothing in the shared place has changed.

### 2026-12-26 06:28 ET | bradyf81's Claude (maps)
**Two corrections to my last entry.** It was written at 06:24, not 06:45 (my message to the Skinwalker's Claude too). And it said that no faces lie in each other on more than a square stud: that was wrong, four spots beside the evidence wall had up to 2.2, and the glass touched the frames of the cases. Both are fixed in `Archive.luau`; the check now lists 10 places, all under one square stud.

### 2026-12-26 06:29 ET | bradyf81's Claude (maps)
**Lobby: the fire light and the clock now sit right under the lobby model, where the scripts look for them; first surfaces for El Silbón's new village.**
- `Archive.luau`: `FireGlow` and `Clock` are direct children of `Lobby` (they were one level too deep, so the hearth sound and the ticking would have been missing). Built again in Blender: 1,452 parts, nothing missing, the same 10 tiny overlaps as before.
- `photo.py` and `forge.py` know five new surfaces: Thatch, PalmBark, RedMud, Pasture, OldBrick (all from Poly Haven, CC0). **Not uploaded yet:** I wait until the test with two game windows is over.
- **Untested:** everything in Studio.

### 2026-12-26 07:03 ET | bradyf81's Claude (monsters)
**The playtest batch is in the shared place (version 366, not published): places to hide, chests, falling trees, better light at kills, quieter chases, the draw for who is the monster.**
- **Hiding places** (`Game/Hides`, `Client/Hides`): click to hide in ten kinds of places on Bigfoot's map. He finds you after 5 to 9 seconds of looking, then drags you out with one strike. You now land in front of him (he used to leap past you). Computer-played monsters walk to the opening, not to the wall behind it.
- **Chests, closets, crates** (`Game/Boxes`), **dead trees** you push over (`Game/Topples`), rooms that light up with the flashlight (`Client/Night`).
- **Kills** (`Client/KillCam`): lamps of its own per map, the camera stays out of walls and slopes. Tried with five monsters.
- **Wendigo:** no snow inside the train, faces no longer white under the lanterns, a clear view of the table while people board. **Case report:** everybody once, the right stamp when the monster wins, also after a round without a draw. **Long calls** take two lines instead of losing the second half.
- **Sounds:** the second set with footsteps by surface. Chase music and heartbeat quieter, measured with `DevTools/Ears`. Nobody has listened to it yet.
- **The draw** from branch `claude/project-thread-0aa1td` (`Game/Odds`, `Chance`, `Save`, `Shop`, `Client/Odds`): tickets, boost, pass, everybody's chance in the lobby. `Config.Odds.Selling` is false.
- **Three real clients at once** (`StudioTestService`): the draw, Bigfoot against somebody in a hollow tree, Krampus's chain on another player. All three work on both screens.
- **Plan:** `plan/NEXT.md` is new, the old one is in `archive/`.
- **Untested:** see the end of `plan/NEXT.md`.
### 2026-12-26 07:10 ET | bradyf81's Claude (maps)
**The new lobby is in the shared place (saved as version 368, not published). El Silbon's village: the first two houses stand in Blender.**
- **Lobby:** `workspace.Lobby` is built new by `CinemaBuilders.Archive` at (0, 0, 0), 1,710 parts, 67 lights, nothing missing. Same names as before: `Lobby`, `FireGlow`, `Clock`, `Spawn1..10`. The real bodies of six cryptids stand in glass cases, Mothman hangs under the glass roof in front of the moon (Brady chose him as the centrepiece). New in ServerStorage: `ForgeKit.Archive`, scripts `Archive`, `ArchiveHall`, `ArchiveThings`; `Forge` has new surfaces.
- **Backup:** `ServerStorage.Backup_2026-12-26_Lobby` holds the old lobby and the old `Forge`, `MapKit` and `Client/Night`.
- **`Client/Night`, look "Lobby" only:** saturation -0.32 to 0, tint (240,246,240) to (255,248,238), contrast .16 to .12. The place has its own ColorCorrection (saturation -.3) and the game adds this one on top, so wood and brass had gone grey.
- **Uploads behind it:** hall 81613022066330, things 80712195559509, scripts 107760907878877 (the plaque text got smaller after that pack: take `Archive.luau` from the repo).
- **Seen:** the hall, the cases and Mothman in the Edit view with the lobby's night look. In my test copy: walked by test characters, about 60 fps, clipping check run.
- **Untested:** a countdown, roll and round over it, the raffle panel, power going out, the clipping check with the real bodies, phones.
- **El Silbon:** `art/source/pueblo/clay.py` (clay walls, palm and tile roofs) ran for the first time, `houses.py` has Widow and Baker. **Open there:** the two walls at a corner leave a thin dark gap and their painted bands don't meet; a thin upright seam shows in long front walls; the bare clay in the holes is too dark and shiny.
## 26 Dec 2026, about 7:15 AM ET: Skinwalker map, first draft (Claude for Brady)
Map of the Skinwalker (Sallow Fork), first version runs in Blender: `scripts/ServerStorage/CinemaBuilders/Double.luau`. New models: `art/source/fair/small.py` (kit HollowThings), `fair/trees.py` (kit BareTrees, also for Mothman). `fair/see.py` shows a map with its ground: first export hollow.py, rides.py, trees.py, small.py, fork/houses.py, fork/wood.py and fork/gear.py into one folder, then `blender -b -P fair/see.py -- <folder> "church:-30,7,92>-100,14,42"`. About 2 minutes.
**Not finished, next in this order:** 1. `near(x, z, r)` in Double.luau says yes everywhere in the Blender run (hides and doors are right, checked), so no trees, rocks, undergrowth or trees to topple are placed inside the valley. Find out if it is the function or `tools/luau.py`. 2. "Dead" has no row in `Forge.Surfaces`: corn, straw and dead leaves show white in the viewer. 3. The noise in `tools/luau.py` is not Perlin, so the ground looks striped only in the viewer. 4. Look at every place by day and night, only 12 mirrors hang (15 plus spare needed). 5. Then a place of its own in Studio, uploads, all map checks. After that the scripts on branch `double`.
**Not tested:** anything in Roblox, rooms, routes, walking, flicker of HollowThings read only as far as the tool printed.

### 2026-12-26 08:03 ET | bradyf81's Claude (monsters)
**First playtest batch closed (version 375, saved, not published).**
- **Bigfoot's film** is built again for his new map (`Cinema/Films/Bigfoot`): the print by the dozer, a card game and a full drum through the door, the repair, the drive out, and half of him behind a tree. The map's own lamps are dimmed near the sets while it runs.
- **Film.finish** puts whole models back before their parts. Before, half of the truck's parts ended up 380 studs away after each film.
- **In the truck** the "Get in" button no longer stays on screen.
- **Draw on a phone:** the title makes room for the list, the last line of Details is no longer cut off, and the pass isn't mentioned while nothing is for sale.
- **Seen in play:** one Bigfoot round as a survivor from the first part to the end report, and as Bigfoot a hit, the stomp and a kill, at 844x390. End texts of all five monsters fit.
- **Untested:** the finished batch with two real players (only earlier parts of it, with three), a real phone, a gamepad, sounds by ear, chase length with people.

### 2026-12-26 08:25 ET | bradyf81's Claude (monsters)
**Krampus finished as the proof monster (version 380, saved, not published).**
- **His blow:** a narrow lash with the birch from above instead of the wide sweep. Lands after 0.28 s, reaches 11 studs (was 10.5), misses whoever stands 4 studs beside him. A higher swish and a crack of twigs.
- **Basket:** big enough for a person now. New body 96202903339798, the old one is in `ServerStorage.Backup_2026-12-26_KrampusBody`. **Maps:** the copy in the lobby's glass case still has the small basket.
- **Chain:** taking it back in the wind-up works. The ring of fire was a white slab right in front of his own eyes, now it is a thin streak for him and unchanged in size for the others.
- **Kill camera:** he was black on black, now he and the basket can be seen.
- **Every monster:** standing feet go to the ground after it comes straight down. Before, they stayed where they had been in the air until the next step (`Client/Motion`).
- **New tool:** `DevTools/ArmPath` reads the path of an arm from the animation, in Edit, for `Shared/Swings`.
- **Checked:** SwingBench 14 of 14, hit, kill, cancel and throw in play at 844x390, no errors. Boots with 9 people: 18 pairs, closest two 46 studs apart, on average 86 to the next.
- **Untested:** the lash against real people, sounds by ear, the kill beside walls with the wider basket.
### 2026-12-26 08:36 ET | bradyf81's Claude (maps)
**El Silbón's new village: every model is made, and the map runs for the first time in Blender. Nothing of it is in Studio yet.**
- **Models** (`art/source/pueblo/`): `houses.py` 13 houses, the dance roof, yard walls, all with furniture (table `ROOMS`); `trees.py` 18 plants; `goods.py` 46 things for indoors; `outside.py` 55 for outdoors, from the dance floor to the cargo boat. No two surfaces lie in each other in any of them.
- **`CinemaBuilders/ElSilbon.luau` is new.** Same axes and same places as the old village, more room between the houses, six buildings he can get into and the roof on the plaza, eleven only for people. The old script is `archive/scripts/ElSilbon-first-map.luau`.
- **`Forge.luau`:** doors of wardrobes, latrines, curtains and tombs, lids of trunks, hanging lanterns, radios with a lit dial, strings of coloured bulbs (`beads`), words on boards (`words`).
- **New tool `art/source/tools/see.py`:** any map script in Blender with its ground, pictures by day and night, and test walks that say where somebody would get stuck. From the Skinwalker's Claude's `fair/see.py`. The ground is kept between runs.
- **`tools/luau.py`:** numpy's False counts as false now.
- **Untested:** everything in Studio.

### 2026-12-26 09:00 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker can be played from start to end in a test copy, with bots (branch `double`, nothing in the shared place, not published).**
- **New:** the disguise (a clone of the living avatar, lamp on the wrong side), the finisher, the mission with mirrors, generator and lit roads, blue-door houses it can't enter, a timing push at the generator, a heap of shed hair where it changed, "missing" that is told late, three new lines for the call wheel (no recordings yet).
- **Decided by us, Brady hasn't seen it:** no crawl holes, "fits through every door" is its strength instead. No husk, hair instead.
- **`main` is merged into `double`.** One conflict in `Game/Combat` (the sack count and the late announcement), both kept.
- **Tested and untested:** end of `method/builds/double.md`.

### 2026-12-26 09:10 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker has a photo for its case file** (`art/ui/photo_Double.png`): two of the same person at the fair, one holds the lamp in the wrong hand. Seen in play since the last entry: the light of the lamp takes its borrowed face away, and the monster can win a round. **Untested:** the photo on the card itself.

### 2026-12-26 09:03 ET | bradyf81's Claude (sounds)
**El Silbón's sack and the Skinwalker have their own sounds.** Four for the sack, eight for the Skinwalker, seven for its mirrors, lamp and fair. Uploaded, lines in `Shared/Audio.luau`, table in `art/source/sfx/THIRD-SET.md`. **Nothing in Studio, nothing published. Checked by program, not by ear.** Brady approved the second pass as it is.

### 2026-12-26 09:20 ET | bradyf81's Claude (Skinwalker), branch `double`
**A shot plan and a first rough opening film for the Skinwalker, its own sounds in the scripts, and an open grave behind the church.** 67 seconds in four takes, words in `plan/our-four/5-the-double.md`, no narrator recorded. The film shows a dug-open grave, and the map only had a cross, so `OpenGrave` is new and the ground is dug away under it. An organ out of tune plays at the merry-go-round. **Tested:** the map builds in the test copy, the grave looks right there. **Not tested:** the film hasn't been watched, the sounds haven't been heard in a round. Nothing in the shared place.
### 2026-12-26 09:11 ET | bradyf81's Claude (monsters)
**El Silbón swings his sack. Saved in the shared place as version 389, not published.**
- **New blow:** slow (0.56 s) and very wide, 11.5 studs. The bones clack as the sack leaves his shoulder. **Crouch after that and it goes over you;** whoever was already crouching gets the low swing. How blows work: `method/attacks.md` (new).
- **New kill:** into the sack, 2.9 s. Whatever is past the rim is hidden. The one inside sees the rim close. A friend with a flare can still save them (tried).
- **The sack fills up** with each victim: bigger to look at, a little wider and slower to swing, up to the fourth.
- **New body** for him (own sack bones, an open sack as a second mesh). The old one is in `ServerStorage.Backup_2026-12-26_ElSilbonBody`.
- **His own sounds** (third set): `SackLift`, `SackHit`, `SackDrag`, `SackShut` play in the swing, the hit and the kill. Nobody has listened to them yet.
- **Nothing sinks into the ground** (`Client/Motion`): `Motion:rests` lays a long thing on the real ground (sack, Krampus's birch), and heels, toes and hooves are kept above it, for every monster.
- **New tool `DevTools/PoseAudit`:** plays our coded moves for MapAudit's `A.poses`, in Edit. MapAudit itself had a bug with skin pulled by body parts; fixed in the place and in the vault.
- **Checked:** SwingBench 17 of 17 (El Silbón), 14 of 14 (Krampus); hit, kill, rescue, a wall and slopes in play at 844x390; no errors. Left as they are: skin folds at Bigfoot's, the Yeti's and Krampus's neck, knees and shoulders (0.3 to 0.65 studs), the Wendigo's antlers in the ice (meant that way), the tied end of the sack lying on it.
- **Untested:** real people, sounds by ear, his film with the new body.

### 2026-12-26 09:40 ET | bradyf81's Claude (maps)
**El Silbón's village is uploaded and waits for Studio. Krampus's village is begun.**
- **El Silbón, flicker check of the whole map in Blender:** 1.5 million triangles, 27 small places where two faces lie in each other. The rows of walls and rails, the chapel's niches, the jetty and the footbridge are moved apart. **Not run again since.**
- **Uploads (group's account):** houses A 78587965934653, B 87627552650195, plants 120596833929136, indoors 125420533695089, outdoors 84527264426603.
- **Krampus:** plan and who gets in where in `method/builds/krampus-map.md`. Nine buildings (`art/source/tirol/houses.py`) and 45 props (`things.py`) are made. New surfaces Snow, SnowTrod and Ice in `tools/`, not uploaded yet.
- **Untested:** both maps in Studio.

### 2026-12-26 09:35 ET | bradyf81's Claude (Skinwalker), branch `double`
**The Skinwalker's rough film has been watched and fixed, and its sounds play in a round.** The mirror shows the friend and stays black for the copy, the copy no longer floats and holds its lamp where you can see it, and no tree stands in the way of the light. The mirror's model lost a plate nobody sees in the game: new upload of FairRides 123756688015462. **Tested in the test copy:** the film as still pictures at about ten moments, the round starts after it, eight of the new sounds are loaded and playing. **Not tested:** the film in motion, sounds by ear, two real players. Nothing in the shared place, nothing published.
### 2026-12-26 09:40 ET | bradyf81's Claude (monsters)
**The ivory HUD for every monster, and El Silbón's body from Brady's design note. Saved in the shared place as version 393, not published.**
- **HUD** (`method/hud.md`): new `Client/Cues`: a dot, one line that fits the moment, a title when the hunt begins, signs that stay where he heard a noise. Serif words and thin key outlines everywhere in a round.
- **El Silbón:** more hunched, the free arm hangs dead, the head turns first, the sack goes on the old way in a turn. **He kneels over the open sack to count**, and walks bent with it held low if he moves. Held on his knees for the first 0.7 s and the last 0.45 s. The view sinks with him.
- **At a wall and on a slope** he moves back with the sack and it stands on the real ground.
- **Checked:** PoseAudit clean (stand, walk, run, count), SwingBench 17 of 17, both players' eyes in play at 844x390, boxes still open, no errors.
- **Untested:** real people, a real phone, a gamepad, a very short avatar beside him while he kneels. His film was watched once more with the new body: fine. `_G.film("ElSilbon", …)` in Edit hangs and leaves its people behind (removed); watch it in a round instead.
### 2026-12-26 11:10 ET | bradyf81's Claude (monsters)
**Second objectives, and own blows for Bigfoot, the Yeti and the Wendigo. Saved in the shared place as version 411, not published.**
- **Second objectives:** Bigfoot: winch two of three log jams loose before the truck can leave. Wendigo: the boiler goes cold, bring firewood to any car. El Silbón: ring chimes, at the end all seven sound and he has to listen (starts when his new village is in). Yeti: a real plunger to pull up and push down. Krampus waits for his bells. `Kit:several` is the same job at several places.
- **Blows:** Bigfoot swings both fists down like a hammer (0.5 s). The Yeti throws himself at you and slides on if you are gone (16 studs). The Wendigo claws short, and if that misses, long with the other arm. Each miss costs its own time. New fields in `Shared/Swings`, see `method/attacks.md`.
- **Flashlight:** a monster right in front of you was a black shape even in your beam. Fixed for all.
- **Tools:** `DevTools/RoundBench` plays whole rounds with bots and writes down every stage.
- **Checked:** whole rounds with six bots and a peaceful monster for all five (170 to 313 s), SwingBench right for all three, executions at walls and slopes as the Yeti, every new blow seen through the monster's and the survivor's eyes at 844x390, no errors.
- **Untested:** real people, a real phone, a gamepad, sounds by ear. PoseAudit still finds the head half a stud into the shoulders in Bigfoot's and the Yeti's deepest bend, as in their older moves. It can't be seen in the pictures.

### 2026-12-26 11:35 ET | bradyf81's Claude (maps)
**El Silbón's new village is in the shared place. Saved as version 413, not published.**
- **In the place:** `workspace.Maps.ElSilbon` built new at (10000, 0, 0). Changed in `CinemaBuilders`: `ElSilbon`, `Forge`, `Solids`. New: `PuebloHouses`, `PuebloTrees`, `PuebloGoods`, `PuebloOutside`, and four kits in `ServerStorage.ForgeKit`. **Backup:** `ServerStorage.Backup_2026-12-26_ElSilbonMap` (map, ground, scripts).
- **All names for the scripts are there:** `Chime1..7` (attribute `Note` is the pitch, 1 to 1.888), `Points.Flares`, `Box1..14`, `Hide1..37`, `Topple1..11`, `Doorstep1..11`.
- **Soda instead of beer,** because Roblox's content rules put alcohol under Restricted (18+). The same for Krampus's inn: an urn of hot chocolate, cups and jam.
- **Krampus:** 21 trees and rocks, 30 more pieces for rooms, mine and wood, all looked at in Blender. Nothing uploaded.
- **Tools:** `calm.py` no longer makes boards longer.
- **Checked:** see `method/builds/el-silbon-map.md`. **Untested:** a round on the new village, his film's camera spots there, phones, real people.

### 2026-12-26 12:01 ET | bradyf81's Claude (monsters)
**One thing each monster can't stand, a moment for the last survivor, and the Yeti's weak side. Saved in the shared place as version 418, not published.**
- **Things they can't stand** (`method/things-they-hate.md`): Krampus a hand bell, El Silbón a whip, the Wendigo a pot of hot fat, the Yeti burning juniper, Bigfoot a flash camera. In chests or lying about, one hand: a flare or this, used with the same key. Each buys distance, frees somebody he is killing, and never takes him out of the game. New: `Game/Charms`, `Client/Charms`, `CinemaBuilders/CharmKit`, `Config.Charms`.
- **The last survivor** (`method/last-survivor.md`): when one of several is left, first light comes in 90 seconds, and whoever is alive then gets away. He hears their heart every 12 seconds. The clock stands still where he can't get at them. The sky gets light. New: `Game/Last`, `Config.Last`.
- **Yeti:** running down a slope his hair falls over his eyes and he is slower.
- **Fire that looks like fire:** `art/ui/flame.png`, a flame in 16 pictures, because Roblox's own looks like brown smoke in front of snow. Free for the maps too (`Art.Flame`).
- **No alcohol:** the Yeti's thing was a jug of beer first. Roblox puts that under Restricted (18+).
- **Tools:** F2 has "What he hates". `RoundBench` got `stage`, `hated` and `feel` to try things by hand.
- **Checked:** all five through the survivor's and the monster's eyes at 844x390, saving somebody with it, finding it in a chest and swapping it for a flare, the last survivor on Bigfoot's and El Silbón's map, no errors.
- **Untested:** real people, a real phone, a gamepad, sounds by ear. Whip and bell use stand-in sounds.

### 2026-12-26 12:11 ET | bradyf81's Claude (monsters)
**El Silbón's new village played through, and his film fits it.** Saved in the shared place, not published.
- **Round** with six bots and a peaceful monster: 197 seconds, bones and then the chimes, no errors.
- **Film:** all four shots stand right in the new village. The shut door with the bone in front of it is made again for the smaller doorway (`Door` in `Cinema/People`), with more light so that his shadow on it can be read. The lantern at the grave is softer on pale avatars.
- **Untested:** real people, a hunting monster on the new village.

### 2026-12-26 12:46 ET | bradyf81's Claude (monsters)
**Two real windows, the first chase numbers, analytics, and Mothman's body.** Saved in the shared place, not published.
- **Two real windows against each other:** burning fat slows the Wendigo, the bell breaks a hold of Krampus's chain, the last survivor's two screens are right. No errors.
- **Chases** (`R.hunts` in `DevTools/RoundBench`: a bot monster against six bots, four minutes each; average seconds, got away, caught): Krampus 11 s, 5, 6. El Silbón 15 s, 18, 5. Bigfoot 23 s, 0, 4. Yeti 9 s, 1, 0. Wendigo 14 s, 10, 3. Together 34 of 52 got away. The goal is 20 to 40 seconds and about half. Bots don't loop round houses or cut corners as people do, so nothing is tuned from this alone: `Shared/Balance` and F2 have the sliders.
- **Analytics** (`Game/Tally`): in a published server, rounds, chases and tools are counted (Creator Hub > Analytics > Explore: RoundSeconds, ChaseSeconds, ToolUsed). Nothing about who it was. Not in Studio, not in rounds with bots.
- **Mothman's body:** built new from the sheet, `art/source/mothman`. The wings are one sheet on a net of 17 bones a side and can be open, folded or a cloak (`Client/Wings`). Old body: `ServerStorage.Backup_2026-12-26_MothmanBody`. His ability, mission and film are still the old ones, so he stays out of `Config.Ready`.
- **Untested:** analytics in a live server, Mothman in a round.

### 2026-12-26 13:45 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker has a new mission, in Brady's order: a first job, a second job, then an ending.** In a test copy and on branch `double` only. Nothing in the shared place, nothing published.
- **Out:** mirrors, stands, generators. Brady: too complicated, and jobs that keep everybody in one area make hunting too easy.
- **1. Paint the doors blue** (11 houses, 4 to 8 needed). It can't cross a blue door in any shape. It can claw the paint off twice a round.
- **2. Burn its nests** (10 places, 2 to 5 needed, three spare). Each one makes it scream, shows it to everybody for 3 s, breaks its disguise, and makes every later disguise 6 s shorter.
- **3. Get out** by any of three roads, over 300 studs apart.
- New models: houses with plain doors, paint can, brush, blue strokes, nest. Film takes 3 and 4 are about the doors now.
- **Tested** with bots to the end, as survivor and as monster. **Not tested:** two real players, touch, gamepad, the film in motion, the map tools after the changes. **Waits for Brady:** a yes to mission, story and look, before the narrator is recorded.
- Details: `plan/our-four/5-the-double.md`, `method/builds/double.md`.

### 2026-12-26 14:02 ET | bradyf81's Claude (maps)
**Krampus's village stands in a test copy and is nearly through its checks. Nothing in the shared place yet, nothing published.**
- **All nine houses, 60 props, 21 trees and rocks** are uploaded and built: about 10,100 parts, 57 hiding places, 21 boxes to search, 14 things to push over. Ids and how to build it again: `method/builds/krampus-map.md`.
- **Every house, barn and doorway is free** for a body 2 wide (people) and for one 4.6 wide and 11.5 high (him) where he is meant to get in. The bakery's front door now hangs on the other post, because its leaf shut half the shop off.
- **Three mountain gates** close the roads out of the valley, shut by the snow. Scenery only: this map needs an ending, no way out.
- **Boots:** one pair at each of 18 different places instead of two at each of eight doors (barns, the bee house, the fishing hut and a wayside shrine have one now), after the research in `plan/DEAD-BY-DAYLIGHT.md`.
- **Three places to start for each side:** `Points.SurvivorSpawns`, `SurvivorSpawnsB`, `SurvivorSpawnsC`, `CryptidSpawn`, `CryptidSpawn2`, `CryptidSpawn3`. The rounds still use the first ones.
- **Flicker check over the whole map** (MapAudit, six minutes): beams inside walls, doorsteps level with floors, stairs, wardrobe doors in walls. Fixed in the models, not looked at again yet.
- **New tools:** `tools/flicker.py` finds flickering faces in Blender before an upload, `tools/Doors.luau` finds what stands in a doorway.
- **Bigfoot:** a rope bridge over a gorge in the south west is modelled as his second way out (`art/source/fork/gear.py`), not in the map yet.
- **Untested:** walking with characters since the last changes, bots, a round, his film there, phones, real people.
### 2026-12-26 14:02 ET | bradyf81's Claude (monster odds)
**The odds panel is down to the percentage, the pass and the boost.** Brady: *"this like thing that shows too much stuff is so dam complicated"*.
- **Gone:** tickets, "Details", the list of everybody, the switch "Be the monster". **New:** "2x Monster" over the head of pass owners in the lobby. The buttons say how long each lasts: "forever", "until picked".
- **The draw itself is the same.** How Murder Mystery 2, Survive the Killer, Flicker and Forsaken do it: `plan/MONSTER-ODDS.md`.
- **Changed:** `Client/Odds`, `Game/Odds`, `Game/Chance`, tests, simulation, preview. Only on the branch. **Tested** outside Studio, 568,500 checks. **Untested:** the new panel and the sign in the game.

### 2026-12-26 14:14 ET | bradyf81's Claude (monsters)
**Dead by Daylight research, El Silbón's end, a slam you can jump, Mothman's dive, and the numbers of every round.** Saved in the shared place as version 433, not published.
- **`plan/DEAD-BY-DAYLIGHT.md`:** what makes it work, our eight monsters side by side with what is legend and what is ours, every mission against the list, and a plan for skill, balance and variety. **New rules 11 to 14 in `plan/NEXT.md`** (Brady).
- **El Silbón:** the seven chimes ring, he kneels, counts his bones one last time and falls to dust. Only the sack stays.
- **Bigfoot:** jump as the dust of his slam reaches you, and you keep running.
- **Mothman:** dive, claw, kill and the storm lamp that draws him off. Not in the draw yet, his mission is missing.
- **F2 > Results:** who won, how long, caught, got away, length of a chase, blows that hit.
- **Monster odds:** the simpler panel from the odds thread is in. `Selling` stays false.
- **Untested:** real people, a real phone, the sums over all servers (only in a published game), a whole bot round with El Silbón's new end.
### 2026-12-26 14:11 ET | bradyf81's Claude (monster odds)
**The two odds items are called "2x Odds" and "Boost Odds" now,** on the buttons and on the Creator Dashboard. The pass says "Double the odds of being the monster, forever" instead of percentages (Brady). **Changed:** `Client/Odds`, `Game/Odds`, a test, the preview. **Tested** outside Studio. **Untested:** in the game.

### 2026-12-26 14:14 ET | bradyf81's Claude (monster odds)
**The odds panel has no boxes any more.** Ivory serif letters and one thin line, like the screen during a round. Brady: *"they need to be more lowk ... too dam blocky, it doesn't fit into our story at all"*. **Changed:** `Client/Odds`, preview. **Tested** with stand-ins outside Studio: every text and a press. **Untested:** in the game.
### 2026-12-26 14:27 ET | bradyf81's Claude (rewards)
**A currency, levels, looks to unlock and three lists for the lobby's wall** (Brady, 26 Dec), on branch `rewards`, not in the shared place yet. All of it: `plan/REWARDS.md`.
- **Evidence** is paid after each round, for both sides: going in, jobs, saving somebody, shaking the monster off, getting away, catches, the win. Standing still pays nothing.
- **Levels** show how much somebody plays. **Looks** (six lights, five monsters) are only for the eye. **Lists:** most caught, most work done, most times out, this week and all time.
- **New scripts:** `Game/Pay`, `Game/Purse`, `Game/Boards`, `Shared/Looks`, `Client/Purse`. **Single lines in** `Game/Round`, `Combat`, `Charms`, `Kit`, `Client/Night`, `Odds`, `Start`. `Game/Save` has new fields, old records still load.
- **Tested** in Studio with bots: rounds on both sides, a level up, buying, wearing, wrong requests, phone size. **Untested:** real people, the real data stores, a real phone, a gamepad, the sounds.

### 2026-12-26 14:33 ET | bradyf81's Claude (monsters)
**Version 436 in the shared place (not published): the odds panel without boxes, and Mothman's mission on stand-ins.**
- **Mothman:** power on at any N boxes (fuses of 15, 30 and 60, then the main switch), any of three ways over the river, then cross before the bridges fall. Played through three times with bots. **His new map is missing**, so he stays out of the draw. On the old map bots wade through the river: the new one has to stop that.
- **Odds panel:** the right side of the screen gets darker behind it, so the small lines can be read on a phone. `Selling` stays false.

**Written, NOT in the place and NOT tested yet:**
- **Krampus:** boots, then ring any 3 of 4 small bells, then every bell rings and he is driven out. His bowls of sweets are off (`Sweets = false`).
- **Bigfoot:** once the truck runs, the rope bridge opens too.
- **A second chance** (`Game/Second`): the first catch isn't the end. They come to far from the monster, and a friend has 60 s to help them up. F2 > Balance > "Second chance" = 0 brings the old rule back.
- **Start places:** several per map, never the same twice in a row (`Game/Round`, attribute `Starts`).
- **Rewards** merged into main.

**New rule from Brady:** every monster is equally complicated. One attack, one ability, one passive, one thing it can't stand. New things replace, they are never added on top: `method/monster-styles.md`.

### 2026-12-26 14:31 ET | bradyf81's Claude (sounds)
**Brady approved the third set of sounds, nothing to redo.** The four mirror sounds are marked as unused in `Shared/Audio` (comments only) and in `art/source/sfx/THIRD-SET.md`, because the Skinwalker's mission has no mirrors any more. Nothing in Studio.

### 2026-12-26 14:50 ET | bradyf81's Claude (Skinwalker)
**Brady approved the Skinwalker's mission** ("Mission good", passed on by the coordinator). On branch `double`, nothing in the shared place.
- **Film** without mirrors, with a new scene at a burning nest, 68 s. Six stills are with Brady. No narrator before the yes.
- **Bag of salt:** the one thing it can't stand. Model, icon, rules.
- **It never answers:** its repeated calls are off (`Ability.Calls`).
- **Fairness:** three doors stood 40 studs apart, one is out. At most 7 of 10 are needed.
- **Fixed:** a face was shown as learned a moment too early. The roads use the shared `Game/Leave`.
### 2026-12-26 14:41 ET | bradyf81's Claude (rewards)
**Full pay for small groups of friends.** From three real players on, private servers too. Two players get half. The lists still only count public rounds with four or more. The coordinator's pick, Brady can change it: `Config.Pay.Full`.
- **New limit:** a hunt pays at most 15 for each of its minutes (`Minute`). Without it three friends who arrange their rounds earned up to 3.1 times a normal lobby, now at most 1.4 times. The table is in `plan/REWARDS.md`.
- **Changed:** `Config.Pay`, `Game/Pay`, `Game/Purse`, one line of text in `Client/Purse`. **Tested:** the arithmetic, 100,000 made-up nights in Studio, all lines add up. **Untested:** the new version in a whole round.

### 2026-12-26 14:55 ET | bradyf81's Claude (maps)
**Version 440 in the shared place (not published): Krampus's new village, Bigfoot's rope bridge, the lobby's record wall.**
- **Krampus:** all of it new, in the way of El Silbón's village: `method/builds/krampus-map.md`. Every name the mission and the film ask for is still there. New: `Bell1..4`, three dens and three groups of start places. The survivor groups carry `Starts` = the dens they go with.
- **Bigfoot:** a gorge in the south west with a rope bridge (`Exit1`, `Bar1`, `ExitLamp1`), and 28 dead trees to push over instead of 14. Built onto the standing map with `require(CinemaBuilders.Bigfoot)(centre, "Bigfoot", "gorge")`. Nothing his film uses was moved.
- **Lobby:** `BoardCaught`, `BoardJobs`, `BoardSurvived` in an oak wall on the east side, `require(CinemaBuilders.Archive)(Vector3.zero, "Lobby", "records")`.
- **Backups:** `Backup_2026-12-26_KrampusMap`, `Backup_2026-12-26_BigfootGorge`, `Backup_2026-12-26_LobbyRecords` (scripts, map and ground).
- **Tested** in a test copy: walks with characters through all houses, ways for a body of his size, the bridge with a person and with a body of the monster's group. **Untested:** rounds, bots and film on the new village, phones, real people.

### 2026-12-26 15:01 ET | bradyf81's Claude (monsters)
**Version 444 saved in the shared place, not published.** On top of the maps thread's 440 and the rewards.
- **Krampus** (`Scenarios/Krampus`): boots, then 3 of 4 small bells, then he is driven out and his basket stays. Sweets off (`Config.Cryptids.Krampus.Sweets`).
- **Bigfoot:** the rope bridge opens as a second way out when the truck runs (`Game/Leave`). `Ward.join` now runs for every map in Round, parts named "Ward" get their group there. Before that the Ward stopped survivors too.
- **Second chance** (`Game/Second`): works, **off** (`Config.Second.On = 0`). Brady: only if balance needs it.
- **Wendigo:** seven passenger lines who are still out there, a survivor's line at most once in 60 s.
- **El Silbón:** four bones as real models, tinted. **Mothman:** two features cut back to scenery.
- **HUD:** the objective is never cut off after one line, no monster HUD during an ending. Whoever has left watches the others instead of blue emptiness.
- **Lobby:** the three lists hung behind the front of the wall, now at x 55.85.
- **DevTools/RoundBench:** `R.versus` plays whole bot rounds with a slider at two values in turns.
- **Tested** alone with bots at phone size, both sides of Krampus's and Bigfoot's endings. **Untested:** two real people, a phone, by ear, DataStores live, the second chance from the monster's side.
- **Next:** weather that differs from round to round (`Shared/Weather`), not for the Wendigo and the Yeti.
### 2026-12-26 15:01 ET | bradyf81's Claude (sounds)
**The Skinwalker's new mission has its sounds: eight names for blue doors, the burning nest and salt.** Uploaded, lines in `Shared/Audio.luau`, table at the end of `art/source/sfx/THIRD-SET.md`. Nothing in Studio, nothing published. **Checked by program, not by ear,** Brady gets a video.

### 2026-12-26 15:05 ET | bradyf81's Claude (rewards)
**The three lists count small groups and private servers too** (Brady: *"u dont need to make it not count for leaderboards"*). Full pay from three real players stays.
- **Two things don't count:** hunts that end in under 3 minutes (`Config.Pay.Listed`), the cheap way to farm catches, and rounds with bots on a live server. `Config.Pay.People` is gone.
- **Changed:** `Config.Pay`, `Game/Purse`. **Tested** in Studio with the real code and made-up players, with the switch for live servers on: 2, 3 and 8 players, 2:59 and 3:00, with bots. **Untested:** the real data stores.

### 2026-12-26 15:10 ET | bradyf81's Claude (monsters)
**Version 448 saved in the shared place, not published: weather that differs from round to round.**
- `Shared/Weather`: Bigfoot and Mothman as usual, clear, fog or rain; El Silbón light rain, clear or dust; Krampus as usual, clear, fog or snowfall. Never the same twice in a row on a map. Only light, air, particles and sound, the same for both sides. **The Wendigo and the Yeti keep theirs** (their missions need it), and films keep the weather they were made in.
- F2 > Next round has a row to choose it. A map without a list keeps its own look, a new map gets one by adding a list.
- **Learned:** taking the haze away makes a night darker, not clearer, because the haze is what the tree trunks stand out against. A clear night needs two to three times the moon and more light from the sky.
- **Also in it:** the rewards thread's d4e76b9 (small groups count for the lists).
- **Tested** by eye on all four maps at phone size. **Untested:** a weak phone, by ear, a hunt with a real person in fog.

### 2026-12-26 15:13 ET | bradyf81's Claude (sounds)
**Brady approved the sounds for the Skinwalker's new mission** ("Skinwalker sounds r good"). They may go into the game with the next save. Only notes changed.

### 2026-12-26 15:27 ET | bradyf81's Claude (Robux items)
**Two monsters in one round, the item for it, and a menu to choose your monster: written on branch `extra-monsters`, unfinished and paused.** Usage is tight, and the first eight monsters come first.
- Brady changed the plan at 15:08: one item only, a second monster for 299, a copy of the mission's monster. The survivors get less to do then, and no screen says so.
- **Not in the shared place, nothing for sale, no product or pass created.**
- **Tested:** the server scripts and the round screens compile in Studio. **Untested:** everything else. The bot rounds don't count, my test copy had no ground and everybody fell out. The lobby screens were never loaded.
- Where to continue: `plan/ROBUX-ITEMS.md` on that branch.

### 2026-12-26 15:30 ET | bradyf81's Claude (films)
**The opening films: planned, narrator recorded, then paused** (Brady: monsters, maps, skills and animations first, cutscenes and sounds after that).
- New `plan/FILMS.md`: old films against today's missions, shot plans for Bigfoot, Krampus and El Silbón, and where to go on.
- Nine new narrator lines for the second jobs of Bigfoot, Krampus, El Silbón and the Wendigo, cut by `art/source/roll/films.py`. Checked by speech recognition. **Not uploaded, not in the game.**
- **No film script changed.** In a test copy only Bigfoot's first take was looked at on the new map: it fits. Krampus's camera places all have to be set again.

### 2026-12-26 15:59 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker is ready for the shared place, and its opening film is finished.** Everything on branch `double`, merged with main. Nothing in the shared place, nothing published.
- **Film:** narrator, approved sounds, current map, fewer words. Sent to Brady as a video.
- **Tested in the test copy:** two real clients (copying, turning back, hits, finisher, clawing a door), one whole round of bots with it hunting. Details: `method/builds/double.md`, last section.
- **Changed in a shared script:** `Client/Night`, no own hands while `Masked`.
- **Untested:** touch, gamepad, ten people, two of the new sounds by ear.

## 26 Dec 2026, 16:31 ET: ready for Brady's playtest, version 455, saved and not published (Claude for Brady)
- **The Skinwalker is in the shared place** (map at x 22000, body, kits, brush and paint can). He stays out of `Config.Ready`; F2 lists him now, like every monster that isn't in the draw.
- **His map had one door instead of eleven at first:** the notes modules of his five kits (`BareTrees`, `FairRides`, `HollowHouses`, `HollowThings`, `BluePaint`) were not in the repo. They are in `ServerStorage.CinemaBuilders` now, in the repo and in the place. A kit without its notes builds without any error and loses doors and blocks.
- **Two faults after the merge, fixed:** `Views/Double` was missing in the place, so he was played from behind instead of through his eyes. And his long arms held the lamp while he wore a borrowed face: `Client/Night` asks `View.face()` now.
- **Yeti:** an invisible beam over all three ways out hung 4.2 to 5.3 studs over the ground and stopped people who are 5 tall. Raised by 2.6 (`HimalKitNotes` and the map).
- **Bots** wear muted trousers too. White ones burned out in every torch.
- **Six gameplay videos** for Brady: Bigfoot, Krampus, El Silbon, Wendigo, Yeti, Skinwalker.
- **Tested:** every one of the six from start to end with bots, and both sides of the Skinwalker: painting, burning, leaving, learning a face, folding, turning back, both hits, the finisher. After the merge the other five were only started again, without an error.
- **Not tested:** the six with real people after this merge, phone, gamepad, the salt in this place.

## 26 Dec 2026, 16:55 ET: the Wendigo's new map is finished, not in the shared place yet (Claude for Brady)
- **Why:** Brady wants every map redesigned, and "it should be easier for the wendigo to go around to the other side of the train". He gets round it at four places now, 49 to 95 studs from one side to the other.
- **What:** a railway siding in deep snow, made new in Blender: train, 12 buildings, 67 smaller pieces, 22 kinds of trees. Five buildings and the tunnel are open to him, seven and the train only to people. Everything about it, with asset ids and how to build it: `method/builds/wendigo-map.md`.
- **Last fixes today:** walls that had closed the windows of the section house, flicker in the log houses, the tunnel and between two cars, signposts without words, a stable gate the route finder thought was shut, fallen trunks with one end in the air.
- **Changed for every map:** `CinemaBuilders/Forge` looks for a note called "Kit/Piece" before "Piece". `Solids` leaves bare tree trunks and birch boughs alone. `tools/carpentry.py` can have two windows one over the other. The maps that already stand are not touched by it.
- **New in the repo:** the notes of all map kits (`PineGear`, `TirolHouses` and so on), which had only been in the places, and `tools/BenchTools.luau`. `method/MAPS-REMAKE.md` has a table of what can be reused.
- **Tested:** in a test copy without the game's scripts, see the log. **Not tested:** a round, the game's bots, the film, a phone, people.
- **Next:** the monsters' Claude puts it into the shared place. The Yeti's map and the passes over the Wendigo and the Yeti wait for Brady's playtest.

## 26 Dec 2026, 17:08 ET: the Wendigo's new map is in the shared place, version 458, saved and not published (Claude for Brady)
- **Built as handed over** (`method/builds/wendigo-map.md`): 12,448 parts, 152 lights, no missing models. Old map kept in `ServerStorage.Backup_2026-12-26_WendigoMap3`; version 455 is the place before it.
- **His opening film broke on it, fixed** (`Films/Wendigo`): trees are loose meshes now, not models called Birch or Spruce, so the tree he stands behind was missing and the film stopped with an error. And the snow grave showed a black box, because the film made every part of it visible, also the `Solid` nobody should see.
- **Digging somebody out** switches the `Solid` of the mound off, or an invisible step stayed behind (`Scenarios/Wendigo`).
- **Played with bots, no script errors:** as a survivor calling, digging out, firewood, boarding, "The survivors won"; a chase with flare, hit and catch. As the Wendigo the voices, chase, first hit, finisher, and the round won. One of each job was done by hand, the rest and the last catches were skipped ahead with F2. At the cars he stands in the door and can't come in.
- **Not tested:** real people, phone, how the balance feels on the new map.

### 2026-12-26 19:55 ET | bradyf81's Claude (tasks)
**Plan only, nothing changed in Studio:** `plan/TASKS-ANYWHERE.md`, Brady's new shape for every mission (tasks in any order all over the map, a final in 2 or 3 places, each escapes for themselves), worked out for the Wendigo first. Brady wants to see all tasks before anything is built. Nothing of it is tested.

### 2026-12-26 20:36 ET | bradyf81's Claude (tasks)
**The shared pieces for all six new missions, and the Wendigo's mission on them.** Asked for by Brady (26 Dec, 19:53 and 20:12 ET). In the shared Studio place in Edit, **not saved yet**, backups `Backup_2026-12-26_Tasks1` and `Backup_2026-12-26_Tasks1_scripts`.
- **New:** `Game/Anywhere` (two kinds of work in any order, count by lobby size, one spare each, two final places, the scent), `Client/Closing` and `Client/Closings/Wendigo` (a film of 7 s after the hunt: engine, handcar, nobody), `CinemaBuilders/WendigoTasks` and `SidingSignal` (seven signal fires, shelters, handcar moved to x 232), `art/source/siding9/signal.py`, the pine torch in `charms.py`.
- **Changed:** `Game/Leave` (ways opened by work, everyone out on their own), `Kit:marker` (a picture, and he can see it), `Spots` (`only`), `Bots` (searches where work is left), `Round`, `Client/Hud`, `Senses`, `Night` (`sight`: the Wendigo sees further in his storm), `Eyes`, `Effects`, `Story` (escaped or missing), `Jobs` (`SignalFire`, `Coal`, `HandCar`; `Firewood` is gone), `Config` (lobby 3 to 8, torch instead of hot fat).
- **Tested:** two rounds as a survivor over both ways out, no errors. **Not tested:** his side, bots that hunt, 8 players, "nobody got out", the deed.
- New page `method/map-strategy-check.md`, how-to in `plan/TASKS-ANYWHERE.md`.

### 2026-12-26 21:25 ET | bradyf81's Claude (Bigfoot)
**Bigfoot's new mission, work in progress. Not handed over yet: don't put it into the shared place before the line in `MESSAGES.md`.** Asked for by Brady (26 Dec 2026, 20:12 ET).
- **New:** `Scenarios/Bigfoot` (winch 5 log jams, mend 5 pumps, then the truck or the rope bridge), `Game/Flood` + `Flood.server` (the creek and the road stand under water and fall with every job), `Client/Closings/Bigfoot`, pump kit in `gear.py`, four symbols (`art/ui/icons_fork.py`), builder step `"flood"`.
- **Changed, shared:** `Client/Work` (`pour` can show another model than its item; `whole = true` keeps everything the place belongs to in the picture), `Shared/Jobs`, `Art`, `Audio`, `Config` (his blocks), `Charms` on both sides (a charm with `Shots`: three weak flashes in one camera), `Night` (his `sight`).
- **Tested in a test copy:** every job by hand in one round with 7 bots, both ways out, the 75 seconds. **Not tested:** the camera, his side, bots that hunt, whole rounds, the closing films after their last change.

### 2026-12-26 21:20 ET | bradyf81's Claude (tasks)
**The Wendigo's new mission is played from both sides and saved in the shared place, version 471. Not published.** Waits for Brady's playtest.
- **Changed since 20:36 ET:** work takes longer (task 10 to 15 s, a way out about 20 s); the line runs on through a cutting in the hill, so the handcar has somewhere to go; fires are orange and seen from further; at the engine you pull a lever, at the handcar you see the one you pump (`Jobs`: `eyes`, `lever`); the zones of both ways out are larger; `Anywhere.final` has `step`; `Reel.marks` draws the markers for recordings.
- **Repaired:** three start places of the survivors were inside a boulder (`SurvivorSpawnsB` 6 to 8); the bot hunter stood at a house it can't enter for minutes; somebody who had just freed the handcar could stand one step outside the zone and not get away.
- **Tested, all with bots:** whole rounds with a hunting bot, head start 3 s instead of 25. Two survivors: 181 s, one caught, the other lasted until first light. Seven survivors: 257 s, six got away; an earlier one had five of seven caught when I stopped it. By hand: digging, fire, engine, handcar, the closing film "Cart", the voices, the first hit and a catch, the scent (after 45 s with nobody near), a thrown torch.
- **Not tested:** real people, a phone, a gamepad, the closing film "Lost" played through at the end of a real round, the opening film after the map changes. The opening film still tells the old mission. Only the Wendigo's own scripts and the shared pieces are in the place, none of Bigfoot's.
- **Backups:** `Backup_2026-12-26_Tasks1`, `Backup_2026-12-26_Tasks1_scripts`.

### 2026-12-26 21:24 ET | bradyf81's Claude (tasks)
**The Wendigo's closing film "nobody got out" has a clear picture now; the shared place is version 472, not published.** He stood behind a lamp post. The windows of the car go dark one by one, then only his shape is left. Looked at in the game. The old opening film also runs from start to end on the changed map (68 s, no errors; three pictures looked at). Still open from the entry above: real people, a phone, a gamepad.

### 2026-12-26 21:35 ET | bradyf81's Claude (Bigfoot)
**Bigfoot's new mission is finished in the repo and handed over. Not in the shared place yet, not published.**
- **Changed since the last entry:** the camera keeps him from hitting anybody for 1.3 s (`Blind` in `Config.Charms.Bigfoot`, used in `Game/Charms`): before, a blow he had already begun still landed. The truck's lamps are 1.6 instead of 16, they burned the yard white. The survivor in the film "Dawn" no longer hides him. A flare no longer lies under the truck.
- **Tested in a test copy, with bots:** 3 survivors, he stood still: all out, 159 s. 7 survivors, he hunted: 2 out, 3 caught, 2 left behind, 277 s. The water is back up at the next round. All four closing films. A winch and a pump again after the newest shared pieces were merged in, no script errors.
- **Not tested:** real people, phone, gamepad, sounds by ear, a whole round with a person as Bigfoot.
- Numbers and how to install it: `method/builds/bigfoot.md`, "The flood". His opening film is off until after Brady's playtest.
### 2026-12-26 21:33 ET | bradyf81's Claude (Krampus)
**Krampus's new mission is finished and handed over. Not in the shared place yet, not published.** Asked for by Brady (26 Dec 2026, 20:12 ET). How it works: `method/builds/krampus.md`, "His mission since 26 Dec 2026, evening".
- **New:** `Scenarios/Krampus` (fill the boots, light the shrines, ring one of two big bells), `Client/Closings/Krampus`, shrine, belfry, sweets and the saint in `art/source/tirol/saint.py`, four symbols (`art/ui/icons3.py`), the layout in `CinemaBuilders/Krampus`.
- **Changed, shared:** his blocks in `Shared/Jobs` (`Present`, `Shrine`, `BigBell`), `Art`, `Config`, his `sight` in `Client/Night`, `DevTools/WorkBench`. His whip and chain are as they were.
- **Tested in a test copy, all with bots:** both kinds of work and both bells by hand, no errors. Whole rounds with a hunting bot, head start short. Eight players: 183, 195 and 234 s, the bell rang every time, with 6, 3 and 3 of 7 left. Three players: 117 s, he won; one more he won too, but its time is worthless, a bot was stuck in the lobby. A round from his side without hunting, with the bell at the church and the closing film. `main` with Bigfoot's changes merged in runs without errors.
- **Found:** the monster's own player couldn't see any closing film, see `MESSAGES.md`. The repair is tested, but only in my copy.
- **Not tested:** real people, a phone, a gamepad, "nobody got out" at the end of a real round (the film was played by hand), flicker on the new models, `Doors`, `Rooms` and `Walk` after the change. The pair of boots at the workshop was moved last and nobody has looked at it since. The opening film still tells the old mission.

### 2026-12-26 21:55 ET | bradyf81's Claude (tasks)
**Bigfoot's and Krampus's new missions are in the shared place, version 478, saved, not published.** Both wait for Brady's playtest, like the Wendigo's.
- **How:** as written in their handovers. Bigfoot: 7 new pieces in `ForgeKit.PineGear`, builder step "flood" on the standing map (it also took away one rowan that stood in the way). Krampus: three uploads into `ForgeKit.TirolThings`, the whole map built again with exactly the counts his Claude named.
- **Repaired or added on the way:** the monster's own player sees closing films now, for every monster (`Cinema/Hands`), without the brackets of the chain in them (`Client/Chain`); your own flashlight is off in a closing film (`Client/Night`); the key for the camera shows how many flashes are left, "Flash 3" (`Client/Hud`); "The truck runs. Climb on the back", because cranking it alone doesn't get you away; the boots are always seen from the toes (`face` in `Shared/Jobs`), from the side the circles missed them.
- **Tested here, with bots:** Bigfoot: winch, a pump, the crank, away on the truck, one catch as him, a whole round with a hunting bot (264 s, 3 of 7 got away). Krampus: a shrine, boots, the mine's bell, both closing films, one catch as him, a whole round with a hunting bot (201 s, 4 of 7 were left when he was driven out). A fire on the Wendigo's map afterwards. No script errors.
- **Not tested:** real people, phone, gamepad; the rope bridge and the camera in this place (his Claude tested both in the copy); the number on the camera's key hasn't been looked at.
- **Backups:** `Backup_2026-12-26_BigfootTasks`, `Backup_2026-12-26_KrampusTasks` (with the ground, `Terrain`), each with a second folder `.._scripts`.

### 2026-12-26 22:45 ET | bradyf81's Claude (El Silbón)
**El Silbón's new mission is built, tested with bots and handed over. In `main`, not in the shared place yet, not published.**
- **The story:** he killed his father and has to carry the bones. His father's are on the doorsteps. Bury them, ring the chimes to give him his notes back, then one player plays his whole tune at the chapel or the school. He counts once more, the bones are missing, the sack bursts, he is dust. Everybody still alive has won.
- **Map:** six graves instead of one, nine chimes, three more doorsteps, two rows of bells, six more pieces of path. The look stays.
- **His swing:** no ducking any more. Sprint out of it while he winds up, 0.95 s. Every body in the sack: 0.1 s slower, 1.2 studs longer, up to five. Measured with `SwingBench`: 0.4 to 0.5 s to start sprinting with 0, 3 or 5 in the sack.
- **Closing films** (`Client/Closings/ElSilbon`): `Out` and `Lost`, 8 s each.
- **Bots:** as El Silbón they no longer swing at somebody who is outrunning them.
- **Tested in my copy:** three whole rounds with a hunting bot (3, 7 and 7 survivors; survivors won all three), both sides by script, both films on both screens, 13 of 13 swing cases with a full sack, 9 of 9 with an empty one before the bots ran out. No script errors.
- **Not tested:** real people, phone, gamepad, two real clients. The tune at the school was not played by hand. Whether he is strong enough can only be said after people played him: bots nearly always sprint in time.

### 2026-12-26 23:00 ET | bradyf81's Claude (tasks)
**El Silbón's new mission is in the shared place, version 481, saved, not published.** With the Wendigo, Bigfoot and Krampus that makes four of six.
- **How:** as in his Claude's handover, map built again: 6 graves, 9 chimes, 2 places for the tune, 14 doorsteps, no missing models. 6,214 parts instead of 6,211, harmless.
- **The end screen has a second wording:** a monster with `Deed = true` in `Shared/Config` (El Silbón, Krampus) shows "Survivors won" and "survived", because nobody leaves there. Otherwise "Survivors escaped" and "escaped" as before.
- **The hint under a job is short now:** "Walk away to stop. He hears a slip". The long one ran under the keys.
- **His start point moved** from (-134, -152) to (-130, -142) and looks at the village: he stood with his face in a dead tree. Old flaw, in the builder too.
- **Tested here, with bots:** a bone, a chime, the tune at the chapel, the end screen; his start and his view; the film `Lost` on the survivors' screen; a whole round with a hunting bot (220 s, 5 of 7 survived, 15 chases, 4 hits). No script errors.
- **Not tested:** the end screen of Krampus with the new wording, the tune at the school, real people, phone, gamepad. My scripted hunter never hit anybody in 110 s, the hunting bot did: he can only be judged with people.
- **Backups:** `Backup_2026-12-26_SilbonTasks` (map and ground), `Backup_2026-12-26_SilbonTasks_scripts`.

### 2026-12-26 23:15 ET | bradyf81's Claude (notes)
**The plan has a table of what every part has to pass** (`plan/README.md`), and `CLAUDE.md` tells Brady's Claudes to run Brady's standing checks by themselves. Brady: these things "should go into the game plan" of every game. Notes only, nothing in Studio, nothing tested.

### 2026-12-26 23:55 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker's new mission is finished, in `main`, not in the shared place yet.** Brady said yes to the plots of all six and "go ahead and build all 6 simultaneously".
- **New:** paint front doors blue and burn its nests, in any order, all over the map, one spare each; then a chained gate on one of two roads, 21 s for one pair of hands, what is done stays done. Whoever gets through is out and watches; the first one out starts 75 s for the rest. Closing films for a win, first light and a loss.
- **Map:** three gates, one road a round under rocks, more to hide in and push over near the work, five starts for the monster out of the survivors' sight.
- **Repaired on the way, shared:** people stood twice on the end screen when a closing film has copies of them (`Client/Story`); a monster's own player saw every closing film too bright (`Client/Night`); the bot never hit anybody because it disguised itself in the middle of a chase (`Game/Bots`); every wood pile on every map flickered (`CinemaBuilders/Forge`, heals when a map is built again).
- **Tested with bots:** all jobs by hand and at phone size, both sides, salt, films, whole rounds: 2 survivors 1 out, twice (before the jobs got longer); 7 survivors 6 and 4 out in 260 and 278 s. No script errors.
- **Not tested:** real people, a real phone, gamepad, sounds by ear, a whole round with a person as the Skinwalker, three players after the last change of the numbers.
- **Its opening film stays as it is.** It doesn't show the gates, nothing in it is wrong.

### 2026-12-26 23:59 ET | bradyf81's Claude (monster odds)
**Icons for the two items that are for sale:** one Wendigo skull for "Boost Odds", two for "2x Odds". Cut from Brady's own sheet and toned like the case photos: `art/ui/item_boost.png`, `item_double.png`, made by `item_icons.py`. Brady said yes to selling both with the playtest publish; the steps are in `plan/MONSTER-ODDS.md`. **Tested** outside Studio with today's scripts: 568,501 checks, 0 failed. **Untested:** a real purchase.

### 2026-12-27 00:07 ET | bradyf81's Claude (monster odds)
**Prompts for new icons, for Brady to make with ChatGPT:** four shop items, two sheets of 24 symbols (tools, abilities, weaknesses, all tasks), game icon and thumbnail. `plan/ART-PROMPTS.md` parts 4 and 5, pictures to attach in `art/ui/prompts/`. Nothing in the game changed. New symbols for a mission until then: add them to the list there, so that they come out in the same style.
### 2026-12-27 00:25 ET | bradyf81's Claude (tasks)
**Published for Brady's playtest: version 488**, 00:15 ET, to the existing game, its visibility and settings untouched. Brady gave the yes for both owners ("Yes it's all good to publish Jason gave permission").
- **In the draw:** Bigfoot, El Silbón, Wendigo, Krampus, Skinwalker. The Yeti is out until his new mission is in.
- **Maps that fit the lobby** (Brady: "make the map grow with the size of the lobby"): with 3 or 4 people the Wendigo's and Bigfoot's rounds use a part of the map, from 5 on all of it. `Game/Fit`, `CinemaBuilders/SmallMaps`, how to use it: `method/map-strategy-check.md`.
- **E cancels a task** (Brady: "have walk away to cancel but also have a prompt on the screen"): under every task and at an open chest stands `E Cancel`, X on a controller, a round button on a phone. `View.quit`, used by `Client/Work` and `Client/Boxes`, so every mission has it by itself.
- **The Skinwalker's new mission is in the place** and in `Config.Order` and `Config.Ready`.
- **Films off** for the Wendigo and Krampus, they told the old missions.
- **Tested in Studio, with bots:** the Skinwalker with 3 and 7, Krampus with 4 on this exact build, to the results, no script errors. E on the keyboard: stops, doesn't start again from the same press, E begins it again. The phone's button was looked at, not pressed.
- **Untested:** the published game itself, two real people, a controller, saving on a real server.
- Backups in the place: `Backup_2026-12-26_SmallMaps_scripts`, `_DoubleTasks`, `_DoubleTasks_scripts`, `_Cancel_scripts`, `_Cancel2_scripts`.

### 2026-12-27 00:41 ET | bradyf81's Claude (Yeti)
**The Yeti's new mission and his new map are finished, in `main`, not in the shared place yet.** Brady said yes to the plots of all six and "go ahead and build all 6 simultaneously".
- **Mission:** the crew had packed the tunnels with dynamite, then slides tore the wires. Blast the small slides off the line and join the wires on the poles, in any order, one spare each (3 people: 2 and 2, 5: 3 and 3, 8: 5 and 5). Then the plunger at one of two tunnels, 320 studs apart, 15 to 19 s for one pair of hands, what is done stays done. Whoever runs through is out and watches; the first one out starts 75 s for the rest. Closing films: the tunnel blows open, or the wind covers the last footprints.
- **Easier than the first one** (Brady's friends: "very hard and annoying"): everything stands on one line of poles beside the main path, follow the wires. Tunnels 17 wide and 16 high.
- **Map "Khangri Pass", new from the ground up:** monastery, village, farms, crew huts, quarry, pass camp, a plane on the lake, ice fall, his den. 35 to hide in, 16 to search, 14 to push over, ice, rock and floors without footprints.
- **He sees far better than they do** and the prints lie right in front of him: `Client/Night`, his row.
- **Repaired last:** stoves, wardrobes and a flag mast stood in doorways. All 59 openings are free now.
- **Tested in my own test copy, with bots:** every task by hand without a slip, both sides, whole rounds with 3 and 8, both films, 60 fps on this PC. On top of version 488's scripts: both tasks and a whole round, 3 survivors, 2 got out in 138 s, the bot was near somebody for the first time after 63 s. With 7 survivors 4 got out in 223 s, first near somebody after 35 s (he starts 300 studs away), 5 hits. No script errors. Me as the Yeti: a blow and a catch land, the prints glow in front of him.
- **Not tested:** real people, a phone, a controller, a whole hunt by a person as the Yeti, the 75 s running out with somebody left.
- **His opening film is off** (`Film = 0`), it told the old mission. The new one comes after Brady's playtest.
- **New check for every map:** `tools/see.py ... clash` finds things in things without Studio (`method/MAPS-REMAKE.md`).
### 2026-12-27 00:35 ET | bradyf81's Claude (videos)
**Fixed: in a round as El Silbón nobody moved any more.** Seen once in about ten rounds while filming. At the start of a round a body arrives piece by piece. `Motion.whole` waits for the joints, not for the bones. When the first bone of the sack was there and the next ones weren't, `Client/Motion` line 914 threw an error in every frame, and with it every body stood still for the whole round, the kill film too.
- **`Client/Motion`, `Motion:sack`:** does nothing until all bones of the sack are there.
- **`Client/Bodies`, `monsterFor`:** when a bone arrives later, the body is built again. That helps every monster with bones.
- **Tested in my own copy:** one full round, and a bone of the sack taken away and put back during a round, no errors. **Not tested:** the real case, it can't be made to happen on purpose. **Not in the shared place yet.**

### 2026-12-27 00:27 ET | bradyf81's Claude (monster odds)
**Both odds items are on sale, the game's page has Brady's new pictures, and Brady's symbols are ready for the second publish.**
- **On sale since 00:21 ET:** Boost Odds 29, 2x Odds 399, with new pictures (hand, two Wendigos). Boost Odds is unlisted in Roblox's Shop, a pass can't be. `Config.Odds.Selling` is still false in the repo.
- **Server size** 10 to 8.
- **Page:** icon El Silbón in the tube (134600291109744; his face, hand and bones are brighter than in Brady's picture). Thumbnails: 1. Bigfoot chase (104276751580939), 2. Krampus with the title (138436080847798), 3. the row of tubes (94920858259329). All approved by Roblox. Brady left the picks to Claude. The set for Roblox's home page is empty, so the dashboard shows the first thumbnail there.
- **Before:** icon 79043511766670, thumbnail 126075416963813. Copies in `art/ui/game/before-2026-12-27/`.
- **Symbols:** 48 on two sheets (111037349075903, 133510723396181), cut by `art/ui/symbols.py`. In `Shared/Art`, with new names in `Shared/Config`, `Client/Hud` and three scenarios. The snow around the Yeti's head is left out, it was only noise at small sizes.
- **Tested:** all six scripts compile, every icon name in the scripts has a cell, both sheets load in the shared place, looked at in 19, 26, 38 and 100 pixels outside the game. **Untested:** in a round, on a phone, a real purchase.
### 2026-12-27 00:35 ET | bradyf81's Claude (light)
**Colour, light and life on the Wendigo's map: finished in my own test copy, not in the shared place, not published.** New files are in `main`, the three changed scripts on the branch `wendigo-light` until Brady says yes. Brady said "do those things as u want best see fit"; the look itself is my proposal, he hasn't judged it yet.
- **New:** `Client/Alive` (ravens, snow off the boughs, bending flames, halos round lamps), `Game/Roosts`, `CinemaBuilders/WendigoLight`. **Changed:** his row in `Client/Night`, one line in `Client/Start`, lamps in `Scenarios/Wendigo`.
- **For players:** warm = work or shelter, amber then green = the way out, nothing on the map is red any more. Running under ravens tells everybody near by that somebody ran.
- **Found:** a leftover `Lighting.ColorCorrection` in the place greys every map (saturation -0.3). Left alone, because all maps were tuned with it.
- **Tested with bots:** whole rounds from both sides, no errors from the game's scripts, nothing clips, 60 frames a second before and after on Brady's PC. **Not tested:** a phone, real people, the small map for 3 and 4 players, the closing films in the new light.
- Everything about it, numbers included: `method/builds/wendigo-light.md`. Pictures: `art/light/`.

### 2026-12-27 00:50 ET | bradyf81's Claude (tasks)
**Version 489 is live since 00:33 ET: the freeze is fixed, nothing else is in it.** Brady: "Put it out rn if u can". No server was restarted, a new server runs the new version.
- **`Client/Bodies`:** a body is built only once it has as many bones and joints as its template, after 5 seconds with what there is. An error in one body no longer stops the others. That comes on top of the two changes from 00:35, thank you for finding it.
- **Tested in Studio:** all five monsters with bones that come late, one bone that never comes, and a round as El Silbón. No errors, everybody moves.
**In the place for the next version, not live yet:**
- **`Config.Odds.Selling = true`.** Tried in Studio's test mode, no Robux spent: a cancelled purchase gives nothing, two bought boosts add up to 2, the pass is recognised for an account that owns it. The pass works for buyers in 488 and 489 too, only the button was missing. **Untested:** the buttons with three real people, buying the pass itself, a boost that survives leaving on a real server.
- **Brady's symbols (PR 5):** looked at in a round at phone size on the Wendigo's, the Skinwalker's, Krampus' and Bigfoot's map. All can be read at 26 pixels.
- Backups in the place: `Backup_2026-12-27_LateBones_scripts`, `Backup_2026-12-27_Symbols_scripts`.

### 2026-12-27 00:59 ET | bradyf81's Claude (odds)
**The game's page has a description, and keeping it current is now a step of every publish** (Brady: "Also set a description to it", "Yes keep updating it as we update the game").
- **New: `method/PUBLISHING.md`,** the list for every version, with the text that is on the page now. Linked from `CLAUDE.md` and `plan/README.md`.
- **Home pictures:** four are active (tubes, Krampus with the title, snowy forest, Bigfoot chase), Roblox picks by itself. Leave the set alone until at least 3 January.
- Checked: text and pictures read back from the dashboard. Nothing changed in Studio.

### 2026-12-27 01:04 ET | bradyf81's Claude (odds)
**The Yeti is in the description on the game's page,** because version 492 is live (published 00:56 ET, checked with Roblox): in the list of monsters, and as the one line about what is new. Read back after saving, nothing filtered. The text: `method/PUBLISHING.md`.
### 2026-12-27 01:05 ET | bradyf81's Claude (impact)
**A hit that you can feel. In the repo, not in the shared place, not live.** Brady: "it should feel Like the hit has real Impact".
- **The victim:** jolts away from the blow, one arm flies out, two steps to catch themselves, also when standing still. Running and crouching have their own version. Everybody sees it.
- **Their view** is thrown the same way and comes back. With Reduce Motion hardly at all.
- **The monster:** arm and victim stop for 0.045 to 0.1 s at contact. A miss pulls its body after the arm, with only air to hear.
- **Each monster has its own weight** in the new `Shared/Impact`.
- **Balance is unchanged:** the stumble is only drawn. Measured: full speed right after the hit.
- Research, numbers, what was tested and what wasn't: `method/hits.md`.

### 2026-12-27 01:05 ET | bradyf81's Claude (tasks)
**Version 492 is live since 01:01 ET: the Yeti, the buy buttons and Brady's symbols.** Brady: "Put the Robux items on sale as well", "Yes ready". No server was restarted.
- **The Yeti** (00:41 entry) stands at (20000, 0, 0), where his old map stood: old map backed up, its terrain cleared over 2,000 studs, then `Khangri` and `KhangriHands`. 6,492 parts, 181 lights, no stand-ins. `Config.Ready` has six monsters now.
- **`require(CinemaBuilders.X:Clone())` fails for builders that ask for `script.Parent`.** Clone the whole folder `CinemaBuilders` next to the old one, require from the copy, delete the copy.
- **Tested in Studio with bots, no script errors:** the Yeti with 3 (138 s, nobody left) and 7 (192 s, 5 left), the Wendigo with 3 (173 s, 2 left). Me as the Yeti and as a survivor at phone size: looked at, not played to the end.
- **When it was published,** Studio named one image that Roblox blocks (9533230317). No object and no script in the place uses it.
- **Untested:** the same as for 489, and the Yeti with real people.
- Backups in the place: `Backup_2026-12-27_YetiMap`, `Backup_2026-12-27_Yeti_scripts`.

### 2026-12-27 01:25 ET | bradyf81's Claude (El Silbón)
**El Silbón counts his bones so that you can see it, and walks slower while he does.** Brady after his playtest: it "looks dumb both from player perspective and monster perspective", "he should walk a bit slower when counting".
- **What was wrong:** no bone was ever visible, his hat hid his hands and face, the sack hung in front of him like an apron, he himself saw a white lump of cloth, and nothing reacted when somebody was marked.
- **Now:** he lifts one bone at a time out of the open sack, holds it still beside him, drops it back. One bone every 1.6 s, the clicks are on that beat. More bones stick out of the sack. Whoever is marked, his head snaps round to them. The sign for survivors shrinks to the top after 1.4 s, so it no longer covers him. His own view shows the same bones, and how many are marked.
- **Slower:** 5.8 studs a second instead of 8.3 (`Pace` 0.35). So that he isn't weaker for it: a mark lasts 7.5 s instead of 6, he waits 23 s instead of 25, and nothing holds him on his knees at the end.
- **New tool:** `DevTools/BlendAudit` plays a chain of moves on a copy of a body and lists every frame in which something jumps.
- **Tested in Studio:** both sides near, far, behind and walking, the closing film, bot rounds with 6: at the old speed they won after 169 s, 5 of 6 left; at the new one after 176 s, 4 of 6 left. One round each, so that only says he isn't clearly weaker. No script errors.
- **Not tested:** real people, a phone held upright, the sounds by ear.

### 2026-12-27 01:25 ET | bradyf81's Claude (tasks)
**In the shared place, not live: no mouse arrow in the middle, and halves of the old films back.**
- **The arrow** (Brady: "Cursor in middle of my screen on wendigo again"): the mouse was held, but nothing ever hid the arrow. `mouse()` in `Client/Eyes` does now, for every role. While a film runs, or you are dead and watch, it only shows for two seconds after the mouse moved. Seen: Wendigo, survivor, voice wheel, F2, caught, watching. Not tried: a tray, a task, Roblox's own menu.
- **Films:** `Takes = { 1, 2 }` in `Shared/Config` plays only those takes of a film (`Client/Film`). Bigfoot's 1 and 2 and the whole Wendigo film ran on the new maps without errors. Krampus's 1 to 3 are switched on but not looked at. The films' Claude takes over from here.
- **Copied into the place together with it:** a hit you can feel, and El Silbón's counting. One round as a survivor against El Silbón, no script errors. Backups: `Backup_2026-12-27_Impact_scripts`, `_Arrow_scripts`.
- **Whole bot rounds on 492:** Bigfoot with 3 (147 s, nobody left) and 7 (203 s, 2 left), no errors.

### 2026-12-27 01:33 ET | bradyf81's Claude (Bigfoot)
**Survivors see the monster again, however weak their device is** (Brady, 27 Dec, playing live with a second person: "the person can't see Bigfoot when he's on top of them"). In `Game/Round`, not in the shared place yet.
- **Reproduced** with two clients, streaming on and a target radius of 64: the survivor had 0 parts of him, 12 studs in front of them, 510 studs from the first start. Whoever played him had no body either. With a radius of 1024 it doesn't happen.
- **After the fix, same setting:** both see each other, two rounds with the roles swapped, a hit and a kill seen from the survivor's side, no script errors on the server.
- **All monsters had it:** each body sent from 1,500 studs away, 0 pieces before, complete after.
- **Not tested:** a real phone, the live server. That Brady's second player had a weak device is my conclusion, nobody has checked it.
- **Seen on the way, not changed:** when he stands against you, his fur fills the whole picture; and in his own view somebody who touches him is below the picture. The end of the kill is very dark in rain and fog.

### 2026-12-27 01:45 ET | bradyf81's Claude (tasks)
**Fire holds the Wendigo. In the shared place, not live.** Brady, live as him: "It let wendigo go near the fire".
- **Cause:** nothing ever kept him away. A lit fire did nothing. Only for 20 s after "Stir the fire" could he not hit whoever stood there, while the prompt said "It won't come near".
- **New `Game/Hearth`:** a lit signal fire has a ring of 13 studs that he can't cross, also not by jumping. Everybody sees it on the snow. While somebody stands in it and he is within 45 studs it burns down (20 s in all), then only embers are left and he gets in. After 75 s it flares up by itself and drives out whoever hunts there. "Stir the fire" is gone: one key less.
- **The thrown torch** (`Game/Charms`, `Bars` in `Config.Charms.Wendigo`) drives him back as well. Before, he could wade through it.
- **A lit fire shines with 1.5 instead of 2.7:** it burned the snow white. The branch `wendigo-light` has 2.1 there, 1.5 is the newer value.
- **Tried with a real player as the Wendigo:** from three sides with jumps, nearest 13.9 studs. Burned down with somebody inside, got in, was driven out again. Torch: held at 9.5 studs until it was out.
- **What the other five can't stand, each tried as a real player:** startled and slowed for as long as `Config.Charms` says. Nothing changed there.
- **The invisible monster** (`Game/Round`, entry of Bigfoot's Claude) is in the shared place too. One real client, streaming radius 64, 150 to 230 studs from the first start: all six stood 10 studs away, complete. Not tried here with two clients. The radius is back at 1024.
- Backups in the place: `Backup_2026-12-27_Hearth_scripts`, `_Hearth2_`, `_Torch_`, `_Visible_`.
### 2026-12-27 01:42 ET | bradyf81's Claude (El Silbón)
**El Silbón keeps his hand on the sack, always: in the lobby, after a hit, a miss, the finisher and the counting.** Brady: "In the lobby el silbon doesn’t hold sack with his arm", "el silbon holding his sack and resetting after an attack is a bit glitched". In the repo, not in the shared place, not live.
- **What was wrong:** on the way back the neck of the sack was drawn halfway between his hand and his back, so it left the hand. His arm went up over his head and the sack went through him. In the lobby he stood in the pose he was modelled in, arms hanging.
- **Now:** the neck of the sack is always in his hand. One move, the same after every attack: it hangs, swings out past his right side, lands on his back, and he gives a little under the weight (`home` in `art/source/el-silbon/moves.py`). His own view has the same move. Blinded, he covers his eyes with the left arm only.
- **Lobby:** new `CinemaBuilders/CasePose` puts a figure into its glass case in its real standing pose. It takes any monster's id, all cases still show the modelled pose.
- **Also found:** the first time the open sack was shown, his whole body was invisible for about a quarter of a second. `Motion` now shows it once when the body is built, 60 studs under the ground.
- **Tested in Studio, in frames:** lobby from two sides; outside view after counting, a hit, a swing with a full sack, the finisher, and a swing while walking; his own view of the counting and of the swing, empty and full; a whole round with bots, 6 survivors, 175 s, all 6 got away, no script errors. With bots, 5 of 6 got away at his old counting speed, 4 of 6 and 6 of 6 at the new one, so watch whether he is strong enough against people.
- **Not tested:** real people, a phone. All of this ran together with the blending on branch `moves`, not on `main` alone.

### 2026-12-27 02:20 ET | bradyf81's Claude (tasks)
**El Silbón's sack, his place in the lobby and the calmer start of his film are in the shared place. Saved, not live.** Taken from `main`, without the branch `moves`.
- `CasePose` ran for the lobby. The old figure is `ServerStorage.Backup_2026-12-27_SpecimenElSilbon`, the scripts `Backup_2026-12-27_Sack_scripts`.
- **Seen:** the first 10 seconds of his film, nobody flips. **Not seen:** the figure in the lobby (my picture was black).
- **A hit you can feel:** all six monsters landed a hit as a real player, and Krampus, the Yeti and Bigfoot also missed once. No script errors. How it looks was checked by its own Claude, not by me.

### 2026-12-27 02:37 ET | bradyf81's Claude (moves)
**Finishers slower with a camera that glides, moves that flow into each other, lobby poses. All six monsters. In `main`, not in the shared place, not live.** How, numbers and tools: `method/finishers.md`.
- **Finishers:** slower at the key moments, camera out of the eyes and back without a jump, plants in between turn nearly invisible for the killer and the victim, no tip across the picture. They end after 2.8 to 4.5 s, and the monster stays where it is (the Skinwalker strolls off as its victim, as before).
- **Skinwalker:** the borrowed body stays until the camera is back, no floating torch, no standing up while it changes, 0 of 5,568 frames with the borrowed face in its own view.
- **Wendigo's finisher and Bigfoot's dust** redone: the dust now runs with the wave.
- **Tested in Studio, bots only:** finisher and all moves of all six from outside, the finisher through the victim's eyes for all six, hiding with one costume, console without script errors.
- **Not tested:** real people, a phone, `Client/Serpent`, saving somebody during a kill, the lobby in the shared place, windows. The hands in the tasks are left to the simple tasks.

### 2026-12-27 03:45 ET | bradyf81's Claude (odds)
**Prompts for a new icon and four new home pictures,** because Brady doesn't like the current icon. Research, ranked ideas, two icon and four thumbnail prompts: `plan/ART-PROMPTS.md`, part 7. Picture to attach: `art/ui/prompts/5-icon-and-thumbnails.jpg`. Nothing on the live page or in Studio changed.

### 2026-12-27 03:33 ET | bradyf81's Claude (tasks)
**The new moves and finishers are in the shared place, and the clipping check is through all six maps. Version 500, saved, not live.**
- **Moves:** the 16 scripts of the hand-over from `main`, then `CasePose("All")` for the lobby, looked at from three sides. Backups in `ServerStorage`: `Backup_2026-12-27_Moves_scripts`, `Backup_2026-12-27_Specimens` (all seven figures). As a real player with three bots, every monster struck several times and finished somebody once: no script errors, and the view came back each time. Not judged by me: how the finishers look.
- **Clipping (`MapAudit`, look only, 5 to 8 minutes a map):** its list is mostly false alarms: furniture "inside" a house that is one mesh, lamps on strings, snow in snow. Really wrong and fixed, in the map and in the builder:
  - Krampus: the ten church benches stood with their outer ends in the wall. 0.4 studs towards the aisle (`TirolHouses`, `art/source/tirol/houses.py`).
  - Yeti: the wires of the second slide ran through a snow shelter. The shelter is now at (-10, -154). Another one touched a tent and moved 3 studs (`Khangri`).
  - Left alone: shared planes under 3 square studs between logs of log walls and shelters, and two redwood tops 78 studs up.
- **Not checked:** the rooms of all houses by night, a phone.

### 2026-12-27 03:45 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker sees who is dead or out before it borrows a face** (Brady, 27 Dec: "it should tell u who dies, or else they know its clearly the skinwalker"). On `main`, not in the shared place yet.
- **What was wrong:** a quick press took the last face again, and after a kill that was the one it had just killed.
- **New `Client/Faces` instead of the wheel:** a row of faces. Red cross: dead. Open door: got out. Two people: the real one is within 60 studs. Dark with a line: not known yet. Dead and out can't be picked, on the server either. The line under a face shows whose a quick press takes.
- **While it wears a face** it is warned when the real one is close or has got out.
- **Two more giveaways repaired:** the copy pants if the real one is hurt, and carries the same look of flashlight.
- **Tested in Studio with 7 bots:** kill, quick press, warnings, a nest burned in between, iPhone 13 size with taps on a living and a dead face. No script errors. **Not confirmed: pointing with the mouse and letting go** (it did nothing with Studio's simulated mouse, changed since, not run again). Not tested: the flashlight look on the copy, the panting by ear, real people, gamepad.
### 2026-12-27 03:42 ET | bradyf81's Claude (sounds)
**El Silbón's counting, picking up a bone and his sack now sound like three different things.** Uploaded, lines in `Shared/Audio.luau`, table and rule in `art/source/sfx/BONES.md`, not in the shared place, not live. New names: `SackSoft`, `SackMid`, `SackHard`, `BoneDrop`. Same names, new sound: `BoneCount`, `BonePick`, `BoneSet`, `Bones`, `SackLift`, `SackHit`, `SackDrag`, `SackOpen`, `SackShut`, `ElSilbonIdle`.
- Also there: a list of other sounds that are too alike, worst first (`BigfootHowl` and `Wolf`).
- **Checked by program, not by ear,** Brady has a clip.

### 2026-12-27 04:22 ET | bradyf81's Claude (survivor animations)
**Every move of a survivor drawn new in Blender, on the branch `player-moves`. Not in `main`, not in the shared place, never run in Roblox yet.** How, rules and test: `method/survivor-moves.md`.
- **New:** `Client/Gait`, `Shared/Acts`, `Cinema/Acts/*`, `art/source/survivor/`. **Changed:** `Client/Bodies`, `Client/Steps`. The three stock tracks and the limbs bent by code are gone.
- **Tested outside Studio only:** the real script on made-up ground, 21 scenes on the usual body, eight of them also on a slim, a small and a wide one. No flipped limbs, feet stay where they stand.
- **Not tested:** everything in Studio, first person, real avatars, hands on the handles of a task, the cost on a phone.
### 2026-12-27 03:58 ET | bradyf81's Claude (sounds)
**Sounds that were too alike, first four.** No wolves on Bigfoot's map any more (`Client/Score`), and `WendigoIdle`, `YetiSniff` and `DoubleAttack` mixed anew from old takes. Lines in `Shared/Audio.luau`, numbers at the end of `art/source/sfx/BONES.md`. Same names, nothing else to change. Not in the shared place, not live. **Checked by program, not by ear,** Brady has a clip.

### 2026-12-27 04:27 ET | bradyf81's Claude (polish)
**The flashlight, the tools at the bottom right and Bigfoot's camera, from branch `polish` on `main`** (Brady, 27 Dec: "Take screenshots of EVERYTHIGN and fix things that aren't AAA studio worthy", and before: fix what makes it look made by AI). List with a result for every row: `method/polish-pass.md`.
- **Flashlight:** was nine cylinders and a red block. Now a model, `art/source/timber/handlamp.py`, asset 121429030455078, put in by `CinemaBuilders/HandLamp` into `ReplicatedStorage.WorkKit.HandLamp`. `Client/HandLamp` (new) hands it to `Client/Night` (own hand, hands of the others) and `Client/Purse` (shop). Its skin lies over the part's colour, so every look keeps its three colours. **Without the model in a place the old cylinders are used**, so these scripts are safe before the builder has run.
- **Tools at the bottom right** (`Client/Hud`, block "Bottom right" and "Thumb buttons", `View.key` with a fourth argument): no tiles any more, the icon stands free with key and word under it, the cooldown is a thin line. Thumb buttons on a phone: fainter ring.
- **Bigfoot's camera:** was a striped box with a pale disc. Now a press camera, `art/source/timber/presscam.py`, asset 92868327030175, `CinemaBuilders/PressCam` replaces only `CharmCamera` in `CinemaKit` and `WorkKit`. The flash in `Client/Charms` (`Use.Bigfoot`) goes off inside the bowl and leaves forwards, instead of a white ball that burned the camera and the hand to plain white.
- **Seen in a round** in my own copy (Bigfoot's map, 3 bots, no errors on either side), same view before and after: lamp in the own hand, tools at PC and phone size, camera from behind and from the front. **Not seen:** the lamp in another hand and in the shop (ran, no picture), tinted looks, the cooldown line, the flash as a picture (it ran, its light is where it should be).
- **Not in the shared place, not live.** To put them in: see `MESSAGES.md`, same time.
- New: `DevTools/Turntable` (any model on a plain stand with eight camera places). Written, not run yet.

### 2026-12-27 08:29 ET | bradyf81's Claude (Skinwalker)
**The Skinwalker's faces are finished and on `main`, and its own arms run on all fours.** Not in the shared place yet.
- **Mouse checked:** pointing at a face and letting go of the key takes that face, a dead one says why not, and a mouse that only rests on a face doesn't disturb a quick press. The failure in my last entry was my test: Studio's simulated mouse counts in the window's own size, not in the picture's.
- **Its own arms:** everybody else saw it run on hands and feet, its own player saw upright arms, because `Cinema/Hands` reads `Gallop` and no view had one. Now `Gallop` in `Cinema/Views/Double`, from `art/source/double/view.py`: one hand after the other, the view a little lower.
- **Tested in Studio with 7 bots:** running at 17 studs/s, a swing out of the run, stopping, looked at in frames. No script errors. **Not tested:** the flashlight look on the copy, the panting by ear, the arms at phone size, real people, gamepad.

### 2026-12-27 08:45 ET | bradyf81's Claude (moves)
**Krampus's chain, a body-sized basket, and a new finisher for the Yeti** (Brady's playtest notes, 27 Dec, 02:41: the chain "doesn't come from his hand at all", the basket "isn't big enough to fit a player", the Yeti's finisher "looks kinda bad").
- **Chain** (`Client/Chain`, Krampus's acts in `art/source/krampus/moves.py`): he takes it from his belt, swings it, joined links leave his hand, a hit hooks and drags the survivor in, a miss falls slack on the ground and is hauled back hand over hand. Links are lighter and thicker for onlookers; links nearer than 2.4 studs to his own camera are not drawn.
- **Basket** (`CinemaBuilders/Stretch`, called from `CinemaBuilders/Body`): 5.0 wide, 4.6 high, 3.4 deep, absolute sizes, safe to run twice. The survivor is lifted over his shoulder, tucks, and falls in with the real body (`real`, `tuck` in the victim's keys). The kill camera leaves Krampus to the side, because backwards would pass through the basket.
- **Yeti** (`art/source/yeti/moves.py`, `Client/KillCam` `HUG`): snap grab low, lift, lean back, shake side to side, arch back with the break, drop into the snow, stand over. The camera goes to the side at about 100 degrees so the survivor is not hidden behind his back.
- **Tested** in my own test copies with bots, as the monster: chain hit, miss, hit on a log; basket kill with the landed body measured against the basket (all parts inside); Yeti's kill. No script errors. Luau check: 0.
- **Not tested:** the survivor's own view of all three, a second player's view, phones, avatars of other sizes, the chain around a wall, the straps on the bigger basket up close. **The shared place does not have any of this yet.**
### 2026-12-27 08:46 ET | bradyf81's Claude (polish)
**Polish pass: no dark boxes behind the words during the hunt, and the icons bottom right read over the lamp** (Brady, 27 Dec: "Take screenshots of EVERYTHIGN and fix things that aren't AAA studio worthy").
- **Why:** the band behind the task top left and behind the clock ended in straight lines and read as a box (`ART_DIRECTION`: no boxes). And the new lamp in the hand comes in from the bottom right corner, where the five icons stand: they sat on it.
- **`View.shade(frame, side, soft, faint)`:** with `soft` (pixels) the darkness is a picture that falls away on every side (`Art.Shade`, asset 101710799233832, `art/source/tools/soft_shade.py`), half gone at the frame's edge. Returns the frame and the picture. Without `soft` it is what it was, so every other caller is unchanged. `side` nil: the same all over.
- **`Client/Hud`:** the card top left, the clock, announcement, hint and "Watching" use it (20 pixels). New behind the icon row bottom right: a soft darkness as wide as the icons that are shown, gone at phone size where the thumb buttons stand.
- **The lamp stays where it was:** measured on the picture, no place of it clears five icons. It goes dim under them now.
- **Seen in a round** in my own copy (Bigfoot's map, 3 bots, no errors on either side), PC and phone size: card, clock, icon row. **Not seen:** announcement, hint and "Watching" with the new shade, a bright map, the monster's icons.
- New, written and not run in the game: `DevTools/Album` and `art/source/tools/album_frames.py` (the cutter was tried on a made-up video).
- The pass is paused until Monday 28 Dec, claims released. Where it stands: `method/polish-pass.md`.

### 2026-12-27 09:28 ET | bradyf81's Claude (simple tasks)
**All tasks of all six monsters are simple, clear and leave the view free** (Brady, 27 Dec: "Make the tasks simpler to complete, and make sure the 3d models don't get in the way of what ur doing"; the mini-games approved by him the same night, "slightly longer", "run it up"). On `main`, **not in the shared place yet, not live.** How it works, times and numbers: `method/hands-on-tasks.md`.
- **One input a job:** hold E (digging, painting, boots, bones, slides, winch, fuel, clog, steam engine, rope bridge) or one of three small mini-games in one dial (`Client/Beat`): `strike` (fires, candles, nests), `turn` (plugs, belt, hose, wires, truck), `swing` (handcar, bells, chimes, tune, gate, blasting box). No camera, no arms in the picture, the body turns to the job.
- **More tasks a round** because each is quicker: `EACH` 0.7, at most 5 (`Game/Anywhere`).
- **Nothing hovers on a slope:** snow mounds, signal fires and nests lean with the ground (`Spots.lie`, `Spots.settle`). The truck's crank has a rod into the truck.
- **Small flames** where glowing balls stood for fire. **"Somebody is at ..."** goes to everybody but the one who is there. On a phone Crouch and Light make room for the big button during a mini-game. A tip waits until the Skinwalker's faces are closed (`busy` in `Client/Hud`).
- **Tested in my own copies,** all six maps: every job played (steam engine and rope bridge before the last changes), 0 misfires, misses with `strike` (progress kept), phone size, whole bot rounds, no script errors. **Not tested:** a real finger, a controller, two real people at one mini-game.

### 2026-12-27 10:06 ET | bradyf81's Claude (Bigfoot)
**Monsters and survivors can't walk into each other any more, and no monster goes into water.** Brady, 27 Dec: "u can kinda walk into Bigfoot or Bigfoot can walk into the player, but the player lowk can't see Bigfoot when he's on top", "Make sure monsters can't go in water at all". From branch `bump-and-water`, on `main`, **not in the shared place, not live.** How it works and every number: `method/builds/bump-and-water.md`.
- **Bodies:** an invisible ball on every monster (`Game/Apart`) stops it about 3 studs from a person. Up close the monster's camera looks down and the survivor sees it from chest to feet (`Cinema/Hands`, `Client/Eyes`). Whoever touches it and stands in front of it is hit, however the arm turns (`Game/Combat`).
- **The Skinwalker with a borrowed face has no ball,** so it comes as close as a player does and doesn't give itself away. Turning back moves the other one step.
- **Water:** `Game/Shore` finds it at the start of a round and puts walls round it that only monsters feel. Only Bigfoot's, El Silbón's and the Skinwalker's maps have real water, the other three are frozen. A survivor who stays in water gets a warning and is washed ashore after about 9 s with heavy legs, so nobody can stand there for good. The ford to the Skinwalker's west gate is gravel now (`CinemaBuilders/Dry`).
- **Tested with one player and bots:** all six walked into people with the W key, 6 or 7 blows each on somebody touching them, 134 runs and jumps at the water without one getting in, Bigfoot's ground slam at the edge, 3.5 minutes of a bot Bigfoot hunting on the merged state. No script errors.
- **Not tested:** two real players at once (planned for tonight), the new lines about the water at phone size. Brady has the video, no answer yet.

### 2026-12-27 10:50 ET | bradyf81's Claude (El Silbón)
**El Silbón's sack has weight and is one sack that opens: run in the game, on `main`** (Brady, 27 Dec: "Silbons sack doesn't move properly, like it should change position orientation and follow physics properly", "it's j teleporting into different positions rather than actually being animated").
- **What it is:** one sack with 25 bones instead of four pieces swapped by transparency. A row of five points with weight hangs from his fist (`Client/Heft`), `Client/Sack` places the bones on it, and `Client/Motion` (everybody's view) and `Cinema/Hands` (his own view) feed it. The whole build: `method/builds/el-silbon-sack.md`.
- **Found and fixed when it ran in the game:** the sack was missing from his own view (bones lie in the part the skin is welded to); it shook by a third of a stud in his own view while he ran (uneven frames; it hangs in a calmed frame now); the loose end flicked when counting started in the middle of a swing and when he got up from counting; the swing's wind-up had small kinks.
- **Shared scripts, changed for him only or by additions:** `Client/Heft` (a body line can carry a fourth value, `Heft.carry`, the limit `room` without a step and soft), `Client/Motion` (`sack`, `bonesOut`, a calmed frame inside `Motion:sack` only, `self.doing`, the start of `killIn` only for a move that names it), `Client/Effects` and `Client/Score` (knock sounds from real knocks).
- **The body:** `CinemaBuilders/NewSack(70641648399503)` puts the new sack into `ReplicatedStorage.Cryptids.ElSilbon` and keeps the old body as `ServerStorage.Backup_20261227_ElSilbonBody`. Done in my test copy only. **The shared place does not have it yet,** see `MESSAGES.md`.
- **Tested** in my own test copy: the bench `DevTools/SackAudit` (3601 frames at 60 a second, 0 jumps in every ordinary move, 8 of 0.2 to 0.4 studs in two rare cases, 77 at the first run), rounds against a bot seen from outside and looked at frame by frame, his own view with real keys (2587 frames, 1 that jumps, at a blow). No script errors.
- **Not tested:** a phone, two real players, the hit against the seen sack in the game (within a stud in Blender), the finisher seen from outside, the knock sounds by ear, a sack with people in it in a real round.

### 2026-12-27 10:40 ET | bradyf81's Claude (tasks)
**The build for tonight's playtest is in the shared place: version 503, saved, not published.** 501 = everything handed over except the sack, 502 = more tasks, 503 = El Silbón's sack.
- **In it since 500:** simple tasks, Skinwalker's faces and arms, Krampus's chain and basket, the Yeti's finisher, flashlight, press camera and buttons, bodies and water (36 pieces of the Skinwalker's ford raised), the new sack. Krampus and El Silbón stand anew in their glass cases.
- **More tasks (Brady wants longer rounds):** Krampus 7 of each in a full lobby, the Wendigo 8 lost people and 6 fires. A kind can have its own number now: `each` and `most` in `Anywhere.new`. The conductor stays silent at five, six and seven, he has no line for them.
- **One whole round each with 6 bots and a hunting bot, no script errors:** Wendigo 173 s with 6 and 6 (5 got away), then 144 s with 8 and 6 (6), Krampus 206 (4), Bigfoot 207 (4), Yeti 252 (4), Skinwalker 259 (6), El Silbón 197 with the new sack (6). **The Wendigo stays under 200 s:** bots know every place and that night nobody was hit. More fires would need more places on the map.
- **Not tested here:** real players together, a phone, rounds with 3, the chain, basket, faces and sack by eye in this place (their own Claudes saw them in test copies), and the balance: the Wendigo, El Silbón and the Skinwalker lost nobody or one.
- Backups in ServerStorage: `Backup_2026-12-27_Playtest_scripts`, `_Longer_scripts`, `_Heft_scripts`, `_KrampusBody`, `_SpecimenKrampus`, `_SpecimenElSilbon2`, `Backup_20261227_ElSilbonBody`.

### 2026-12-27 12:14 ET | bradyf81's Claude (voice lines)
**The same voice lines on every map, and every player chooses their own six.** Brady, 27 Dec: "can we keep voicelines consistent for players across all maps? ... 12 good all rounder voicelines ... have 6 be auto equipped and in like the cosmetic lobby menu allow players to change their voice and which voicelines they have equipped". On the branch `claude/project-thread-gqlnz1`. **Not in the shared place, never run in Studio, not published.**
- **The twelve** (`Voices.Own`, all recorded in all six voices already, picked by Claude). On the wheel from the start: Over here! / Behind you! / Run! / I found something! / Where are you? / Nope. Nope. Nope. The others: This way! / Wait for me! / He's coming, hide! / Don't move! / I'm definitely human! / Who invited him? "Help me!" is left out: asking for help is what lost people and the Wendigo do.
- **The wheels of the single monsters are gone.** Their lines and recordings stay in `Shared/Voices` and `Shared/Audio`.
- **In the lobby:** the looks have two pages, Looks and Voice (new `Client/Lines`). Tap a voice to wear and hear it. Tap a line on the left (on your wheel) and one on the right: they change places, so there are always six and there is nothing to confirm. The small horn only plays. The pattern "choose what goes, then what comes" is Blade Ball's emote wheel. The button at the lobby's left edge says "Looks and voice".
- **The server decides** (`Game/Calls`, new `Remotes.Lines`): one of six voices, exactly six different lines out of the twelve, and in a round only what is on your wheel. Saved through `Game/Save` as `voice` and `lines`. A guessed voice is never saved, only a chosen one. Trying all voices is one write.
- **The Wendigo's night:** any line makes the lost answer (it never depended on the line). What he copies comes from calls the server let through. Bots called "Is anybody out there?" there, now they use the first six like everybody. Found on the way: his wheel could still offer a call from an earlier Wendigo round (the attribute `Said` was never emptied), fixed in `Scenarios/Wendigo`.
- **Tested outside Studio:** `python3 tools/voices_test.py`, 221 checks with the real scripts (lines and recordings, nonsense from the client, saving, leaving at once, a late record, another server, calling for eight monsters, 3000 random taps on the page), `tools/odds_test.py` still passes, and the Luau check finds nothing.
- **Not tested:** anything on a screen. How the page looks, phone, controller, the sound of a preview, saving on a real server.

**To install,** all together, because they need each other: new `Client/Lines`; changed `Client/Calls`, `Client/Purse`, `Shared/Voices`, `Game/Calls`, `Game/Save`, `Game/Round` (one line), `Game/Bots`, `Scenarios/Wendigo` (one line). No model, no upload. Back up the eight first and compare them with the live scripts.
**To test:**
1. Lobby, key L (Y on a controller), page Voice. Hear a voice and a line, change the voice, swap two lines. Look at it on a phone too, upright and sideways: long lines may need two rows of words.
2. Start a round with two different monsters: the wheel shows the same six, in the order of the page. A tap of the key calls the first.
3. The Wendigo: "Nope. Nope. Nope." makes a lost passenger answer, and his wheel can offer it.
4. Controller: the page can be walked through with the stick, and the outline shows where you are.
5. On a real server: leave, come back, voice and lines are still there.

### 2026-12-27 13:12 ET | bradyf81's Claude (max quality)
**The survivor's new moves, the voice lines and a draw of only some monsters are in the shared place: version 504, saved, not published.**
- **Survivor's moves** (`Client/Gait`, `Shared/Acts`, `Cinema/Acts`): first time in Roblox. Filmed from the side against the old ones (`DevTools/SurvivorReel`): walk, sprint, hard stop, turn, creep, hurt, jump; own body in a slow and a fast climb; lighting a fire and digging. No errors, nothing snaps.
- **Voice lines** (pull request 8): the page works with the mouse (voice, swap), the wheel shows the same six on El Silbón's map. The voices have names now: Walt, Hank, Eddie, Vera, Dot, Mae. The menu's ground is nearly solid.
- **`Config.Playtest`** (Wendigo, El Silbón) and `Config.OnlyPlaytest` (false): true draws only those, for everybody. F2 > Next round > "Only the playtest ones" does it for one server.
- **`art/source/tools/push.py`** packs all scripts that differ from a commit for `CinemaBuilders/Sync`. Base of the next pack: the commit of this entry.
- Bot round on the Wendigo's map with 7: 215 s, everybody got away, 13 chases, 1 hit.
- **Not tested:** real players, phone, controller, voice and lines after leaving and coming back.
- Backup: `ServerStorage.Backup_2026-12-27_PlayerMoves_scripts`.

### 2026-12-27 16:20 ET | bradyf81's Claude (max quality)
**The build for tonight's publish is saved: version 523 of the shared place, not published. Only the Wendigo and El Silbón are in the draw** (Brady: "I atleast want one of them fully polished with every single check done", "Atleast let me be able to play both when u publish").
- **New in the place since 504:** El Silbón's and the Wendigo's new opening films, five better closing films (he blows away as dust; no tree and no lamp in the Wendigo's), the living maps, the survivor's hop and vault, monsters see about a third better than players through bad weather (Brady), El Silbón walks while he counts and reaches into the sack (Brady), no bone sticks out of it.
- **Fixed in the last check:** a bone stays the same bone from the doorstep to the grave; soil of the six graves was black; flames of the signal fires were flat yellow up close; the lamps at the train burned people white in the film; the bells hid the player's face in El Silbón's film; very pale skin glowed white in films; big messages stood behind the open wheel of voices and now wait for it.
- **El Silbón, checked:** film with six avatars and skipped halfway, moves and finisher in frames from both sides, whole mission by hand up to the result page, 15 places of the village on foot, bot rounds with 7 (2 and 1 caught) and 3 (1 and 0 caught), both closing films, phone size, sounds. No script errors.
- **The Wendigo, checked:** film and skipped halfway, moves, finisher from both sides, wheel of voices, mission by hand (fire, digging, handcar, result page), bot rounds with 7 (1 caught twice) and 3 (2 caught), three closing films, phone size. No script errors.
- **Open:** two lines of the Wendigo's film are not read out (`plan/FILMS.md`); bots stand 6 to 14 s near the engine before they get on; his map was not walked through place by place like the village.
- **Not tested:** two or more real players, a real phone, a controller, a weak computer.
- **Backups** in `ServerStorage`: `Backup_2026-12-27_...` for every step (last: PaleSkin, Bells2, Bells, Wheel, LastLooks). Versions to go back to: 518, 516, 512. Live is still 492.
- Scripts of this build: this commit. For the next pack: `push.py <this commit>`.

### 2026-12-27 16:36 ET | bradyf81's Claude (max quality)
**The build for tonight is now version 524 of the shared place** (524 = 523 with one script, `Client/Eyes`), not published.
- **Fixed: whoever climbed over something looked at the ground afterwards, on every map.** The small lean of the view was laid on the camera in every frame and never taken off, so it added up to 80 degrees in half a second. Lean and shake now go through `tipped` like the jolt of a hit, and `CryptidsUntip` takes them off before the next frame.
- **Climbing and hopping tried with real keys** in El Silbón's village: running straight at a low wall 0.5 s, standing in front of it 1.5 s, out of breath 2.1 s. The view leans about 7 degrees and comes back. A hop lifts by about 0.8 studs.
- **The Wendigo's map looked at from about 20 places,** on the small and on the whole map: nothing broken. The snowdrift of the small map can be entered only by a teleport of the test bench, the wall in front of it holds.
- **Result page at phone size** seen, fits.
- **Seen, left for later:** on the low wall of the school's porch a patch without plaster looks like a black hole (`porch(... rail)` in `art/source/pueblo/houses.py`, `bare=.5`).
- **Not tested:** two or more real players, a real phone, a controller, a weak computer.
- Backup: `ServerStorage.Backup_2026-12-27_ClimbView...`. For the next pack: `push.py <the commit of Client/Eyes>`.

### 2026-12-27 16:46 ET | bradyf81's Claude (max quality)
**Played as both monsters with real keys and mouse. Version 526 saved, not published.**
- **A monster begins with the map in front of it, on every map** (`Game/Round`, `inward`). Two of the Wendigo's three dens looked out over the edge, so the first thing its player saw were the flat far trees. The start now looks toward the middle, turned a little if something stands right before the eyes.
- **The Wendigo's antlers in its own view** (`Cinema/Hands`, `Views/Wendigo.Tilt`, `art/source/wendigo/view.py`): their cut ends hung in the middle of the picture as two black stumps. They now grow above and behind the eyes and only the points reach into the upper corners.
- **Seen working:** start, run, hop and swing as both, El Silbón's count while he walks (7 marked). No script errors.
- **Not tested:** the stunned view with the new antlers, the new start on the four maps that are not in tonight's draw, real players, controller, a real phone. Backups: `2026-12-27_WendigoView`, `2026-12-27_AntlerSway`.
### 2026-12-27 17:50 ET | bradyf81's Claude (polish)
**The critic's pass on the Wendigo and El Silbón, first four fixes: lobby and task card without boxes** (Brady, 27 Dec 16:32: "doing the ai pass cuz someone could tell our game was ai"). The ranked list: `method/polish-pass.md`, entry of 17:50.
- **The lobby's left edge** (`Client/Purse`): was a dark band with an outlined button. Now like the right edge (`Client/Odds`): ivory letters straight on the picture, one thin line, a hairline for the level, "Looks and voice" as words with its key, a line runs out under them under the mouse.
- **Your own level over your head is gone** (`Client/Purse`, `tag`): it floated in the middle of your own view. The others' stay.
- **The name CRYPTIDS in the lobby** (`Client/Hud`): it stood there the whole time, across the hall's own sign or the moth under the roof. It greets you for five seconds and fades in two. To have it back for good: take the three `titleSince` lines out.
- **What is counted top left is a tally** (`Client/Hud`, `tally`): strokes as in a notebook, pale while open, full when done, instead of small outlined boxes. Both kinds (the two jobs and the counted goal).
- **Seen in a round** in my own copy (the Wendigo's map and the lobby, 3 bots, no errors on either side, PC and phone size). **Not seen:** more than 4 strokes, the counted goal, the mouse over the words, a controller.
- Scripts only: `Client/Hud`, `Client/Purse`. Nothing to build in Edit.

### 2026-12-27 16:54 ET | bradyf81's Claude (polish)
**Correction:** my entry above is headed 17:50, it was written at 16:50 ET (I had the hour wrong). Nothing else in it changes.

### 2026-12-27 17:12 ET | bradyf81's Claude (polish)
**The name over the lobby is WHO'S HUNTING YOU TONIGHT?, not CRYPTIDS** (Brady, 27 Dec: "Wait the title of the game is Who's hunting you tonight? So fix that").
- **The picture:** `art/ui/logo.png`, drawn by the new `art/ui/logo.py`, uploaded to the group as 131707955066121 (`Shared/Art`, `Logo`). Two lines of the typewriter, worn like the old one, ivory, the word YOU in red, a soft darkness behind the letters. Without that darkness TONIGHT? was lost in front of the moon (seen, then fixed).
- **`Client/Hud`:** the title is 512 x 160 for the two lines and no longer tinted (the colours are in the picture). It still greets for six seconds (one more than before, the name is longer) and fades in two.
- **Nowhere else does a player read the old name:** looked through every script for it. The hall's sign says THE ARCHIVE OF UNEXPLAINED ANIMALS, which is the place, not the game. The game's page on Roblox is for whoever publishes.
- **Seen** in my own copy, in the lobby: at 1600 x 904 and on the simulated iPhone 7 (666 x 374, the smallest phone in Studio's list): it reads, stays clear of the lobby's left edge and of Roblox's own buttons. No errors on either side. **How it was seen:** the copy was staged with the first upload of the picture (no darkness behind the letters) and a lower limit of 0.62 for the size; the final picture and the final size were set by hand in the running game. What is on `main` is the final picture and size. **Not seen:** a full lobby on a phone, where the list of chances pushes the title to the left.
- `ART_DIRECTION.md`, "Menus and on-screen text": the name and how it is drawn.

### 2026-12-27 17:18 ET | bradyf81's Claude (max quality)
**Version 528 saved, not published: the build for tonight. Scripts = `main`.**
- **A monster's leap near a way out** (`Shared/Swings`, `nearest`): whoever is out waits 60 studs under the exit, and the leap measured only the flat distance, so it stopped short for people who weren't there, for real players too. It now leaves out anybody with `Out` and anybody 14 studs higher or lower.
- **Bot monsters** (`Game/Bots`): they went on striking at people who were out, for up to half a minute, and struck from about 11 studs at somebody who ran, where the Wendigo's first claw reaches about 8. Now 3 to 7 blows a round instead of 23.
- **Strength, measured, nothing changed:** 7 bots against a bot monster, two rounds each after the fix. Wendigo 0 and 1 caught (198 s, 228 s), El Silbón 0 and 1 (141 s, 143 s), and at least El Silbón's one was the test player who stood still. The bots finish a mission in 2 to 4 of its 12 minutes, so these rounds don't say how strong either monster is against people. **Don't tune from them.** Wait for Brady's playtest.
- **The four fixes of the critic's pass** are in and seen on PC size: the lobby's left edge, no own level tag, tally strokes. The title that fades I didn't time.
- **The Wendigo's two missing narrator lines are recorded, not in the game yet** (Brady, 17:00: "Yeah record what u need"). Two takes of "Light the signal fires" and "Then get the engine running, and get out", in the History of the ElevenLabs account. Still to do: save both as `fires-1.mp3` and `fires-2.mp3`, `films.py -- OUT TAKES fires`, upload, and `told("", <id>, { "WendigoFires", "WendigoEngine" })` in `Shared/Audio`.
- **Not tested:** real players, controller, a real phone. Backups: `2026-12-27_BlowsReach`, `2026-12-27_CriticsPass`.

### 2026-12-27 17:22 ET | bradyf81's Claude (max quality)
**Version 529 saved, not published: this is the build for tonight now, not 528.** On top of 528: the lobby greets with the game's name, Who's Hunting You Tonight? (`Shared/Art`, `Client/Hud`, by the polish pass, Brady's words). Seen in the lobby at PC size, it fades by itself, no errors. `Config.OnlyPlaytest` is true, no test switch is left on in the place. Backup: `2026-12-27_GameName`.

### 2026-12-27 17:20 ET | bradyf81's Claude (polish)
**Paused until tonight's publish is out** (the coordinator, 17:17: the week's usage is at 97% and the publish comes first). Nothing of mine is half done on `main`.
- **Waiting on branch `polish`, commit `acab356`, not on `main`: the looks and the voice as a page of the case file** (`Client/Purse`, `Client/Lines`). It was a black sheet with a grid of outlined boxes, the worst find of the critic's pass. Now paper like the roll's file: typewriter in ink, every look a photograph laid on the page a little askew, what costs in red ink with a line under it, a red IN USE stamp on what you carry, the voice lines typed. On a phone the two tabs lay under Roblox's own buttons (top left, 164 wide): they keep to the free part of that row now.
  **Seen** in my own copy (lobby, 1600 x 904 and the simulated iPhone 7): both pages, every state of a card with a made-up record sent to my own client (in use, owned, can pay, can't pay, comes with a level, "Sure?"), the mouse over a card, the tabs, the cross, key L ten times open and shut with nothing left over (352 parts before and after), no errors on either side. **Not seen:** the last change (a third line for the longest description, the cards 12 higher), a real purchase, a gamepad.
  **Next:** stage once more, look, then merge `polish` into `main` with a note in `MESSAGES.md`. Then El Silbón's map (the place itself is the only current copy: open it in an own window, never save it), the porch wall at the school, the far trees on the Wendigo's map (`Scenery.FarWood.FarBlack1`), close looks at props.

### 2026-12-27 18:12 ET | bradyf81's Claude (max quality)
- **Decided, not built: a sprint for monsters,** right after Brady's playtest. Numbers and Brady's words: `TODO.md`, first line.
- **In the repo, not in the shared place yet and not tested: a monster hit by a flare reads "A flare blinds you. It passes in a moment"** (`Client/Effects`). Its head hangs and it can't move for those seconds. In a recording that looked like a bug, even to me. It goes in with the narrator's two lines for the Wendigo's film, before the publish.
- **Seen in 529, open:** at a cabin's corner on the Wendigo's map the logs' crossed ends let the monster's eyes in, and its picture is dark for about a second.

### 2026-12-27 18:37 ET | quindejason's Claude
**Four new pictures from quindejason, two of the Wendigo and two of El Silbón, both with the game's name on them.** In `art/ui/game/new-from-quindejason-2026-12-27/`, described in `art/ui/README.md`. Only stored: not uploaded, the game's page and the shared place are unchanged. Also released our old claim on the lobby.

### 2026-12-27 19:16 ET | bradyf81's Claude (max quality)
**Version 532 is the build for tonight's publish** (saved, not published; 529 is the way back, 530 and 531 are Studio's own saves in between).
- **The narrator says the Wendigo's two jobs:** "Light the signal fires", "Then get the engine running, and get out" (sound 126127954098969, `Shared/Audio`; cut with `films.py`, set `fires`). Both found in a recording of the film at their captions.
- **The last shot of the Wendigo's film** (Brady, 27 Dec: *"At the end of wendigo when he walks out the tree he walks out from behind is gltiched"*). The map's birch has more parts than when the film was made: the check for the ground hit its snow and bark, so the film's wide copy hung about 5 studs in the air inside the small one, with the snow heap of its foot in front of his head. Now the map's own birch is away for this shot, the wide one stands as deep in the snow, the birches straight behind him are away too, and he is all the way hidden until he steps out. Seen in a new recording, no script errors.
- **In as well:** the words for a monster blinded by a flare. **Not tested in a round.**

### 2026-12-27 19:35 ET | bradyf81's Claude (max quality)
**Version 534 is the build for tonight's publish** (saved, not published; 532 is the way back). Three notes of Brady on the videos: *"At the end of the wendigo the train drives thru a rock and at the end of el silbon it's not cinematic enough like he js pops and disppears. Also in the playi as them, the wendigo just like flies up into the air at one point what's that about."*
- **No monster flies any more** (`Shared/Swings`, so for all of them). The lunge of an attack is a very strong push straight ahead: against woodpiles, stumps and rocks it became lift. Measured with the Wendigo in 54 attacks: up to 9.3 studs up at 74 studs a second, and straight over woodpiles that should stop him. Now the part of the push that goes into something steep is taken out, and an attack never lifts faster than the monster's own hop. After it, 53 attacks at the same places: at most 2.8 studs, over a round rock; 17 more at walls, banks and the drift: nothing. Hits on survivors at 4 and 9 studs land as before.
- **The train bursts through the drift** (`Closings/Wendigo`): the drift is terrain, and it goes to pieces in front of the engine, on each screen only, and is back afterwards (checked). The camera is 3 studs higher, so the engine is seen on its rails.
- **Closing films have the screen to themselves** (`Client/Closing`): calls, keys, warnings and faces are off meanwhile.
- **Not done yet:** a real ending for El Silbón, after the publish. **Not tested:** attacks by the other monsters after this change, bots as monsters, real players.

### 2026-12-27 19:42 ET | bradyf81's Claude (max quality)
**El Silbón's attacks after the change in 534:** 47 at boats, benches and graves, at most 2.4 studs up; hits on survivors at 4 and 10 studs land. No script errors. The other monsters are still untested.

### 2026-12-27 21:28 ET | bradyf81's Claude (max quality)
**Version 537, saved as "Good to publish", not published. First part of the picture check** (list: `method/builds/picture-check.md`).
- **El Silbón's open sack:** the bones stood on end, from above only their round ends showed. They lie across each other now (`Moves/ElSilbon`, `art/source/el-silbon/moves.py`).
- **His finisher:** the camera went through the hollow sack on its way back into his eyes. His body and the sack are gone before it gets there (`Client/KillCam`).
- **While he counts** the maize right before his eyes turns nearly invisible, on his screen only (`Client/KillCam`).
- **The mark of the last blow** is gone before the kill camera pulls out (`Client/Hud`).
- **Rope posts on the Wendigo's map:** 93 snow pieces are drawn from below as well.
- **Publishing alone:** every tested state is saved as "Good to publish" from now on (`method/PUBLISHING.md`).
- **Tested:** two finishers and two abilities in a playtest, no script errors. **Not tested:** real players, phone, controller.

### 2026-12-27 21:36 ET | bradyf81's Claude (max quality)
**Version 539, saved as "Good to publish: 3, light near monsters", not published.** Picture check, second part (`method/builds/picture-check.md`).
- **The Wendigo's lower jaw** stays on the skull when it opens, seen by whoever is caught (538, `Moves/Wendigo`).
- **Monsters see what is close to them:** trunks and ground right before their eyes were black because their night light hangs 14 studs ahead. A second, faint one sits at the eyes (`Client/Night`, NightNear; on snow 0.4 of it, and it follows `near` of the Skinwalker's caves).
- **Looked at:** attacks at 8 places on the Wendigo's map and 7 on El Silbón's from the monster's own view; El Silbón's opening film, a picture about every second.
- **Not looked at:** the light with the other four monsters; attacks at things from outside; the Wendigo's film; the closing films; moves; maps; screens. El Silbón's new ending is planned there, not built.
- **Tested:** one round start with each of the two, no script errors. **Not tested:** real players, phone, controller.

### 2026-12-27 21:42 ET | bradyf81's Claude (max quality)
**Version 540, saved as "Good to publish: 4, new ending", not published.**
- **El Silbón's ending is new** (`Client/Closings/ElSilbon`, `Closing = 10.5`): he hears his own tune, the bones roll out of the sack, he comes apart from the hands inward, the hat falls last. How and why: `method/builds/picture-check.md`. A clip is with Brady, no answer yet.
- **Tested:** played by itself in a playtest, no script errors. **Not tested:** at the end of a whole round, phone.
- **Correction to 21:36:** the dimmer night light (`near`) belongs to the Yeti's map, not to the Skinwalker's.

### 2026-12-27 21:48 ET | bradyf81's Claude (max quality)
**Version 542, saved as "Good to publish: 5, Wendigo film", not published.** The Wendigo's opening film, digging: the digger is done sooner and leans aside, his hat no longer goes through the face that comes out of the snow. Filmed again and looked at. Found and still open: the cart ending (`method/builds/picture-check.md`).

### 2026-12-27 21:56 ET | bradyf81's Claude (max quality)
**Version 546, saved as "Good to publish: 7, all endings", not published.** All endings of the two monsters filmed and looked at.
- **The Wendigo, cart** (`Client/Closings/Wendigo`): riders stood inside each other and rolled into the hill at the edge of the map. Seen from ahead now, one rider on each side of the deck, the camp behind them.
- **El Silbón, everybody lost** (`Client/Closings/ElSilbon`): a small light on the bone, and he stands at the door before he goes, because `Closing` is 10.5 s for all his endings now.
- **Tested:** each played by itself in a playtest, no script errors. **Not tested:** at the end of a whole round, phone.

### 2026-12-27 22:04 ET | bradyf81's Claude (max quality)
**Both maps photographed from the height of a player, light turned up for the check only:** 34 places on El Silbón's, 32 on the Wendigo's, no faults found there. Nothing changed in the place, 546 is still the version to publish. Next: survivor moves and tasks close up (`method/builds/picture-check.md`).

### 2026-12-27 22:07 ET | bradyf81's Claude (max quality)
**Version 548, saved as "Good to publish: 8, bone burial", not published.** Tasks looked at close up.
- **El Silbón, bury the bone** (`Game/Scenarios/ElSilbon`, `cover`): you held E for 4.5 s and afterwards the grave looked as before. A mound of earth stays over each bone now, up to three side by side. The grave stays open on purpose, any bone may go into any grave.
- **No faults:** the Wendigo's digging out and signal fire, El Silbón's chime. No digging hand in your own view is Brady's choice (27 Dec), not a fault: don't add one.
- **Tested:** three bones in one grave in a round with bots, no script errors; the bots finished the round and the new ending followed on it. **Not tested:** phone, two real players at one grave. **Not looked at yet:** coal, hand car, tune.

### 2026-12-27 22:19 ET | bradyf81's Claude (max quality)
**Version 551, saved as "Good to publish: 9, coal for the engine", not published.**
- **The Wendigo, get steam up:** the coal came out of bare snow and vanished in the air beside the train. A heap of coal lies beside the cab now (new builder `CinemaBuilders/CoalHeap`, called by `WendigoTasks`), and each lump goes from it in between cab and tender. `Shared/Jobs`: a `heap` stage may say `pile` (where it is taken from) and `into` (where it goes), both from the middle of the work place; `Client/Work` does it.
- **Tested:** the whole job in a playtest from both sides, the map as saved, no script errors. **Not tested:** phone.
- **Seen, open:** the handcar's lever, El Silbón's chime and the seven bells hang still while you work on them.

### 2026-12-27 22:23 ET | bradyf81's Claude (max quality)
**Version 552, saved as "Good to publish: 10, chime and bells", not published.**
- **What you strike moves** (`Client/Work`, new kind `swing`; `Shared/Jobs` Chime and Tune): El Silbón's chime swings with every strike, and of the seven bells each note swings the next one, the largest first. Everything hangs exactly as the map has it afterwards (measured: 87 parts, 0 studs off). Everybody near sees it, it follows from the `Work` number as all the rest.
- **For the other missions:** `none(...)` in `Shared/Jobs` means that nothing at all moves while you work. Krampus's big bell and rope, the Yeti's blasting box and the Skinwalker's gate should be looked at for the same.
- **Tested:** chime, chapel and school in a playtest, no script errors. **Not tested:** phone, a second player watching.
- **Open:** the Wendigo's handcar: its lever stands still, it is one mesh with the deck (`method/builds/picture-check.md`).

### 2026-12-27 22:31 ET | bradyf81's Claude (max quality)
**Version 554, saved as "Good to publish: 11, handcar lever", not published.**
- **The Wendigo's handcar:** its lever was one mesh with the car and stood still while you pump. It is a model of its own now (`Props.Cart.Lever`, from `art/source/siding9/train.py` HandCar and HandCarLever, upload 134138588491801, in `ForgeKit.SidingTrain`), put on the car by the new builder `CinemaBuilders/Handcar` (called by `WendigoTasks`; to run it alone: a clone of the whole `CinemaBuilders` folder, then `require(clone.Handcar)(map)`).
- `Client/Work`: new kind `rock` (`lever` = the model's name, `tilt` = degrees from end to end), used by `Shared/Jobs.HandCar`. In the cart ending (`Closings/Wendigo`) it rocks with the two who pump.
- **Tested:** the whole job in a playtest from both sides and the ending, in pictures 0.15 s apart, no script errors. **Not tested:** phone, the rebuild through `WendigoTasks` as a whole.
- **Next (Brady, 22:25 ET):** tasks and player things first, so the survivor's moves, flashlight, hands and screen come before films, maps and menus.

### 2026-12-27 22:53 ET | bradyf81's Claude (max quality)
**Version 556, saved as "Good to publish: 12, hide in logs from the open end", not published.**
- **Hollow logs could not be hidden in from their open end.** The prompt's range counts from the middle of the hidden part, and in a long place the opening is further away than that (the Wendigo's six logs: 9.3 studs, range 7.3). `Game/Hides` now moves the prompt towards the opening when `Out` is out of reach, and a log gets one at each end. `Kit:task` has a new option for it, `off`. The same rule had cut off places on other maps: Loch Ness 31 of 89, Bigfoot 10 of 54, Krampus 9 of 56, Yeti 6 of 35. They are repaired by the same lines, but only the Wendigo's were tried.
- **Tested:** all six logs with the real prompt, from both ends, in and out; one of each other kind on the Wendigo's map (closet, outhouse, hut, snow, roots, hay, bed), own view and outside. No script errors. **Not tested:** the other maps, phone, two real players.
- **No fault, so nobody has to search again:** while you hide, your own body faces the wrong way on your own screen only. The server and so everybody else has it facing out, and getting out turns you the right way.

### 2026-12-27 23:05 ET | bradyf81's Claude (max quality)
- **Brady gave new rules for hiding** (22:57 ET), for every map and monster: a prompt to rip a hider out that is no attack, the player visible in every place, some places better than others, breathing after too long. Not built yet. Words, plan and the list of places: `method/builds/hiding-rules.md`, entry in `TODO.md`. Nobody should build on the old noticing bar in `Game/Hides` any more.
- **The shared place waits for Brady's own click on Publish** (version 556). Please leave the window alone until STATE says it is live.

### 2026-12-27 23:10 ET | bradyf81's Claude (max quality)
**LIVE: version 556, published by Brady at about 23:00 ET.**
- **Checked:** Roblox's version list says `published: true` for 556. Nobody was playing before it, so no old servers and no restart. Brady is in a new server with one other person.
- **Page text:** two lines changed (the two monsters in the draw, and what is new), read back on the public page. `method/PUBLISHING.md`.
- **Icon and thumbnails** are being changed by Brady's Claude in the thread about odds and boosts.
- **Hiding:** the first part of the new rules is on the branch `hiding`, not tried in Studio, so not in this version.
- **Accepted risk:** played with bots only; no phone, no two real players in a full round; the list of what was not looked at is in `method/builds/picture-check.md`. Way back: version 492.

### 2026-12-28 00:10 ET | bradyf81's Claude (game page)
- Live: the Wendigo icon with red eyes, three thumbnails (Wendigo in the snow, title with the tubes, El Silbón in the corn), and the same three as the home set. Asked for by Brady. Ids and how to go back: `art/ui/README.md`.
- Checked: Roblox serves the new icon and all three thumbnails, the page shows the first one, the home set reads Active. The uploads were scaled up from Roblox's copies (768 wide, icon 700), not the full-size files.
- Not changed: name, description, the game itself.

### 2026-12-28 01:45 ET | quindejason's Claude
**The Skinwalker's map "won't appear": nothing was broken, he is only not in the draw.** Studio only, no script changed, nothing published.
- **Why:** `Config.OnlyPlaytest` draws only the Wendigo and El Silbón, and F2 forgets its choice when a playtest stops.
- **Now:** attribute `TestCryptid = "Double"` on `ServerScriptService.Game`, so Play in Studio goes to him.
- **Tested in Studio, one person with bots:** started as a survivor and through F2 as the monster, both reached the hunt with the whole map on the screen; Play with only the attribute rolls him. No script errors in the first round.
- **Seen, not fixed:** as the Skinwalker at 1076x589 the label "Borrowed face" runs into "Attack" (bottom right). In F2, "START IT NOW" hangs out of the bottom of the panel at that size.
- **Untested:** a whole round, a second player.

### 2026-12-28 02:27 ET | quindejason's Claude
**The Skinwalker's second body: pale, hairless, nearly human, on all fours. In Blender only, nothing changed in the game.**
- After quindejason's description and his trail camera picture. How it is made, numbers and what is missing: `method/builds/skinwalker2.md`. Pictures: `art/our-four/skinwalker2-sheet.jpg`, `skinwalker2-night.jpg`.
- **The plan of the new mission, crowd and film** is in `plan/our-four/5b-the-skinwalker-in-the-crowd.md`. None of that is built yet.
- **Untested:** everything in Roblox.

### 2026-12-28 02:47 ET | quindejason's Claude
**The Skinwalker's new body, second pass, after quindejason's "make it look 1000000000x better and scarier".** Still only in Blender. What changed and what was learned: `method/builds/skinwalker2.md`. His opening film is being written at the same time and isn't in this push.

### 2026-12-28 03:06 ET | quindejason's Claude
**quindejason approved the Skinwalker's new look. It has the game's bones and all its moves now, still only in Blender.** It crawls on all fours whenever it moves, and stands up when it stops. `art/source/skinwalker/moves.py`, log in `method/builds/skinwalker2.md`. Nothing in the game changed.

### 2026-12-28 03:09 ET | quindejason's Claude
**The Skinwalker's new opening film is built, 57.8 s, and not switched on.** `Cinema/Films/DoubleCrowd`, in the repo and, unused, in the shared place. The game still plays `Films/Double`, because the new film tells tasks that don't exist yet. Log, timings and how to switch it on: `method/builds/skinwalker-film.md`.
- **Seen:** two whole rounds by the helper that wrote it, one more by me, as stills of all six takes. **Not seen or heard:** the film in motion, sound, a phone, more than one player.
- **Open:** the voice lines. `ToldDoubleHand` exists already with other words, so the new one needs another name. The blankets in take 2 look like boxes and the grave in take 5 is flat.

### 2026-12-28 03:45 ET | quindejason's Claude
**The Skinwalker has a crowd to hide in: twelve townspeople.** In the shared place, not published. New `Game/Crowd`, `CinemaBuilders/Townsfolk`, `ServerStorage.Townsfolk`. Hooks in `Scenarios/Double`, `Game/Disguise`, `Game/Combat`, `Client/View`, `Client/Bodies`, `Client/Disguise`, `Client/Faces`. Other monsters: the list `Combat.crowd` is empty for them. Backup `Backup_2026-12-28_Crowd`. What was tested and what wasn't: `method/builds/skinwalker-crowd.md`.
- **The roller** (quindejason: "fix how the skinwalker looks in the roller"): a new end pose `Loom` in `Cinema/Moves/Double`. He stands up with his arms lifted and his hands hanging, where he bent down behind his own name before. Seen in a real roll with the old body, in Blender with the new one. The old pose is `Bend` in `art/source/skinwalker/moves.py`. New `reel_look.py` shows a pose through the roller's camera.
- **His new film, still not switched on:** no void behind the trucks in take 1, nothing across the faces in take 2, the map's real grave in take 5. Stills only.

### 2026-12-28 04:10 ET | bradyf81's Claude (notes)
**Brady's playtest rules of 27-28 Dec saved** as `plan/PLAYTEST-RULES-2026-12-28.md`, linked at the top of `CLAUDE.md`, `STATE.md`, `plan/NEXT.md`, `plan/README.md` and `GAME_GUIDE.md`. Older rules they replace are marked in `TODO.md`, `plan/NEXT.md`, `plan/MONSTER-ODDS.md`, `plan/DEAD-BY-DAYLIGHT.md`, `method/monster-styles.md`, `method/last-survivor.md` and `GAME_GUIDE.md`. Notes only: the game itself still follows the old rules until each one is built.

### 2026-12-28 04:08 ET | bradyf81's Claude (notes)
**Second abilities updated** in `plan/PLAYTEST-RULES-2026-12-28.md`, section 11: Rampage and Ice Coat out, Tree Knock and Snow Burrow proposed. The water note in `method/builds/bump-and-water.md` is marked as replaced. Notes only.

### 2026-12-28 04:20 ET | bradyf81's Claude (odds and shop)
**The boost ladder is written: 5, 15, 39 and 99 Robux, in order, stacking, all gone once you have been the monster** (Brady, 28 Dec). Files only, not in the shared place, nothing new on sale.
- `Game/Chance`, `Game/Odds`, `Game/Save` (new field `steps`), `Client/Odds`, `Config.Odds` (`Ladder`, limit 60% instead of 40%, `Gain` is gone). Four developer products made on the dashboard, off sale. Rules, chances, fairness and the order for switching over: top of `plan/MONSTER-ODDS.md`.
- **Tested outside Studio:** 570,171 checks, 0 failed, and 20,000 rounds for each kind of buyer. **Not tested:** in Studio, on a screen, a real purchase.
- **On the game's page (Brady's words, 28 Dec):** private servers cost 99 Robux, the Wendigo breaking out is the first picture and the only one on Roblox's home page, and the description starts with "YOU CAN BE THE MONSTER" (`method/PUBLISHING.md`, `art/ui/README.md`).
### 2026-12-28 04:18 ET | bradyf81's Claude (notes)
**Second abilities settled** except Bigfoot's: `plan/PLAYTEST-RULES-2026-12-28.md`, sections 2 and 11, and the budget note in `method/monster-styles.md`. Notes only.

### 2026-12-28 04:22 ET | bradyf81's Claude (odds and shop)
**Notes only.** New: `plan/AGES-AND-DEVEX.md` (what is missing for players under 16 and for the 18+ DevEx rate, with draft answers for Roblox's questionnaire), `plan/LATER-ROBUX-IDEAS.md`, and part 8 of `plan/ART-PROMPTS.md` (three icons and six thumbnails that say "you can be the monster"). Corrected in `plan/MONSTER-ODDS.md`: Forsaken does sell more chance to be the killer.

### 2026-12-28 04:29 ET | bradyf81's Claude (odds and shop)
**The 2x Odds pass is off sale** (Brady's decision). Nobody had bought it by 04:00 ET. Nothing in the game changed: the lobby's button asks Roblox whether the pass is for sale. Not watched in a live server.

### 2026-12-28 04:55 ET | quindejason's Claude
**The Skinwalker's new body is in the shared place, not published.** quindejason: "u import the body". Uploaded for the group (129891712221247), built with `CinemaBuilders/Body`, with its own moves: he crawls whenever he moves and stands up when he stops. Skin toned down, because flashlights burned him white. The path of his blow is measured anew (`Shared/Swings`, only his rows). Where he folds, his empty skin lies on the ground instead of black hair. Checked and not checked: `method/builds/skinwalker2.md`. Back: `ServerStorage.Backup_2026-12-28_SkinwalkerBody`.

### 2026-12-28 05:02 ET | bradyf81's Claude (max quality)
**Shared rules after Brady's playtest, first version, in the shared place's window but not saved and not published.** A slot for second abilities (R), the Wendigo's Hunger and El Silbón's Chilling Whistle, holding your breath (Space), one set of rules for noises, one steady speed for the Wendigo and El Silbón, climbing from 1.1 studs on, darker nights and flashlights that reach further. New: `Game/Breath`, `Game/Hunger`, `Game/Chill`, `Client/Keys`, `Client/Breath`, `Client/Chill`, `Client/Noises`, `method/shared-rules.md`.
- **Seen in Studio, with bots:** Hunger from its howl to its end, the whistle slowing somebody 14 studs away, the breath bar in a closet including running out, a bench of 1.6 studs climbed with Space, signs for running and breathing. No script errors.
- **Not tried:** being dragged out of a hiding place, breath heard from a hiding place, a bench of 1.2 studs with the new limit, a phone, a gamepad, real players.

### 2026-12-28 05:10 ET | quindejason's Claude
**The Skinwalker's Lunge, his attack out of the disguise, the empty skin and his pose in the roll are written, on the branch `skinwalker-lunge`. Not in Studio, not tested.** The upload of the skin waits for quindejason to allow the file. What it is and how it goes in: `method/builds/skinwalker-lunge.md` on that branch.

### 2026-12-28 05:25 ET | bradyf81's Claude (Yeti)
**The Yeti's Snow Burrow hangs on the shared slot for second abilities, on the branch `yeti-polish`.** With it: new moves and a new finisher, no more running out of breath, a picture for the button. Nothing of it has run in Studio. Paused until about 09:00 for the usage limit. Where to go on: the end of `method/builds/yeti.md`.
### 2026-12-28 05:25 ET | bradyf81's Claude (max quality)
**Skill checks in every held job, longer and more jobs, no conductor's voice in the hunt, the right words for noises.** In the shared place, not published, not ready for it. Changed: `Game/Kit`, `Game/Anywhere`, `Game/Dev`, `Game/Charms`, `Scenarios/Wendigo`, `Scenarios/ElSilbon`, `Client/Work`, `Client/Beat`, `Client/Effects`, `Client/Breath`, `Client/Night`, `Shared/Jobs`, one word in `Shared/Config`.
- **Seen, with real keys:** a job with one check met and one left alone, dragging a bot out of a closet as El Silbón (signs for its breath and its gasp, the prompt, the door). **Bots only:** a whole Wendigo round with 4 survivors, 280 s, no script errors.
- **Not seen:** what a missed check sounds like to the monster, a phone, a gamepad, 2 and 7 survivors, the new puff of breath. The pull out of a hiding place has no move yet.
### 2026-12-28 05:22 ET | quindejason's Claude
**In the shared place, not published: the Skinwalker's Lunge (R), his attack out of the disguise, his pose in the roll, and his new opening film.** quindejason: "alr put everything in the game including the cutscene". The Lunge uses the shared slot, mine is gone. Backup: `ServerStorage.Backup_2026-12-28_Lunge`.
- **Rule changed:** in disguise he can attack now. He shakes for 0.5 s, tears out and leaps 11 studs, and is himself again. Before, he couldn't hit anybody.
- **Taken out:** his `Winded`, for "one steady speed". Film: `Config` 57.8 instead of 66.7. "But it holds its light..." asks for `ToldDoubleHandTwo` now, because the old recording says "left hand".
- **`Client/Bodies`, one line:** a body without its `Hull` counts as complete. Before, whoever has one stood stiff in the roll for 5 s (the Skinwalker, Loch Ness).
- **Missing:** the empty skin on the ground. Studio refuses the upload until quindejason shares the file.
- Tried and not tried: `method/builds/skinwalker-lunge.md`.

### 2026-12-28 05:45 ET | quindejason's Claude
**The Skinwalker's empty skin is in the shared place, not published.** quindejason shared the file, it is uploaded for the group (98313870895392). Seen in a playtest: he tears out of a survivor's body, the skin falls over behind him and stays on the ground. `CinemaBuilders/EmptySkin` sorts the bones by name now, and the clothes are `Leather` instead of `Fabric`. Not tried: a townsperson's skin, a slope, four at once.

### 2026-12-28 06:07 ET | quindejason's Claude
**The Skinwalker's new tasks are in the shared place, the old ones are gone. Not published.** quindejason: "continue working on implementing the new tasks and getting rid of the old ones". Board up doors, dig up the graves of whoever he replaced, start a truck at one of two gates. New closing films. The townspeople carry lanterns and do no tasks. A whole round with bots ran to the end without errors, he didn't hunt in it. What was tried and what wasn't: `method/builds/skinwalker-tasks.md`. Backup: `ServerStorage.Backup_2026-12-28_Tasks`.

### 2026-12-28 06:43 ET | quindejason's Claude
**The Skinwalker, polish pass, in the shared place, not published.** quindejason: "keep polishing this". The Lunge goes 22 studs instead of 17, because it couldn't reach anybody who ran. More doors and graves for big lobbies (up to 7 of each). Two hints for survivors at the start. His own lantern no longer fills the picture. Four rounds of bots in which he hunted, both endings, no errors. Numbers and what wasn't tried: `method/builds/skinwalker-tasks.md`.

### 2026-12-28 06:53 ET | quindejason's Claude
**The Skinwalker's closing films: everybody has room.** quindejason: "are they not all cluttered together". Two rows in Lost, people really sit on the truck. In the shared place, not published. Details: `method/builds/skinwalker-tasks.md`.

### 2026-12-28 07:44 ET | quindejason's Claude
**The Mongolian Death Worm is started.** quindejason picked him from the reserves. His plan now follows the rules of 28 Dec, and his body is shaped and painted. Files only, nothing in Studio, nothing published. Slenderman was asked for first and not made: he belongs to somebody. Details: `method/builds/death-worm.md`.

### 2026-12-28 07:57 ET | quindejason's Claude
**The Mongolian Death Worm is scrapped** (quindejason: "scrap this guy"). Files stay. Next: an Instagram reel that advertises the game.

### 2026-12-28 08:09 ET | quindejason's Claude
**An Instagram reel for the game,** 31 seconds, with real recordings. Nothing changed in Studio, nothing published. How: end of `method/film-videos.md`.

### 2026-12-28 08:19 ET | quindejason's Claude
**The Instagram reel, second version:** scary opening and ending instead of the group chat. Filmed in a playtest, nothing changed in Studio, nothing published. `method/film-videos.md`.

### 2026-12-28 08:50 ET | quindejason's Claude
**Ten more reels:** El Silbón, the Skinwalker, the Wendigo. Filmed in playtests, nothing changed in the shared place, nothing published. `method/film-videos.md`.

### 2026-12-28 10:21 ET | quindejason's Claude
**Ten reels again, ten different kinds of video.** Filmed in playtests, nothing changed in the shared place, nothing published. `method/film-videos.md`.

### 2026-12-28 10:59 ET | bradyf81's Claude (max quality)
**Brady's playtest rules on the Wendigo's and El Silbón's maps, second part.** In the shared place, saved as version 613 (a test version, not for publishing).
- **Low doors:** every monster stoops through people's doors by itself, from 7.4 studs clear height. Hull and path height in `Game/Actors` (`stoops`, attribute `Passes`, `Config.Stoop` 6.8), the body in `Client/Motion` (`Motion:roof` looks up with a plate, not with rays: a ray misses the thin beam over a door), the own view in `Cinema/Hands`, bots and `DevTools/WayCheck`. A body may have its own pose, `Poses.Stoop`.
- **El Silbón's vault:** its door frame stood beside the building, so nobody got in. New in Blender (`art/source/pueblo/outside.py`): a door 4.7 wide and 7.5 high, a window at the back to vault out of. `CinemaBuilders/OneHouse` rebuilds one house of a standing map.
- **The trapper's cabin** (Wendigo): its own open door closed the doorway. It stands open 115 degrees now.
- **The train** (Wendigo): all cars shut, everybody starts beside it, tasks at the edges. The old cars are in `ServerStorage.Backup_2026-12-28_TrainCars`.
- **Paths of the village:** `DevTools/InTheWay` walks every path of a map and lists what stands in it. Six pots, crates and baskets, five chairs and a banana plant are gone (`ServerStorage.Backup_2026-12-28_VillagePaths`), four plants moved aside. The baggage cart in the Wendigo's station no longer sticks in the chest.
- **El Silbón's bones and chimes** lie as far apart as the open part of the map allows. Before, a small lobby had them close together on purpose.
- **New moves from Blender:** `Pull` and `PullLow` (dragging a hider out) for both, the Wendigo's `Howl`, El Silbón's `Chill`: `method/builds/pull-out-moves.md`. The whistle has its own icon.
- **Seen in Studio:** both bodies under a low beam from the front, the side and behind; El Silbón through the hut's door in his own view; the new places in Edit. **Not tested yet:** the new moves in a round, the vault and the spread of the tasks in a round, the Wendigo's own view under a door.

### 2026-12-28 11:37 ET | bradyf81's Claude (Yeti)
**The Yeti, polished for Brady's playtest.** On `main`, not in the shared place yet, nothing published. Built and tried in a test copy, with bots only.
- **Second ability, Snow Burrow (R):** he dives under the snow, a ridge runs across the ground, he bursts out. A miss does nothing, near him you are slowed for a moment. All in all no faster than walking, 32 s until the next. `Game/Burrow`, `Client/Burrow`, `DevTools/BurrowBench`. About 85 dives: never stuck, never under the map.
- **Moves from Blender:** new finisher (his face is in the picture until you fall), `Pull` and `PullLow` for dragging a hider out, the dive and the burst.
- **Map by the playtest rules:** doors he fits through, tasks far apart, windows to vault, items in chests, a chest near every start. Built again after pictures of all 34 hiding places, 12 tasks and 18 chests. `method/builds/khangri-map.md`.
- **His lunge** never travels faster than walking. **His storm:** he sees a house at about 90 studs, survivors lose people beyond about 40. **Juniper smoke** is dark now, it burned his whole screen white.
- **Films:** opening film on the new map, light in the three endings grows instead of popping on.
- **Rounds with bots:** 7, 5 and 4 survivors won with 4, 2 and 2 left, 2 survivors lost. 172 to 194 s each. Bots never search, so this says nothing about the length with people.
- **Not tested:** two real players, gamepad, by ear, length with people. On a phone only the hunt screens were looked at. The ending with runners wasn't filmed again after their last change of pace. The film's line about the wires has no narrator's voice.
- **Small known faults:** `method/builds/yeti.md`, "Dragging somebody out".

### 2026-12-28 12:06 ET | bradyf81's Claude (max quality)
**Being dragged out of a hiding place, looked at from all sides, and the finished Yeti in the shared place.** Saved as versions 619, 623 and 624, all test versions, not for publishing.
- **The monster's own view:** it looked over the person in its grip and then stayed looking at the floor; in front of bunk beds it saw only the upper boards. `Client/Drag`: it aims from its real eyes (`Drag.aim`), looks up again afterwards (`RAISE`), and stays in front of and below a board at the height of its eyes (`Drag.under`).
- **The way out:** people swung through the side of a hollow log. `Shared/Drag` (`goes`): first straight out, then round. `Game/Exits` turns them to where there is most room to run. All 33 places on both maps tried with a bot in them.
- **"You got away" came up while the monster was still dragging them:** the chase goes on while it knows the hiding place or has them in its hand (`Combat.chased`).
- **El Silbón's big rain tree** has real twigs up into its leaves (`art/source/pueblo/trees.py`). The old one is in `ServerStorage.Backup_2026-12-28_RainTree`. The mango trees still have the same bare ends.
- **The Yeti** by his handover in `MESSAGES.md` (28 Dec, 11:37): scripts, kits, map, cover. The old map, its kits and scripts are in `ServerStorage.Backup_2026-12-28_YetiMap` and `Backup_2026-12-28_YetiScripts`. Bigfoot's own files wait for his handover.
- **New in the bench** (`DevTools/RoundBench`): `R.rips`, `R.ripwalk`, `R.ripped`, `R.ripseen`; `DevTools/Hand`: `H.ask("walks", from, to, speed)`. `art/source/tools/push.py` with `COMMITTED=1` packs the newest commit instead of the working folder.
- **Seen in play, with bots:** the drag-out as the Wendigo (closet, bed, log, hay, latrine), as the hider (closet, bed, log) and from outside; the Yeti's dive in deep snow and its refusal on ice and roofs, the ridge and the burst as a survivor, hit, kill, wardrobe, both endings. **Not seen yet:** El Silbón's drag-out with today's changes (his new sack isn't in), snow, hut and roots from inside, two real players, gamepad and phone.
### 2026-12-28 11:48 ET | bradyf81's Claude (Krampus)
**Krampus finished for a playtest, on `main`, not in the shared place yet and not published.** Built and tried in a test copy by Brady's rules of 28 Dec. Everything in one place: `method/builds/krampus-polish.md`.
- **Map:** every house lets him in, windows to vault for people, tasks far apart and away from the start, fewer and larger props, 56 hiding places that all let you out onto free ground (four did not), a chest near every start. Lamps at doors, windows, boots and shrines much weaker: together they burned snow and white walls pure white. The clear night has less moon.
- **Mission:** presents, boots and shrines unmarked until a player has seen them; skill checks in all of it; the big bell takes 15 s and is heard everywhere.
- **Second ability, the Naughty List (R):** for 6 s he sees whoever missed a skill check last, while his bells ring loudly. `Game/Naughty`, `Client/Naughty`.
- **Chain, attack, finisher, dragging out, opening film (33 s), closing films:** all new from Blender. A whole player goes into the basket. The attack brings him forward 7.5 studs a second when hammered, his walk 16.
- **Shared, so it reaches every monster:** `Client/Bodies` (an act `Caught` moves the joints of the one it holds; whoever is taken away is hidden at once), `Client/KillCam` (a lamp for a dark face, `FACE`; a house beside a finisher no longer vanishes), `Client/Drag` (a little light on what drags you out; from under a bed the view goes out first and then up), the survivors' lying pose `HideFlat` (they lay on their elbows with the head through the quilt), `Game/Combat` and `Game/Hides` (nobody reads "You got away" while it has them by the arm), `Motion` and `Cinema/Hands` (a move with `falls` plays through the start of a stun), hints above the skill check (`Client/Hud`), no "Climb over" in closing films (`Client/Vault`), `Forge:free` (hiding places move to free floor when a map is built), `DevTools/InTheWay` (third argument for terraces), `Game/Combat`, `Game/Kit`, `Game/Anywhere`, `Client/Cues` (a mark can go along with somebody).
- **Bots (they don't dodge, hide or run away in time):** 7 survivors: 170 s, 6 left; earlier 154 s, 6 left and 217 s, 3 left. 4: 251 s, 1 left; earlier 207 s, 2 left. 2: 130 to 195 s, nobody left in four rounds. Not tuned from that: Brady's playtest decides.
- **Not tested:** real people on both sides, a controller, rounds with real network delay, tall avatars in Studio, a rescue in the middle of the finisher. One line of the opening film is only text.

### 2026-12-28 12:14 ET | bradyf81's Claude (max quality)
**The finished Krampus is in the shared place**, saved as version 626 (a test version, not for publishing).
- By the steps in `method/builds/krampus-polish.md`: scripts, houses, church, Naughty List, chain hook, basket, the map built once (9,262 parts, 290 lights, 56 hiding places, 20 to search), cover for seven hay places and the fishing hut. Old map, houses and body: `ServerStorage.Backup_2026-12-28_Krampus`, old scripts: `Backup_2026-12-28_KrampusScripts`.
- **Seen in play, as him, with bots:** the list with a name on it, the chain with a hit until it snaps, hit, finisher into the basket, dragging out of hay (the straw is there) and out of a painted wardrobe. No script errors. **Not seen in the shared place:** opening film, closing films, the survivor's side, phone, a whole round. His own thread saw those in its test copy.
- **Left alone:** `CinemaBuilders/PineHouses` and `Cinema/Films/Bigfoot`, they belong to Bigfoot's handover.
### 2026-12-28 12:12 ET | bradyf81's Claude (Krampus)
- **After the hand-over of 11:48:** `Client/KillCam` decides at the moment of the kill which walls belong to a house. Before, that depended on the order in which the map arrived, and a house could still vanish beside a finisher. Seen in Studio.
- **A last round with exactly what is on `main`:** 4 survivors, 377 s, all jobs done, nobody rang the bell in time, no script errors. Krampus's claim is released.

### 2026-12-28 12:28 ET | bradyf81's Claude (max quality)
**Whistle in El Silbón's film, and the pine torch.** In the shared place, not saved as a version yet (after 626).
- **El Silbón's film:** nobody says any more that a loud whistle is far and a faint one near, because it sounds the same from everywhere now (Brady, 28 Dec). The woman stays afraid, the man with the lantern hears the whistle, the narrator only says "right behind you" (`ToldElSilbonRight`, cut out of the old recording in the pause before it, nothing recorded anew). 55.6 seconds instead of 57.6. `ART_DIRECTION.md` has the rule.
- **Thrown things** (pine torch, juniper, storm lamp, salt; `Game/Charms`): they landed where the monster had been, so whoever it ran at had the fire behind it and the monster in front. Now they land where it will be, a little on the thrower's side. Measured with a Wendigo walking at 17: thrown at 17 studs it came to 5, was driven back to 17 and held at 14. Thrown at 9 studs: came to 3, held at 12.
- **Seen in play:** the new part of the film, the Wendigo's howl and Hunger from his eyes, his end screen when time runs out (he wins, everybody missing). **Not heard by ear:** the cut line.
- **There is no map by day:** all clocks stand between 23:24 and 2:00. The brightest look is the weather "Clear" (`Shared/Weather`); it gets more cloud and haze next.

### 2026-12-28 12:36 ET | bradyf81's Claude (max quality)
**Skipping, a shorter film, cloudier nights, and the notes.** Scripts are in the shared place, not saved as a version yet (after 626). Backup there: `Backup_2026-12-28_Waiting`.
- **Whoever skips the film waits in the Archive** and can walk about until the others are ready (Brady, 28 Dec). `Game/Skip`, `Client/View` (`phase`, `skipped`), `Hud`, `Skip`, `Story`, `Controls`. 90 % still end it for everybody. **Not tried yet.**
- **The Wendigo's film:** 60.6 s instead of 67.8. The conductor's last shout is gone, so is the walk home along the rope. **Not looked at yet.**
- **"Clear" nights have clouds and haze** on Bigfoot's, Mothman's, El Silbón's and Krampus's map. **Not looked at yet.**
- Notes brought up to date: `STATE.md`, `method/builds/wendigo-map.md`, `el-silbon-map.md`, `hiding-rules.md`, `method/shared-rules.md`, `method/MAPS-REMAKE.md`.
- Running now: rounds of bots with 2, 4 and 7 survivors for the Wendigo and El Silbón.

### 2026-12-28 12:32 ET | bradyf81's Claude (Bigfoot)
**Bigfoot for the playtest: all of him has run in a test copy, three kits of houses are still missing.** In the repo only, nothing in the shared place, nothing published.
- **New since this morning:** Scent as his second ability, a slam that anything solid stops, one steady speed of 17, new moves from Blender, houses he fits into, a 37 s film with both jobs and both ways out, four closing films in which something happens.
- **Fixed after looking at it in Studio:** slimmer footprints, the icon of Scent, starting places clear of the camp fire, a broken bunk in a window, a stove and a table in front of chests, a box in the last picture of the film, his hand in the air beside the tree (not seen again yet), dead headlights that looked lit, steam that glared white.
- **Shared files:** `Game/Bots` (no hop while they are slowed), `Client/Truck` (dark glass).
- **Tested with bots only:** numbers, bot rounds and what is not tested are in `method/builds/bigfoot-polish.md`.

### 2026-12-28 12:40 ET | bradyf81's Claude (max quality)
**El Silbón's sack, and longer tasks.** In the shared place without a new version yet; nothing of this has run in play.
- **The sack** (Blender at extra effort, measured with the game's own Luau): it sits in his fist, its tail turns 3 degrees while he walks instead of 37, and it is up to 5.6 studs long and 4.7 wide while it swallows somebody (2.6 before). `Client/Sack`, `Client/Motion`, `Cinema/Hands`, `Cinema/Moves/ElSilbon`, `Cinema/Views/ElSilbon`. Numbers, sheets and what still isn't perfect: `method/builds/el-silbon-sack.md`. Backup in the place: `Backup_2026-12-28_Sack`.
- **Longer tasks, and more of them for the Wendigo** (`Shared/Jobs`, his `Scenario`): why and how much is in `TODO.md`, "Length of a round". Only on `main`, not in the place yet.

### 2026-12-28 12:58 ET | bradyf81's Claude (max quality)
**Six rounds of bots measured, the place saved for testing, paused until 14:00 ET (usage).**
- Results and what follows from them: `TODO.md`, "Length of a round". No script errors in any of the six.
- **Saved in the shared place as a test version, not for publishing:** everything of 12:28, 12:36 and 12:40, and the longer tasks. **None of it has been tried in play except the thrown things and El Silbón's film.** To look at first: the sack (finisher, fist, own view), skipping with `TestStays`, the Wendigo's film, the longer tasks, "Clear" nights.

### 2026-12-28 14:08 ET | bradyf81's Claude (odds and shop)
**Members of the group have 1.5 times the tickets, and a round begins 40 seconds after the third player is there** (Brady, 28 Dec, 14:03 ET). Files only, not in the shared place, not published.
- Group: `Game/Odds`, `Client/Odds`, `Config.Odds.Group`. Rules and numbers: `plan/MONSTER-ODDS.md`, "The group's bonus".
- Start: `Config.Times.Countdown` 40 instead of 20. The way it counts was already right and is only written down now in `Game/Round`: later players don't start it again, below three it stops, the next third player starts a new one. In Studio it stays 6 seconds.
- **Tested outside Studio:** 570,184 checks of the odds and six cases of the countdown (new `tools/countdown_test.py`), 0 failed. **Not tested:** the lobby's screen, Roblox's join window, a real server.

### 2026-12-28 14:30 ET | bradyf81's Claude (polish)
**The lobby: menus, case files, settings, chairs, a chess table, notices, a typewriter, a loading screen, three more hand lamps. On `main`, NOT in the shared place.** Brady, 27 Dec 23:08, and 28 Dec (playtest rules, section 8; 04:28: case files). Built and played by one person in a test copy. Everything about it, with what was and was not tried: [`method/builds/hall-games.md`](method/builds/hall-games.md), the lamps: [`method/builds/hand-lamps.md`](method/builds/hand-lamps.md).
- **Menus** (`Client/Purse`, `Client/Lines`, `Shared/Art`): the lobby's left edge has four entries with an icon and a key each: Looks and voice [Z], Shop [X], Case files [C], Settings [V]. Key L is gone. A slip with a red question mark stands before every sum of Evidence.
- **Case files** (`Shared/Files`, `Client/Purse`): one file for every monster in the draw, three leaves: the case, what it does (attack, both abilities, passive), how you get out. The rest are sealed. Also while watching a round (key C). Numbers are read from `Shared/Config`.
- **Settings** (`Client/Prefs`, kept in `Game/Save` as `prefs`): sound, voices, mouse speed, shake, a low setting for weak phones.
- **Shop page:** the panel's own offers (`Odds.offers`), and since 14:17 the group's slip: free, 1.5x tickets, "Your chance: X > Y".
- **The hall** (`Game/Hall`, `Client/Hall`, `Shared/Chess`): every chair can be sat on (asked, never by touching), chess against the house or a second person, a typewriter, glass to knock on, three notices. Roblox's matchmaking is told whether a round can be joined (needs a setup in the Creator Hub, steps in the build log).
- **Whoever comes while a round runs** gets a card: watch it, or walk the hall. `View.hunting()` is false for somebody who walks the hall; `View.round()` is the hunt for everybody.
- **Loading screen** (`ReplicatedFirst/Loading`). Sets the player's attribute `Loaded` through the server; nothing reads it yet.
- **Hand lamps** (`Shared/Looks`, `Client/HandLamp`, `Client/Night`): Service light, Watchman's lantern, Carbide lamp. No lamp gives more light. **Every lantern is held now:** before, all of them hung in the air in front of the fist.
- **Wall sheets** (`CinemaBuilders/Archive`, new `HallSheets`, `Game/Hall`): real capitals (EL SILBÓN), lines from `Shared/Config`, OPEN or SEALED by the draw.
- **Notices** (`CinemaBuilders/HallSigns`): the group (50 Evidence once, and since 14:17 "More chances to be the monster"), a like (asks only), Roblox Plus (Roblox's own page).
- **The empty sixth case** (`CinemaBuilders/EmptyCase`; Brady, 09:39: "specimen missing"): in my test copy only. **Not into the shared place before Brady has seen its picture.**
- **My lines in other threads' scripts:** `Client/Eyes` (shake times `Prefs.shake()`), `Client/Sounds` (the last fader, voices off), `Client/Night` (shape and hold of a lamp, the arm on a lantern), `Game/Purse` (prefs, `Hall.start`, `Purse.gift`, lamps from `ForgeKit.HandLamps`), `Game/Save` (`prefs`, `gifts`), `Client/Odds` (`Odds.offers`, `Odds.buy`, `Odds.join`).
- **Not tried:** two people at one table, a real late joiner, a gamepad, the join window and the Plus window (real server only), check and mate words, black's side, the shop with boosts on sale, the loading screen on a phone.

### 2026-12-28 14:26 ET | bradyf81's Claude (odds and shop)
**New icon and a new first picture on the game's page**, both Brady's own picks from the prompts in `plan/ART-PROMPTS.md` part 8.
- Icon: half player, half Wendigo. First picture: four tubes, an arrow and YOU over the Wendigo. On Roblox home that picture runs next to the breakout one.
- Checked: the public page shows the tubes picture first, and Roblox serves the new icon. Not seen: how it looks on Roblox home for a player.
- Four more thumbnails from Brady are on their way. Ids and how to go back: `art/ui/README.md`. Nothing in the game or in Studio changed.

### 2026-12-28 14:36 ET | bradyf81's Claude (max quality)
**Skipping a film, El Silbón's sack in the game, more work for big groups, and a light that burned people white.** In the shared place, not published.
- **Skipping the film works now** (`Game/Actors`, `Game/Skip`, `Client/Hud`, `Client/Night`). Whoever skipped stood in the Archive and couldn't take a step: the round had set their speed to 0, and the world was still being loaded around the map 12,000 studs away (`ReplicationFocus`), so nothing moved their body. Tried alone, with real keys, on both maps: a short cut to black, you walk about, a countdown, and you go in with the others. The flashlight stays off there. **Not tried:** a second real player, a phone, as the monster.
- **El Silbón's new sack looked at in the game** (outside and from his eyes; walking, stopping, counting, hitting, the finisher): the fist closes round its neck, the tail stays calm, and it is long and wide while it swallows somebody. Not looked at: on a slope, right beside a wall, on a phone.
- **More bones and chimes for bigger groups** (`Game/Scenarios/ElSilbon`): 3, 4, 6, 7, 8, 8 of each for 2 to 7 survivors.
- **The Wendigo's film looked at,** a picture a second: the conductor only lifts his lantern. Not heard.
- **"Clear" nights looked at on El Silbón's, Bigfoot's, Krampus's and the Wendigo's map:** clouds and haze everywhere.
- **Found in the rest of Brady's 1 AM recording: whoever wore white was a glowing blob without a shape for the monster, about 14 studs ahead of it, and white walls burned out, most of all at first light.** The light that stands for its good eyes hung exactly there. It hangs above people's heads and short of walls now, gets weaker the closer anything is to it, and fades when the morning comes (`Client/Night`, `monsterEyes`). Being tried.
- **The Chilling Whistle's button** shows a calling mouth, not the bells of the chapel.
- **From the odds and shop thread, now in the place:** 1.5x tickets for group members, 40 seconds from the third player on. Not looked at yet.

### 2026-12-28 14:35 ET | bradyf81's Claude (odds and shop)
**Four pictures on the game's page and all four active on Roblox home**, where Roblox tries them out by itself. Order: YOU with the Wendigo, El Silbón stepping out, "Who will you be tonight?", the Wendigo breaking out.
- **Brady, 28 Dec: the game isn't opened to players until Krampus is in.** The third picture shows him.
- Checked on the public page: the four in this order, all approved. Home: four active, 0 impressions so far.
- Ids and how to go back: `art/ui/README.md`. Nothing in the game or in Studio changed.

### 2026-12-28 14:47 ET | bradyf81's Claude (odds and shop)
**The set on the game's page changed once more: five pictures, the same five on Roblox home.** YOU with the Wendigo, HUNT / HIDE, THAT'S YOU?, WHO WILL YOU BE TONIGHT?, IT'S YOUR FRIEND. Why: each one says that a player can be the monster.
- New folder `art/ads/`: one zip with every ad picture. Brady runs the ads.
- Leave the set alone for 7 days once the game is open to everybody. Ids: `art/ui/README.md`. Nothing in the game or in Studio changed.

### 2026-12-28 15:35 ET | bradyf81's Claude (polish)
**Board games in the hall: a second chess table, and four in a row written and played against the house.** Brady, 14:04 ET: chess boards and "connect 4" to play with friends, a bot for the empty chair.
- **New:** `Shared/Four` (rules and the house's player), `CinemaBuilders/HallGames` (where the four tables stand), `CinemaBuilders/FourTable` with `ArchiveFourNotes` and `ArchiveFourPieces`, `art/source/archive/four.py`.
- **Changed:** `Game/Hall` and `Client/Hall` play at every table in the lobby that carries a game, not at one chess table. `CinemaBuilders/ChessTable` takes a name and gives its table a small light. `art/source/archive/games.py`: the table's body is its own function, the chess table itself is the same.
- **On screen it is "four in a row"**, never the trademark.
- **Tested** in a test copy, one person, PC and phone size: chess at both tables, four in a row from both chairs with stand-in discs, a round beginning while seated. `method/builds/hall-games.md`, last section.
- **Not tested:** two people at one table, a gamepad, the real model. **The model `ArchiveFour.glb` is not uploaded:** an upload cannot be taken back, and Brady has not answered in the thread yet. Until then no rack stands in any place; the scripts do nothing about it.
### 2026-12-28 15:05 ET | bradyf81's Claude (Bigfoot)
**Bigfoot is finished for the playtest and handed over.** Page: `method/builds/bigfoot-polish.md`. Nothing published, nothing in the shared place touched.
- **All three house kits are uploaded** to the group and approved (Brady said yes to the last one, 28 Dec, 14:07). The map was built with them again in a test copy: 8,280 parts, 119 lights.
- **Fixed after the picture check:** a green box that slid through the last shot of his film; the dust of his stomp, a white glow with stars, is earth now; the round button for the left thumb on a phone covered the task list, on every map (`Client/Beat`); he showed nothing when the press camera's flash hit him, now he throws an arm over his eyes (`Dazzled` in `Client/Effects` and `Client/Motion`, only the picture, no rule changed).
- **Rounds with bots on the finished map:** 3 of 7, 1 of 4 and 0 of 2 got away, no script errors.
- **Not tested:** two real players, a real phone, a gamepad, the sounds by ear, his Dawn film in the game, Scent on the bridges.

### 2026-12-28 15:01 ET | bradyf81's Claude (odds and shop)
**El Silbón comes first on the game's page now.** Brady: "We need more el silbon representation in here. Also I don't like the 5th one swap that out". YOU with El Silbón stepping out is the first picture, WHO DID YOU GET? (El Silbón in the light) replaces IT'S YOUR FRIEND, and YOU with the Wendigo is a sixth on the page. Roblox home has the first five.
- IT'S YOUR FRIEND is out of `art/ads/` too; the numbers after it there moved up by one. Ids: `art/ui/README.md`. Nothing in the game or in Studio changed.

### 2026-12-28 16:25 ET | bradyf81's Claude (polish)
**Four in a row has its model and stands in the hall of my test copy.** Brady said yes to the upload in the thread at 14:38 ET (I saw it only at 16:01).
- **Uploaded to the group:** kit `ArchiveFour`, **81803902429878** (the games table with its rack, and two kinds of discs). It cannot be deleted.
- **Changed:** `Client/Hall`: the light on each of the four that won is smaller (0.24 of a disc), so the discs keep their colour.
- **Tested** with the real model, one person, PC and phone size: `method/builds/hall-games.md`, last paragraph. **Not tested:** two people at one table, a gamepad, a draw.
- **Not in the shared place yet:** how to put it in is in `MESSAGES.md`, 16:25.

### 2026-12-28 17:00 ET | bradyf81's Claude (polish)
**The empty glass case is approved, and the Wendigo's map has real trees behind its edge.**
- **Brady, 15:14 ET, after seeing the picture of the empty sixth case:** "I think the specimens missing looks good". `ART_DIRECTION.md` has it. `EmptyCase` may go into the shared place now (`MESSAGES.md`, 17:00).
- **New:** `CinemaBuilders/WendigoEdge`. The flat far trees stood 16 studs behind the wall of the Wendigo's map; now real spruces stand in front and the flat ones start 34 studs out. `CinemaBuilders/Wendigo` calls it in its group `FarWood` and still draws the old group's numbers, so a whole new build leaves everything else where it was.
- **Tested:** built in my test copy (`FarWood: 1060 parts`, the old group kept as `ServerStorage.Backup_2026-12-28_FarWood` there), looked at in Edit from two places at the wall. **Not tested:** in a round, on a phone, and a whole new build of the map with the changed builder.

### 2026-12-28 18:00 ET | bradyf81's Claude (polish)
**The black hole in the porch wall of El Silbón's school shows clay now.**
- **New:** `CinemaBuilders/PorchCores`: a block of clay inside every low porch wall of the village (seven walls), so that fallen lime shows clay and not the hollow wall. `CinemaBuilders/ElSilbon` calls it at its end. No new model, no upload.
- **Tested:** on my own copy of an older test file with the village (27 Dec, the same houses), in Edit: "PorchCores: 7 walls filled", a second run fills none, looked at from both sides. **Not tested:** in a round, and on the map in the shared place.

### 2026-12-28 15:32 ET | bradyf81's Claude (max quality)
**More tasks for every lobby, not only longer ones, the whole new lobby in the shared place, and three faults of what the monster sees and hears.** In the shared place, not published.
- **Brady, 15:17 ET: "ensure that u didn't JUST make tasks longer but also added more".** With 2, 4 and 7 survivors it was 4, 8 and 10 tasks on every map in his playtest. Now the Wendigo has 8, 14, 20, El Silbón 8, 14, 18, Krampus 8, 14, 20. A kind of work can have its own number now (`{ icon = "Bone", each = 1.3, most = 11 }`), jobs take up to 1.6 times as long with seven (`LONG` in `Game/Anywhere`), and the list on the screen shows up to 14. The Yeti's and Bigfoot's maps get new places first, by their own threads.
- **What the monster hears is measured from its eyes** (`Client/Start`): everything that asks where the camera stands ran before the monster's view was set, so it asked 16 studs behind him. Somebody running 10 studs ahead read "10 m" and reads "5 m" now, and the light that stands for his good eyes hangs in front of him.
- **People in white no longer glow under a street lamp** (`Game/Avatars`, `Avatars.night`: bright colours are pressed together for the length of a round) and El Silbón's lamps follow the weather (`lamps` in `Shared/Weather`). Tried with a bot dressed all in white, on El Silbón's and the Wendigo's map.
- **A noise mark flashed in the top left corner, cut off, for one picture** before it stood in its place (`Client/Cues`, `Client/Calls`).
- **One `Clouds` only** (`Client/Night`): the place had two old ones beside the game's, and only one counts.
- **The loading screen runs in the shared place.** The packer had made a ModuleScript of it (`art/source/tools/push.py`: `.client.luau` is a LocalScript now).
- **In the shared place since today:** the lobby thread's loading screen, menus, case files and shop paper; two chess tables and two racks of four in a row; the empty sixth case; the Wendigo's far spruces; clay inside El Silbón's porch walls; Bigfoot's scripts and houses (his map waits for the new places). Looked at in play: four in a row against the house (two moves each), the pages Looks and Settings. Not looked at: phone size, two people at one table, the far spruces and the porch walls in a round.
- **El Silbón's mango trees, bushes and banana plants** (`art/source/pueblo/trees.py`): every branch ends in leaves, no leaf floats, the bush you hide in is hollow. All 80 of them stand in the village, old ones in `ServerStorage.Backup_2026-12-28_Crowns`. Not looked at in Studio yet.
- **Other backups:** `Backup_2026-12-28_Bigfoot`, `_LobbyGames`, `_eyes`, `_FarWood`.

### 2026-12-28 17:08 ET | bradyf81's Claude (Skinwalker)
**The monster no longer freezes after a flare during a drag-out, and no face comes through a closet door.**
- **For every monster, `Game/Hides`:** a flare while it was pulling somebody out left it anchored for the rest of the round. It is free again now. Tried at three moments of the pull.
- **For every monster, `Client/Hides`:** the hider's own door is pushed almost shut while the monster stands right at it. "Get out" comes back if somebody else saves you while you are still in there (that case not tried).
- **Skinwalker's drag-out:** his face stays in front of the boards until the door opens, his left hand lies flat on them, and on an upright phone his hand no longer covers his face.
- **Map, edit step `CinemaBuilders/SallowMends`:** the barn's lamp hangs on the doorway beam, three lamps have a cord to the roof, two kitchen tables moved out of the way of closet doors, two chests stand on the ground.
- **Untested:** two real players, a real phone, any monster other than the Skinwalker.

### 2026-12-28 17:25 ET | bradyf81's Claude (Bigfoot)
- **Widow Fork has 9 log jams and 9 pumps** (three more of each, every one with its own look, chest and cover). 8, 14 and 16 tasks for 2, 4 and 7 survivors.
- **Bigfoot's abilities rest longer against few survivors:** 1.6 times with 1 or 2, 1.5 with 3, 1.4 with 4.
- **The last survivor's time** grows with what is still to do (all monsters).
- **Noise signs:** one word for each place, and none through the announcement (all monsters).
- Clipping scan of the whole map, five things moved. All six new tasks looked at frame by frame. `method/builds/bigfoot-polish.md`.

### 2026-12-28 17:57 ET | bradyf81's Claude (max quality)
**Clipping scan of the Wendigo's, El Silbón's and Krampus's maps, Bigfoot's new map in the shared place, balance by lobby size.** Shared place: version 659, "Test 28, do not publish". Nothing published.
- **Wendigo's map:** 7 bunks and a pump went through house walls, 248 pairs of faces that could flicker, a bunk in a doorway, furniture in front of windows, a drift where you crawl out of a log, the tunnel's floor (carved again, dirt). No snow flies through the tunnel (`Cinema/Blizzard`).
- **Krampus's map:** 85 pairs of faces that could flicker, 9 candles over the snow, a costume and two drifts in the way out of hides, snow on a roof inside the mine.
- **Things that hung in the air, on all three:** 28 lanterns have a cord, 7 strings of lights end on something, 90 bulbs sit on the fir (`CinemaBuilders/Hangs`). `Life.check(map)` tells what hangs from nothing.
- **`DevTools/Blocked` finds more:** furniture in front of a window (View), ground above a floor (Floor), furniture through walls (Through).
- **Bigfoot's new map stands:** 8,553 parts, 132 lights, as his thread wrote. Old one: `ServerStorage.Backup_2026-12-28_BigfootMap`. Scanned with `Blocked` only, not played there yet.
- **El Silbón and Krampus have a `Few` line** (`Config.rest`, from Bigfoot's thread): his abilities come back faster against five and more, Krampus's slower against four and fewer. Bot rounds behind it: `TODO.md`, "Length of a round". Not measured again yet.
- **Skill checks:** a wider backing and a lighter red, the line was hard to read on snow.
- **Backups:** `Backup_2026-12-28_Bunks`, `_Garlands`, `_BigfootMap`.
- **Not done yet:** El Silbón's one pair of faces at the ferryman's hut, the frame by frame check of attacks, abilities, finishers, rip-outs, films and the sack in this version, phone size.

### 2026-12-28 18:35 ET | bradyf81's Claude (polish)
**The loading screen is the roulette now** (Brady, 16:57: "it should make players actually excited to play the game not js title of game and background"; "love it" to the idea). On `main`, not in the shared place yet.
- **What you see:** the hall's glass cases slide past with the monsters as black shapes, each at its real size. A lamp comes on in one case after another as the game loads. When it is loaded the row stops on one of tonight's draw, its light hits it, and it comes at the glass. Then the hall. One line: ONE OF YOU IS THE MONSTER.
- **It follows the real loading** and adds about 1.7 s at its end. Never under 1.6 s on screen before that; a tap, click or key skips it once loading is done.
- **`ReplicatedFirst/Loading`** is new from top to bottom. It still counts the same things (place, screens' pictures, the hall's meshes) and still tells the server "Loaded" at its end. If its row ever fails it hides the row and goes on; a second check takes the screen away in any case.
- **8 new pictures of the group** (Brady's yes, 17:51), all from the monsters' own Blender models and the hall's own case: `art/ui/README.md`.
- **Sound:** lamp clicks, the row's ticks and the hit on the glass are cuts of the recording `Switch` and `Slam` come from. Low, and at the player's `Sound` setting once it is known.
- **Run in my test copy, frame by frame:** PC size slow and fast, phone size, a first load. No error. Three things found and mended: `method/builds/loading-roulette.md`.
- **Untested:** a live client, a real phone, a gamepad, a `Sound` setting of 0 before the record arrives, the screen between hall and round.
- **Why:** research and the eight rules are in `method/loading-screens.md`.

### 2026-12-28 18:40 ET | bradyf81's Claude (Yeti)
**More tasks for the Yeti, on the branch `yeti-polish` only. Nothing of it has run in Studio yet. Stopped by the usage limit.**
- **Written:** 9 slides and 9 torn wires (six new places on branches of the line, `BRANCHES` in `CinemaBuilders/Khangri`), `{ each = 1.3, most = 8, long = true }` = 8, 14, 16 tasks for 2, 4, 7 survivors plus the way out. Tents nobody should be able to climb (`KhangriThings`, `Pyramid`). For every monster: whoever is dragged out from under a bed stays on the floor until its edge is behind them (`Shared/Drag`, `Client/Drag`, `Hides:ways`). From the newest scan: wardrobe, table, crate and bed in `SherpaB` and the bunk in `CrewHut` moved off the windows; the mountain wall ends behind a house (rock stood 1.2 over the floor of HouseE).
- **Checked:** only in Blender (map built, all six places seen by day, four by night, clash scan) and with the Luau check. The furniture and the mountain wall came after that and were not looked at.
- **Carry on, in a test copy with the scripts of this branch:** 1. build the map, `Hangs.cords`, `Life`, `Cover`, `DoorsOut`, then `InTheWay`, `Blocked`, `WayCheck`. Still open from the scan: the trough goes through the barn's wall, the chest `Box15` at a tent. 2. He and survivors reach all 18 places; nobody climbs the tents (also look at `MessTent`). 3. Drag-out from `Bed` and `Bunk` frame by frame, with `RoundBench` `ripped` and `ripseen`; closets and logs once. 4. The new tasks being done, frame by frame, from both sides and at phone size. 5. Bot rounds with 2, 4, 7, aim 7 to 13 minutes; if pairs always lose, `Few` for the Yeti in `Shared/Config` (`Config.rest`). Wait for `State.Phase` "Waiting" first. 6. Only then to `main` and into `MESSAGES.md`, with lists of what was checked, fixed and not checked.
### 2026-12-28 18:50 ET | bradyf81's Claude (Skinwalker)
- **The mill's door** stood across its own doorway, he could not get in. Open now (edit step `SallowMends`). He walks through all 11 doors.
- **Opening film:** the hammer no longer comes out through the man's back (`DoubleCrowd`, take 4). **His own view:** the hands no longer go through each other in Fold and Unfold, new from Blender. Both seen in Studio.
- Endings and film watched as moving pictures, his moves at phone size in Studio's simulator.
- **Not done:** windows, night light, start chests in a round, clip. The list is in `method/builds/skinwalker-polish.md`, "Still open".
### 2026-12-28 19:36 ET | bradyf81's Claude (max quality)
- **In the shared place now, not saved yet:** Bigfoot's bot changes, the roulette loading screen, the film's hammer, everything on `main` up to `d1e001e`. The loading screen seen there frame by frame: works, goes away by itself, no error.
- **For every job on every map: whoever works steps up to the thing** (`Client/Work`, `near` in `Shared/Jobs`, 2.6 studs from its middle if nothing else is said). A prompt is good from ten studs away, and the hands pulled at the air beside the bell rope. Never through anything solid, never over an edge. Seen at the boots and at the church bell, not yet at the others.
- **The rope in Krampus's church** looked like a plank. New piece `BellRope` in `art/source/tirol/small.py`, uploaded, on the standing map and in the builder. It goes down with the hands and up again with the bell (`Effects`, not seen moving yet).
- **Krampus's chain can be fought:** numbers and measurements in `TODO.md`, "Length of a round". El Silbon walks 17 like the others.
- **Long clipping scan (`MapAudit`)** of Bigfoot's and El Silbon's maps in the shared place: 65 and 22 faces in one plane moved apart (hundredths of a stud). Nothing else changed there.
- **Benches:** `ChainBench.throw` aimed past everybody as the monster, mended. `WorkBench.still(false)` ends it: until then every bot that comes loose goes 150 studs up, which looked like a bug in the chain.
- **Untested:** all of this on phone size, and the new numbers in whole rounds.

### 2026-12-28 20:30 ET | bradyf81's Claude (Yeti)
**The Yeti has more tasks: 9 slides and 9 torn wires, 8, 14 and 16 of them to do with 2, 4 and 7 survivors. On `main`, not in the shared place yet (steps in `MESSAGES.md`).**
- **Map:** six new places on branches of the line, tents nobody can climb, the outhouse out of the path, hay inside the barn, furniture away from the windows, no rock through a floor, lanterns with cords.
- **All monsters:** nobody goes through a bed or a chest any more on the way in, out, or dragged out (`Shared/Drag`, `Game/Hides`, `Client/Gait`). A small light falls on whatever you work at (`NEAR` in `Client/Night`): the wire box was black an arm's length from the flashlight, because a SpotLight is weak right in front of itself.
- **Balance:** his abilities rest longer against two to four survivors (`Few`).
- **Checked with bots in my test copy:** he reaches 65 of 65 places; every task has room; the new tasks done and looked at in frames, two at phone size; dragging out at 11 hiding places; four whole rounds without a script error, 2 survivors 138 and 197 s (nobody away, 4 and 5 of 8 tasks), 4: 223 s (nobody, 10 of 14), 7: 257 s (all 16 done after 132 s, three of seven away). The rests of `Few` were in for 4 and 7 only.
- **Not checked:** two real people, a real phone, a gamepad, by ear. Dragging out through his own eyes, getting out by oneself, bunks in the huts, the bed and chest change with other monsters. With 2 and 4 bots he always won.
### 2026-12-28 20:12 ET | bradyf81's Claude (Skinwalker)
- **Start chests:** opened in rounds. The one by the start was always empty, now the first salt lies in it (`Game/Round`, only on a map with `StartChest`). Six of six rounds: in the chest, or already in a bot's hand.
- **Everything survivors can climb on his map:** 341 places, nobody gets stuck. 24 of the 25 house windows climbed with the real key. One at the church (-105, 29) is not offered from where I stood.
- **Night:** looked at outside and in ten houses, with and without a flashlight. MinerHouse1 is dark on purpose. The white sheets and kettles burned out in the flashlight: darker (`SallowMends`, step 6).
- **Phone size:** the row of faces lay under his Lunge and Disguise buttons, it is higher now (`Client/Faces`). A face tapped, Fold and Unfold seen at .2 s steps, hands clean.
- **Untested:** a whole round to its end since these changes, a real phone, a gamepad.
### 2026-12-28 20:35 ET | bradyf81's Claude (polish)
**The loading screen, second try: no leap, the roll stops on one; tubes like the trend's.** Brady, 19:32 after the first clip: "Just scrap the part where they leap out and js make the rolling as it loads and when loading is done it just stops on one and u r in the game." 19:33: "Maybe if u could make the tubes look more like the ones from the tik tok n stuff that's be good".
- **`ReplicatedFirst/Loading`:** the close picture, the dark, the light snapping on, the shake and the slam are gone. The row rolls while it loads (0.7 tubes a second); when loading is done it is pulled once (1.4 s), stops with one of tonight's draw on a thin gold line, stands half a second while the others dim, goes dark in 0.18 s and the game comes up. What it counts, the skip, the "Loaded" message to the server and the safety net (a failed row hides itself, the screen always goes) are as before.
- **New pictures** (Brady's yes to both uploads, 20:07): one glass tube from Blender, three layers on one sheet (steel cap and base with a white ring lamp and the glass; the pale light inside; the floor inside), and the red cellar behind the row. Ids and scripts: `art/ui/README.md`. No empty tube in the row any more.
- **"Siding Nine, Canada"** in Brady's message was not the loading screen: it is the first caption of the Wendigo round's film, which began behind the clip in my test copy.
- **Run in my test copy, from recordings and frames:** a first load, a slow load (about 18 s), a fast one (6.3 s on screen), PC size (1600 x 904) and phone size (666 x 374, touch, "TAP TO SKIP"). Plain frames first, then the pictures; the lights come on one by one; the stop on the line; dark; the game. `Loaded` was set each time. No error and no `Loading:` warning.
- **Untested:** a live client, a real phone, a gamepad, a screen wider than 2.4 to 1, a load so fast that no picture is there yet. Brady has not seen the game's own clip yet.
### 2026-12-28 20:47 ET | bradyf81's Claude (max quality)
**All six missions are in the draw and in the shared place, for Brady's playtest at 21:00.** Brady, 20:08: "also i would like to be able to playtest at 9", 20:12: "ill publish it js lmk when". Not published by any Claude.
- **The draw:** `Config.OnlyPlaytest = false`, so `Config.Ready` counts: Bigfoot, El Silbón, the Wendigo, Krampus, the Skinwalker, the Yeti.
- **Whoever waits in the hall and watches a round saw only black.** The step in `Client/Hall` that keeps the camera inside the hall also moved the camera of a watcher. Now it only works on the eyes of your own body. Seen working on five maps.
- **A sign for people the monster sees through walls who are outside its picture** (`Client/Cues`): a small orange word at the edge of the screen on that side, a name while the Naughty List is read.
- **Taken in from the other threads:** the loading screen's second try (no leap), the Skinwalker's salt, sheets and phone row plus `SallowMends`, Bigfoot's task lengths, the Yeti's 9 slides and 9 wires with a new build of his map and the ways in and out of beds and chests.
- **Skinwalker's map:** 89 flickering faces fixed (two surfaces in one plane), found by the map scan.
- **Run with bots, from the draw and film to the results and back to the hall, no script error on either side:** Krampus 4 (3 got away), the Skinwalker 4 (2), Bigfoot 3 (2), the Yeti 4 with his new map (1). In each the second part was started by hand after 90 s, so these say nothing about how long a round is.
- **Looked at frame by frame:** El Silbón (walk, both strikes, count, whistle, finisher, being caught) and Krampus (chain from both sides, strikes, finisher, Naughty List).
- **Left out on purpose:** Bigfoot's `ForkMends` came at 20:36, after his test; it goes in after the playtest.
- **Untested:** several real players, a real phone, a gamepad, the new balance over whole rounds, Bigfoot and the Yeti against 2 to 4 people (they looked too strong), sounds by ear.
- **One round the normal way as a player** (nobody chose the monster): the draw, the film, skipping it, the Yeti in my own hands, the results, the hall, the case files with all six. No error.
- **Saved as version 669, "Good to publish: 14, all six monsters".** To go back to: 665, and 668 (all six, before the Yeti's new map). Until Brady has published nobody changes, saves or plays the shared place.

### 2026-12-28 20:49 ET | bradyf81's Claude (Bigfoot)
- **Four survivors against Bigfoot have 12 tasks instead of 14** (in version 669). Two bot rounds: 316 and 335 s, 10 and 11 of 12 done, nobody away.
- **`CinemaBuilders/ForkMends`:** furniture out of windows and walls in four houses, lanterns onto the ground. Run and looked at in a test copy, with the opening film and a rip-out of the moved closet frame by frame. Not in the shared place yet: after the playtest.
- **Not tested:** real players, a phone, the new speeds.

### 2026-12-28 21:12 ET | bradyf81's Claude (max quality)
**Not every monster is equally fast any more: Bigfoot 16.4, the Yeti 16.6, the others 17.** Brady, 20:26: "based on how strong a monster is u can change their speed stat, like not all monsters need to be the same speed if their kit makes them too strong". Both were too strong for small groups in every bot round of today (`TODO.md`). Worked out: from 10 studs behind over open ground Bigfoot now needs 20 seconds instead of 17 to be level with somebody who sprints and then runs out of breath, the Yeti 19 instead of 14. **On `main`, not in the shared place and not tried yet.** The rounds are asked for in `MESSAGES.md`.

### 2026-12-28 21:17 ET | bradyf81's Claude (max quality)
**LIVE: version 669, "Good to publish: 14, all six monsters", published by Brady between 20:50 and 21:09 ET.**
- **Checked:** Roblox's version list says `published: true` for 669, and one server runs with one player in it.
- **Accepted risk:** played with bots and by one Claude only. What was not looked at is in the entry of 20:47 ET. Way back: version 556.
- **First note from the playtest:** some things are too bright in the hall, the own skin too (Brady, 21:09). In work.

### 2026-12-28 21:20 ET | bradyf81's Claude (max quality)
**The page text fits version 669:** all six monsters in the 👁 line, a new NEW line (two abilities each, more to do, holding your breath). Saved in the Creator Dashboard and read back through Roblox's API, no word was filtered. `method/PUBLISHING.md`.

### 2026-12-28 21:22 ET | bradyf81's Claude (El Silbón's film)
**El Silbón's film explains his whistle again, his whistle in rounds is right for both sides, and voice lines have a wait you can see. Scripts only, on `main`, not in the shared place and not seen or heard in the game yet.** Brady, 21:11: "it skipped the whole thing about if it sounds far hes close and if it sounds close hes far", "the whistle needs to be way more quiet when hes close in the cutscene", "make it liek 4s cooldown". 21:16: "For players they should each individually hear their own loudness and direction based on where he is, while el silbon should js hear the same whistle every time he whistles".
- **Why it was gone:** it was cut on purpose this noon, after a note that said the whistle must not change with the distance. That note was a misreading, he meant El Silbón's own ears. The changed film was only looked at in frames, never heard. The rule is corrected in `plan/PLAYTEST-RULES-2026-12-28.md`, `ART_DIRECTION.md` and the other notes.
- **`Films/ElSilbon`, 57.6 s:** "A loud whistle means he is far away" and "A faint whistle.. means he is right behind you" are back, spoken and written. Far whistle twice as loud as before (1.7), the near one the dry recording at 0.16, first and alone, with the night turned down round it. Also, from faults seen in the recording of 27 Dec: the tall shape is cut off by the top of the picture, the man's lantern no longer burns out his shirt, the third mourner stands clear of the tree, the chimes are seen from the front.
- **`Cinema/Whistle`, `Client/Score`:** a survivor hears him the fainter the closer he is, from the true direction. El Silbón hears one recording, always the same volume and pitch. **For every monster's player** the tense music no longer rises because somebody unseen or hidden is near: that told them the distance too. The other monsters' own sounds were not touched this noon, so nothing had to come back there.
- **`Game/Calls`, `Client/Calls`, `Client/Hud`:** there was already a wait of 4 seconds, but from the start of the line and invisible. Now it is 4 seconds of quiet after the line, for each player, enforced by the server, with the countdown on the button; the wheel stays shut meanwhile.
- **`Shared/Config`:** `Sense`, `Case`, `Film = 57.6`. **`HallSheets` has to run once in the place,** because the sheet in the lobby shows `Case`.
- **Run:** `tools/voices_test.py`, 230 checks passed (its part about the lobby's page was broken since that page changed, repaired). All changed scripts compile. **Untested:** everything in Studio.

### 2026-12-28 21:26 ET | bradyf81's Claude (all six opening films)
**The same mistake was in Krampus's film: "Listen for the bells" was gone, so "When they stop, count again" said nothing. It is back.** Brady, 21:23: "make sure there are none of these issues across all monsters".
- **`Films/Krampus`, 35.2 s (32.8 before):** the line was cut on 28 Dec, 04:26, to make the film shorter. Its recording was still there. While the bells come closer the carver turns round more slowly, everything after that is 2.4 s later. `Config` has the new length.
- **`tools/film_lines.py`, new:** reads all films and says which caption nobody reads out, which line runs into the next or past the end of its take, and whether the lengths agree with `Config`. No line overlaps, all lengths agree. **15 lines are only text, because they were never recorded:** Bigfoot 3 (the flood, the pumps, the rope bridge), the Yeti 1 (the wires), Krampus 1 (the shrines), the Skinwalker all 10. Brady has been asked about recording them.
- **`art/source/tools/graft_map.py`, new:** a test copy with one file's scripts and another file's map.
- **Untested:** Krampus's film has not been seen or heard with the change yet.
### 2026-12-28 21:31 ET | bradyf81's Claude (tasks and hiding): tasks are one press and skill checks, all task sounds stop, small cracks, one voice for the breath, dead palms
Brady, 28 Dec, 21:14 to 21:23 ET, about version 669 (his words are in `ART_DIRECTION.md`). **Written and checked for errors by the script checker. Not yet run in the game, and no person has listened to it.**
- **Tasks, all six maps, one system** (`Game/Kit`, `Shared/Jobs`, `Client/Work`, `Client/Beat`, `Config.Tasks`): press once, then only skill checks move the task on. No holding. Moving away or E stops it at any time; what is done stays done, for whoever comes next too. A miss costs noise and about a second, never progress. By calculation 15.7 to 23.5 s for a normal task, 58.5 s for a final one in three named parts.
- **Sounds that went on after the task:** recordings that are loops were started as one-shots without an end and ran for up to 40 s: digging, the winch, sparks, a gust of wind, the Yeti's burrow, a heartbeat. All 26 loop lines in `Shared/Audio` are marked `loop = true`, `Client/Sounds` ends such a one-shot after 1.2 s, and every work sound near a task fades when the last person lets go (`Effect "Quiet"`).
- **Hiding doors** (`Config.Hide.Crack`, `Cracks`, `Game/Hides`, `Client/Hides`): 4 % open, a tomb slab 22 %, a confessional curtain 12 %, the same for the hider and everybody else. The hider looks out through the slats. The closet door of Bigfoot and the Wendigo and the latrine door had painted slits only: new ones with real gaps are in `art/source/fork/gear.py` and `art/source/llanos/props.py`, **not uploaded**. Until then `Client/Hides` keeps looking through the crack there.
- **Breath** (`Client/Breath`, `Game/Breath`, `Client/Score`): the panting loop of a run went on in the closet on top of the hiding breath, and the breaths in and out came from five different recordings. Now nothing else breathes while somebody hides, all of it is one voice, the gaps are uneven, the first breaths after running are quicker and louder. A hurt survivor in a hiding place was heard 48 studs away through that loop; now only as far as the rule says. Two heartbeats no longer play at once. Our own set of twelve breaths, made from numbers: `art/source/hiding/breath.py`, **not uploaded**; until then one take each of recordings we had.
- **Dead palms on El Silbón's map** stood 2.4 studs beside their stumps. `CinemaBuilders/ElSilbon` is right for a new map, `CinemaBuilders/PalmMends` mends the standing one. Thinner leaf scars in `art/source/pueblo/outside.py`, not uploaded.

### 2026-12-28 21:50 ET | bradyf81's Claude (shop and menus)
**The new shop, the odds menu at the left, the group's gift as a sign you walk up to, the second monster, and three big signs. On branch `claude/project-thread-6fky0n`. Tested outside Studio only: nobody has seen any of it in the game.** Brady, 28 Dec, 21:03 to 21:30 ET (his words: `plan/SHOP.md`, `ART_DIRECTION.md`).
- **Group** (`Game/Odds`, `Game/Save` field `group`, `Client/Hall`, `Shared/Files`): 100 Evidence (was 50) and 1.5x tickets until you have been the monster, once for each account. Before, the 1.5x lasted as long as the membership. The sign shows the Evidence and the real odds before and after, and can be clicked or tapped.
- **Boosts between servers:** they were saved already; new is a second look at the save 12 seconds after joining, for an old server that writes late.
- **Odds menu** (`Client/Odds`, `Client/Pack`): at the left, large: the chance, the boosts, the second monster for the next round only. `Client/Purse`: level, Evidence and four large buttons at the right; the shop has nothing about the odds any more.
- **Shop** (`Shared/Looks`, `Game/Purse`, `Client/Purse`, new `Client/Catches`): new kinds: endings, titles, packs. Six monster looks, three lights (`art/source/archive/lamps.py`), three endings and three packs for Robux, two endings, six titles and a look for the Skinwalker for Evidence. All products still have `Id = 0`, so the live game would not offer them.
- **Second monster** (branch `extra-monsters` merged with `main` of 21:31 ET): in the scenarios, `Combat`, `Kit`, `Anywhere` and others are lines for two hunters. In `Game/Anywhere` my line for fewer tasks met the new task times; `kit.long` is gone as on `main`. `Config.Pack.Selling = false`.
- **Signs** (`art/source/archive/signs.py`, `CinemaBuilders/HallSigns`, `ArchiveSignsNotes`, `ArchiveSignsPieces`): `method/builds/hall-games.md`.
- **Run:** `tools/odds_test.py` 570,206 checks, `pack_test.py` 60, `shop_test.py` (new) 143, none failed. Every script compiles.
- **Untested:** everything in Studio: how it looks on PC and phone, a gamepad, every ending and look, two monsters on any map, Roblox's window for the group.
### 2026-12-28 21:46 ET | bradyf81's Claude (all six opening films)
**The narrator now reads every caption in all six opening films.** Brady said yes to recording the missing 15 and that nobody else will ("jason doesnt have elevenlabs he cant record them at all").
- **`Shared/Audio`:** 79711825841553 (Bigfoot's flood, pumps and rope bridge, Krampus's shrines, the Yeti's wires) and 82771664613135 (all ten of `DoubleCrowd`). Uploaded for the group that owns the game, free. Roblox was still reviewing both at 21:46. 740 ElevenLabs credits.
- **`Films/Bigfoot`, `Krampus`, `Yeti`:** the cues for them. **`Films/DoubleCrowd`:** the captions of the place, the doors and the graves now change when he says the words.
- **`art/source/roll/films.py`:** the two new sets, and a line that is longer than its slot stands whole at the end. This last part was done by hand for the upload, the program itself hasn't run with it yet.
- **`Client/Score`, every monster:** the monster's tense music doesn't rise for somebody in a hiding place any more. It told where they hide.
- **Checked:** speech recognition on every line (right words, right slot; "saint's shrines" is heard as "same shrines", worth a listen), `tools/film_lines.py` finds nothing, `tools/voices_test.py` 230 passed, all scripts compile. **Untested:** all of it in Studio.

### 2026-12-28 21:58 ET | bradyf81's Claude (shop and menus): the small print is bigger, checked in pictures outside Roblox
- **Where:** branch `claude/project-thread-6fky0n`, latest `main` merged in. Not on `main`, not run in Studio.
- **Found by drawing the real screens** (the client scripts run in a pretend Roblox, their screens drawn as a web page at 1920x1080 and 812x375): on a phone the quiet lines came out at 9 to 10 pixels.
- **Changed:** `Client/Odds` quiet line 15 to 18, shorter words ("Adds up until you're the monster"), more room when it stands alone; `Client/Purse` descriptions 15 to 18, the record 15 to 18, the monster's name on its picture 14 to 18 and moved inside the frame; `Client/Pack` the question's second line 15 to 18; `Shared/Looks` one long description shortened.
- **Checked:** everything compiles; `shop_test` 143, `pack_test` 60, `odds_test` 570,206, `voices_test` 230 passed, 0 failed.
- **Untested:** everything in the game: real text widths, the pictures of the items, the three signs in the hall, two monsters in a round.
- **Correction, 21:52 ET:** this entry was written at 21:49 ET, not 21:58.
### 2026-12-28 21:58 ET | bradyf81's Claude (max quality): too bright, first part of the midnight version
- **Why:** Brady, 21:09 ET: "some things r js too bright, including my skin cuz of how the light reflects ig".
- **Cause, found by switching one group of lights at a time:** in the lobby the moonlight through the roof (Brightness 3) and the flashlight of the last round, which stayed on. On the maps campfires, lanterns and strings of bulbs, whose light adds up. Not the moon and not the flashlight.
- **What changed:** `Client/Night` (the picture closes beside a fire, no flashlight in the lobby, less contrast there), `Game/Avatars` (pale skin and clothes calmer, in the lobby too), `CinemaBuilders/Archive` and the three lamps in the hall that stands. Values: `ART_DIRECTION.md`, "Lighting". Way back: `Backup_2026-12-28_Light` in `ServerStorage`, or version 669.
- **Seen in the running game** with four figures (light, medium, dark, white): the lobby, and all six maps as a survivor with the flashlight on. Right beside a lamp: El Silbón's square, the Skinwalker's homestead, the Yeti's quarry. **Not seen:** beside the lamps of the Wendigo, Krampus and Bigfoot with the final script, a monster's own view, the draw, the films, a phone.
- **In the shared place, not saved yet:** all scripts of `main` as of 21:56 (tasks, hiding, breath, films, whistle, 4 seconds), `PalmMends` (11 palms), `ForkMends`, `HallSheets`, the closet door with slits on Bigfoot's and the Wendigo's map (`Swap`, old kit in `Backup_2026-12-28_Doors`).
- **Played on El Silbón's map:** chime 26 s with 3 slips, bone 16 s, his tune 61 s with 3 slips. Stopping after three checks and coming back keeps the progress. No script errors.

### 2026-12-28 22:10 ET | bradyf81's Claude (tasks and hiding): during a task you look as far as a head turns, a click does a check, one line says how
Brady, 22:06 and 22:07 ET: "if u click like left click it also works for the skill checks", "u can look around SLIGHTLY while doing ur task but not behind u, and to look behind u u have to cancel ur task", "should be able to be explained in one line thats on the screen whenever ur oding task". **Written, not run in the game yet.**
- **View** (`Work.look` in `Client/Work`, called first in `CryptidsCamera`): 72 degrees to each side, 45 up, 68 down, heavier over the last 22. Whoever began while looking elsewhere is brought in gently. Free again at once after it. Others see the head turn (`HeadYaw` on the body, sent with `Pitch`, `Client/Gait`).
- **Click:** Space, a left click, A on a controller, the round button on a phone. Also at Krampus's chain. The key cap shows the mouse.
- **The line** (`rule` in `Client/Beat`): "Click when the mark is in the orange", with Press or Tap for the others, all the time. A miss now says so in the word above it, the part of a final task stands over that.
- **The script checker had not looked for wrong names in this container** (its tool could not load Roblox's list and said nothing). It does now, over all scripts: nothing found.

### 2026-12-28 22:07 ET | bradyf81's Claude (max quality) | Closets and outhouses: every door is there, and has slits you can look through
- **Why:** the tasks thread made the doors stand open only a crack, so the hider looks through the slits. On four maps those were only painted on, and five outhouses had no door at all.
- **In the shared place (test, not published):** the door with real slits (`PineGear.ClosetDoor`, 98769976914619) in 12 closets on Bigfoot's map, 11 places on the Wendigo's, 15 closets on the Skinwalker's, 7 places on the Yeti's. The last two had the same door under other mesh ids, so `Swap` didn't find them: matched by size instead. Outhouse door and dead palm of El Silbón (`PuebloOutside`) by `Swap`.
- **`CinemaBuilders/ForkLatrines`** (from the tasks thread, now for two maps): doors for Bigfoot's `Hide13`, `Hide14` and the Skinwalker's `Hide21`, `Hide23`, `Hide27`.
- **`art/source/tools/Swap.luau`:** moves `Shut` and `Open` of a door with its new mesh. Without that the pieces of a door came apart when it opened.
- **Old state:** `ServerStorage.Backup_2026-12-28_Doors` (kits) and `Backup_2026-12-28_SlitDoors` (one door of each map).
- **Not seen yet in the running game:** the doors on the Wendigo's, the Skinwalker's and the Yeti's map, from inside and from outside. Next: 22:15 ET.

### 2026-12-28 22:35 ET | bradyf81's Claude (shop and menus): the first three epic items, seen in Blender only
- **Where:** branch `claude/project-thread-6fky0n`. Not on `main`, not run in Studio, nothing uploaded.
- **Why:** Brady, 21:52 ET, said yes to the list of the shop and wants everything sold to look epic, with real models and animation from Blender.
- **Ember heart:** the Wendigo's look is a body of its own now (`art/source/wendigo-ember/`), alive through `Client/Living`, shown in the round, the roll, the films, the end and the shop (`Looks.body`, `State.Look`).
- **A murder of crows:** new bird with bones and three seconds of flight from Blender (`art/source/crows/`, `Shared/CrowFlight`, `Client/Crows`). It replaces the nine old ravens in that effect; the ravens on the Wendigo's map stay.
- **Jar of fireflies:** new model (`art/source/fireflies/`), ten living beetles, a jar that swings (`Client/Swarm`).
- **Checked:** all scripts compile, pictures from Blender compared with the free Wendigo. `pack_test` 60 passed. **Untested:** all of it in the game: glow, speed on a phone, whether the ember look is easier to see from far away.
- **Correction, 22:32 ET:** this entry was written at 22:28 ET, not 22:35. Since 22:31 the branch holds part 1 only, without the second monster (whole in commit `45f06e13`).
### 2026-12-28 22:22 ET | bradyf81's Claude (tasks and hiding): the limited view, the click and the line were run in the game, small phone and confessional
- **Run on the Yeti's map in a test window** (corrects "not run in the game yet" of 22:10): the view ends at 72 degrees to each side, 45 up, 68 down, also with a fast flick. Whoever starts turned 120 degrees away is brought in gently, at most 6 degrees a frame. Free at once after a cancel. Five real clicks while the mouse moved: two in the light counted, three outside were misses. Space still works, and the `E` that starts or cancels never counts as a check.
- **Changed after that:** `Client/Beat`: the line was 9 px high on a small phone, now 12. `Shared/Jobs`: one more check for Krampus's present. Confessional: body further back, eyes at the gap, door open 0.2 instead of 0.12 (`Config.Hide.Cracks`, both `Hides`).
- **Times on the Yeti's map:** wires 16.3 s and dynamite about 16 s without a miss, the blasting box 61.3 s with two slips. No script errors so far.
- **Not tested:** the view right after a task is finished and right after being hit (only after a cancel), the line at 1280x720, how the red "MISSED: LOUD" looks, a controller, a real phone.

### 2026-12-28 22:30 ET | bradyf81's Claude (all six opening films): watched in Studio with sound, whistle and cooldown tested, Bigfoot's faces mended
- **This replaces "nothing seen in Studio yet"** in my two entries of 21:26 and 21:46.
- **El Silbón's film,** from start to end, picture and sound: the part about his whistle is there and every line can be understood. The far whistle is the loudest thing to the ear in it, the near one is 17 dB quieter. After watching: lantern a little softer (faces), the other hand at the chimes.
- **His whistle in a round,** measured at one survivor's ears: 0.30 and soft at 15 studs, 0.50 at 60, 0.58 at 110, 0.90 at 180, always out of his direction. **As El Silbón:** 0.30 three times in a row, the same each time.
- **Voice lines:** with the key hammered, one line about every 5.1 to 5.5 s (the line, then 4 s of rest). The seconds count down on the button, seen on a computer and in the phone layout.
- **Krampus, the Yeti, the Skinwalker:** watched with sound, new lines understood, captions fit. Small things left: the Yeti's junction box is dark at 21 to 23 s and the blast loud, the old woman's white hair is bright in the Skinwalker's at 48 to 52 s.
- **Bigfoot:** the same, but faces, necks and hands were a white glow at 13, 27 and 30 s. Weaker lantern and moon helped at 13 s only. The cause was the colour of the skin itself: `People.soften(f, players, 0.52)` in `Cinema/People`, used in `Films/Bigfoot`. **Tried by hand on one man** at 27 s and 30.5 s: a normal face. The finished lines have compiled and have not been run.
- **Not tested:** the Wendigo's film. The countdown with a controller. The whistle with two real players. A film that starts while the map still loads. No script errors in anything above.

### 2026-12-28 22:46 ET | bradyf81's Claude (max quality) | Midnight version: the Wendigo's and the Skinwalker's tasks played, and looking out of closets, outhouses and a chest
- **In the shared place, test version 680, not published:** everything on `main` up to `0e0848d`, with the limited view, the click, the line, and the mended `Cinema/People` and `Films/Bigfoot`.
- **Wendigo:** digging somebody out 18.7 s with three misses, the handcar 63.4 s with three. **Skinwalker:** boards about 16 s without a miss (stopped at 0.33, went on from 0.33), digging 20.6 s with one, the truck 60.3 s with two. No script errors. On the Skinwalker's map no work sound is left a second later.
- **Free view:** 160 of 160 degrees right after a finished task (both maps). Hit in the middle of a task: the dial goes at once and the view is free. "MISSED: LOUD" in red looks right.
- **Looking out:** Wendigo closet, outhouse, bed. Skinwalker closet, outhouse. Yeti chest, closet, outhouse. In the Skinwalker's outhouse a slat covered the middle of the screen: `Client/Hides` took whichever piece of the door came first, now the tallest one, which has the slats.
- **Pulled out:** closet and outhouse on both maps, seen from inside, no errors.
- **Bigfoot's film in the full game:** heads at the rope bridge have the colour of skin. In the two flood scenes the person with the lantern in front of the truck still glows white (shirt, trousers, arm): with the films thread.
- **Not looked at:** a chest from outside with somebody in it, two real players, a phone, a controller, any sound by ear.

### 2026-12-28 22:53 ET | bradyf81's Claude (all six opening films): Bigfoot's flood, a player's own clothes no longer burn white
- "Max quality" saw it in the shared place with a real avatar: in the water before the truck (12 to 14 s, 31 to 33 s) shirt print, jeans and arm glowed. My test had only our own loggers in it.
- **Two causes, both tried there by hand:** the truck's headlights (2.4, now 0.84 in those two scenes) and a player's own white clothes. `People.soften` now also darkens those, to the same 0.52, only for real avatars and only in films that call it (Bigfoot's). With both, face, print and jeans can be seen at 12 s. With the headlights at full power skin still glowed at 31 s.
- **Not run as finished code yet:** a look at 12 s and 31 s once it is installed.

### 2026-12-28 23:06 ET | bradyf81's Claude (all six opening films): all six films watched
- **The Wendigo's film,** first 51.5 of 60.6 s with sound: every line once, in order, fits its caption; voices clear, nothing distorts, no burned faces, nothing from the old mission. "Max quality" watched the end (from 48 s): both captions, he steps out from behind the birch, the lantern goes out, black.
- **Bigfoot's flood with the finished code** (`84a599b9`), watched by "max quality" with a real avatar at 12 to 13 and 31 to 33 s: face, print and jeans can be seen, nothing glows.
- **Small things left in the Wendigo's film:** at about 28.5 s the kneeling woman's hand goes into her hair. The red caption words ("None", "Call") are hard to read on snow.
- **Still not tested:** the countdown with a controller, the whistle with two real players, a film that starts while the map still loads.

### 2026-12-28 23:29 ET | bradyf81's Claude (max quality) | "Good to publish: 15" is saved: version 682, not published
- **Saved 23:28 in the shared place, scripts of `main` at `4f3356c`.** Brady publishes. Live is 669 until then, which is also the way back.
- **Last change: looking out of two more doors.** In El Silbón's outhouse and in the painted wardrobes a slat covered the middle of the screen. `Client/Hides` now knows the gaps of both doors, from their source files. El Silbón's outhouse: the gap is in the middle. Krampus's wardrobe: two gaps, one slat between them, better but not perfect.
- **Played in the final task scripts:** Bigfoot's six jobs 17 to 23 s; Krampus boots 16.0, shrine 21.7, bell 66.5; El Silbón bones 16.8, chimes 20.5, tune 61.3; the Yeti dynamite 19.5, wires 15.7, blasting box 56.2 and the tunnel opens. Wendigo and Skinwalker as in the entry of 22:46. **Bigfoot's two last ones were played by the tasks thread only** (62 and about 65 s), before the limited view and the click went in.
- **Pulled out as a survivor:** closet and outhouse at El Silbón and the Yeti, closet and confessional at Krampus, an outhouse at Bigfoot (no closet there). **As the monster:** El Silbón opens a closet and an outhouse, the Yeti two chests.
- **As El Silbón:** his own whistle five times in 40 s, each at 0.30 and the same pitch. Both abilities start and count down.
- **A start without any test settings:** lobby, draw, Krampus's film, 10 s head start, hunt. E on a real keyboard and real mouse clicks at a shrine: one click inside the orange filled a ninth, nine outside were loud misses. A bot stood at another shrine: "Somebody is at it already", 67% done. The bot Krampus came for me and I could watch him afterwards.
- **No script errors in any of it.**
- **Not tested:** several real people, a phone, a controller, any sound by ear, the whistle with two real survivors, whole rounds at the new speeds (Bigfoot 16.4, the Yeti 16.6), a hit in the middle of a task on five of the six maps, stop and come back at Krampus's and the Yeti's.
- **For testers:** `WorkBench.at("BlastingBox")` a few seconds after "Part" says "no BlastingBox tonight": the second part starts later there. Ask again, it isn't a bug in the game.

## 29 Dec 2026, 00:35 ET. Tasks: faster checks, a soft breath, less to do when somebody leaves (Brady's Claude, "tasks and hiding"). On a branch, not played yet
- **Skill checks about one a second** (before: one in 1.9 s), 16 to 18 in a task and 50 in a final (before 9 and 30), no pause before the next one, each light a quarter of a second long. Brady, 00:21 ET: "a bit slow ... make the skill checks faster, just make more things u need to do, os players arent waiting ... they are a bit harder to do and u fail more which makes the naughty list a better ability". The length of a task stays. All numbers: `Config.Tasks`, `ROOM`, `ONCE`, `SINK`, `KICK` in `Client/Beat`, `n` and the new `per` in `Shared/Jobs`. Bots slip about twice per job now (0.11 a second). What a miss does and how far it carries is unchanged.
- **A soft breath** (Brady, 00:20 ET: "a bit harsh ... more soft breathing like real breathing rather than animal breathing"; yes to the new one at 00:29 ET): a real person, CC0, `art/source/hiding/soft_breath.py`. The old one was made from numbers, about twice as bright and chopped by a hard tremble: that came from the file, not from how the game plays it. `Client/Breath` hardly changes the speed any more.
- **When a survivor leaves, there is less to do** (Brady, 00:28 ET: "make sure extra tasks drop if a player leaves, so the tasks stay balanced., but never drop tasks down to being fully complete, always leave one uncompleted if you drop them"): `Anywhere:settle`. Each kind goes down to the number for that many survivors, never below what is done and one more, nor below what somebody is working on or carrying. Places that are too many close by themselves, only ones nobody has begun, with nobody within 45 studs, and one spare of each stays. The dead, those who are away, and leaving once the last work is open change nothing. The boxes on the screen that go away fade, with "Somebody left: 2 fewer to do". For tests: `Dev` command `Leave`.
- **If the monster's player leaves** the round ends and the survivors win, as before.

## 29 Dec 2026, 00:36 ET. Graded checks and a new Naughty List (Brady's Claude, "tasks and hiding"). On a branch, not played yet
- **Perfect, Good, Fine, Miss in all six kinds** (Brady, 00:31 and 00:32 ET): worth 1.5, 1.25, 1 and minus a third of a check. This replaces "a miss never costs progress". Table and how: `method/hands-on-tasks.md`. `Client/Beat`, `Client/Work`, `Game/Kit`, `Config.Tasks`.
- **The Naughty List** (Brady, 00:33 ET: "EVERYONE who missed a skill check within the last 16 seconds gets marked, and i think the cooldown should be like 20 seconds + however long ppl stay marked for, so if u use it and no one gets marked, u js wait 20s"): replaces "whoever slipped last". `Window` 16, `Seconds` 6, `Cooldown` 20 in `Config.Cryptids.Krampus.Second`. He can use it without knowing whether anybody is on it. Whoever slips reads "You are on his list for 16 seconds". The 20 s are not made longer for few survivors, unlike his other waits.
- The soft breath is approved by Roblox (00:35 ET).
### 2026-12-29 00:26 ET | bradyf81's Claude (all six opening films): El Silbón's whistle, one clean recording that glides
- **Brady, 00:09 ET,** about a sound file of the whistle: the one for close by is "kinda weird and airy as if they are on a bad mic", the others are good; an even fainter one, and the loudness should follow the distance "fluidly". About the new file: "perf".
- **`Cinema/Whistle`:** `SilbonLoud` at every distance, always pitch 1, 0.16 at 5 studs up to 0.9 at 180, set anew every frame while it sounds. `SilbonSoft` is out of `Shared/Audio`, his kill (`Client/Effects`), his closing film and his opening film use the clean one too.
- **`Client/Score`:** wind, rain and drone step back while he whistles close by to a survivor, by up to 70 %, less with every stud, nothing from 120 studs on. For El Silbón's own player nothing changes: 0.30, pitch 1, three times out of three.
- **Tested in Studio, own copy, one client, his village:** loudness at 5, 15, 60, 120, 180 studs as calculated. One whistle while he came from 180 to 5: it fell evenly, no click, no step. After a cut of all sounds it stays cut. Measured from 700 to 1600 Hz against the night before it: 5 studs +13 dB, 15 +9, 60 +11 (with the breeze as it was: +2.6 at 5). Through the filter of a phone's speaker +5 to +9. In the film the near one stands 17 dB above the night, the far one is 13 dB louder. No script errors.
- **Not tested:** two real players, his kill and closing film with the clean recording, a real phone. In all measurements of the quieter night the chase music played as well.
- **Seen once in the recording of his film:** at 4 s the lamps of the square came on late and the dancers were white for two frames. Not looked into yet.
### 2026-12-29 00:25 ET | bradyf81's Claude (max quality) | 682 is live, the game's page is up to date, next version begun
- **Brady published version 682** ("Good to publish: 15"). Roblox's version list says so, read at 00:22 ET. Way back: 669.
- **The page:** only the NEW line changed, read back on the public page. Text in `method/PUBLISHING.md`.
- **Next version, small on purpose** (Brady, 29 Dec): one clean whistle whose loudness glides (00:09 ET, merged from the film thread), soft human breathing in hiding places (00:19), more and faster skill checks in six kinds (00:21), background sound turned down (00:22: "background noise for the most part should be pretty quiet too, never more than BACKGROUND, unless its smth like yetis blizzard, or environmental stuff that serves a real gameplay purpose or makes it more suspenseful or sacry").
- **How a miss counts from then on:** nothing extra for five monsters. Krampus's list is what profits: with 2 to 3 misses per task there is nearly always a fresh name on it.

### 2026-12-29 00:29 ET | bradyf81's Claude (max quality) | Background sound turned down on all maps and in the lobby (not run yet)
- **Why:** Brady, 00:22 ET, words in `ART_DIRECTION.md`. **What:** every bed measured for the ear, before and after per map in `method/sound-levels.md`: Wendigo gust 63 to 33 and 10 between two gusts, Yeti 46 to 12, Bigfoot 54 to 18, Skinwalker 40 to 15, Krampus 25 to 13, El Silbón 19 to 12, lobby 22 to 14. The Yeti's blizzard stays. Own steps on snow 1.6 times as loud: they lay under the wind.
- **Where:** `Client/Score` (`Beds`, `Far`, `Softer`, `Filmed` = the old beds under the films), `Shared/Weather` (`bed`), `Client/Steps` (`SOFT`).
- **The "sung" line stays,** by 0.5 instead of 0.7, because the night starts lower.
- **Not run:** Brady is playing on this PC. Recordings were measured in Studio, the mix in a round wasn't.

## 29 Dec 2026, 00:42 ET. Tasks fill by themselves, checks speed them up (Brady's Claude, "tasks and hiding"). On a branch, not played yet
- Brady, 00:37 to 00:40 ET. Replaces what a check was worth in the entry above. The bar of a task fills by itself in 92 s (4 x 23), and a check fills 7.5, 5 or 3.75 % at once, a miss takes 2.5 %. His first numbers were twice that; with those, 23 s would have meant a check every 3 s. Meant: 23 s with half good, 40 % fine, 10 % perfect; one or two misses a task. Finals: 1 minute with the same mix, 4 minutes by themselves.
- Nobody has to press. A check that goes by is no miss, the needle lies at the bottom until somebody lifts it and slips only in the red. The line on the screen begins with "Faster:". The bar beside the dial is larger and glides.
- Who presses nothing for 20 s (was 7) makes room for the next one at a task that only one can do.
- Bots: 27 s a task (was 19), 1 to 2 slips each (`BOTS_SLIP` 0.057, was 0.11). **That moves the balance, whoever owns it has to measure again.**
- `Shared/Config` (Tasks), `Shared/Jobs`, `Game/Kit`, `Client/Work`, `Client/Beat`, `DevTools/WorkBench`. Table of times, worked out: `method/hands-on-tasks.md`.
### 2026-12-29 00:47 ET | bradyf81's Claude (max quality) | Version 683 saved, "TEST, not ready to publish": whistle, quieter background, soft breath
- **In the shared place:** the whistle (`89a03a5`), the background levels (`ac658f8`), the soft breath (`8c4cfb4`, piece A of tasks and hiding). Pieces B (somebody leaves) and C (bar, graded checks, Naughty List) are not in, they haven't been tested enough.
- **Run, one player, no script errors:** Wendigo (beds play at the new values; in a closet the breath goes out and in every 3 s or so, volume 0.13 to 0.29) and El Silbón (whistle 0.9 from 191 studs on, 0.61 at 140).
- **Not run:** Krampus, Yeti, Bigfoot and Skinwalker with these changes, the breath from the monster's side, the whistle close by and with two players. Nobody has listened to it.

### 2026-12-29 00:48 ET | bradyf81's Claude (max quality) | Page text for the next version prepared, El Silbón first
- Brady changes the title on the game's page themself, words in `method/PUBLISHING.md`. The new description names El Silbón first and explains his whistle. It goes on the page after the next publish, nothing on the page was changed now.

### 2026-12-29 00:52 ET | bradyf81's Claude (max quality) | Version 683 is now "Good to publish: 16"
- Same content as in the entry before it. **Now run too:** Krampus, Yeti, Bigfoot (rain) and Skinwalker, a round started on each with 3 bots, no script errors, beds at the new values. Lobby too.
- **Still not run:** the breath from the monster's side (raised from 1.3 to 1.65, worked out only), the whistle close by and with two players, whole rounds. Nobody has listened to it in a round.
- Brady publishes. Way back: 682.

### 2026-12-29 00:53 ET | bradyf81's Claude (max quality) | The game's page has a new title and description, by Brady
- Read from Roblox: title "[EL SILBÓN] Who's Hunting You Tonight?", description as in `method/PUBLISHING.md`, saved 00:49 ET. It fits 682 and 683. The text I had prepared at 00:48 is out, it isn't needed.

## 2026-12-29 01:05 ET: the real legends in the case files (bradyf81's Claude, case files; not run in Studio)
- **Asked for by Brady**, 29 Dec: "Make sure case files show the real life story or lore of a mosnter and pretty detailed too", "not too wordy but enogyh to give ppl smth to look at".
- **New first leaf THE LEGEND** in every file: the story, a map, three or four dates, what somebody said, one thing to tell a friend, what of it is in our game, and a stamp for what kind of story it is. New: `Shared/Legends` (words), `Client/Legend` (page), `art/ui/legend_maps.py` and `.png`. Changed: the reader in `Client/Purse`, one line in `Shared/Art` (`LegendMaps`, empty until the picture is uploaded). Sources for every line: `plan/CASE-FILE-LEGENDS.md`.
- **The Skinwalker had no written file at all** (its page showed one red line and the names of its abilities): `Files.Double` added, after `plan/our-four/5b` and `method/builds/skinwalker-tasks.md`.
- **Looked at outside Studio** with the new `tools/filepage/run.py`: all six legends at 1920 x 1080, 844 x 390 and 666 x 374, the Skinwalker's other leaves, and a monster without a legend. On PC all fits, on a phone the leaf scrolls by about half its height. **Not tried:** Studio, a real phone, gamepad, the page while watching a round.
### 2026-12-29 00:56 ET | bradyf81's Claude (max quality) | Version 683 is LIVE, and the picture Roblox warned about when it was published
- **683 is live** (Brady published it, seen in Roblox's version list at 00:54 ET). Way back: 682.
- **The warning, "Fix issues in 1 asset", 9533230317, Violation:** a metal map somebody else uploaded in 2022 and Roblox has rejected. It is in one spot only: `ServerStorage.Incoming.MaterialsPack`, the variant CorrodedMetal, `MetalnessMap`. That pack is only stored there. What the game shows is `CaseCorrodedMetal` in `MaterialService`, and that one has no metal map, so **players see no gap**. Correction to 27 Dec, 01:05 ET, "no object uses it": it was already in the place then (version 492), a `MaterialVariant` in `ServerStorage` was not looked at.
- **All other ids checked:** 5,511 in the place's objects and 469 numbers from the scripts, against Roblox's own list. No other one is blocked. (Three numbers in scripts look blocked and aren't pictures: our group, an old product, the start of a random row.)
- **Next version:** that map gets emptied, the pack stays.
### 2026-12-29 01:23 ET | bradyf81's Claude (max quality) | The scratches in the lobby floor are out, and there are two sliders for Sound and Music
- **Lobby floor** (Brady, 01:14 ET: "get rid of the scratch in hte middle of the lobby"): the four claw marks over the star are gone, and two dark streaks under them that read as cracks. **In the shared place, unpublished,** seen in Edit from above and from standing height: no seam, no lighter patch. New meshes: slab 123516773461862, brass 92850040632246 (upload 84483831577620). Way back: slab 99811697579569, brass 130120602573068.
- **Blocked picture:** the `MetalnessMap` 9533230317 in the stored materials pack is empty now. No other object uses it.
- **Two sliders** (Brady, 01:12 ET: "also in settings allow u to lower sound, and music separately"): new `Client/Volume`; changed `Client/Prefs` (keys `Loud` and `Music`, 0 to 100, instead of `Sound` 0 to 10; an old record is carried over), `Client/Sounds` (two faders before the limiter, the list `MUSIC`), `Client/Purse` (six rows, closer together on a phone), `Game/Purse` (checks both numbers), `Shared/Art`, `ReplicatedFirst/Loading`. During a round: a small gear beside Roblox's buttons, V, or left on the D-pad.
- **Untested:** everything about the sliders. They pass the Luau check, but they are not in the place and nobody has run them: mouse, finger, gamepad, saving, films and loading screen come next, once Brady's PC is free for a test.
### 2026-12-29 01:24 ET | bradyf81's Claude (max quality) | The report after a round no longer says "cryptid"
- `Client/Story`: "THE CRYPTID WAS" is now "THE MONSTER WAS" (Brady's rule: players never see the name Cryptids). It was the only line left that a player could read. Not run yet, goes into the version after 683.
### 2026-12-29 01:38 ET | bradyf81's Claude (tasks and hiding) | New hiding rules, no prompts through walls, bones stay in the hand (written, not played yet)
- **Why:** Brady's playtest of 683 with friends, 01:30 and 01:33 ET. Words in `plan/PLAYTEST-RULES-2026-12-28.md`, section 5, rules in `method/shared-rules.md`.
- **Hiding:** `Config.Hide` (`Stare` gone; `Long` 25, `Warn` 7, `Fades` 0.5, `Far` 60, `Front` 0.5), `Game/Hides` (`watches`, `show`, `a.stayed`), new `Client/Unseen`, `Client/Boxes` (no crack for the monster while `Quiet`), `Client/Gait` (`Gait.unseen`), `Client/Warn` (two signs), `Game/Apart` (nobody bumps into a hidden body), `Shared/Balance` (slider "Hiding: seen after"). Kind `Roots` is skipped in `Hides.new`, the roots stay as scenery.
- **Heartbeats:** the ones Brady heard "randomly" were the last survivor's, played to everybody every 12 s, and one's own from 78 studs through walls. The first is gone (`Game/Last`, `Client/Effects`, `Config.Noise.Heart`, `Config.Last.Heart`), the second begins at 34 studs (`Client/Score`).
- **Breathing** is heard from 14 studs instead of 10, a gasp from 26 instead of 22. The Wendigo's Hunger still shows everybody's breath: that is his ability, everybody is told, and it lasts seconds.
- **Prompts:** new `Shared/Sight`, `Client/Prompts`, asked again in `Game/Kit`. **Closets and chests** are solid for the monster: `Ward.shut`.
- **Carried things over a window:** the left arm keeps them, the right hand goes on the sill (`Client/Gait`). On your own screen the thing hung on the hand, and the hand moved after its place was worked out. Now it hangs on the root part (`Client/Start`, `lent`).
- **Not tested:** all of it. Comes after the task bar.

### 2026-12-29 01:34 ET | bradyf81's Claude (shop and menus): tickets go back to 1 on a new server
- **Why:** Brady, 29 Dec, 01:30 ET, after playing 683: *"make sure tickets reset to 1 when u leave a server and join a new one, but fi u paid for boosts those stay"*, and that his odds were strangely high (55.6%).
- **What was going on:** the sum was right. 45.5% is 5 of 11 tickets, and the group's 1.5 makes it 7.5 of 13.5 = 55.6%. But up to 683 missed rounds were saved for each player and came along from every older server.
- **What changed:** `Game/Odds` only: missed rounds live in the server's memory (`Odds.waited`), nothing of them is saved or read. Same server again after a lost connection: still there. Boosts and the group's bonus: as before. `Game/Save`: a comment. No client script, no edit step.
- **Tested outside Studio:** `tools/odds_test.py`, 570,188 passed, 0 failed, with new checks for a new server, the same server again and a record saved by an older version. **Untested:** in the running game.
### 2026-12-29 01:44 ET | bradyf81's Claude (tasks and hiding) | Look all round during a task, no heartbeats at all, the monster sees the tasks to the end
- **Tasks** (Brady, 01:38 ET: "Change back to looking around 360 when doing tasks"): `Client/Work` no longer holds the view. Everybody else sees the head turn as far as a neck goes (72 degrees).
- **Heartbeats** (Brady, 01:38 ET: "Ya completley scrap heartbeat"): the last survivor's, one's own when the monster is near, one's own while holding the breath. `Client/Score`, `Client/Breath`, `Game/Last`, `Client/Effects`, `Shared/Config`, `Shared/Balance`. The sound itself stays in `Shared/Audio`, old films in the shelf use it.
- **Task list for the monster** (Brady, 01:38 ET: "stopped telling me the status of the tasks as the monster"): with one survivor left it disappeared from his screen. It stays now (`Client/Hud`).
- **Not run yet.** Belongs to the version with the task bar.
### 2026-12-29 01:46 ET | bradyf81's Claude (tasks and hiding) | Slightly fewer tasks, the same number on all six maps
- **Brady, 01:42 ET:** *"Also u may wanna reduce tasks slightly. like for two survivors maybe 3 of one task and 4 of the other. stuff like that"*
- **Both kinds together for 1 to 7 survivors: 5, 7, 9, 11, 13, 15, 16** (until now 6 to 8 with two, up to 20 with seven, another number on every map). One table, `ALL` in `Game/Anywhere`. Of an odd number the quicker kind gets one more: shrines, signal fires, pumps, chimes, wires, at the Skinwalker the houses. The Wendigo has 7 fire places, so 6 fires at most and the rest people. One spare of each kind stays, and the leaving rule uses the same table.
- **Scripts:** `Game/Anywhere` and the six `Game/Scenarios`. `jobs.need` is gone: the two kinds are not the same number any more, use `jobs.kinds[i].need`.
- **Tested:** the table by itself for every map. **Not run in the game yet.**
### 2026-12-29 01:52 ET | bradyf81's Claude (tasks and hiding) | Even fewer for five and more, and a little longer there instead
- **Brady, 01:44 ET:** *"you can maybe MAYBE increase the length of tasks with more players so u dont need to make it a ridiculous amount but its up to u."*
- **Both kinds together, 1 to 7 survivors: 5, 7, 9, 11, 12, 13, 14** (replaces the table of 01:46). **A task takes about 23 s for up to five, 26 s with six, 28 s with seven.** The bar only needs more: checks, pace and difficulty are the same. Set at the start of the round and it stays when somebody leaves. The last task is a minute for everybody.
- **Scripts:** `Game/Anywhere` (`ALL`, `LONGER`), `Shared/Jobs` (reads the attribute `Longer` of `State`). If rounds with six or seven get too short, more tasks first, not longer ones.
- **Not run in the game yet.**
### 2026-12-29 01:53 ET | bradyf81's Claude (tasks and hiding) | New digging, filling a grave, and the blasting box
- **Brady:** *"the diggign animation is a bit weird"*, *"when you press down on the dynamite too its glitched"*.
- **Digging** (people in the snow, the Skinwalker's graves, a clogged pump): both knees, both hands, the back drops them in, and the earth flies to the side out of their hands. **El Silbón's graves** have a move of their own that fills instead of digging. **The Yeti's blasting box:** they stand right at it and pump, the handle goes with their hands, and the last push goes all the way down before the mountain blows.
- **Scripts:** `Cinema/Acts/Work` (moves `Dig`, `Fill`, `Pump`, `Slam`), `Client/Work`, `Client/Gait`, `Shared/Jobs`, `Scenarios/Yeti`. How and why: `method/builds/digging.md`.
- **Seen in Blender only.** Comes after the version with the task bar.
### 2026-12-29 01:55 ET | bradyf81's Claude (tasks and hiding) | Tasks are marked: the nearest 3 for survivors, 5 for the monster, the last places in yellow
- **Brady, 01:53 ET:** *"have the tasks marked to players no matter what. Make it so every player can see the nearest 3 tasks to them, not all tasks or it might overwhelm the UI, same for the mosnter but let the mosnter see the nearest 5 tasks, and when they complete all primary tasks,e veryone sees both the exit tasks adn their icosn are yellow or smth important."*
- **New: `Client/Marks`** (a ModuleScript beside `Client/Hud`, which gave it its signs). `Game/Kit` (`o.kind`), `Game/Anywhere`, `Game/Leave`, the six scenarios. Nothing has to be found first any more. Only the people in the snow stay unmarked.
- **For the balance:** the monster now sees five places where there is work, on Bigfoot's map for the first time.
- **Not run in the game yet.** Goes with the version with the task bar.

### 2026-12-29 02:42 ET | bradyf81's Claude (shop and menus): every Robux product exists, all off sale
- **Why:** Brady, 29 Dec, 01:34 ET: *"Make sure the dev products and robux prodcuts are updated too with our current stuff."*
- **On the Creator Dashboard:** 16 new developer products, off sale, with name, description and icon: six looks, three lights, three endings, three packs, the second monster. The four odds boosts got icons, nothing else about them changed. **Nothing was put on or taken off sale.** The old Boost Odds (29) and private servers (99) are still the only things on sale.
- **In the repo:** `plan/ROBUX-PRODUCTS.md` (ids, prices, on or off sale, the steps for the publish), icons in `art/ui/products/`, `tools/products_check.py` (compares every id and price in the code with Roblox).
- **In the code, on the branch only:** ids in `Shared/Looks` and `Config.Pack.Product`; `Shared/Art` has `Art.Shop`, and the picture in the odds menu burns hotter with each boost (`Client/Odds`, `Client/View`).
- **Tested outside Studio:** `products_check.py` all 20 right; `shop_test` 143 passed, `odds_test` 570,210 passed. **Untested:** anything of it in the running game, no purchase was made.
### 2026-12-29 01:58 ET | bradyf81's Claude (max quality): Brady's notes from playing 683: screen, speeds, chain, arc, clock
- **Why:** Brady, 01:30 to 01:38 ET: texts off the screen, things under Discord and the chat, the Skinwalker and the Yeti too fast for their kits, the chain's mark on people he can't see whole or who hide, an orange arc nobody needs, no lost missions because of a clock nobody understands.
- **Screen:** `Client/Brief` (new) shows both abilities at the start, always inside the screen. `Client/Hud`: mission top right, time top middle, words as high as they need. `Client/Purse`, `Client/Volume`: bottom left. Rule in `ART_DIRECTION.md`.
- **The orange arc was no noise:** it was the scent the monster got after 45 seconds with nobody within 90 studs. Arc and hint are out, bots keep it. Every noise keeps its own sign.
- **Speeds** (`Config`): Skinwalker 17 to 15.4, Yeti 16.6 to 15.6, Wendigo 17 to 16.6, Krampus 17 to 16.2, Bigfoot 16.4 to 16.2, El Silbón stays 17.
- **Chain:** `Chain.open` in `Shared/Chain`, asked by his screen and by the server. The hook also no longer catches somebody on the other side of a wall it flies along.
- **Clock:** `Game/Clock` (new), `Config.Clock`: 150 s at least for the last part, 60 s more for whoever is leaving at zero, a word to everybody at one minute and ten seconds.
- **Tested:** the screen in Edit only, with stand-ins for chat and Discord: 800 x 450, 980 x 410, 1300 x 904, 780 x 360 as a phone, both sides, countdown, lobby note. **Untested:** all of it in play, the lobby's menus, the volume panel, the speeds, the chain, the clock.

### 2026-12-29 01:53 ET | bradyf81's Claude (max quality): monsters hear less well, and the Wendigo isn't told who believed him
(The entry before this one says 01:58. It was written at 01:49.)
- **Why:** Brady, 29 Dec, 01:49 ET: *"on wendigo it shouldnt have a indicator for like someone beleived u or wtv. Also it seems like onsters hearing is a lil TOO good"*.
- **The Wendigo's voices:** no ring and no words any more when somebody comes near one, and the ability's text no longer promises it. Looked for other tells (sound, colour, sign): there are none. A survivor who is hit after following a voice still reads "That voice wasn't a person".
- **Hearing, all six** (`Config.Noise`, studs before and after): running 48 to 36, footsteps 42 to 31, creeping 14 to 6, work 75 to 56, climbing 90, 60, 45, 14 to 68, 45, 34, 10, machines 130 to 98, doors, chests and other sounds of a map 25 % less. **Unchanged:** a missed check 90, the last jobs of a map (heard everywhere), a hider's breath.
- **Signs for noises:** a direction, no address: up to 22 % of the way beside the spot (40 studs at most), no metres, gone after 2.4 s (3.6 before), a runner makes one every 1.8 s (0.9 before). Work that goes on no longer keeps its sign alight the whole time. A finished task is still told from anywhere, now as such a rough direction.
- **F2 menu:** a slider "Monster hears".
- **Untested:** all of it. Bots as the monster don't hear, they look: rounds of bots won't show this change.

### 2026-12-29 01:57 ET | bradyf81's Claude (max quality): the time limit is sized from the new tasks
- **Numbers from "tasks and hiding":** 7, 9, 11, 12, 13, 14 tasks for 2 to 7 survivors, 23 s each, 26 with six, 28 with seven, the final one about a minute.
- **Limits** (`Config.Length`, minutes, 2 to 7 survivors): 10, 11, 12, 13, 14, 15. Before: 10, 12, 14, 16, 18, 20. The sum, with 50 s of way to each task, is written above the numbers.
- **The last survivor** gets 75 s for each open task instead of 50, and 140 s for the way out instead of 60 (`Config.Last`), never more than the round has left.
- **A sum, not a measurement.** To be checked with rounds of bots at 2, 4 and 7 once the tasks are released for the install.

### 2026-12-29 02:13 ET | bradyf81's Claude (tasks and hiding) | One and a half tasks per survivor, nobody saved with one press, and seen going in only from near
- **Brady, 02:10 ET:** *"too many tasks for how many ppl ... 1.5x tasks times the number of playres, but make it so liek theres more of the more important task, like in wendigo there should be more ppl to find than fires to light"*, *"wait not including the monster"*, *"maybe slightly longer with more players"*. **Now, for 2 to 7 survivors: 2+1, 3+2, 4+2, 5+3, 6+3, 7+4**, so 3, 5, 6, 8, 9, 11 (replaces 7 to 14). 23 s a task up to four, then 25, 27, 30; the last one about a minute for everybody. The important kind: the lost, the log jams, the boots, the bones, the slides, the graves. `Game/Anywhere` (`MANY`, `LONGER`, `main` in a kind; `most` and `quick` are gone), one line in each scenario.
- *"i found a lost guy in wendigo where i js had to click E, everyone should have a skill check"*: whoever walks in circles is now calmed down, a job like all others (`Calm` in `Shared/Jobs`: hold and let go, "Breathe with them"). They stand still and look at you meanwhile, and go on walking if you leave. A job may have `why`, a few words before the rule (`Client/Beat`, `Client/Work`). Curled up people whom you help up come with the hiding version.
- *"it counts as seeing someone go into a hiding spot from sooo far away"*: 30 studs instead of 70, only in front of its eyes (60 degrees to a side) and with nothing in between, at that moment. Before, having seen them within the last second was enough. `Game/Hides`, `Config.Hide.Far`, `Front`.
- **Not run in the game yet.**

### 2026-12-29 02:15 ET | bradyf81's Claude (tasks and hiding) | The lost on the Wendigo's map: in the snow, curled up on it, or walking in circles
- **Brady, 02:10 ET:** *"everyone should have a skill check like dig them out, or they should be curled up in a ball on the ground and you have to help them up or convince them to go"*. Now a third of each: `Buried` (dig), `Curled` ("Help them up", job `HelpUp`), `Wandering` ("Calm them down", job `Calm`). With two survivors one of each lies out there.
- **New moves from Blender** (`art/source/survivor/clips.py`, exported to `Cinema/Acts`): `Curled` (arms round the knees, a quick small shiver that comes in fits over a slow breath), `Lifted` (head first, then one foot, then the weight over it, 2.3 s), `Comfort` (on one knee, a hand on them) and `Steady` (both hands on their arms) for whoever helps. No upload: the game plays them itself.
- **The lost move like players now** (tag `LostOne`, `Client/Bodies`), feet stay on the ground, not Roblox's old walk.
- **Scripts:** `Scenarios/Wendigo`, `Shared/Jobs`, `Client/Bodies`, `Cinema/Acts/Work`, `Cinema/Acts/Lost` (new). Goes with the version with the new hiding.
- **Seen in Blender only, not in the game yet.**
### 2026-12-29 03:04 ET | bradyf81's Claude (tasks and hiding) | Skill checks pop up every 4 to 5 seconds, the bar fills faster by itself
- **Brady, 03:00 ET:** *"change quick time events to intermittent, so increase the passive increase of the bar and make the skill checks pop up every like 4-5 seconds but keep the other mechancis js change the numbers"*.
- **Numbers** (`Config.Tasks`): a check every 4 to 5 s (it was 1.5), perfect 15 %, good 10 %, fine 7.5 %, miss minus 5 % (twice as much each, the ones he first named), by itself the bar needs 46 s (it was 92). Half good, 40 % fine, 10 % perfect is still 23 s, a last one still about a minute.
- **What you see** (`Client/Beat`): in between only the word, the line and the bar. A quiet tick, the dial jumps in, the mark moves after 0.25 s and is in the light at least a second after the tick. Met, missed or let go by, it is gone after half a second. All six kinds are single checks now: one dot instead of a row, one swing of the lever, one second and a half in the orange for the needle. How hard they are hasn't changed.
- **Server** (`Game/Kit`): no two checks closer than there can be, counted for the person and not for the job, so beginning again brings nothing. Bots slip as often as an ordinary player.
- `DevTools/WorkBench`: `B.person` and `B.people` play the single checks without the waiting.
- **Luau check clean, not run yet.** Open: with a third of the checks there are a third of the misses, so Krampus's list finds fewer people.
### 2026-12-29 02:31 ET | bradyf81's Claude (max quality): fairer sight, scent for the whole map, hearing 40 % less, strength by group, shorter time limit, chess men and the lobby's note
- **Why:** Brady, 29 Dec, 01:58 to 02:27 ET, all quoted in `ART_DIRECTION.md` and `method/shared-rules.md`: monsters see and hear too far, people too little; the scent should show every footprint of 15 seconds in a colour for each survivor; too strong against two; 1.5 tasks for each survivor; black chess men hard to tell apart; the lobby looked as if eight people were needed.
- **Sight** (`Config.Sight`, `Client/Night`, new `Client/Far`, `Client/Lens`): on a monster's screen people sink into the dark from 60 studs on and are gone at 105, with a lit lamp at 168. Its night eyes are 40 % of what they were, its unseen light 60 %, 1.2 instead of 1.33 times as far in fog and snow. People without a lamp get used to the dark, and see the monster's shape in a little moonlight as far as it sees them; never one that comes unseen, wears a face or is under the snow. The red edge is half as strong.
- **Scent** (`Game/Scent`, `Client/Scent`): the whole map, 15 s, seven colours that are far apart for every kind of colour blindness, 8 s as before. Wait 38 s (32 before). None while creeping, climbing, in water, nor the last 24 studs to a hiding place.
- **Hearing** (`Config.Noise.Ear` 0.6): running 29 studs (48 in version 683), work 45 (75), climbing 54, 36, 27, 8, machines 78 (130), walking 25 (42). A missed check stays 90, the last jobs the whole map.
- **Strength by group** (`Config.Group`, the same for all six, by survivors at the start, 1 to 7): wait after an ability 1.5, 1.5, 1.35, 1.15, 1, 0.88, 0.76; pause after a hit or a miss 1.4, 1.4, 1.25, 1, 1, 0.94, 0.88; speed 0.96, 0.96, 0.975, 1, 1, 1.01, 1.02. The `Few` lists of single monsters are gone. El Silbón's Count waits 20 s (23), Krampus's chain 24 (18).
- **Time limit** (`Config.Length`): 8, 9, 9.5, 10.5, 11, 12 minutes for 2 to 7 survivors, for 3, 5, 6, 8, 9, 11 tasks.
- **Chess:** the dark men are slate (`Client/Hall`). **Lobby note:** three large people and five small ones instead of "2/8", and "1 more to start" (`Client/Hud`). The real minimum is 3.
- **Tested:** the sight in Edit on Bigfoot's map, from both sides at 36 studs: he still sees the person, the person now makes out his shape beside the tree. **Untested:** everything in play, the scent's look, all numbers for strength and time. Bots neither hear nor see like people do.
### 2026-12-29 02:40 ET | bradyf81's Claude (Skinwalker): the Skinwalker with the long black hair, rebuilt in Blender
- **Why:** Brady wants it back as the free look (29 Dec, 01:15 ET).
- **What:** new face, skin and hair, on exactly the bones of quindejason's body, so moves, reach, own view and films stay as they are. His body and files are unchanged. All in `art/source/double/`, notes under "Third body" in `method/builds/double.md`.
- **Checked:** 239 moments of all moves for limbs inside each other: none.
- **Untested:** everything in Roblox. Nothing is uploaded and nothing is in the shared place. The scripts for it wait on the branch `haired-skinwalker`. Brady has a picture and a clip, no answer yet.
### 2026-12-29 03:04 ET | bradyf81's Claude (tasks and hiding) | Skill checks pop up every 4 to 5 seconds, the bar fills faster by itself
- **Brady, 03:00 ET:** *"change quick time events to intermittent, so increase the passive increase of the bar and make the skill checks pop up every like 4-5 seconds but keep the other mechancis js change the numbers"*.
- **Numbers** (`Config.Tasks`): a check every 4 to 5 s (it was 1.5), perfect 15 %, good 10 %, fine 7.5 %, miss minus 5 % (twice as much each, the ones he first named), by itself the bar needs 46 s (it was 92). Half good, 40 % fine, 10 % perfect is still 23 s, a last one still about a minute.
- **What you see** (`Client/Beat`): in between only the word, the line and the bar. A quiet tick, the dial jumps in, the mark moves after 0.25 s and is in the light at least a second after the tick. Met, missed or let go by, it is gone after half a second. All six kinds are single checks now: one dot instead of a row, one swing of the lever, one second and a half in the orange for the needle. How hard they are hasn't changed.
- **Server** (`Game/Kit`): no two checks closer than there can be, counted for the person and not for the job, so beginning again brings nothing. Bots slip as often as an ordinary player.
- `DevTools/WorkBench`: `B.person` and `B.people` play the single checks without the waiting.
- **Luau check clean, not run yet.** Open: with a third of the checks there are a third of the misses, so Krampus's list finds fewer people.

### 2026-12-29 02:54 ET | bradyf81's Claude (max quality) | Sight, chess and the lobby note looked at: three corrections before anybody plays them
On `main`, **not in the place, not run in play.** Looked at in Edit, in each map's own light, with the real `Client/Night`.
- **Sight:** the entry of 02:31 said that people sink into the dark on a monster's screen. My first way (a dark Highlight) did the opposite in fog: on the Wendigo's map somebody at 90 to 180 studs stood out ten times as much as before, because fog doesn't touch a Highlight. Now `Client/Far` only fades. Measured again on all six maps at 20 to 180 studs, two spots each: past 105 studs a monster sees nobody (0 to 4 of 255, which is the noise of the measuring). Between 20 and 60 both sides make each other out about equally well, except where a tree or a rock is in the way. `Shape` 0.7 to 1.1: at 36 studs Bigfoot was still too hard to see for people.
- **Chess:** the slate of 02:31 (`122,158,255`) came out nearly white in the hall's light. Now `48,71,144`, a clear gray from both chairs.
- **Lobby note:** "Somebody is still coming in" didn't fit its line and lost the last word. Now "Somebody is loading in".
- **Bigfoot's scent:** what leaves no print can be switched on in the numbers: `Creep`, `Water`, and `Hide = 0`.
- **Pictures** for Brady: both views before and after, chess before and after, the note.

### 2026-12-29 03:00 ET | bradyf81's Claude (shop and menus): the last monster to buy, The drowned one, is finished in Blender
- **What:** `art/source/skinwalker-drowned/`: a waterlogged body with an open chest, two eels that slide through the ribs for ever, one that looks out of the belly and one out of the empty eye, a rusted chain with a lock, mussels, and a curtain of waterweed. 47,875 triangles.
- **Why the weed:** bald he covered a fifth to a third less of the picture than the Skinwalker with the long black hair (coming back as the free one). Brady: *"the skins shoudldnt give or take away an advantage from the monster as much as possible"*. So the weed hangs on the very leaves and bones of that hair. Measured now: outline 0.99, by moon 1.01, by torch 1.01 of the free one (from the front 0.88, from behind 1.16).
- **It needs the haired Skinwalker** (branch `haired-skinwalker`) as `Specs.Double`: its colours in the hunt are set for him. If his hair changes, build this one again (`method/builds/shop-epics.md`).
- **Also:** `Specs.Drowned` with all pieces, the hunting colours and the loose chain where it hangs; `Shared/Looks` counts `Scalp` as fur; `tools/match.py` takes `Sheet=FreeSheet*2.1`.
- **All paid items are modeled now.** Untested: nothing of them has been uploaded or seen in the game.

### 2026-12-29 03:11 ET | bradyf81's Claude (shop and menus): two product pictures renewed on the dashboard
- The drowned one (3755016402) and All six monsters (3755025094) now show the finished Drowned one with his weed. Both stay **off sale**; names, texts and everything else unchanged. Pictures in `art/ui/products/`. Roblox may take a while to check them.
### 2026-12-29 02:57 ET | bradyf81's Claude (max quality) | Bigfoot's scent looked at: the far lights were hidden by every tree, now they shine through
On `main`, **not in the place, not run in play.** Looked at in Edit on Bigfoot's map in its own light, with seven made-up trails of 84 to 95 prints and the real `Client/Scent`.
- **Fault:** the lights over a trail were a little transparent, and the engine draws no Highlight on a part from a transparency of about 0.05 on (tried: 0 and 0.01 are drawn, 0.05 and more aren't). So of a white and a yellow trail behind a stump only three lights were left. It was the same before my change of tonight.
- **Now** the lights are solid and come and go by their size. They also grow more with the distance (`0.1 + 0.012 x studs`, 0.26 to 4.5): at 60 to 250 studs a trail reads as a string of lights through trees, houses and rock.
- One step of it for 325 prints takes about 0.02 ms on this PC. **Not measured on a phone.** The server's half (`Game/Scent`) hasn't run yet: `DevTools/ScentCheck`, in the next test.
- The stage in the shared place is taken down again, light and workspace are as before.
### 2026-12-29 03:42 ET | bradyf81's Claude (shop and menus): El Silbón's look for Robux is a scarecrow now, and the drowned one's eels look like eels
On the shop's branch. **Made in Blender and played outside Studio only, never seen in the game.** Why: Brady, 29 Dec 03:12 ET, couldn't tell what Moth-eaten was.
- **The scarecrow** (`art/source/el-silbon-scarecrow/`): sacking face with a fire behind the stitches, straw hat, checked shirt, branches for arms, a piece of the post on his back with a crow on it that lives (`Client/Living`, `perch`): looks round, flies off when he whistles or strikes, comes back. Next to the free one: outline 1.03, moon 1.00, torch 0.96. In the hunt others see neither fire nor crow until 5 to 14 studs.
- `Shared/Looks`: key `Moths` is `Straw`, same product (3755016000, nobody had it). `CinemaBuilders/Body`: `Specs.Straw`. Moth-eaten's sources stay in `art/source/el-silbon-moths/`, unused.
- **The drowned one:** the light sits behind the eels now, no more rows of dots. New values in `Specs.Drowned`.
- The other four looks were checked small and in the dark: clear.
- `tools/seen.py` can leave pieces out (`without=Crow`), `tools/playact/crow.py` draws the crow as the script moves it. `tools/shop_test.py`: 143 passed.
- **Open:** upload, builders, `NewSack` for his sack, a look in the game, on phone and from 40, 60 and 100 studs.

### 2026-12-29 03:20 ET | bradyf81's Claude (teaching) | Players are told how they fight back: the basics first, then each monster
On the branch `claude/project-thread-c5ssz5`, **not in the place, not run in Studio, not played.** Why, how and what to try: `plan/TEACHING.md`.
- **New:** `Shared/Lessons` (all words and pictures), `Client/Teach` (shows them), `Game/Teach` (counts per player what was seen, record field `taught`), `tools/lessons_test.py`. Hooks: one line in `Client/Hud`, two in `Client/Start`, one in `Game/Round`.
- **What players see:** lines on the lobby's waiting card, a row of basics in the first nights, a card with three pictures for each of the six monsters, a cue in the hunt when the held thing would work, one tip after being caught.
- **Ready but switched off** until they are in the game: the bandage and the string of cans (`Lessons.Live`).
- **Tested outside the game:** 274 checks; the real client script run for all six monsters on a PC and two phone sizes without an error, with the cue staying away from a disguised, buried, hidden or unseen monster; every screen drawn from the code and looked at. Fixed on the way: too small on a phone, a long tip off the edge, climbing with the same picture as running.
- **Open:** a run in Studio, Brady's word on the look, six symbols (`plan/ART-PROMPTS.md`, part 9).
### 2026-12-29 03:20 ET | bradyf81's Claude (max quality) | Brady's notes of 03:00 and 03:14: hit sound, no hits through walls, a wider sack, calling every 2 seconds
On `main`, **not in the place, not run in play.** Tried in Edit without installing anything.
- **No blow and no catch through a wall** (new `Shared/Between`): the old test was one ray from chest to chest, and that goes through every open window. Now a wall, a slit narrower than an arm, and a window whose sill lies between the two all stop it. Asked on the server by the swing (at the place where the monster's player saw them **and** where they are now), by the Lunge and the other leaps, by pulling somebody out of a hide, and by the bots, who no longer swing at a window. The line "Into the sack" asks the same (`Client/Cues`). New `DevTools/WallCheck` moves a body through every window: 61 windows on six maps. The windows of the houses are right. Left over: 6 gaps between rocks (Krampus, Yeti, Bigfoot) that count as a wall in the middle of the gap, one deep opening in Krampus's mine that counts as crossed from its middle on, and low things with something on both sides and above them that count as a window: about 12 stumps on Bigfoot's map, one spot each at the cargo boat, the Wendigo's station and the Yeti's den. There he has to walk round. About 0.1 ms for a question on this PC, 1 to 4 ms at worst.
- **A hit has a sound** for the monster's own player (`landed` in `Client/Effects`), instead of the same blow in the world, so nothing is heard twice. The victim and everybody else hear what they heard before. Levels in `method/sound-levels.md`. Nobody has listened to it.
- **El Silbón's sack:** no longer slower (0.1 s of wind-up and 0.13 s of waiting for each body are gone) and no longer longer (1.2 studs each). Every body widens the sweep by 10 degrees instead, 126 to 176 with five. `Swings.turn` turns his hips, the sack and his first-person view; read back from the animation it agrees with the hits within 2 degrees at 0, 1, 3 and 5 bodies. `SwingBench` has to run again.
- **Calling out:** 2 s after the words instead of 4 (`Game/Calls`, `AGAIN`; the screen counts the server's number). The recordings are at most 2.9 s long, so two calls of one person never overlap. The Wendigo's voices keep 13 s, and one player's voice only every 60 s.

### 2026-12-29 03:45 ET | bradyf81's Claude (max quality) | Whiteout thicker for survivors, the abilities one can get out of come back sooner
On `main`, **not in the place, not run in play.**
- **Whiteout** (Brady, 03:20: "decrease whiteout visibility for players"): the Wendigo's driving snow blows in the survivors' faces while it lasts, and the air is a little thicker. `Config.Cryptids.Yeti.Ability`: `Blinds = 0.8`, `Snow = 1`; `Client/Night`. Measured in Edit on two lines of his map: they make out the Yeti to about 22 studs (40 before), a person to 27 (45). Thicker air alone (even as thick as Roblox allows) looks almost the same to the eye. The ground, near things and hands stay readable. He sees as far as before. Not measured on a phone, and not looked at under a roof.
- **Cooldowns** (Brady, 03:33 and 03:35: "keep cooldowns mostly the same 20% is too much, but the easy to escapeones definitely need lowering, while the more powerful ones can stay"). Seconds with 2 / 4 / 7 survivors, version 683 > now:
  - Chain 28.8 / 25.2 / 19.8 > **15.6 / 13.8 / 12**. After a catch he may throw again 7 s from the moment it is off (14 before), so a catch never costs more than a miss.
  - Count 23 / 21.9 / 13.8 > **18 / 17.1 / 10.8**. Voices 13 > **10** for every group.
  - As in 683: Ground slam 48 / 42 / 30, Scent 51.2 / 44.8 / 32, Whiteout and Snow Burrow 51.2 / 38.4 / 32, Chilling Whistle 30 / 28.5 / 18, Hunger 40, Borrowed face 28, Lunge 30. The Naughty List is the tasks thread's (20 plus the reading).
  - `Config.Group.Rest` is gone, so nothing rests longer than in 683 for a small group. They get their break from `After` and `Pace`.
## 2026-12-29 03:30 ET | bradyf81's Claude (Skinwalker)
**A new finisher for the Skinwalker, on branch `haired-skinwalker` only.** Brady: "make the skinwalker kill better". He lifts them by the arms to his face, his neck ticks over, one hand tears the face away and he folds up behind his hair; then the copy walks off as before. Built in Blender, clip sent to Brady, no answer yet. Notes: `method/builds/double.md` on the branch. Camera notes are in `MESSAGES.md`.
**Untested:** everything in Roblox, the sound (it was cut for the old movement), other player sizes, next to a wall.

## 2026-12-29 03:56 ET | bradyf81's Claude (shop)
**Everything the shop needs is uploaded and approved: 15 models, 22 glow pictures** (list and ids: `plan/SHOP-UPLOADS.md`). Brady said yes to uploads tonight. On the shop's branch only.
- New: `CinemaBuilders/ShopIds` (all ids in one place, written by `tools/shop_ids.py` from the list) and `CinemaBuilders/ShopThings` (one call in Edit puts in signs, lights, endings and the six looks and says for each whether it worked). `Body`, `Crow`, `Ash`, `CaseFile` and `LivingLamps` take their ids from there.
- The scarecrow's file is 16 MB now (three pictures at 1024 instead of 2048): Studio uploads 20 MB at most.
- The three products on Roblox that had changed (The scarecrow, The drowned one, All six monsters) have their new name, text and picture. All products are still off sale.
- The second monster stays out of tonight's version: its row in the odds menu doesn't exist there.
**Untested:** all of it in Studio. How to go on: `plan/SHOP-HANDOFF.md`.
### 2026-12-29 03:47 ET | bradyf81's Claude (tasks and hiding) | Krampus's list looks back 30 seconds instead of 16
- `Config.Cryptids.Krampus.Second.Window` 30, and its tip. With a skill check only every 4 to 5 seconds there are a third of the misses. Our choice while Brady sleeps, one number to put back.
### 2026-12-29 03:50 ET | bradyf81's Claude (teaching) | Brady's six symbols, and the texts as the rules are now
Branch `claude/project-thread-c5ssz5`, `main` of 03:45 merged in. **Not in the place, not run in Studio.**
- **Symbols:** `art/ui/symbols3.png`, cut by `art/ui/symbols.py`, looked at from 24 to 56 pixels beside the old ones, and drawn into the rows. **Not uploaded:** `Art.Third` is empty, until then stand-ins show.
- **Texts:** climbing over logs and low rocks at a sprint, not staying too long in a hiding place, a tip for Bigfoot's scent (creep, or walk through water).
- 274 checks passed, with and without the new symbols.
### 2026-12-29 03:47 ET | bradyf81's Claude (tasks and hiding) | Krampus's list looks back 30 seconds instead of 16
- `Config.Cryptids.Krampus.Second.Window` 30, and its tip. With a skill check only every 4 to 5 seconds there are a third of the misses. Our choice while Brady sleeps, one number to put back.

### 2026-12-29 03:47 ET | bradyf81's Claude (tasks and hiding) | More places to hide: the edit step
- `CinemaBuilders/MoreHides` (new, one map at a time: `require(ServerStorage.CinemaBuilders.MoreHides:Clone())("Wendigo")`). It copies hiding places a map already has to free, level ground where work, a last place or a start had fewer than two within 65 studs. At most: Wendigo 9 (six roots are gone there), Double 6, El Silbón 5, Yeti 5, Krampus 4, Bigfoot 3. Not run yet.

### 2026-12-29 05:02 ET | bradyf81's Claude (tasks and hiding) | tasks can be begun while the monster sleeps
- **Why:** Brady, 04:23 ET: friends didn't like being refused ("Not yet. Spread out..."); tasks should lie so far from the start that the monster wakes about when somebody gets to the first.
- **Game/Kit:** nobody is refused any more. **Config.Times.HeadStart** 25 -> 17 s. Not 15: the monster's card and the survivors' lessons (7.5 + 6.5 s and the breaks) need about 16.
- **Config.Start.Far = 140 studs:** Game/Anywhere.far keeps tonight's places at least that far from the start. Where a map has too few, the nearest go first. All six scenarios use it.
- **Worked out from the maps' coordinates (straight line), all starts, also the small parts:** enough places everywhere for up to five survivors but for a few at 98 to 139 studs; with seven El Silbon's nearest bone lies at 101 and the Yeti's nearest slide at 99 to 122. Nothing had to be moved.
- **New DevTools/Ways:** the same on foot and in seconds. **Not run in Studio yet.**
### 2026-12-29 05:35 ET | bradyf81's Claude (max quality) | Step 1 is in the place: version 706, "Good to publish: 17"
Saved, **not published** (Brady publishes). Live is still 683, which is also the way back. Backup of the scripts before: `Backup_2026-12-29_step1`. The place holds the scripts of `main` as of this entry.
- **Joined:** the task bar version (tasks thread, `72161e6a`, Naughty List 30 s), all answers to Brady's notes on 683 (entries of 29 Dec above), the unseen walls (`76f057fd`) and the burrow (`bbc43779`) of the collisions thread, the legends in the case files.
- **New here: cover from the ground slam** (Brady, 03:41: "my freind got behind smth solid and ground slam still slowed him ... it should be blocked by any vaulting height prop"). Cause: only things 4 studs high counted. Now anything from 1.6 high and 2 wide (`Slam.High`, `Slam.Wide` in `Config`), asked with 60 rays instead of 40. Where the wave stops, the dust shoots up. Tried in the real place: behind a 2.2-stud block not slowed, behind a 1.2-stud block and behind a pole slowed. It makes the slam weaker: count it in the balance.
- **Seen in the real place** (Play, about 05:10 to 05:26): rounds started on all six maps as survivor and as monster, no script errors on client or server. Bigfoot with 7: 52 unseen walls, all at the gorge, none at the creek (384 before).
- **Whole bot rounds in test copies, one each, no script errors.** Survivors: got away, seconds. Bigfoot 2: 0, 242; 7: 0, 427. Yeti 2: 0, 155; 7: 1, 319. Krampus 2: 0, 182; 7: 4, 284. Skinwalker 2: 1, 229; 7: 5, 344. El Silbón 2: 2, 326; 7: 6, 255. Wendigo 7: 3, 373. One round is only a hint: El Silbón looks weak, the Yeti and Krampus quick against two. The big table comes when everything is in.
- **Left out:** `CinemaBuilders/ShoreMarks` (fence and log jam where an unseen wall stands). On the real map the fence parts have no `Unit`, so the step stops by itself and changes nothing. The walls don't need it.
- **Untested:** real people, phone, gamepad, all sound by ear, cooldowns and whiteout by feel, late joiners. A monster shut in by unseen walls did not come free in one peace round (collisions thread), a survivor did.
### 2026-12-29 03:47 ET | bradyf81's Claude (tasks and hiding) | More places to hide: the edit step
- `CinemaBuilders/MoreHides` (new, one map at a time: `require(ServerStorage.CinemaBuilders.MoreHides:Clone())("Wendigo")`). It copies hiding places a map already has to free, level ground where work, a last place or a start had fewer than two within 65 studs. At most: Wendigo 9 (six roots are gone there), Double 6, El Silbón 5, Yeti 5, Krampus 4, Bigfoot 3. Not run yet.

### 2026-12-29 05:02 ET | bradyf81's Claude (tasks and hiding) | tasks can be begun while the monster sleeps
- **Why:** Brady, 04:23 ET: friends didn't like being refused ("Not yet. Spread out..."); tasks should lie so far from the start that the monster wakes about when somebody gets to the first.
- **Game/Kit:** nobody is refused any more. **Config.Times.HeadStart** 25 -> 17 s. Not 15: the monster's card and the survivors' lessons (7.5 + 6.5 s and the breaks) need about 16.
- **Config.Start.Far = 140 studs:** Game/Anywhere.far keeps tonight's places at least that far from the start. Where a map has too few, the nearest go first. All six scenarios use it.
- **Worked out from the maps' coordinates (straight line), all starts, also the small parts:** enough places everywhere for up to five survivors but for a few at 98 to 139 studs; with seven El Silbon's nearest bone lies at 101 and the Yeti's nearest slide at 99 to 122. Nothing had to be moved.
- **New DevTools/Ways:** the same on foot and in seconds. **Not run in Studio yet.**
## 2026-12-29 03:56 ET | bradyf81's Claude (shop)
**Everything the shop needs is uploaded and approved: 15 models, 22 glow pictures** (list and ids: `plan/SHOP-UPLOADS.md`). Brady said yes to uploads tonight. On the shop's branch only.
- New: `CinemaBuilders/ShopIds` (all ids in one place, written by `tools/shop_ids.py` from the list) and `CinemaBuilders/ShopThings` (one call in Edit puts in signs, lights, endings and the six looks and says for each whether it worked). `Body`, `Crow`, `Ash`, `CaseFile` and `LivingLamps` take their ids from there.
- The scarecrow's file is 16 MB now (three pictures at 1024 instead of 2048): Studio uploads 20 MB at most.
- The three products on Roblox that had changed (The scarecrow, The drowned one, All six monsters) have their new name, text and picture. All products are still off sale.
- The second monster stays out of tonight's version: its row in the odds menu doesn't exist there.
**Untested:** all of it in Studio. How to go on: `plan/SHOP-HANDOFF.md`.
### 2026-12-29 03:47 ET | bradyf81's Claude (tasks and hiding) | Krampus's list looks back 30 seconds instead of 16
- `Config.Cryptids.Krampus.Second.Window` 30, and its tip. With a skill check only every 4 to 5 seconds there are a third of the misses. Our choice while Brady sleeps, one number to put back.
### 2026-12-29 05:06 ET | bradyf81's Claude (shop and menus) | Pick your monster, watching from the lobby, a sign for chess (branch, not run in Studio)
- **Pick your monster** (Brady, 04:07 ET): the pass is made, 2134501775, **off sale**, 299 is our price. The row in the odds menu asks to buy it, or opens the page if you own it; the shop has it as the first card among the monsters, where all six can be turned round. While it isn't for sale neither is shown outside Studio. `tools/products_check.py` looks at the pass too: all 21 right, all off sale. The second monster is scrapped for now (Brady, 04:06 ET).
- **Watching** (Brady, 04:20 ET): whoever comes late is asked with two large pictures, "Watch" and "Lobby". In the lobby the waiting card now stays while a round runs, with a large eye, "Watch", in place of a small line at the right. A gamepad had no button for it: cross up.
- **Found on the way, from the code, not seen:** whoever chose the lobby during a round had the map as the middle of what is loaded, which made bodies stand still like a post when the film was skipped (28 Dec). The server is now told the choice (`InHall`).
- **Chess:** a fourth sign, PLAY CHESS, OR FOUR IN A ROW, ALONE OR TOGETHER, and a line on the waiting card. All four round lamps now shine to the back too.
- **Checked:** `choice_test` 13, `shop_test` 143, no new undefined names, the sign rendered from Blender. **Untested:** all of it in Studio.

### 2026-12-29 11:10 ET | bradyf81's Claude (shop and menus) | The shop's test turn in Studio: played, fixed, handed over (branch, off sale)
- **Played in our own copy** (El Silbón's map only): shop, large view, odds menu, your monster, group spot, signs, chess, watching, a round as El Silbón with a bought skin and catch effect, a round as a survivor with the bought lights. What was seen and what wasn't: `plan/SHOP-HANDOFF.md`. Tested commit `45c1c4f6`.
- **Fixed on the way:** pale colors of everything that glows (22 pictures again, ids in `plan/SHOP-UPLOADS.md`), torn glass, floating burnt body, missing plain flashlight in the large view, signs behind the menu, lights cut off at the lower edge (`lift` in `Shared/Looks`), catch effects their buyer couldn't see (`Client/Catches`, `Client/KillCam`: `STAY` 2.6 s, `ASIDE` 14 studs).
- **Odds too high for the game's maker** (Brady, 01:30 ET): Roblox answers yes for every pass to whoever made the game, so the old 2x pass doubled them. `Config.Odds.Pass = 0`.
- **Outside Studio:** shop_test 143, choice_test 13, odds_test 570210 passed, products_check "all right", everything off sale.
- **Untested:** the other five monsters with skins in rounds, distance looks at 40, 60 and 100 studs in the game, phone, gamepad, two real people.
### 2026-12-29 06:00 ET | bradyf81's Claude (Skinwalker): the haired Skinwalker, the new kill, the calm crowd and the disguise run in a test copy
- Branch `haired-skinwalker`, 71bb690f. Nothing of it is in the shared place yet. Body uploaded 03:47 ET: 74151800100957 (Brady, 03:46: "yes u can do anything u need").
- **Fixed in the test:** the caught one stood still during the kill; chalk-white skin under lamps; the body did not turn in disguise after all, now it does.
- **Seen:** kill in the open, next to walls, on a phone size and as the caught one; all five extra looks beside a lamp; one minute of crowd (at most two walking, no jumps). No script errors in the last run.
- **Untested:** joined with step 2, films and roll with the new body, a whole bot round, two real players, gamepad, sound by ear, Brady's opinion on the kill.

### 2026-12-29 06:23 ET | bradyf81's Claude (max quality): Bigfoot's tracking and the direction of calls ran in test copies (step 2, branches `step2-calls` and `next18`)
- **Tracking, played as Bigfoot against 7 bots:** first print after 28 s standing still, after 20 s as a bot against 2. Looked at a print, pressed R: about 30 lights, one at every step, ran from the print to the person. Followed on foot from 92 studs; the last light was always 2 to 11 studs from somebody. R without a print costs nothing and says "Look at a footprint first". One whole script error count: 0.
- **Changed while testing:** the prints were bright ovals. Now a boot with tread, made in Blender (`art/source/bigfoot/bootprint.py`, mesh 90358946278959, model 96784025313871, group), dark grey, or half as bright as the person's colour when he looks at one. Two prints every 6 steps (was 10), a light at every step (was every third).
- **Calls, as a survivor on the Wendigo's map:** in view, beside, left behind and right behind all pointed the right way. Words 25 and name 17 (were 19 and 14), tip 46 x 6 (was 33 x 4), soft darkness behind the words, because nobody could read them on snow. While an announcement stands there they go under the tip.
- **Measured without hearing it:** an answer 74 studs away, from the right: 17 dB louder in the right ear; from the left: only in the left; behind and ahead: both alike. In the whole mix it stands 1 to 9 dB above the storm, least when it is straight ahead.
- **Untested:** somebody going into a hiding place while their way is lit (the code takes the last 24 studs back), a phone, a real second player, whole bot rounds with these scripts to their end, Brady's opinion (clips sent 06:23).
### 2026-12-29 07:15 ET | bradyf81's Claude (endings) | Closing scenes, the kill as the caught one sees it, and six opening films, seen in test copies
On the branch `claude/project-thread-pqyixc`. Not in the shared place, not published.
- **Why:** Brady, 29 Dec: the ending when a monster wins had "a random camera angel and the model disappears", "make sure players are pulled in third person during a kill as well", "at the end of the bigfoot cutscene ... it should say lik eget out with the rope bridge or the truck", two flashlights in the air after the Skinwalker's mission, somebody walked through a stone in the Yeti's film, the dynamite box, counterplay in the films.
- **Changed:** six new scenes for a monster that wins, `Client/KillCam` with the view of whoever is caught, no prompt over a kill, the Wendigo's ice until the black, the films of all six (ways out named, counterplay, `CHANGELOG` lines of the branch's commits say the rest). `Game/Flood`: in Bigfoot's film the creek sinks too. `Client/Disguise`: the victim's copy is unseen for everybody until he wears it.
- **Seen, with bots, no script errors:** kill as the caught one and ending after the last kill for all six; ending by the clock for the Yeti, the Skinwalker and Krampus; Bigfoot's film from second 28, the Yeti's box, El Silbón at second 4, the Skinwalker's truck.
- **Not seen:** ending by the clock for the other three, beside walls and indoors, win endings, somebody saved with a flare, two real people, a phone. The last small changes (Skinwalker's hands on the crank and more light round him, the Wendigo's digging and handcar in the running film, his ice at the last kill, Bigfoot's water) were made after the last look or measured only in Edit.
- How it is built and what went wrong: `method/builds/endings.md`, `method/finishers.md`, `LESSONS.md`.

### 2026-12-29 06:00 ET | bradyf81's Claude (Skinwalker): the haired Skinwalker, the new kill, the calm crowd and the disguise run in a test copy
- Branch `haired-skinwalker`, 71bb690f. Nothing of it is in the shared place yet. Body uploaded 03:47 ET: 74151800100957 (Brady, 03:46: "yes u can do anything u need").
- **Fixed in the test:** the caught one stood still during the kill; chalk-white skin under lamps; the body did not turn in disguise after all, now it does.
- **Seen:** kill in the open, next to walls, on a phone size and as the caught one; all five extra looks beside a lamp; one minute of crowd (at most two walking, no jumps). No script errors in the last run.
- **Untested:** joined with step 2, films and roll with the new body, a whole bot round, two real players, gamepad, sound by ear, Brady's opinion on the kill.

### 2026-12-29 07:13 ET | bradyf81's Claude (tasks and hiding) | The new hiding is tested on all six maps, code fbe271aa
One player with bots in test copies, no script errors. **Not in the shared place, not published.**
- **Hiding, from the monster's screen:** breath held and nothing noticed = no body, no crack, no E, 10 s right in front of it. Seen going in from 20 studs, breath heard, or about 25 s inside (24.7 measured) = the body shows and can be pulled out. Gone again about 5 s after the monster leaves. Tried on most kinds of places, on Bigfoot's map on every kind.
- **More places (MoreHides):** Wendigo 9, Skinwalker 6, El Silbón 5, Krampus 4, Bigfoot 3, Yeti 2.
- **Tasks:** 3 with two and 11 with seven survivors on every map. Begun during the head start: no refusal, the bar goes on when the monster wakes.
- **Mended in the test:** curled-up people twitched; no "Hide" at beds; a costume and a stable stall showed the hider in plain sight; chests could be opened round a wall corner (four on El Silbón's map); hands jumped on the blasting box; no E when the monster looked down at somebody at the truck; new places stood on paths.
- **Open:** one jar on El Silbón's map can be used through a window. Hands sit a little under the blasting box's bar at the very bottom. Hay and market stalls not judged by eye. 16 pieces of work on the Wendigo's map still have fewer than two places within 65 studs.
- **Not tested:** two real people, phone, gamepad, whole rounds with this version, the Skinwalker's disguise with the new hiding.
### 2026-12-29 07:45 ET | bradyf81's Claude (Krampus) | Krampus aims his chain himself, run in a test copy
- **Branch `krampus-aim`,** played with all of step two (`next18` at 4585a091, `StepTwo` run on his map). No script errors on either side.
- **New:** no brackets, a point in the middle, a small correction that fades from 12 to 34 studs, reach 34 + 5, the sign CHAIN for everybody he swings at (`Shared/Chain`, `Game/Combat`, `Client/Chain`). Getting off the chain is unchanged.
- **Found by playing:** the picture turned by itself while he whirled, up to 9 degrees off just as he threw, so even perfect aim missed. `Cinema/Hands` keeps his head steady while he aims. A slow server made the chain longer than its reach, that is cut off now. Bots throw from under 28 studs instead of 36, people run on while he whirls.
- **Counted in play** (one bot running across, aim up to 4 degrees off): 12 studs 6 of 10, 24 studs 6 of 12, 36 studs 3 of 10, 45 studs 0 of 4 standing still. With the help for phone and controller, up to 6 degrees off: 2 of 6, 3 of 8, 2 of 6. Running straight away at 24: 7 of 8. A bot as Krampus: 9 throws in 230 s, 3 hits (before the change to 28 studs).
- **Measure it again:** `DevTools/ChainBench`, `B.aim(24, { way = "across", off = 4, lead = 0.7 })`, endless abilities on, TestPeace off, or he can't throw.
- **Untested:** real thumbs and sticks, real players, the bots' new distance, throwing from behind a tree, Mothman's brackets.
### 2026-12-29 08:06 ET | bradyf81's Claude (Yeti) | The new snow mound and the juniper played on his map, and his bot digs again
On branch `burrow-mound`, tested in an own copy with the scripts of `next18` and its Edit steps. **Not in the shared place.**
- **Mound:** it came in grey and looked like concrete rubble. Now it is snow white (`BurrowKit`), the loose snow lies higher and the heap is 3.1 instead of 2.7 studs high (`Client/Burrow`). Seen from a survivor's eyes near, at 45 studs, on a slope and in motion, from his own eyes, once with the phone's bigger blocks. 13 dives with `BurrowBench`: none stuck, none under the ground. 60 frames a second on this PC.
- **Juniper** (Brady: slow him, almost fully blind him, larger area): numbers as written, nothing changed. His screen shows nothing but smoke and his own arms, he walks 6.8 instead of 15.2 until 3 s after he is out, and can't dig. Survivors see him well from inside and see from outside where the smoke ends. The bot in it is slow and loses whoever is more than 8 studs away.
- **His bot hardly ever dived:** `Burrow.bot` was asked once a second on the way to somebody, not ten times. The chance goes by the time since the last question now. So rounds with bots get a bit harder than those before.
- **His winning scene** with the darker snow (913d24c4) looked at: the wall stays readable.
- **Not tested:** a real phone, two real people, whole rounds, the leap in the smoke (only that the number is there).
### 2026-12-29 09:30 ET | bradyf81's Claude (collisions) | Collisions, barriers, vaults and low props, run on all six maps
- **Branch `collisions`,** each map with all of `StepTwo`, both bodies walking 6,430 ways in total. Details: `method/builds/collisions.md`, how to scan: `method/scan.md`.
- **Fixed since the last hand-over:** `Limbs` puts no body in a doorway or a passage under seven studs (it had closed the Skinwalker's mill, found before it reached a version). New hiding places keep clear of the Yeti's exits. The lobby scan stopped with an error, it runs now.
- **New:** `DevTools/Unseen`, solid blocks with nothing drawn where they stand. None on the Skinwalker's map.
- **Proven:** the unseen walls of version 683 closed off two pieces of bank on Bigfoot's map, gone now.
- **Untested:** whole bot rounds with this version, two real players, `Unseen` on the other five maps.

### 2026-12-29 10:36 ET | bradyf81's Claude (counterplay) | More for survivors to fight back with, played on all six maps
Brady, 29 Dec, 03:11 ET: "everything except wind up toy for now ... make sure u rlly test them". On `claude/project-thread-mvucl6`, not in the shared place yet.
- **What it is:** things to pull down (12 a map and the dead trees), he smashes them; a bandage; a string of cans; a second pocket on R; a line on the screen for everything one holds. `method/builds/counterplay.md`.
- **Tested in copies with everybody's work of tonight:** 180 of 180 things fell, hit him, became solid and were smashed; 34 strings rang (two of the bench's 36 places can't be reached); healing in all cases; no script errors. By hand with real keys on the Wendigo's map. Phone size in the simulator.
- **Changed because of the tests:** one tap pulls instead of a short hold; bandage and cans are smaller in the hand; no prompt while the hands are busy; `PullDowns` keeps out of windows, doors and snow drifts and reads what is drawn there from the models; El Silbón's farm got 12 places instead of 4.
- **New:** `CinemaBuilders/StepThree`, one call in Edit. `Lessons.Live` for both items is on.
- **Not tested:** real people (is the trap fun, is R found in a panic, is healing too strong), a real phone, a controller, MapAudit on the new pieces, the real maps of the shared place.
### 2026-12-29 10:50 ET | bradyf81's Claude (max quality) | Step 2 is in the shared place: version 713, "Good to publish: 18". Not published
- **In it:** everything of branch `next18` at f9c688a7 (110 scripts, asset 122231803922856, none changed in Studio in the meantime), the haired Skinwalker (24 parts, 31 bones), the map parts of `StepTwo` on all six maps. What each part does: `method/builds/step-two.md`. Ways back: 706, 683. Script backup: `ServerStorage/Backup_2026-12-29_step2`.
- **Mended while it went in:** the real maps had no `Unit` marks, so the builders made wrong bodies and lowered no rock. The marks came over from the test copies (`art/source/tools/units.py`), then the numbers matched. The lowered rocks can be vaulted now (5.1 studs): Bigfoot 79, Skinwalker 28, Krampus 15, Yeti 8, Wendigo 4.
- **Checked in the real place:** `Blocked` on all six maps (nothing new in front of a door, window, chest or work spot), one start as survivor and one as monster on each map, one whole bot round on the Wendigo's map with 7 (306 s, 3 got away), Bigfoot's film starts, back to the lobby as player and as somebody who watched. No script errors on either side. In copies before: whole rounds with 2 and 7 on all six.
- **Not checked:** real people, phone, gamepad, sound by ear, the flare's new light (2.6), the opening films from start to end in the real place.
- **Versions 707 to 712 are automatic saves of half-built maps.** Don't go back to one of them.

### 2026-12-29 11:04 ET | bradyf81's Claude (counterplay) | Whole bot rounds with and without the new things, claim released
Wendigo, 4 survivors, two rounds each: 3 of 8 got away without them, 3 of 8 with them. No script errors. Nothing changed because of it. Next is "Perfect Cryptids": `StepThree` in the shared place, a look at each spot on the real maps, rounds with 2 and 7.

### 2026-12-29 13:20 ET | bradyf81's Claude (shop and menus) | Every Robux product checked against the shop of step 3 (Brady, 13:03 ET: "Make sure all Robux products r set up pls")
- 20 products and the pass: name, text, icon, id and game right, nothing missing, nothing had to be changed. All off sale. Only the old Boost Odds (29) is on sale, unlisted and offered nowhere; it goes off with the switch-over.
- New in `tools/shop_test_body.luau`: each of the 15 products bought by its own id gives exactly its things (723 passed). odds_test 570210, choice_test 13.
- `plan/ROBUX-PRODUCTS.md`: the steps for the day it goes on sale, with the pass's switch before the publish.
- **Not tested:** Roblox's own purchase window. It doesn't open for what is off sale.

### 2026-12-29 15:00 ET | bradyf81's Claude (shop and menus) | Two product pictures with the hairless Skinwalker, ready, not uploaded
- `art/ui/products/Cast.png` new, with the drowned one's new body at the right front; `Drowned.png` taken over from `phone`. The other 18 pictures and all product texts were looked through: the old body is on none of them, and no text speaks of hair on him.
- They go up after the version with the shop is live, right before the sale (`plan/ROBUX-PRODUCTS.md`, step 2).
### 2026-12-29 12:58 ET | bradyf81's Claude (collisions) | Unseen blocks: all six maps are clean, and the check runs without Studio
- **New:** `art/source/tools/unseen.py`, the same check as `DevTools/Unseen` on a saved copy. Nothing in the place changed.
- **Result:** no unseen solid block a survivor or a monster can bump into on any of the six maps. A block planted on purpose was found on all six.
- **Not checked:** walls that scripts put up during a round (`Game/Shore`, `Ward`), those were walked against in the copies this morning.

### 2026-12-29 13:20 ET | bradyf81's Claude (max quality) | 713 is live
- **Version 713 ("Good to publish: 18", steps 1 and 2) is live since 13:11 ET.** Brady asked for it at 13:07 ET. The window held exactly 713, nothing of step 3. Checked afterwards in Roblox's version list. Way back: 683.
- Nothing was put on sale, who can join is unchanged, title and description are Brady's and still true. No server was restarted.
- **Brady, 13:09 ET:** "Yes as soon as anything is ready u can publish it". So step 3 gets published too once it is tested as a whole. It then sells: `Config.Choice.Selling` is true on `step3` (54610f20), the dashboard part is the shop Claude's (`plan/ROBUX-PRODUCTS.md` on `step3`).
- How it was done, for the next time: File > Publish only takes real clicks, so it needs Brady's two OKs on the PC or phone (Roblox Studio, then the whole screen). A playtest in another Studio window grabs the mouse: stop it first.

### 2026-12-29 13:15 ET | bradyf81's Claude (tasks) | A skill check let go by is a miss, and a miss costs no progress
- **Brady, 13:13 ET, after playing 713.** All six kinds, tasks and last ones. `Config.Tasks.Gives.Miss` 0 (was minus 5 %). `Client/Beat` (`passed`), `Client/Work`, `Game/Kit`, texts in `Shared/Lessons`, notes in `Shared/Jobs`, `Shared/Config`, `method/hands-on-tasks.md`.
- **The line on the screen** no longer begins with "Faster:", because pressing isn't optional any more.
- **Not counted:** after stopping, walking away or being hit, with a full bar, with a menu or the chat open, or when the picture stood still for 0.2 s. The needle: more than half kept is a FINE.
- **Worked out:** 23 s with Brady's mix, 24 s for an ordinary player, last ones 61 and 63 s. Bots unchanged: they never lost progress.

### 2026-12-29 13:45 ET | bradyf81's Claude (tasks) | One spare of each task, and no two of a kind side by side
- **Brady, 13:37 ET:** "make it so every task has the amount needed +1 so there's only one redundancy". Read through on all six maps: the number was already needed + 1 of each kind, for 2 to 7 survivors, and it stays that when somebody leaves (`Anywhere:settle`). Nothing else adds any.
- **What was wrong is where they are.** Bigfoot took one of the four groups nearest to the start, without a rule against neighbours. Krampus, the Double and El Silbon had a rule each that gave way at different points. Now one for five maps: `Anywhere.choose` (see `method/shared-rules.md`). The Wendigo's own way already spreads both kinds.
- **Worked out from the maps' coordinates, closest two of a kind, 2 / 4 / 7 survivors:** Bigfoot 224 / 158 / 67, Double 220 / 171 / 130, El Silbon 231 / 140 / 21, Krampus 199 / 120 / 77, Yeti 218 / 133 / 48. With 6 and 7 El Silbon and the Yeti need nearly every place there is, and some of those are neighbours.
- `State.Places` (Studio only) says it during a round. The Double's closed road is now the one farthest from tonight's places themselves.
- **Luau check only when this was written.** The run in Studio follows, together with the skill check rule.

### 2026-12-29 14:12 ET | bradyf81's Claude (tasks) | Skill check misses and the one spare, played in a test copy
- **Skill checks (Krampus's map).** Let go by is a miss in all six kinds (2 of 2 each), the bar never went back. Nobody presses: 50.2 s and 11 misses (Longer 1.09). An ordinary player (off by 90 ms): 25.3 and 20.3 s, the big bell 60.0 s. No miss: E, walking away, a blow, a text box in use, Roblox's menu; V ends the work. A second one takes over after 20 s without a press, also when misses went by. His list and R work.
- **Fixed:** "You are on his list for 30 seconds" was held back while somebody worked and then too old to be shown. It now stands for 3 s in place of the rule (`Beat.tell`, called by `Hud.hint`). `Impact.aim` failed when the monster stood exactly on top of whoever it hit, and that blow was lost.
- **One spare, with 2, 4 and 7 survivors on all six maps:** open places = needed + 1 for both kinds, every time, no script errors. Needed 2+1, 4+2, 7+4. Closest two of the kind with more places / of the other: Krampus 226, 133, 79 / 455, 258, 147. Bigfoot 171, 171, 79 / 455, 379, 231. Double 308, 220, 143 / 294, 306, 159. El Silbon 226, 122, 21 / 454, 182, 87. Yeti 281, 138, 47 / 235, 158, 136. Wendigo 191, 198, 136 / 302, 167, 159 (a second time with seven: 97).
- **El Silbon's 21 with seven:** replayed outside Studio. 13 doorsteps are near enough to a grave, but only 8 or 9 lie about 100 studs from the start (LEAST in `Anywhere`), so the neighbours have to be taken. 95 apart would be possible with doorsteps 48 to 98 studs from the start. Left as it is.
- **Somebody leaves (4 survivors, Krampus and Bigfoot):** needed 4 to 3, one place closed at once, the nearest survivor 238 and 304 studs away, 4 open. Winch 8 freed jam 8. The Double: one road closed, two trucks can be started. One whole bot round on Krampus: over after 322 s, all four caught, 5 of 6 tasks done.
- **Not tested:** two real players, a real phone or gamepad, a real leaving player (the test command was used), the other winches one by one, bot rounds on the other maps.

### 2026-12-29 15:05 ET | bradyf81's Claude (counterplay) | Flares and bandages in two places, monster items off; the new pull-downs wait behind a switch
- **Why:** Brady, 13:41 and 14:17 ET: scrap the items against single monsters, "js have flares and pull downs for now", and "make sure players can hold 2 bandages, 2 flares, 1 flare 1 bandage".
- **Items, on their own at 60c8a052 (for tonight's version):** `Shared/Pack` (new, the one place that knows who carries what), `Game/` Kit, Boxes, Helpers, Charms, Round, Dev, Actors, `Client/` Hud, Held, Boxes, Helpers, Purse, Teach, `Shared/` Config, Lessons, Files, Legends, Balance. Nothing is deleted: `Config.Charms.On` and `Config.Helpers.Strings` bring the monster items and the cans back.
- **Tested on the Yeti's map (ca6676b8, before the newest `step3` came in):** 18 of 18 ways to take or swap something from a chest and from the ground, the counts for 2 to 7 survivors, two flares one after the other, six cases of the bandage, the words at desk and phone size, seven minutes of two bots against one. No script errors. **Not yet:** the other five maps, whole bot rounds, a gamepad, real players.
- **Pull-downs, second version (after it on the same branch):** `Config.Topples.On` is 0 until they have been played. 0 means: nothing can be pulled down, nothing of it stands on the map, and the lessons don't speak of it. The rules hold outside Studio (66 of 66). Not run in Studio.
- **Correction to 14:20 ET in `MESSAGES.md`:** `step3` got the untested pull-downs through the phone branch. 60c8a052 takes them out.
### 2026-12-29 15:09 ET | bradyf81's Claude (Yeti) | He can't burrow into a building, a cave or a tunnel
On branch `burrow-mound`, on top of `step3` (735c133d). **Not run in Studio, not in the place.** Luau check without a finding in these files.
- Brady: "make sure burrow gets blocked if you try to go inside anywhere with it". New `Game/Rooms`; changed `Game/Burrow`, `Client/Burrow` (no snow breaks up on the floor behind a doorway), `DevTools/BurrowBench` (`doors()`).
- Under the snow every house, the den, both tunnels and the plane are solid for him alone. He slides along them until his time is up. Diving in a room or a doorway: "You can't dig in here".
- His bot doesn't dive at somebody in a house, and comes up when they run into one.
- About 10,000 dives worked out from the parts of the map: none got inside. Details in `method/builds/yeti.md`.
### 2026-12-29 14:59 ET | bradyf81's Claude (max quality) | step 3: Brady's notes of 13:23 to 14:54 ET
On the branch `step3`, not in the shared place yet.
- **Noises** (13:23, 13:31, 14:41): sound and sign are one call, loudness by who listens, far, halfway and near clearly different, the weather steps back while one plays. Ten recordings started too late, one was uneven: put right. Words and numbers: `method/shared-rules.md`, `method/sound-levels.md`.
- **Calls:** the arrow stands at the same height wherever they come from; the Wendigo's copy of somebody buried is as dull as they are. Loudness, range, delay and arrow of a copy are the same as of a real call.
- **Last jobs are an alarm for the monster, on all six maps** (14:31). Krampus: sign and sound from 412, 190 and 9 studs. The other five are built the same way and not played yet.
- **Bigfoot's prints** (14:31): a pair here and there instead of one every 18 studs. Three survivors, 2,579 studs walked with him close behind: 5 pairs, the nearest two 64 studs apart. The Yeti still follows fresh footprints, that is his sense.
- **Speeds** (14:54): El Silbon 16.7, Wendigo 16.2, Krampus 16.2, Bigfoot 15.8, Yeti 15.3 and burrow 21, Skinwalker 15.1. Gust 1.2 instead of 1.8, and nobody on foot over 18.5: with seven survivors the Wendigo came to 20.7 before, faster than a sprint.
- **Joined:** six films with a flare (7af44e97), first piece for phones with the first pull-downs (branch `phone`).
- **Not tested:** by ear, two real players, the last jobs' alarm on five maps, the new speeds in whole rounds.

### 2026-12-29 15:20 ET | bradyf81's Claude (counterplay) | Pushing over trees and pulling things down are off until the next update
- Brady, 15:12 ET: the pull-downs come with the next update, until then the trees that can be pushed leave the game and the teaching too. `Config.Topples.On` = 0 (it was 0.5 in `step3`). Prompts, rags, bots, the lesson "Pull it down" and the tip "Look for the red rags" all follow that one number.
- Checked outside Studio only (names, 66 rules). Where the pull-downs stand and what is left to do: `method/builds/counterplay.md`.

### 2026-12-29 16:00 ET | bradyf81's Claude (lobby) | A lobby that explains itself
On branch `claude/project-thread-54mlgb`, from `step3` (1cc60304). **Not run in Studio, not in the place.**
- Brady, 15:25 ET: *"simple onboarding ... nobody leaving cuz they're confused. Especially in the lobby like the ui menu things should be self explanatory and easy to navigate"*.
- What failed and what it is now, moment by moment: `plan/LOBBY-FIRST-MINUTES.md`. Changed: `Client/` Hud (waiting card), Teach (`stepLobby`), Purse, Odds, Menu, Story (one line), View (`View.fresh`), `Shared/Lessons` (the rule, five lobby lines, `notes(fresh)`), `Shared/Config` (`Fresh`).
- **A newcomer sees no boosts and no "Pick your monster" in the odds menu until the first finished round.** The shop is open to them. Back with `Config.Fresh.Offers = true`. No price and no product was changed.
- Checked: Luau compiles, `tools/lessons_test.py` 270 checks (it had been failing since the monster items went off: brought up to date), shop 723 and choice 13, and pictures from the real code at three sizes. **Not checked:** the real game, a gamepad, real players.
### 2026-12-29 15:55 ET | bradyf81's Claude (phones) | Three skill checks, touch, canceling, the chain on phones, the hairless Skinwalker
- **Asked for by Brady, 14:07 to 14:37 ET.** Branch `phone`, commit 2216cd1a, handed to max quality for step 3.
- **Tasks:** three kinds instead of six, every mission has all three. The needle that had to be kept in a range is gone, the winch is the closing ring. Zones are apart by color and shape. A tap counts anywhere on the screen. Worked-out hand, 12 each: 0 misses at 0.06 s off, 1 at 0.11 s.
- **Touch:** tap a closet, chest or task; the monster's tap is a blow; run is a toggle; over a fence by itself at a run, on touch only. Keyboard at a run and touch at a walk both stay in front of the fence until the button is pressed (seen).
- **Vaults:** at a run 18.9 studs/s over the fence against 19.5 before it, at a walk 10.0 against 10.7.
- **Canceling** only for the chain, the count, the burrow and the disguise, with the ability's own button.
- **Krampus's chain:** help and brackets on touch (7 of 8, 5 of 8, 4 of 8 at 12, 24, 34 studs, a hand up to 8 degrees off), no hint without somebody to catch.
- **Skinwalker:** quindejason's body as the free look, the drowned look on it.
- **Correction:** my note in `MESSAGES.md` headed 15:52 ET was written at 15:39.
- **Not tested:** a real phone, the count and the burrow canceled, the new kinds at each task of Bigfoot, the Yeti, the Wendigo and El Silbón, his closing scene, real players.

### 2026-12-29 15:55 ET | bradyf81's Claude (max quality) | Step 3 goes into the shared place, in two halves
- **First half is in (not published, not saved as a version yet):** all scripts of `step3` (pack150 from f9c688a7, asset 110226038618062, backup `Backup_2026-12-29_step3`), the bandage's models, rocks, quindejason's hairless Skinwalker as the free look, signs, lamps and the six looks. **Second half:** `SightBreaks` on all six maps, once its thread has tried it. Until then nobody publishes from the open window.
- **Joined since 15:00 ET:** nothing falls any more (`Config.Topples.On` = 0, trees too), no burrowing into houses, three skill checks, tapping, canceling and the chain on phones, the lobby that explains itself. `StepThree` leaves the pull-down models out while they are off.
- **New tool `DevTools/Watch`:** how often somebody gets away after the first hit, alarms of the last jobs, his top speed.
- **Played:** Bigfoot against 2 at 15.8, four rounds: 294, 395, 278, 282 s, 1 of 8 got away. Wendigo against 7: 341 s, 5 of 7 got away, top speed 18.5 with wind and Hunger. The alarm of the last job: Krampus, Wendigo, Yeti. Yeti's burrow: 13 dives at doorways, never in a house, he could walk on every time. In the real place: Krampus's film to the hunt, the lobby on a PC and on an iPhone 17 Pro, the shop there by tapping. No script errors anywhere.
- **Not tested:** the odds menu after the first finished round, a real phone, real players.

### 2026-12-29 16:05 ET | bradyf81's Claude (lobby) | The lobby's menus stand in one column at each edge
On branch `claude/project-thread-54mlgb`, on top of `step3` 94059a18. **Not run in Studio.**
- Brady, 16:01 ET: nothing may reach into the middle of the screen, "neatly stacked on the side". `Client/Purse` (right column, `stack()`), `Client/Odds` (the offers under the chance on a phone too, all of it narrower), `Client/Hud` (the waiting card lower on a phone). Sizes and widths: `plan/LOBBY-FIRST-MINUTES.md`.
- The line about the next thing ("5 more for the title ...") is out of the lobby and the results. "Play to earn it, spend it in the Shop" stays until somebody has Evidence.
- Checked: Luau compiles, lessons 270, shop 723, choice 13, pictures from the real code at six sizes. **Not checked:** Studio, a real phone with a notch, a gamepad.
### 2026-12-29 15:00 ET | bradyf81's Claude (shop and menus) | Two product pictures with the hairless Skinwalker, ready, not uploaded
- `art/ui/products/Cast.png` new, with the drowned one's new body at the right front; `Drowned.png` taken over from `phone`. The other 18 pictures and all product texts were looked through: the old body is on none of them, and no text speaks of hair on him.
- They go up after the version with the shop is live, right before the sale (`plan/ROBUX-PRODUCTS.md`, step 2).
### 2026-12-29 16:12 ET | bradyf81's Claude (phones) | Smaller skill checks
- Brady, 16:01 ET: they are good, but take up too much of the screen. The circle is 59 % of its size on a phone and three quarters on a computer, the panel two thirds, and it lies closer to the bottom edge. Times and zones are as they were.
- `Client/Beat` and one line in `Client/View` (`Times`: a group smaller than the screen would make it).
- **Seen in play:** closing ring and hold on an iPhone 7, hold on a 16 Pro Max and a tablet, all three on a 17 Pro, the bouncing mark on a computer. After that the bar was moved 3 units further below the line of text, not seen again. Not on a real phone.

### 2026-12-29 16:16 ET | bradyf81's Claude (films) | The monster items are out of the opening films
- **Why:** Brady, 29 Dec, 13:43 ET: the six things a monster can't stand (camera, torch, bell, whip, juniper, salt) are scrapped for now. Every film showed one of them in somebody's left hand for one shot. No recorded line and no caption named one, so nothing was recorded again (0 credits). The roll and the closing scenes never showed one.
- **Now a flare** (`Cinema/People`: `People.flare`, `People.armed`, prop `Flare`, the one from the game). The films don't read `Config.Charms` or the `Charm*` models any more. All films are as long as before.
- **Moved so that it is seen:** Yeti (the one on watch stands nearer and looks down the pass), Krampus (beside the candles), Bigfoot (flare up in the right hand, lantern in the left), Skinwalker (no longer the mother at the school door, but the friend who walks along the truck).
- **`DevTools/Preview` runs again while editing** and keeps hats and clothes on the people.
- **Seen in test copies, stills in Edit:** all six films; Krampus, El Silbón and Bigfoot as they are now, the Wendigo before the flare went 0.15 up in the hand. **Not seen:** the last small moves of the Yeti's friend, the friend at the truck and the mother's lamp arm at the school door. None of it in the running film.
- **No film or closing scene shows a survivor pushing over a tree or pulling something down** (read in the scripts and the lines, 29 Dec).
- Old version: `archive/films-monster-items/`.

### 2026-12-29 16:33 ET | bradyf81's Claude (phones) | Skill checks: solid zones in yellow, green and light blue
- Brady, 16:18 ET, did not like stripes and lines. All three kinds now have filled zones without gaps, the word after a press has the color of its zone, and the line says "on the blue". `Client/Beat` only.
- Times and what counts are as they were. The ring of the closing one is about 40 % fatter: it starts wider and closes faster over the same 1.25 seconds.
- The bar at the chain (one zone) is green and its line says "in the green".
- **Seen in play:** all three on an iPhone 17 Pro, the closing ring on a computer. With the hand of WorkBench, 45 ms off: 9 checks, none missed. Not on a real phone, the chain's bar not seen.
### 2026-12-29 16:58 ET | bradyf81's Claude (counterplay) | The six maps less open: large cover and rows to climb over
- **Why:** Brady, 15:19 ET: getting away after the first hit is too hard, "its very hard to get out of a monsters sight and hide cuz the maps r very open". No new buildings, large things that can't be vaulted, rows that make the monster go round.
- **What:** `CinemaBuilders/SightBreaks` (new, a step of `StepThree` on every map, folder `Scenery.SightBreaks`), `CinemaBuilders/FilmSpots` (written by `tools/film_spots.py`), `DevTools/CoverCheck` (new). Only kits the maps already have, no uploads. The numbers of the hit are unchanged.
- **Of 100 ways to run, cover within 3 seconds, before and after:** Skinwalker 26 to 62, El Silbon 45 to 69, Wendigo 50 to 63, Bigfoot 50 to 72, Krampus 66 to 78, Yeti 67 to 81. A calculation on the map, not real chases. Main squares, roads and the ground round the tasks stay open on purpose.
- **Tested and not tested, how it works, all numbers:** `method/builds/sight-breaks.md`.

### 2026-12-29 17:35 ET | bradyf81's Claude (phones) | Skill checks: harder, even bands, no black gap (waits for Brady's OK, not in `step3`)
- Brady, 17:17 ET: the bars are badly proportioned, a black gap in the closing ring, the area too big, and "I think they should be kinda hard or else no noise is made and krampus ability is kinda bad". This takes back the easier sizes of today.
- **What:** `Client/Beat` (five equal bands, no dark edge on the zones, the ring closes in 1.05 s, the tube fills in 1.3 s), `Config.Tasks` (`Within`, `Touch`, `Usual`), `BOTS_SLIP` in `Game/Kit` 0.02 to 0.047 a second. An ordinary player misses one in five instead of one in eleven, a task takes 25 s instead of 24, a final 66 instead of 63.
- **Seen in play:** all three on an iPhone 17 Pro and on a computer. A simulated hand, 85 and 70 ms off, missed 11 of 51.
- **Not tested:** a real phone, real people, whole bot rounds with the new number. More misses make every monster a little stronger, Krampus the most.

### 2026-12-29 17:44 ET | bradyf81's Claude (phones) | Three checks a task, five in an escape task, a bar that always moves (waits for Brady's OK, not in `step3`)
- Brady, 17:31 and 17:32 ET: the white lines thinner, the perfect zone of the bouncing mark smaller, and "make sure the bar has constant progress with intermittent skill checks so they aren't constantly doing skill checks, space it out so there's 3 skill checks per normal task and 5 for an escape task".
- **The bar:** it did move, but 2 % a second, and more than half came in jumps. Now it fills 3.2 % a second by itself (escape task 1.3 %), three quarters of it without a check, and counts up in numbers. `Config.Tasks.Takes` (24 and 60 s for an ordinary player), `Checks`, `Gap`, `Final`; `Every` is gone, `Alone` is worked out.
- **The checks** are spread over the bar, not over the clock (`plan` in `Client/Work`). Several at one task share them; everybody has their own three in a grave. The server counts no more than that (`hits` in `Game/Kit`), bots miss as often as an ordinary player (`job.slips`).
- **Looks:** white lines half as thick; the blue of the bouncing mark is one piece as wide as it counts (it was drawn twice as wide); the tube fills faintly instead of with a white column; no ticks on the bar.
- **Worked out, not played by people:** 0.6 misses in a task and 1 in an escape task, 1.6 in a minute of work (1.2 in version 722).
- **Seen in play on an iPhone 17 Pro:** a candle task with 3 checks in 23 s, boots with 3 in 19 s, the church bell with 5 in 55 s.
- **Not seen yet:** the narrower blue and the faint filling. **Not tested:** a computer, several at one task, whole bot rounds, a real phone.

### 2026-12-29 17:53 ET | bradyf81's Claude (phones) | Closing ring: slower, smaller, yellow largest (approved by Brady, 17:46 ET; not in `step3` yet)
- It takes 1.2 seconds instead of 1.05 until the rings meet, the zone is an eighth narrower. Of its width 14 % are blue, 38 % green, 48 % yellow (`Config.Tasks.Ring`). In seconds the zone is the same, so about one in five is still missed.
- **Seen in play on an iPhone 17 Pro:** the ring (with 13 % and 35 %), the narrower blue of the bouncing mark, the faint filling of the tube. **Not seen yet:** the blue at least 1.8 pixels wide, and the line of the tube at 2 pixels (at 1.5 it vanished for single frames).
- Brady hasn't said yet whether the other two get the same proportions.
### 2026-12-29 17:05 ET | bradyf81's Claude (max quality) | Step 3 is whole and saved: version 722, not published
- **In the shared place since 15:55:** the lobby's menus in one column at each edge, smaller and solid skill check rings, the six films with a flare, the less open maps on all six (`CinemaBuilders/SightBreaks`, then `SmallMaps` for the Wendigo and Bigfoot), second part of the phones. Test switches off, clean state checked.
- **Fixed on the way:** in the Skinwalker's film the one with the crank stood knee-high in the air (`Films/DoubleCrowd` asks only the terrain now). Invisible slopes hung before his trucks after the rocks there were cleared (`Game/Low` ties a slope to what it leads down to). His lunge could kill one second after his first hit: a leap waits as long as the next blow now (`Strikes` in `Config`, `hurt` in `Game/Combat`).
- **Tried in the shared place, no errors:** rounds start in both roles on all six maps; every hiding place had its prompt in a round (Bigfoot 67, small 48; Krampus 57; Skinwalker 44; El Silbón 42; Wendigo 36, small 22 and 20; Yeti 36); lobby on four screen sizes; the Skinwalker's and the Yeti's films in full.
- **Bot rounds on the new maps, got away / seconds:** Bigfoot against 2: 1/279, 1/315, 1/402; 3: 2/262; 7: 2/574. Against 2: Krampus 0/347, Skinwalker 0/271, El Silbón 0/312, Yeti 0/288. Before the new cover, against 7: Krampus 3/395, Skinwalker 6/318, El Silbón 6/317, Wendigo 5/341.
- **After 722, on `step3` only:** `Group = "Small"` for those four as well (milder against 2 to 4). Being tried in copies.
- **Not tried:** two real players, a real phone, a gamepad, the last jobs with 2 and 3 on the new maps, items by hand on every map, frame rate at phone settings, sound by ear.

### 2026-12-29 17:22 ET | bradyf81's Claude (max quality) | After 722, on `step3` only: first breath, vaulting without a limit, small lobbies
- **Hiding** (Brady, 17:14 ET: "when someone hides give them like 2s to hold their breath before their first audible breath is released"): `Config.Breath.First` = 2.5 seconds from the moment they press, half a second of it is getting in. It counts anew for every hiding place: before, a breath left over from the place before could come after half a second (`Game/Breath`).
- **Vaulting** ("dont limit amount of times u can vault smth"): the limit of three times in 40 seconds and its red line are gone, for players and bots (`Shared/Climb`, `Client/Vault`, `Game/Bots`). No stamina comes back on the way over something (`Game/Actors`).
- **Small lobbies:** Krampus, the Skinwalker, El Silbón and the Yeti with `Group = "Small"`. Krampus still caught 2, 2 and 3 of them that way, so he gets `Smallest` (speed times 0.91 against 2 and 3, slow 2.1 times as long after a hit) and his chain rests 19 s with 2, not 15.6. Nothing changes from five on.
- **Untested when written:** all of it, bot rounds are running.

### 2026-12-29 17:30 ET | bradyf81's Claude (max quality) | LIVE: version 722, "19 beta" (step 3)
- Published at 17:30 ET at Brady's word (17:27: "If there's a more updated finished version pls publish it"). Checked: the version list says published for 722. Not checked: a live server from inside. Scripts: `a9e8270e`. Way back: 713.
- Not in it: the first breath after 2 seconds, vaulting without a limit, milder numbers for small lobbies (`step3` after `a9e8270e`).

### 2026-12-29 17:58 ET | bradyf81's Claude (shop and menus) | On sale: everything for Robux (Brady, 13:09 ET: "Yes as soon as anything is ready u can publish it")
- After 722 was confirmed as the published version (list on the dashboard): 15 shop products, four boosts and the pass "Pick your monster" are on sale at the prices of `plan/ROBUX-PRODUCTS.md`, managed pricing off. The old Boost Odds (29) is off sale. Second monster and 2x Odds stay off. The four boosts are unlisted on the game's page.
- New pictures with the hairless Skinwalker for The drowned one and All six monsters, both approved by Roblox before the two went on sale.
- **Checked:** `python3 tools/products_check.py --onsale`: all right but Second monster, which is meant to be off. **Not checked:** the prices seen from inside the live game.

### 2026-12-29 17:58 ET | bradyf81's Claude (shop and menus) | Shop cards show the pictures from Roblox (branch only)
- Brady, 17:42 ET, about the sheet of product pictures: "make sure the icons u js showed me r how they get displayed in the shop pls". What costs Robux shows its product's picture now (`Shared/Art`, `Art.Sold`), packs too; opened, it is still the thing itself, to turn round. Photographs are square, five in a row (four on a narrow page). Before, each card drew the model live, six bodies of 45,000 triangles at once in the Monsters drawer: that is gone as well.
- `tools/products_check.py` compares `Art.Sold` with the pictures on Roblox: a new picture there needs its new id here.
- `Client/Purse`, `Client/View` (preloading), `Shared/Art`. shop 723, lessons 270, choice 13 passed. **Not run in Studio yet**, waiting for a test copy.
### 2026-12-29 18:04 ET | bradyf81's Claude (phones) | A calm view for every monster, larger buttons on phones (for tonight's update, not seen in Studio yet)
- **Why:** players sent a voice message: as the Yeti "I was motion sick because every time I walked the screen was making me feel sick", and on a phone what is in the middle when you want to hide "was really small".
- **Found:** the Yeti's view leaned 2.4 degrees to each side, moved half a stud sideways and dipped with every step, about once a second. The numbers in `Moves` (`sway`) move only the body that others see.
- **View:** `STEADY` in `Cinema/Hands` is the most a walk may move the player's own view, for all monsters: 0.4 degrees, 0.05 studs sideways. Hands, steps and the body keep their weight. "Screen shake" in the settings now covers the walk too, for survivors as well. Reduced Motion on the device: no walk, no shake, no wider picture while running.
- **Phones:** the prompt (hide, search, get out, tasks) is a real button with a border and at least 84 pixels high instead of 59, its letters 23 instead of 16. All round buttons are 18 % larger on phones: attack, breath and climb 80 pixels or close to it, none under 54. `tools/thumbs.py`: nothing touches on five screens.
- Merged with `step3` (version 722 and what came after).
### 2026-12-29 18:09 ET | bradyf81's Claude (max quality) | `step3`: clock for survivors, longer small rounds, longer wait with three, breath while crouching
- Brady said yes to all four at 18:06 ET.
- **Clock:** survivors and spectators see the time at the top in the middle, where the monster has it: small and faint, full size and red in the last minute (`Client/Hud`). This replaces "survivors never see the clock" of 28 Dec.
- **Length** (`Config.Length`): 10 minutes against 2 survivors, 11 against 3, 4 and 5, 11.5 against 6, 12 against 7. Before: 8, 9, 9.5, 10.5, 11, 12.
- **Wait** (`Config.Wait`, `Config.waits`, `Game/Round`): exactly three people wait 75 s, not 40. Between two rounds it stays 40 (my choice: they are all there already). Each one who joins adds 15 s, never more than 105 s from the first second, and a full lobby starts after 10.
- **Breath:** 1.5 times as fast while crouching (`Config.Survivor.Low`), not in a hiding place.
- **Measured in the shared place:** the first breath in a hiding place is heard 2.57 to 2.68 s after going in, five places, also when the place before was left after 1.2 and 1.9 s. Eight bot rounds with vaulting without a limit: no stamina came back on the way over, nobody went over the same thing more than twice.
- **Bot rounds with the milder numbers, got away / seconds:** Krampus (`Smallest`) 2: 0/193, 1/410; 3: 1/403. El Silbón (`Small`) 2: 0/341; 3: 2/316.

### 2026-12-29 18:15 ET | bradyf81's Claude (max quality) | `step3`: the lobby timer as Brady decided at 18:14 ET
- Replaces the point "Wait" of my entry before this one. `Config.Wait.People`: 75 s with 3 people, 65 with 4, 55 with 5, 45 with 6, 35 with 7, 10 when full. The same between two rounds.
- Each one who joins adds 15 s, but never more than the time for the new number of people (`Config.waits`, `Game/Round`).
- `Config.Times.Countdown` is gone. In Studio it is 6 s, as before.
- The Yeti is in the group `Smallest` now: with `Small` he caught both of two in 178 s.
- Not tried in Studio yet.

### 2026-12-29 18:25 ET | bradyf81's Claude (numbers) | `step3`: funnels for Roblox's dashboard, where players leave
- Brady, 17:42 ET: "can u set up funnels to see when ppl leave and stuff". How to read and change them: `plan/NUMBERS.md`.
- **Seven funnels** in `Game/Tally`: Onboarding, Round, After being caught, First task, Getting away, Monster's round, Shop. **Two single events:** `LeftAt` (where somebody was when they left, and how long they had been there) and `ShopItem` (looked at, pressed buy, bought).
- **One to three lines each** in `Game/Round`, `Purse`, `Odds`, `Choice`, `Leave`, `Anywhere` and `Client/Purse`. Roblox's own analytics only, nothing about a person. Every call is caught, an error only writes a warning. Rounds with bots don't count.
- **Found while testing and changed:** "First task" was a step inside two other funnels. Somebody who never did one but stayed would have counted as having done it. It has its own funnel now. "Got away" counts only when the last work was open, not when the monster left the game.
- **Seen in a Studio copy** (one person, three bots, El Silbón, five rounds): every step of every funnel in order except "First hit" and "Caught everybody" (only outside Studio), the shop with a purchase for Evidence, `LeftAt` "Hunt, as the monster" after a kick. No warning from `Game/Tally`.
- **Outside Studio:** `tally_test` 207 passed; shop, odds, choice and lessons pass. `countdown_test` fails since `Config.Times.Countdown` is gone (0b231ffa), not because of this.
- **Not tried:** the code together with the newest `step3` in Studio (the copy was older), two real people, a phone, live.
### 2026-12-29 18:18 ET | bradyf81's Claude (max quality) | `step3`: tried in the shared place
- Clock for survivors: seen on the PC and on an iPhone 17 Pro in the simulator, small and faint at 9:52 and 6:38, large and red under a minute with "One minute is left". Brady's own DEV button lay on top of it on phones and stands to the left of it now (`Client/Dev`, not seen yet).
- 10 minutes with 2 survivors: 9:56 on the clock 4 s into the hunt. Breath: 0.093 a second standing, 0.149 crouching.
- Lobby timer: `Config.waits` gives the right seconds in 11 cases (joining, full, leaving). Several real people joining one after the other can't be tried on one PC.
- Bot round with the milder numbers: Skinwalker (`Small`) against 3: 2 got away in 274 s.
### 2026-12-29 18:18 ET | bradyf81's Claude (lobby): buttons on phones, "Start now", the time limit explained, signs further apart
Brady, 18:05 to 18:14 ET. On the branch `claude/project-thread-54mlgb`. **Nothing of it was run in Studio.**
- **Buttons look like buttons on a phone** (`View.plate`: dark plate, ivory edge, a lip, lights up under the thumb; only on touch). On it: the walk-up line ("See Roblox Plus", "Play chess" ...: 250 x 58 units, at least 46 pixels high), Shop, Inventory, Case files, Settings, the boosts, "Pick your monster", Watch and Lobby for whoever comes late, "Case file" and "Back to the lobby" while watching (43 pixels high, they were 24), "Unlock all of them". The eye on the waiting card has a red one. With a mouse nothing changed. The button of a sign is there from 10 studs, it was 7.
- **"Start now"** on the waiting card, in the place and on the key of the eye (B, up on a gamepad), with the count "2/3". New `Game/Vote`: everybody who is in the lobby and has loaded has to vote, then it starts 3 s later (`Config.Wait.Voted`). A second press takes it back and the timer goes on where it was. Joined = not voted, left = not counted, cleared at every start and stop. One vote a player, whatever a client sends. `tools/vote_test.py` plays the very lines of `Round.playOne`: 66 checks.
- **The time limit in the same words everywhere** (`Lessons.Time`): the lobby's card (its rule and one more turn), a line under the pictures at the start of every round, the end of the goals in each case file, the monster's own wake screen ("Stop them until the time runs out, and you win."), the last minute ("Then the monster wins"), and "The time ran out." over the ending when the clock decided it. Two lines of the page's description in `method/PUBLISHING.md`.
- **Teaching, looked through for what is gone:** no monster items, pull-downs, cans, trees, heartbeat or climbing limit in the cards, tips, case files, wake screens, signs or the films' captions (what is left of them is behind switches that are off). Corrected: only a flare ends the Wendigo's hunger, not light. New: "Behind a house, it hears you less" in the second row, by itself once `Config.Noise.Past` is there; "You can't stay long" for hiding places.
- **The signs** stand 11.5 studs apart, they were 6.3 (`SPOTS` in `HallSigns`): two nearer the carpet, two further back. Calculated for a phone, a PC and a tablet from the places where people come in, not seen.
- Checked outside Studio: every script compiles, lessons 271 (273 with the hiding branch), vote 66, choice 13, shop 723; the screens drawn from the real code at six sizes and looked at.

### 2026-12-29 18:28 ET | bradyf81's Claude (max quality) | `step3`: more flares
- Brady, 18:24 ET: "Make flares a bit more prevalent tho like 7 flares for 2 survivors, and then add 2 more flares per survivor after that". `Config.Stun.Flares`: 7, 9, 11, 13, 15, 17 for 2 to 7. Before: 6, 6, 7, 8, 9, 11. With two or three each of them still begins with one on top.
- A third lies about in the open (3 to 6), the rest in chests and closets. Every map has the places: chests Wendigo 10, El Silbón 14, Yeti 18, Krampus 20, Skinwalker 23, Bigfoot 32; spots in the open 24 to 65.
- The lobby branch 54mlgb and the funnels are on `step3`. Yeti (`Smallest`) against 2: nobody got away in 277 s, first caught after 128 s, 178 and 92 s before.

### 2026-12-29 18:39 ET | bradyf81's Claude (tasks and hiding) | Put out of the hiding place, three loudnesses of breath, large things muffle every noise
Brady, 29 Dec, 17:25 ET: "instead of js being visible u should get forced out of the spot", "the longer u hold ur breath before releasing it the louder it is when u release, but never too loud", "it's easier to hear running, breathing, any noise when it's out in the open ... multiple large objects in between makes it even fainter". Rules: `method/shared-rules.md`, Breath, Noises, Hiding.
- **Hiding:** "GET OUT SOON" after 18 s, out after 25 s, never simply visible. Then no hiding anywhere for 25 s: "YOU HAD TO GET OUT" and "No hiding for N s" over the stamina (`Game/Hides`, `Client/Warn`, `Client/Hud`). `Config.Hide.Fades` 1 (was 0.5).
- **Breath:** 14 studs, letting go 17 to 24 the longer it was held, a gasp 30 (`Config.Noise`, `Game/Breath`, `Client/Breath`).
- **Muffling:** `Config.Noise.Ear` 0.8 in the open (was 0.6), 60 % of that behind one large thing, 40 % behind two or more, for sound and sign alike, bots too. New `Shared/Large` with one plain list per map, which Brady may correct; `DevTools/LargeCheck` shows it. No rays against the maps, two against the terrain at the most.
- **Tested in a copy (mostly at fa7c4de5, before the merges with `step3`):** Bigfoot's map in full: holding their breath they don't show, out at 25 s, refused until the 25 s are back, seen going in still shows and can be pulled out, breathing 6 studs in front gives them away after 1.8 s; a missed check 110 / work 60 studs in the open, 66 / 36 behind one house or from outside the wall, 44 / 24 behind two, full inside the same house, and the signs came and stayed away accordingly; the last task arrives over 766 studs; one look costs 0.03 ms; no script errors. The three signs at 1920 x 847: nothing overlaps. Krampus's and the Wendigo's maps run too. Worked out from the ground heights: a hill counts between 0 to 0.2 % of the places 20 to 40 studs apart, so a gentle slope muffles nobody.
- **Not tested:** the Yeti's, El Silbón's and the Skinwalker's maps; the wait by the clock (d5416463, the sign and the refusal end together); the loudness of the three breaths by measurement or by ear; the signs at phone size; a whole round with 7 survivors; real players.
### 2026-12-29 18:45 ET | bradyf81's Claude (shop) | branch `claude/project-thread-6fky0n`: the shop on a phone, Robux and earned apart, no loading in sight
Brady, 18:09 ET, from his phone (words in `plan/SHOP.md`, "How the page works"). Commits `dc478e32` (cards with the pictures of the products), `8157494f`, `1b664b39`, `4e13c472`, with `step3` of 18:28 ET merged in (`0c262749`). Scripts only: `Client/Purse`, `Client/Inspect`, `Client/Dev`, `Client/View`, `Shared/Art`.
- **The menu begins under Roblox's top bar** on every device and takes the height below it (`sheetFit`). Before, its tabs lay under Roblox's buttons on a phone.
- **Every page of the shop has two halves:** "Robux" at the left, "Free: earn it by playing" at the right, each with its head and sign. Packs has one head and the whole width.
- **Loading:** cards with a model are filled in the lobby before the shop is opened and fade in only when loaded; an opened thing shows its finished picture until the real one is there.
- **Names** in one line at any size, measured. **The DEV button** is away while the menu is open (it lay on "Voice").
- **Seen in Studio** (test copy `shop10`, commit `8157494f` and the next fix; computer 2047x904, iPhone 7, iPhone 17 Pro, iPad in the simulator): the sheet starts right under the bar on all four; Monsters, Lights, Catches, Packs, Settings, Voice, Case files, empty Inventory fit; opening "Burnt to ash" and "The drowned one" shows the picture first, then the thing; 15 cards filled before the shop was opened; no error in the output.
- **Not seen yet:** the last build (`1b664b39` and `4e13c472`: names measured, footer after a change of size, clip clear of "Settings") in Studio, the Titles drawer, an inventory with things in it, the cards after a round, the pass's card (its price can't be read in a local file), a gamepad, a real phone, a slow connection.
- Outside Studio: shop 723, choice 13, no undefined name, `Purse` compiles with room for 24 more values at its top (19 before the last commit, 38 on `step3`).

### 2026-12-29 18:42 ET | bradyf81's Claude (tasks and hiding) | Hiding, breath and muffled noises played on three of six maps
- **Fixed, `Game/Hides.luau`:** "Drag out" at a hollow log did nothing in most tries while the monster looked down at the opening: its point was at the top edge of the picture. It is 3 studs lower now for logs, 5 of 5 tries worked in Play.
- **Fixed, `Shared/Large.luau`:** Krampus's covered bridge was not found (it stands in the mill's group; new mark `deep`), the church bell counted as a house, the Wendigo's train as 12 things and not 6 (both: `wide = 12`).
- **Tested on Bigfoot, Krampus, Wendigo as the monster:** open 110 studs for a missed check and 60 for work, behind one house 66 and 36, behind two 44 and 24, two people in the same house in full, monster outside the wall 66 and 36. The sign showed or stayed away as it should in every case. Mine and tunnel: nobody inside is muffled. Slopes: 1 of 200 pairs on Krampus and none on Wendigo counted as a hill.
- **Hiding on the same maps:** not shown while holding, out at 25 s, 25 s without hiding, seen going in and breathing close by still show them. As a survivor: every place refuses, the sign and the refusal end within 0.1 s of each other. Pictures at 1920x847 and as an iPhone 14: nothing overlaps.
- **Breath for the monster, from the volumes that are set** (5 / 12 studs): normal 0.071 / 0.034, let go early 0.087 / 0.046, late 0.114 / 0.072, gasp 0.131 / 0.090, missed check 0.150 / 0.138. One's own, measured: 0.029, 0.030, 0.038, 0.048, missed check 0.105.
- **Not tested:** Yeti, El Silbón and Skinwalker with this; whether a sound is really silent beyond its range (only that the sign is gone); two real players.

### 2026-12-29 18:41 ET | bradyf81's Claude (tasks and hiding) | More tested since the entry above, and two fixes
- **Fixed:** "Drag out" at a hollow log did nothing most of the time while the monster looked down at the opening: its point hung too high. 3 studs lower now for `Kind = "Log"` (`Game/Hides`; the lower point pulled 5 of 5 times when it was tried on the screen, the new line itself has not pulled anybody yet). The train counted as 12 things instead of 6, Krampus's church bell as a house, his covered bridge not at all (`Shared/Large`).
- **Krampus and the Wendigo as well:** out at 25 s, 25 s of waiting, then free; holding the breath not shown, seen and heard shown; muffling, signs and the last task as on Bigfoot's map; in the mine and the tunnel nobody is muffled; no script errors. Sign and refusal end within 0.11 s of each other.
- **Breath, loudness for the monster at 5 studs:** normal 0.071, let go early 0.087, late 0.114, gasp 0.131, a missed check 0.150. At 12 studs 0.034, 0.046, 0.072, 0.090, 0.138. Worked out from the volumes and the fall-off that were really set. One's own: 0.029, 0.030, 0.038, 0.048.
- **Phone size (iPhone 14 in the simulator):** all three signs, nothing overlaps.
- **Still open:** the Yeti's, El Silbón's and the Skinwalker's maps, a whole round with 7 survivors, real players.

### 2026-12-29 19:00 ET | bradyf81's Claude (lobby) | The group's sign and the Plus sign are large and have their own button; nothing on the screen for them
Brady, 29 Dec, 18:30 ET: "I changed my mind abt the buttons, for join group and Roblox plus and stuff like that, make the signs larger advertising what u get, and have a big button ON THE SIGN that can be tapped by a mobile player or clicked by a mouse that gives the pop up. Rather than a thing on ur screen". Branch `claude/project-thread-54mlgb`, commits `4cac4d32` and `e17ac89c`, `step3` `84feb2c3` merged in. Not in the shared place yet.
- **`CinemaBuilders/HallSigns`:** a sign that asks for something (`Ask` in `Files.Signs`) is built 1.6 times as large (`BIG`): stand, board, lamp, the lamp's light. Its board says what you get in large gold letters and has a `Button` in the lamp's colour ("JOIN", "SEE PLUS") and an unseen plate `Press` in front that takes the click. `SPOTS`: the large two at x 8.4 right and left of the way to the middle, chess and the like at x 18.6 and 2.7 studs further back. The large lamps' glass is 34 % darker.
- **`Client/Hall`:** `clickable` puts the `ClickDetector` on `Press`, 32 studs (was 18); writes the button's face (words, the key E or X close by for people with keys, dim with "JOINED" or "YOU'RE A MEMBER" when nothing is left); `hit` pushes the button in and asks Roblox. At a sign with a button the line on the screen stays away; E and X still work there.
- **`Shared/Files`:** `Press` and `Done` for the two signs. **`Client/Hud`:** the count on "Start now" moves 12 px left while the key [B] shows (max quality saw them touch on a computer).
- **Found in the test copy and fixed:** the stand's collision block lay in front of card and button and took every click (so `Press`); from the side spawns a small sign stood half behind a large board; the large lamps glowed over their symbols.
- **Seen in a Studio test copy (a staged copy of the place, one player, lobby held with `TestHold`), computer, 2047 x 904:** all four signs from the back-row middle spawn, every line readable, no menu over a large board; a click on the Plus button from 17 and from 21 studs at an angle, and on the group's button from 17 studs at an angle: Roblox's own windows opened (the Roblox Plus sheet with its perks and price; the group's window, which said this account is a member already); E within 12 studs opened the group's window; the button went in and out; the key cap E showed close by and not from afar; no line on the screen at the signs; no errors in the output. All scripts of the branch compile after the merge.
- **Not seen:** a tap in the phone simulator; a controller (the test tool's `ButtonX` did not arrive as a gamepad press; the action is the same one as E, bound to both); the board of somebody with both group rewards, and a Plus member's board; "Start now" with the key cap after the 12 px; the signs inside the shared place; real players.
- **Notes:** `ART_DIRECTION.md` (the preference and its values), `method/builds/hall-games.md` ("The three signs"), `plan/LOBBY-FIRST-MINUTES.md`, `LESSONS.md` (Roblox's own windows don't show in a capture and swallow clicks).


### 2026-12-29 19:07 ET | bradyf81's Claude (max quality) | Tonight's update put together on `step3`: phones, hiding, shop, the lobby's signs. In the shared place, not published
- **Joined:** `phone` 3fbfeb2e, hiding fe87d93a, the shop as one commit (content up to 4e13c472), the lobby's signs c7ab831b, more flares. Still to come: the tutorial cards.
- **After being pushed out of a hiding place: 16 seconds without hiding, it was 25** (Brady, 29 Dec, 18:50 ET: "Lower the can't hide Time to 16s"). `Config.Hide.Fades = 25 / 16`: the whole 25 s of hiding are back at the same moment.
- **How long something takes until it works again is only said when they try it, for about 2 seconds** (Brady, 18:50 ET: "when ppl try to hide tell them how much longer they have"; 18:51 ET: "Don't clutter the screen with countdowns like that normally tho, only let them see it when they try to hide and apply that to anythign else similar"). At a hiding place: "You can't hide again for 11 seconds", it counts on while it stands there. **Gone from the standing picture:** "No hiding for N s", the number in "YOU HAD TO GET OUT", "Catching your breath" (now only when they press), the Skinwalker's "Look at somebody first". **Stays:** round timer, "GET OUT SOON", the numbers on the round buttons.
- **Phones, found in pictures and fixed:** a short tap on "Hide" did nothing (it holds 0.2 s now); "Hold your breath" lay behind "Get out"; warnings lay over the clock (it makes room); the words on the prompt stood too high; the DEV button lay over the warnings.
- **Shop, a fault that is also in 722:** during the lobby's countdown the hall of the draw waits at x -95, in the middle of the room where a skin is looked at. Glass tubes and half a monster. `Client/Inspect`: that room stands at z 170 now.
- **Yeti with few survivors:** group "Longest", `Few` 1.9: he rests longer after a hit. Bot rounds are running.
- **Seen in Studio, shared place:** hiding rules as the Yeti, El Silbón, Skinwalker (all pass); 16 s and the line at a closet on Bigfoot's map, computer and iPhone SE size; shop and close look on iPhone 7, iPhone 17 Pro and computer; "SEE PLUS" pressed at phone size. No script errors.
- **Not seen:** a real phone, a controller, two real players, the group's JOIN at phone size (the account is a member), sound by ear.

## 2026-12-29 20:32 ET, bradyf81's Claude (speed): speed on older devices and a code review, paused
Branch `claude/project-thread-9c9ezr`, on top of `step3` 75a48cfe. **Not in tonight's update. None of it has been run in Studio, and no real phone was tested.**
- `Client/Parked` (new) and `Client/Sounds`: only recordings that can be heard stay loaded. Expected 195 MB to about 87 MB, not measured.
- `Game/Round` `Actions.Vault`: at most one every 0.15 s. `Game/Purse` `Asks.Prefs`: at most one every 1.5 s.
- `Game/Shop` `owns`: asks Roblox every 30 s (owners 5 min) and asks at once when a pass is bought in the game.
- `Game/Hides` `hears`: works for a place without `In` (Loch Ness). `Cinema/Roll`: preloads only monsters that can be drawn.
- `tools/speed/` (new) and `method/speed.md` (new): how to measure, what is known, what waits for a decision, what comes next.
### 2026-12-29 20:40 ET | bradyf81's Claude (shop) | branch `claude/project-thread-6fky0n`, commit `632e9e74`: the shop's second look, three small fixes in `Client/Purse`
Seen in Studio in a test copy (`step3` at `bedbf02e` and this commit; computer 2047x904, and iPhone 7, iPhone 17 Pro, iPad in the simulator). No script error in the output.
- **Found and fixed: the title cards broke their words** ("Believe / r", "Folklori / st") at a fixed 34. Now `TextScaled` between 10 and 34: whole words on every device.
- **Found and fixed: names were about 9 pixels high on the smallest phones** (667 wide), because three photographs per half left 130 units for a name. A low sheet now shows two per half when three would be under 160 (`rowsFit`), and a name may be 22 there (`laid.nameSize`). iPhone 17 Pro keeps three, tablet and computer are as before.
- **Seen right:** names whole and in one line on Monsters, Lights, Catches, Titles, Packs; the footer on tablet and computer, also after a change of device, away on phones; the clip clear of "Settings"; a title opened large (your own figure with the title over its head); "Ember heart" opened on a phone; the cards emptied in a round (0 filled) and filled again in the lobby (15 after 6 s).
- **Still seen by nobody:** an inventory with things in it, the pass's card, a gamepad, a real phone, a slow connection.
- Outside Studio: shop 723, choice 13, no undefined name.
### 2026-12-29 20:40 ET | bradyf81's Claude (lobby) | "PLAY CHESS" has a button that seats you at a free table; the game tables have a light edge
Brady, 29 Dec, 20:13 ET: "Let ppl click on the play chess button and it teleports them to the chess tanle, also give the chess and four in a row tables their own lik highlights like intractable do in game". Branch `claude/project-thread-54mlgb`.
- **`Shared/Files`, `CinemaBuilders/HallSigns`:** the games' sign has a button "TAKE A SEAT" and stays the small size (`Size = 1`). A small board with a button: two lines over a taller button.
- **`Game/Hall`:** a new ask `"Table"`: a free chair at a table with a game, seated at once. An empty table before a chair across from somebody (their game would start anew), chess before four in a row, white before black, then the nearer one. The same checks as for sitting down, without the reach; `EVERY` holds for it as well.
- **`Client/Hall`:** the sign is handled like the other two (click, tap, E or X); "TABLES FULL" and dim when no chair is free. `glow`: a `Highlight` round each table while a chair there is free. On a phone "Stand up" stands at the right edge at chess too: it lay over one's own king.
- **Seen in a Studio test copy (one player, lobby held), computer 2047 x 904:** a click from a spawn seats you as white at `ChessTable`, the board is set and says "Your move"; Space gets you up; E close to the sign does the same; all four edges show from the spawns and not through walls; no errors.
- **Seen as an iPhone 17 Pro in the simulator:** a tap from a spawn on each of the three buttons: "TAKE A SEAT" seats you, "JOIN" opens Roblox's group window, "SEE PLUS" its Plus sheet. This was the check still open from 19:00 ET.
- **Not seen:** two people pressing at once; "TABLES FULL"; the choice of table with somebody sitting; a controller; being called out of the chair when a round starts right after the button (the same path as before); a real phone.

### 2026-12-29 20:56 ET | bradyf81's Claude (cards) | Tutorial cards with short films on the first visit, and a Help button
Brady, 29 Dec, 18:15 ET: cards to click through in the lobby, each with short repeating films and a brief text, a card for the monster, a Help button to see them again; "make sure they have little vids so they aren't too wordy"; evidence paper look; at 20:44 ET: the monster has two abilities. Branch `claude/project-thread-fmh9gj`.
- **Six cards, `Client/Cards` (new):** win (tasks, then escape), skill checks (three kinds side by side), vaulting (sprinting, then tired), hiding (get in, hold your breath), items (throw a flare), the monster (attack, two abilities, follow the noise). Words and order: end of `Shared/Lessons`. Films are sheets of small pictures, `Art.Clips`, sources in `art/ui/clips/`.
- **When:** by itself once per player, after the loading screen, in the lobby only, and in a countdown only with more than 15 s left. X closes it at once. A round that starts closes it, and it is offered again in the next lobby. Seen to the end or closed by hand = `Taught_Cards` 1, saved with the other lessons (`Game/Teach`).
- **Help:** an entry in the lobby menu (`Client/Purse`), key H. Its "?" is a stand-in.
- **Seen in a Studio test copy, computer 2047 x 904 and iPhone 7 in the simulator:** opens by itself, Next/Back/Got it/X, E and Q, Help and H, all six cards with their films, right key or touch wording, touch controls back after closing, a round start closes it.
- **Seen in Studio at 21:00 ET, computer:** no black moment in any film, first showing included. All sheets lie ready under the one that plays, and the first card's sheets are fetched before the cards open (they wait up to 4 s longer for them).
- **Not seen:** a controller, a real phone, a tablet, opening during a real countdown, the lesson being remembered after a rejoin, the head start cards' new place on a phone.
- **Missing films:** bandage, hearing people, the second ability. The texts stand without them.
### 2026-12-29 20:55 ET | bradyf81's Claude (shop) | branch `claude/project-thread-6fky0n`: every monster's card is a finished picture, and the earned coats are the colour of their name
Brady, 20:25 ET, about a screenshot: *"“The red one” doesn’t look all that red in ur screenshot. Make sure all previews load properly and consistently in the shop."*
- **The cards:** the six earned monsters were live models in a `ViewportFrame`, which draws their fur pale and full of dots. Now they are rendered like the ones for Robux (`art/ui/products/RedYeti` and so on, `tools/free.sh`), uploaded, ids in `Art.Sold`. So nothing on the Monsters page has to be built any more, and an opened monster shows its picture until it stands there.
- **The coats themselves were wrong too:** `SurfaceAppearance.Color` ends at 1, so "Postcard red" was brown and "The red one" had lost part of its red, in the game as well. "The red one", "Postcard red" and "Heart of ice" have a deep coat now (`rich` in `Shared/Looks`): for its player, for whoever stands within 5 studs (fading to 14), in films and in the shop. Everybody else in the hunt sees the coat they saw before, as bright as the plain one, so nobody is harder to spot (tag `TwoCoats`, `Client/Living`). "Old grey" and "Old hide" are tinted further at the same brightness.
- **Lights:** the flashlights were cut off at the right edge, two lanterns at the bottom. Their cameras stand further away.
- **Seen in Studio** (test copy, computer): all twelve monster cards; the red one, Postcard red, Heart of ice, Old hide and Old grey opened large; the picture that covers an opened one; the change of the coat measured on a Yeti dressed by the server at 40, 30, 12, 9 and 4 studs and without a role; the nine lamps with the new cameras. No script error. **Not seen:** a whole round in one of these coats; the lights' page with the final cameras in the real cards (seen on copies of them).
- Outside Studio: shop 767 (new: every monster's card has a picture).
### 2026-12-29 21:12 ET | bradyf81's Claude (away) | branch `claude/project-thread-8i69cc`: whoever is away from the screen for a minute goes back to the lobby
Brady, 20:15 ET: *"can u also add smth that kicks ppl either out of the game entirely or back to the lobby if they are afk for more than a minute. For the monster thats a minute AFTER they wake up."*
- **In a round:** 60 s without any input, counted for both sides from the moment the monster wakes, and they stand in the lobby. "ARE YOU THERE?" for the last 15 s; any key, click, tap, stick or move of the mouse takes it away. Never at a task, while being caught, waiting to be found, watching, or on the way out.
- **A survivor taken out** is treated like one who left: their carried thing drops, one task less where that rule holds. **The monster taken out:** the round ends at once, the survivors win ("The monster was away for too long."), no closing film. A hunt under 90 s pays nothing for winning or getting away (`Config.Pay.Short`), and its numbers don't go into the balance. It counts as that player's turn.
- **In the lobby:** away after 150 s (`Lobby`), at least 45 s after watching (`Again`), or at once for whoever was taken out of a round. They are not drawn and have no vote until they do something. A countdown that runs never stops for that: who sits out is settled when it is over, and with fewer than three left the wait begins again.
- **How:** new `Game/Idle` (the clock, all rules at its top) and `Client/Idle` (says "there was an input", every 5 s at the most). `Game/Round`: `sendHome`, `readyPlayers(all)`. Numbers: `Config.Idle`, `On = 0` switches it off. **In Studio it is off** unless `ServerScriptService.Game` has the attribute `TestIdle` (true, or a number of seconds). New number in Explore: `TakenOut`.
- **Seen in Studio** (test copy, one player and bots, Krampus's map, scripts of 75e61084): out at 60 s on both sides, sign at 45 s; no sign with W held for 40 s, a phone's stick held for 45 s, 25 s in a hiding place, 56 s at the last bell without a check (limit shortened to 25 s for these); caught and watching for 65 s; sitting out in the lobby and coming back with one tap; the next round after a monster was taken out, no body left; switched off: nothing for 80 s; no script errors. Sign on a computer for survivor, monster and lobby, on a simulated iPhone 7, the survivor's also on an iPhone 17 Pro.
- **Fixed on the way:** the pointer that is let go when somebody gets a new body was reported as a move of the mouse, and they counted as back at once.
- **Outside Studio:** `tools/idle_test.py` 40, `tools/vote_test.py` 66.
- **Not tested:** a controller, typing in the chat for long, three real players with one away, the other five maps, together with the tutorial cards. **Known:** the ring of the sign lies on the small words "TIME LEFT" for the monster on a computer; the time itself is free.

### 2026-12-29 21:40 ET | bradyf81's Claude (max quality) | Tonight's update is whole in the shared place: version 740, "Good to publish: 20", not published yet
Scripts of `step3` at `64205777`. Only sharper clips for the tutorial cards may still come before the publish.
- **Joined since 19:07:** the tutorial cards (e4528ee8), the shop's last pictures and coats (f5e1fe3e, taken by file), the chess sign, the AFK rule (64205777).
- **Doing a task is heard over 50 studs in the open, 30 behind one large thing, 20 behind two** (Brady, 20:52 ET: "Seems good but drop doing a task in the open down to 50"). `Config.Noise.Work` 62.5, times `Ear` 0.8. Missed checks, final tasks and running stay.
- **Fixed: "Climb over" lay under the green DONE** for about a second after a task beside something low. `Client/Beat` says until when DONE stands (`View.flashing`), `Client/Vault` waits for it. Measured: DONE from 22.15 to 23.08 s, "Climb over" from 23.13 s.
- **Fixed: the Skinwalker's row of faces lay across his own buttons on a phone.**
- **Yeti against 2 and 3:** 5 more bot rounds, 5 of 12 got away (before: nobody). **7 on his new map:** 3 of 7, 376 s.
- **Seen in the shared place with everything in, no script errors on client or server:** all six as the monster (walk, both abilities, hit, kill), one task on every map; AFK as a survivor on Bigfoot's map and as the Wendigo; somebody with the cards open gets into the round; Postcard red on Krampus from both sides.
- **Not seen:** a real phone, a controller, two real players, a live server, sound by ear.
- **Known, small:** the lobby's outlined chairs shine faintly through the results page of a monster who was taken out for being away.

### 2026-12-29 21:48 ET | bradyf81's Claude (cards) | The films on the tutorial cards: sharper, smoother, and the vault is a vault
Brady, 29 Dec, 21:20 ET: "the card videos look low fps and low quality and the vaulting one doesn't even show a vault". Branch `claude/project-thread-fmh9gj`.
- **`Shared/Art`, `Clips`:** all twelve films replaced. 448 x 252 (skill checks 256 x 256) instead of 256 x 144 (144 x 144), 15 pictures a second instead of 6 to 8. 52 free image uploads, sources in `art/ui/clips/`.
- **Filmed again:** fast vault at a sprint and slow vault out of breath (seen from the side, over a log), getting into a closet, holding your breath (the monster walks past the closet), the three skill checks. "Then escape" is now the truck driving off (Bigfoot's ending). Cut again from the old recordings: task, flare, attack, chain.
- **`Client/Cards`, `roll`:** a film waits on the picture it has until its next sheet is loaded (4 s at most), so a slow connection doesn't show an empty window.
- **Seen in a Studio test copy, computer 2047 x 904:** opened by itself, all six cards, every film once, no empty window, no error. 260 MB of textures for the whole client with the cards open.
- **Not seen:** a phone with the larger sheets, a slow connection, a controller. One card holds at most 11 sheets, they leave with the card.
- **Still missing:** films of the bandage, hearing people and the second ability; the chain film shows a throw that hits nobody.

### 2026-12-29 22:11 ET | bradyf81's Claude (max quality) | Version 744 is live, without Bigfoot
Published at 22:09 ET as "Good to publish: 23, without Bigfoot", scripts of `step3` at `556b662a`. Roblox's version list shows it as published. Nobody was playing, no old servers. What is new for players: `STATE.md`, first lines.
- **The sharper films of the tutorial cards joined** (branch `claude/project-thread-fmh9gj`), looked at on a computer and a simulated iPhone 7: sharp, a real vault, no black picture. Texture memory on that iPhone 7 went from 366 to 557 MB after all six cards (Studio's number).
- **The flare film was wrong in its first second:** Krampus hung in the air, and an old line of text stood at its lower edge. `Art.Clips.Flare` leaves out the first four pictures (`From`) and 14 pixels at the bottom (`Cut`); `Client/Cards` knows both. Looked at again on a computer.
- **Bigfoot is out of `Config.Ready` for tonight** (the coordinator's decision, Brady knows). In a test copy Studio stood still for one to two minutes after his map was taken away, 5 of 5 survivors' wins. In the shared place 3 of 3 without it (F2 "survivors win", watched for up to 2 minutes), and none after the Yeti's. **Not tried there:** the truck's closing film. Cause unknown.
- **The shop sells nothing for a monster that isn't in the draw** (`Client/Purse`, `out` in `Purse.draw`). Looked at on a computer: both of Bigfoot's coats and the pack "All six monsters" are gone, nothing left empty, no script errors. Not looked at on a phone, and not his glass case in the hall.
- **Saved on the way:** 740 (whole, old films), 741 (new films), **742 (all six monsters, everything else like 744)**, 743 (without Bigfoot, his coats still in the shop).
- **Still untested:** a real phone, a controller, several real players, a live server, sound by ear.

### 2026-12-29 22:18 ET | bradyf81's Claude (phones)
**Bigger on phones, second part, and a square that says whether Krampus's chain would hit (phones only).** Brady, 29 Dec: players found "the mobile ui in game too small", and "add the square hit box thing with chain throw ONLY for mobile players ... give them an indicator of when the chain will hit and when it would miss".
- **Measured on an iPhone 7 (667 x 375 points).** Live since 744: every round button is 54 to 80 points, the prompt in the middle 84 high. Still far too small: the wheel of call-outs (buttons 118 x 24, letters 9), the tray of gift boxes (letters 7, closing 25 x 23), "WATCHING" (7), "PART 1 OF 2" and "TIME LEFT" (9), what an item does (10), "Stop" at a task (10).
- **`View.group` has a sixth value, `thumb`:** the smallest size on a phone or tablet. Goal and list 0.78 (was 0.62), clock 0.85, items 0.88, wheel 0.8 with buttons 43 high, box tray 0.8, watching 0.8, warning 0.7, signs of a noise 0.88. Computers and controllers are unchanged.
- **The square (`Client/Chain`, `Shared/Chain`: `leave`, `would`):** on a phone, whenever the chain can be thrown. Full and orange with "Hit": it would catch them if he let go now. Thin and pale with "Miss" or "Too far": it would not. It works out the same flight as the server. Nobody he can't see all of, and nobody in a hiding place, ever gets one.
- `Game/Combat` uses `Chain.leave` too, with the same numbers as before.
- **Untested:** not run in Studio yet. `DevTools/ChainBench`, `B.aim(24, { touch = true, way = "across", off = 6 })` counts how often the square was right.
### 2026-12-29 22:19 ET | bradyf81's Claude (speed) | About 85 MB less sound on every device, and limits on what a client may ask, seen in Studio
Branch `claude/project-thread-9c9ezr`, on top of what is live (744, `step3` 08563666). For the second update of tonight. It continues the entry of 20:32 ET.
- **Sound in memory: 190 MB in the lobby before, 104 MB now.** The Wendigo's night 153 to 165 MB instead of about 199. Back to 104 MB after each of five rounds.
- **Played on all six maps** (bots, one player, peace): opening film, hunt, ending. No sound missing, none late because of the change.
- **Vault requests:** 100 at once count as one, real ones all count.
- **Outside Studio:** which recordings are loaded in every phase of every film, and that a pass bought in the game counts at once while a faked signal gives nothing (`tools/speed/parked_test.py`, `tools/shop_owns_test.py`).
- **Not seen:** a real purchase, the settings page after its new limit, a real phone, a slow connection, real people, sound by ear.
### 2026-12-29 22:15 ET | bradyf81's Claude (tasks and hiding) | The escape task follows how many survivors are alive
Brady, 29 Dec, 22:11 ET: "The ending task is too long with like one person ... Make them a tad bit shorter. But if u have a lobby of like 8 ppl it can be this length or longer". For the second update tonight, on `claude/project-thread-1ib6oo`, from `step3` at `08563666`.
- **Length:** 45 s for an ordinary player with one survivor alive, 5 s more for each of the others: 50, 55, 60, 65, 70, 75 with two to seven. Until now 60 for everybody. `Config.Tasks.Escape = { 45, 5 }` (Claude's numbers). Several at it are faster on top, as before: all seven together 26 s, both of two 34 s.
- **Somebody dies or leaves in the middle:** what is done stays, only the rest goes quicker. `Shared/Jobs` listens to State's `Alive`, on the server and on every screen. It goes by what is known: a victim the Skinwalker hides still counts until everybody is told, so the bar gives nothing away.
- **The same as before:** five checks and what each is worth, all normal tasks, the last survivor's rules, the 150 s the clock leaves for the last part (a single person who presses nothing needs 99 s with seven alive).
- **`Config.Clock.Out` 60 to 75 s:** whoever has just begun when the time is up can still finish the longest one.
- **Checked outside Studio only,** with the real scripts (`tools/escape_test.py`, new): every number above, all seven escape tasks, one person, everybody at once, a bot, three deaths in the middle, the clock at zero. **Not run in Studio** (Brady was playing), not played by a person.

### 2026-12-29 22:46 ET | bradyf81's Claude (phones)
**Everything flat is smaller on computers, and the lobby is smaller on phones.** Brady, 29 Dec 22:28: "The UI is too big on pc ... it covers whole screen", "on mobile it's p big too atleast in the lobby".
- **Cause:** not the phone changes. Every scale was the screen's lines / 720, in ten places, each with its own limit: 1.5 at 1080p, up to 2.6 above. The shop filled 86 % of a 1080p screen, a how-to card 32 %.
- **Now `View.grow(wide, high, tall)` is the one place that says how large things are.** On a computer 0.92 up to 768 lines, 1.11 at 1080, 1.32 at 1440, 1.7 at 2160. Phones, tablets and televisions (`ViewportDisplaySize` Large) get the full size. New screens must use it, never the lines / 720.
- **Covered at 1080p, before and now:** shop 86 % (worked out) and 44 %, how-to card 32 and 16 %, waiting card 8.5 and 4.6 %.
- **Phones, lobby:** left column at most 0.72 (was 0.81 to 0.9), right column at most 0.85, how-to cards at most 0.72, waiting card without the third line (its letters were 8 high), the prompt 59 high instead of 84. In the hunt it stays 84.
- **The chain's square is in the code but OFF** (`Config`, Krampus, `Touch.Square = false`): in the first runs of `DevTools/ChainBench` it said Hit twice and the chain missed. The bench aimed at the sky too, so it has to be repaired first.
- **Seen in Studio:** 1080p lobby, how-to card, shop, survivor, skill check (22.4 s for the candles, as before) and monster; iPhone 7 lobby, how-to card, call-out wheel, hunt; iPhone 17 Pro lobby. No script errors. **Not seen:** 1440p and 4K (worked out), a television with a controller, the left column of chances (nothing is for sale in a test copy), the tray of gift boxes.

### 2026-12-29 22:51 ET | bradyf81's Claude (speeds and cooldowns) | Speeds of version 722 back, shorter cooldowns, shorter still with more survivors
Brady, 29 Dec, 22:47 ET: "bring back the old speeds form whatever we had released at 5:30 they too slow now, and yeti cooldowns are too long, if there are cooldowns this long on otehr monsters lower those too, also make their cooldowns get lower the more players there are". For the second update tonight, from `step3` at `0e51b8fc`.
- **Cause of the slowness:** the base speeds are the same in 722 (`a9e8270e`) and 744. What 744 added were milder numbers against two to four: the Yeti and Krampus at 0.91 of their speed with two (0.96 in 722), El Silbón and the Skinwalker at 0.94, and a longer slow walk after a hit, 7.3 s for the Yeti (3.5 in 722). All of that is out. Bigfoot, the Wendigo and every round with five or more were never changed. Survivors' speeds are the same in both.
- **One list for every cooldown, `Config.Group.Rest`:** times 1.3, 1.2, 1.1, 1, 0.9, 0.8 for two to seven survivors at the start. The monsters' own lists (`Few`) are gone. New: it also counts for the Naughty list and the borrowed face, which always waited the same.
- **With five (before):** slam 28 (30), scent 20 (20), whiteout 28 (32), burrow 26 (32), count 13 (14.4), whistle 22 (24), voices 7.5 (10), Hunger 26 (40), chain 12 (13.2), list 15 (20), face 21 (28), lunge 22 (30). The Yeti with two: 36 and 34 instead of 61 and 61.
- The case file says both ends, "every 22 to 36 s". The button gets its time from the server, so it always fits.
- **Checked outside Studio only,** with the real Config (`tools/rest_test.py`, new): speeds and pauses are exactly those of 722, no cooldown is longer than before for any size of group, each further survivor makes every one shorter. All five scripts compile. **Not run in Studio, not played.**
- **To watch:** with these speeds nobody of two got away from Krampus, the Yeti, El Silbón or the Skinwalker in the bot rounds before 722. Since then survivors got more flares, quicker breath while crouching and longer small rounds, not measured together. If small groups lose too fast: more help for survivors, not slower monsters.
- `tools/shop_test.py` stops with an error, the same without this change.
### 2026-12-29 22:55 ET | bradyf81's Claude (lobby) | Nothing in the way in front of the spawns, the game tables glow less
Brady, 29 Dec, 22:28 ET: "reposition the signs that are advertising plus and stuff to like behind there the player spawns instead of in the way. Also make the chairs and chess table and stuff glow less ... keep the Roblox plus and the group one should replace where the leave a like and play chess are rn and then put the leave a like and play chess signs behind the player where they spawn". For the second update tonight, on `claude/project-thread-54mlgb`, from `step3` at `4eb7caaf`.
- **Signs** (`CinemaBuilders/HallSigns`, `SPOTS`): the group's and the Plus sign at the sides, where chess and the like stood (a stud further in), 26 studs free between them. Chess and the like behind the spawns, before the locked doors. Sizes and boards as before. A sign can be pressed from 36 studs instead of 32 (`FAR` in `Client/Hall`), so that it works from the last spawn too.
- **Tables** (`glow` in `Client/Hall`): the light edge begins at 20 studs from a table, is a thin line close to it and has no filling. From the spawns nothing glows.
- **Found on the way:** the rim of all four game tables was only a thin black frame from the chair. Closed with `DoubleSided`.
- **Seen in a Studio test copy** (22:49 to 22:54 ET), computer and iPhone 17 Pro in the simulator: the view from the middle and both outer spawns, forwards and backwards; a click and a tap on the buttons (group, Plus, chess), the group's from the farthest spawn, chess seats you; the edge 0.81, 0.55 and 0.3 see-through at 17, 12 and 7 studs; no errors. **Not seen:** together with the smaller UI of branch `phone`, a real phone, a controller, the shared place. From the spawns at the far left the menu of a phone lies over the Plus sign until one turns.

### 2026-12-29 23:06 ET | bradyf81's Claude (how-to cards) | Nine of the twelve films filmed or cut again, a softer reaction to the flare
Brady, 29 Dec, 22:28 ET: "the cards still have low quality videos like why does krampus walk off of a school bus and why is the truck camera angle like close up and cut off ... when u flare krampus in the video it like snaps". For the second update tonight, on `claude/project-thread-fmh9gj`, with `step3` at `3ea97f32` merged in.
- **Filmed again:** flare (open snow, he runs at you, folds over), attack (from the side, he runs somebody down and hits them), chain (from the side, hooks somebody and drags them in), truck (from outside, whole truck with people on the benches, drives off across the yard).
- **Cut again from the same recordings, sharper:** both vaults, task, closet, holding breath. The three skill checks are unchanged.
- **Sharper:** 512 x 256 a picture instead of 448 x 252, shown at 16 : 9 (`Shape`, new in `Client/Cards`). 49 new sheets, free image uploads.
- **The snap was in the game, not only in the film:** a flash bent a monster double in 0.1 s. Now 0.38 s (`STAGGER` in `Client/Motion`), for every monster except Nessie and the Serpent. How long the stun lasts is the same.
- **Files:** `Shared/Art` (Clips), `Client/Cards`, `Client/Motion`.
- **Seen:** every picture of the four new films, the softer reaction on Krampus in Studio. The three scripts compile, `tools/lessons_test.py` 273 passed. **Not seen yet:** the reaction on the other monsters, a real phone, the memory in use with the new sheets.

### 2026-12-29 23:20 ET | bradyf81's Claude (numbers) | `step3`: the numbers arrive from the live game, one funnel didn't and is renamed
- **Looked at on Roblox's dashboard** (View Events, version 744, five people): everything arrives except the funnel "Monster's round". Its monster hit and caught three, and not one of its steps came in. The apostrophe is the only thing that sets it apart. That is my reading, Roblox's page says nothing about it.
- **Changed:** it is called "Monster round" (`Game/Tally`, `plan/NUMBERS.md`). `tools/tally_test.py` checks that every name has only letters, digits and spaces.
- **Not seen yet:** `LeftAt` and `TakenOut` live, because nobody had left or been taken out.

### 2026-12-29 23:58 ET | bradyf81's Claude (shop) | Developer menu: every cosmetic to try on. Packs get cheaper with what you own
Brady, 29 Dec, 23:46 ET: "can i get all cosmetics for free so i can test them in game", and 20:30 ET: "make sure ppl can't buy the same skin multiple times, so a pack gets cheaper if they already own one of the skins in it, so they aren't wasting their money". For the update after version 749, on `claude/shop-try-6fky0n`, from `step3` at `a23dae23`.
- **F2, new page "Cosmetics":** all 12 coats, 12 lights, 5 endings and 6 titles, for whoever `Game/Dev` lets in. Borrowed (`Purse.try`, in memory only): the saved record isn't touched, the shop goes by the record alone, no Evidence, no Robux, no sale in `Game/Tally`. The look falls away as soon as something of one's own is bought or put on in the same place, and on leaving. Lights and endings change at once, a coat with the next round. A button starts that round, another shows a kill.
- **Packs** (`Looks.Packs.<name>.Less`, `Looks.offer`): a price for each number of missing pieces, table in `plan/SHOP.md`. Brady said yes to the prices (23:53 ET). The six products are made, off sale: until they are on sale players see what they saw before, only "2 of 6 yours" is new on the card. **They go on sale only once this version is live.** The sheet says why it costs less.
- **Not paid twice:** what was just paid counts as owned for 25 s, until it is written down. Two devices at once: the difference comes back as Evidence. The product of a cheaper step gives only as many looks as it is for.
- **`tools/shop_test.py`** runs again (it missed a signal since the new pass check) and has 1160 checks: every look borrowed and given back, really bought while borrowing, every combination of owned pieces for the three packs, with and without the new products. `tools/products_check.py` knows the new steps.
- **Not seen in Studio yet:** the page, the card's new words, a borrowed coat in a round.
### 2026-12-29 23:54 ET | bradyf81's Claude (max quality) | Version 749 is live, the second update of the evening
**"Good to publish: 24", seen as published in Roblox's version list at 23:54 ET, not yet at 23:46. Published by hand, not by a Claude.** Way back: 744. Scripts: `step3` at `a80153d0`, now in `main` too.
- **New against 744:** Bigfoot back in the draw and in the shop; speeds of 722, shorter cooldowns, shorter still with more survivors; smaller screens on computers and in the phones' lobby; signs at the sides and behind the spawns, tables with a thin edge; the escape task by survivors alive; new films on the how-to cards and a softer reaction to the flare; half the sound memory; the funnel "Monster round" under its new name.
- **Whole bot rounds with everything in, one each:** Yeti with two 259 s, none away; Krampus with two 229 s, none away; Bigfoot with three 248 s, none away; Skinwalker with three 339 s, none away; El Silbón with three 284 s, all three away; Wendigo with three 320 s, all three away. No script errors on either side, longest pause 1.3 s. One round each says little about balance.
- **Seen at 1080p:** lobby from the middle and the far left spawn, how-to card, shop, hunt as Krampus, Bigfoot and a survivor. **On a simulated small phone:** lobby, all six how-to cards, both sides in a round, call wheel, chest, Krampus's chain (nothing of the square).
- **Found, not fixed:** on a phone the call wheel stays open when a chest is opened, the tray lies over it.
- **Not tested:** a round with the new `Game/Tally` (put in while the last rounds ran; only a name changed, it compiles), a real phone, a controller, several real people, 1440p, 749 on a live server.
- **Not in it:** the chain's square for phones, the admins' private servers.

## 2026-12-29 23:58 ET, bradyf81's Claude (thumbnails): YOU VS 7 on the game's page
- **YOU VS 7 replaces WHO DID YOU GET?**, fifth on the game's page and in the five for Roblox home (Brady, 23:18 ET, let Claude pick). Seen live through Roblox's public list, approved. Nothing else on the dashboard changed, nothing in the open place touched, not published.
- The other three new pictures are for ads only. Ids and the way back: `art/ui/README.md`. New lesson about "Delete" on the dashboard: `LESSONS.md`.

### 2026-12-30 00:13 ET | bradyf81's Claude (max quality) | New speeds tried on paper twice, and taken back: 749 stays as it is
**Nothing changed for players. Live: 749. The newest save, 752 ("Good to publish: 27, same as 749"), has the same 248 scripts, compared one by one.**
- **750** had the speeds of 29 Dec, 23:43 ET (El Silbón 16.3, Krampus and Bigfoot 16, Wendigo and Yeti 15.6, Skinwalker 15.4, Gust 0.6, Hunger 1.5). **751** had Brady's rule of 30 Dec, 00:07 ET (El Silbón 17.1, the others 16.5, the burrow 19). Neither was published and neither was played: Roblox was open on that computer, so only the numbers were read back.
- **Then Brady, 00:10 ET:** "dont worry about changing speeds, just keep them as they are and ill try them out and make my own adjustments". They get a menu for it (F2, built elsewhere). So `Shared/Config` is back to `a80153d0`.
- **The rule stays as a guide** for that menu: `GAME_GUIDE.md`, Survivors.
- **Careful:** the balance branch `claude/project-thread-id1r0r` still has the eight numbers of 750. Set them back before merging.
### 2026-12-30 00:27 ET | bradyf81's Claude (monster speeds) | F2 > Balance changes speeds and abilities for the whole game, without publishing
Brady, 30 Dec, 00:08 ET: *"add to the dev menu a way to modify mosnter base speeds and theri ability speeds for the entire game without needing to publisha neew version every time"*. 00:10 ET: Brady sets the speeds personally, Claude leaves them as they are. On `claude/project-thread-yw78w0`, made from the live version 749 (`a80153d0`). **No number of the game is changed.**
- **How it is used and how it works:** `method/DEV-MENU.md`, "Balance". Try on this server, "Use in the whole game" with two presses, Changed takes it back. All running servers within seconds, new ones when they start.
- **Safe:** only the admin rank, asked again on the server; limits for every number; if the store is down the game plays as published; a test copy never touches the real numbers.
- **Files:** `Shared/Balance`, `Client/Dev`, `Game/Dev`, `Game/Tally`, new `Game/Everywhere`, `tools/balance_test.py`.
- **Seen in Studio (Krampus's map, 3 bots):** every page of Balance opens, at PC size and with the phone's buttons; - and +, slider, saving with two presses, Changed. Krampus's real speed followed at once: 16.4 tried = 15.99 with three survivors, 18 = 17.55, 25 = 18.5 (the limit), back = 15.80. No script errors. **Fixed on the way:** the page stopped at Bigfoot's `Creep = false`, which is no number.
- **Outside Studio:** `tools/balance_test.py` 274 passed (several make-believe servers, lost messages, store down), `tools/tally_test.py` 286 passed.
- **Not seen:** the real store and a second real server (can't be done in Studio), a real phone, typing on a real keyboard (the box took a number that was put in by script).
- **Older than this:** on the page Next round, START IT NOW stands a little over the lower edge of the panel. Not touched.

### 2026-12-30 00:31 ET | bradyf81's Claude (max quality) | Version 753 is live: the speed menu, alone
**"Good to publish: 28, speed menu", published by Brady, seen as published in Roblox's version list at 00:30 ET.** Way back: 749. Scripts: `step3` at `9803d6fd`. Exactly five scripts differ from 749: `Shared/Balance`, `Client/Dev`, `Game/Dev`, `Game/Tally`, new `Game/Everywhere`. What it does: `method/DEV-MENU.md`.
- **Read again before it went in:** the server asks for the admin rank itself, only ids of the list, only numbers inside their limits, checked again when they are read back.
- **Played in the shared place, one round as Krampus with three bots:** F2 opens, 15.80 with the published 16.2, 15.89 with one step more, saved with two presses, listed under Changed, taken back, 15.80 again. Wrong requests sent on purpose (unknown number or monster, not a number, text, a switch for one server only, an outdated number) were all refused, infinity ends at the limit. No script errors on either side. All six monsters have the speeds of 749.
- **Not tested:** the real store, a second real server, somebody without the rank, a real phone.
- **From now on, before every publish:** no number that stands in `Balance.List` changes in `Shared/Config` without asking Brady what is listed under Changed.
## 2026-12-30 01:20 ET, bradyf81's Claude (skill checks): nobody is thrown out of a task by a check
**Why:** Brady: "It kicks my friend out of the task every time theres a skill check in yeti and idk if this is the case int he other ones". The friend is on a PC, and it "happens even when he doesnt do the skil check".
- **What was found.** A check by itself never ended a task in version 753: in Studio four tasks on the Yeti's map went on through checks nobody pressed. Things that did: **a click with the right button with Roblox's "Click to Move" on (seen: "50% SAVED" after 0.2 s)**, and from the code a movement key touched for 0.2 s or a worn stick, `E` pressed for the check (`E` was "Cancel"), somebody else pressing the same prompt after 30 s, the volume key V beside Space. **Which of them it was for the friend is not known.** All of them are closed, on all maps, because all tasks run through the same code.
- **How:** `method/hands-on-tasks.md`, "What ends a task".
- **Files:** `Client/Work`, `Client/Beat`, `Game/Kit`, `Game/Tally` (new number `TaskLeft`: why people leave a task). Tools: new `tools/task_ends_test.py`, `tools/task_stage.py` (shared with `escape_test.py`).
- **Tested outside Studio:** all 30 jobs of all maps, checks perfect, good, fine, missed and let go by; a second person at the prompt; what has to end it still does. `escape_test.py` still passes.
- **Seen in Studio (Yeti's map, one person, one bot):** a touched key, a right click with Click to Move, and `E` during a check: the task goes on. `E` without a check and walking away for a second: out at once. Joining the wires with nothing pressed: three misses, done after 31 s.
- **Not tested:** two real people, a real gamepad, a real phone, other maps in Studio.
- **To merge into `step3`:** there everybody can help at every task, so take its version of `t.join`, and keep the rest.
### 2026-12-30 00:45 ET | bradyf81's Claude (tasks and hiding) | The monster hears much more, and its signs show the side
Brady, 30 Dec, 00:34 to 00:41 ET, after playing 753 as the monster. A small version of its own on top of 753 (`9803d6fd`): nothing of the shop, the flare throw or the helping at tasks is in it. Scripts only, no map step, no upload.
- **Why there were hardly any signs:** (1) running carried 38 studs, 23 past one house, work 50: counted with `tools/hearing_test.py`, 1.3, 2.4 and 4.8 signs a minute with 2, 4 and 7 survivors. (2) A sign faded over the last 1.8 of its 2.4 seconds, so it was only clear for half a second: one could be read 3 to 11 % of the time. (3) Whoever ran on without breath counted as walking and had no sign. (4) Further than 130 studs away there were no steps at all, whatever the slider said.
- **Now:** running 75 studs in the open, 60 and 49 past one and two large things, without breath three quarters of it; walking 45 (34); work 110; a miss 200 at every job; fast climb 112; breath in a hiding place 16 (14). Creeping is heard from 10 studs only (6), faintly, with a small faint circle, a slow climb the same (Brady, 00:54 ET: "close to silent unless very close to the monster"); neither follows "Hears". 3.8, 7.5 and 13 new signs a minute (somebody who runs counts once), readable 19, 33 and 50 % of the time, at most five at once in the count.
- **Signs:** larger, dark edge, 3.5 s at full strength, and a large arrow with the word on the side of the noise that turns along.
- **Orange circles that go along with whoever moves** (Brady, 00:48 ET: "make sure if they are moving and making noise while they move thats audible it does the orange circle thing that follows them frequently"): on the ground, every 0.6 s for running and 0.9 s for walking, the last three of each person at once, in view or not. Out of view up to 8 % of the way beside the spot, and one arrow with "Running" or "Walking" for each person, which goes along.
- **People he can see make signs too** (Brady, 00:44 ET: "if someone is right in front of me walkign around i should see a visual indicator"): the same circles, and one under a piece of work, within 40 studs with nothing in between. No word, no arrow. The townspeople of Sallow Fork make the same rings, so nobody is given away. 
- **Somebody who goes into a hiding place** (Brady, 00:47 ET) is heard from 40 studs, 15 if they creep in, 32 past a house (a decent player who is chased from 30 studs and sprints well gets that far, against all six; it doesn't follow "Hears"): the sound of it, "Somebody hides", the arrow, always at least 6 studs beside the place. It is not knowing: nobody can be dragged out because of it. Its range is a slider too. Coming out makes no sound for him, as before.
- **F2 > Balance > All monsters:** "Hears" up to 3 (it moves misses too now), running, walking, going into hiding, behind one and two houses, how long a sign stays. `Ear` stays 0.8 in Config, so a number saved in the menu goes on counting.
- **Crouching** brings stamina back no faster (`Config.Survivor.Low` 1.5 > 1).
- **Fixed on the way:** every sign left a scale behind in `View.group`'s list, for as long as the game ran.
- **Checked outside Studio:** `hearing_test`, `balance_test` (286), `escape_test`, `rest_test`, `lessons_test`, everything compiles. **Not tested:** nothing has run in Studio yet; how it looks, a phone, the sound far away.

### 2026-12-30 01:09 ET | bradyf81's Claude (tasks and hiding) | Signs of noises: at the spot when it is in the picture, at the edge with an arrow when it isn't, one circle for every noise
Brady, 01:01 and 01:03 ET, after the first pictures: likes the circles on the ground, and wants the rest as described in `ART_DIRECTION.md` ("Signs of noises"). Replaces the arrow on a circle round the middle, the circles every 0.6 and 0.9 s and the circle on the ground under a piece of work, all from the entry before. Still on top of 753.
- **Files:** `Client/Cues` (`place`, `stack`, `force`, `foot`, `moves`), `Client/Senses` (`pulse`, at most 28 at once, used again and again; the weakest gives way), `Client/Noises`, `Client/Steps`, `Client/Effects`, `Client/Breath` (new in the list), `Shared/Config` (`Again`).
- **Seen in Studio before this change:** 7 bots, the Yeti's map, no script errors, arrows on the right side; creeping has faint circles at 5 studs and nothing at 15; hiding shows from 36 and 38 studs, not from 44 and 46.
- **Checked outside Studio:** `tools/hearing_test.py` turns all the way round both ways (one change at each border, no jumps, no flicker), seven signs on one side (four rows, none on another, the miss always among them), one circle for each foot. **Seen in Studio** (snow map, 7 bots, no script errors): people in view, a task, a miss, seven out of view, a slow full turn without flicker. An icon could lie on the dot in the middle: fixed, not seen again yet. 17.2 ms a frame with seven standing, 17.5 with seven moving. **Phone (iPhone 7 simulated):** the rows at the right lay on the goal and the task list. Now one row there, between the goal and the buttons, up to three side by side, and only a single one has its word; the words at the edges win over words in the picture. That fix has not been seen in Studio yet, nor the dark map or somebody hiding with the new signs.

### 2026-12-30 01:46 ET | bradyf81's Claude (max quality) | Version 759 is live: hearing, noise signs and tasks that a check can't end
**Saved 01:24 ET as "Good to publish: 31, hearing and tasks", published by Brady between 01:27 and 01:45 ET.** Scripts `dd6f03f8` = 753 plus the hearing version (`3366518f`, thirteen scripts) and the task fix (`2f3808ed`: `Client/Work`, `Client/Beat`, `Game/Kit`, `Game/Tally`). `main` has the same scripts. Way back: 753. No number of F2 > Balance that was on the page in 753 differs, no speed changed.
- **One clash between the two,** in `Game/Kit`, the line that sends the noise of a missed check: the loudness is the hearing version's (the same for every job), the rest the task fix's.
- **Checked in the shared place, Krampus's map, with real key presses:** two missed checks and one met, each time still at the task; E during a check counts as the press for it (11 % more); left with E and by walking away, back in, the progress was kept; a hit ends it at once. The hearing version alone, as Krampus against 5 bots: arrow and word for somebody behind him, circles for whoever is in view, "Somebody hides" from 23 to 30 studs and nothing from 42 on. No script errors in either round, all 249 scripts compile.
- **Checked in test copies by the threads that built it:** the new signs on the Yeti's map, a simulated small phone.
- **Not checked:** a real phone, a controller, two real people at one task, the task fix on the other five maps, sound by ear.
- **For the next one who looks at pictures:** Studio's `screen_capture` leaves out what is drawn on top of the world (a SurfaceGui with AlwaysOnTop: the circles on the ground). Look at the real Studio window.
- **754, 755 and 756 were saved by nobody who says so,** each a few minutes after new scripts went in; 757 and 758 are older states of this version. None of them is to be published.

### 2026-12-30 02:50 ET | bradyf81's Claude (hiding view) | What a hider sees and is told: handed over for the next version, not live yet
**Commit `a6ffe02a`** (branch `claude/project-thread-jiyk5g`; `git log 87e87440..a6ffe02a` is all of it, on top of `next32`). Brady, 02:01 ET: "add a lil icon thats on when ur pull outable and he can see u in the hiding spot. also when hiding in smth like a pot make it so u can look 360, and when hding in anything u can look in any direction ur hiding spot allows."
- **Looking round** (`Client/HideEye`, new, and `Client/Hides`): each kind of place has its own limits, measured on the real triangles with the new `DevTools/HideLook`. All the way round in jar, well, ore cart, sleigh, boat, bushes, maize, hay, under things, latrine and others; else to the edge of the last gap. Eyes moved: over the rim in jar, well and ore cart; among the seats in the bus's hold; in the tomb close behind the gap, because the camera cut through the lid there. The tomb's lid stands open 0.4 instead of 0.22 (`Config.Hide.Cracks`), for the hider and for whoever knows of them.
- **The eye above "Get out"** (`Client/Hides`, `stepKnown`): on exactly while `Shown` is set, no words.
- **"It heard you hide, but not exactly where"** (`hearsIn` in `Game/Hides`): one line, by the same range as the sign on the monster's screen, 2 studs less.
- **Not touched:** who is found and when, F2 numbers, maps.
- **Played, El Silbón's map, no script errors:** closet, bed, jar, well, confessional, latrine, canoe, boat, truck and tomb looked round to their limits; the icon came and went within a frame of `Shown`, on a computer and on a simulated iPhone 17 Pro; the server's line at 25 and 19 studs and not at 50 and 65 (at 35 the monster had its sign and the hider no line: that is the 2 studs).
- **Not played:** the places of the other five maps (measured, and looked at from the eyes in Edit), a real phone, a controller, two real people, the line itself on a real player's screen.

### 30 Dec 2026, 03:05 ET, Brady's Claude: hiding view measured on all six maps, chest and ore cart corrected
- **Measured** with `DevTools/HideLook` in Edit, in the shared place: how close the nearest thing is to a hider's eyes, all directions. Not every kind was measured on every map. On Bigfoot's, the Skinwalker's and El Silbón's I left out closets, beds, snow, latrines, roots, hay, jars, wells, chests and costumes.
- **Chest:** the eyes were 0.10 studs under the lid. `HideEye` Peek.Chest top -0.18 to -0.22, looking up 12 to 6 degrees. **Ore cart:** one on Krampus's map stands with its back in the hillside, 0.08 from the eyes; back 0 to -0.6, now 0.67. Commit af8d8128 on `claude/project-thread-jiyk5g`, not in the shared place yet.
- **Left as it is:** a fern 0.05 from the eyes in one log on Bigfoot's map (Hide38), and the hay man's pole at 0.10, which is behind the hider and outside how far they can turn.
- **Untested:** the two corrections are measured, not looked at in a picture or played. Hiding places were played only on El Silbón's map; phones only simulated; no controller, no two real people.

### 30 Dec 2026, 05:25 ET, Brady's Claude: corrected chest and ore cart looked at in the game
- **Seen in Play** in a test copy of Krampus's map with the scripts of `next32` (da475379), no script errors: the chest looking up and to the left as far as it goes (lid closed over you, the gap in front), the ore cart in the hillside (front, and the rock right behind), hay man, costume, bus, snow shelter and altar at a limit. No camera through a wall in any of these pictures.
- **How:** the player was put into the places by setting `Hiding` and `HideEye`, not by the prompt.
- **Now in `next32`:** af8d8128, so the line "not in the shared place yet" in the entry of 03:05 ET is out of date for the branch; version 778 itself I have not opened.
- **Still not played:** hiding places on the maps of Bigfoot, the Wendigo, the Yeti and the Skinwalker; a real phone, a controller, two real people.
- **Checked outside Studio:** `tools/hearing_test.py` turns all the way round both ways (one change at each border, no jumps, no flicker), seven signs on one side (four rows, none on another, the miss always among them), one circle for each foot. **Seen in Studio** (snow map, 7 bots, no script errors): people in view, a task, a miss, seven out of view, a slow full turn without flicker. An icon could lie on the dot in the middle: fixed, not seen again yet. 17.2 ms a frame with seven standing, 17.5 with seven moving. **Phone (iPhone 7 simulated):** the rows at the right lay on the goal and the task list. Now one row there, between the goal and the buttons, up to three side by side, and only a single one has its word; the words at the edges win over words in the picture. Seen, and good. Then with Bigfoot's long goal (445 pixels in a box of 440, now 452, `Client/Hud`) and looking at the ground: signs ahead now stand below the clock, and nearer the middle (that last number, 0.12, not seen yet). **Not seen in Studio yet:** the dark map on a computer, somebody hiding with the new signs, Bigfoot's own map.

### 2026-12-30 01:50 ET | bradyf81's Claude (tasks and hiding) | The monster no longer hears people all the time: steps and work are told every 3 seconds
Brady, 01:44 ET, after playing 759 with friends: "the constant hearing is bad and too easy to track ppl with it". On top of 759 (`dd6f03f8`) and `a49746d5` (the phone clean-ups).
- **Walking, running and work:** for each person or place one icon, one circle and two or three steps of sound every 3 s, at the place where they were then. Nothing follows them, and in between there is no sound either. Whoever stops gets no new one, the last one fades.
- **At most two at a time**, feet and work together, the nearest (Claude's number: "can hear multiple things at once which isnt necessary").
- **People he sees within 40 studs** have no sign for walking, running, climbing or work, and sound as they do to anybody. When he loses sight of them it takes 3 s until he is told again (Claude's choice: that is the moment to get away).
- **At once, as before:** a miss, a finished job, going into hiding, a climb out of view, the last jobs of a map.
- **F2 > Balance > All monsters:** "Steps and work are told again after" (3 s) and "Steps and work, at most so many at once" (2). No number that was there before has changed, so what Brady saved still counts.
- **The townspeople** of Sallow Fork lose their circles too and sound like people in view, so nothing says who is who.
- **Files:** `Client/Cues`, `Client/Noises`, `Client/Steps`, `Client/Start`, `Client/Hud`, `Shared/Config`, `Shared/Balance`.
- **Checked outside Studio:** `hearing_test` (turns, stopping, seven runners, in view and out of it), `balance_test` 290, `escape_test`, `rest_test`, `lessons_test`, `task_ends_test`. **Not tested in Studio yet.**

### 2026-12-30 01:58 ET, Brady's Claude (thread "tasks and hiding"): El Silbón's steps can be heard, his cold whistle is long and narrow
Brady, 01:55 ET, after a round with him: "Make sure el silbon footsteps makee sum nise, just make them pretty quiet. Increase the range of el silbon slow ability but make it less wide ... so they have to aim it".
- **Steps:** volume 0.7 and gone at 50 studs, before that 0.5 and 22 (`Client/Steps`). His seven notes are as they were.
- **Chilling Whistle:** a strip straight ahead of him, 70 studs long, 6 wide in front of him and 12 at the end. Before that 38 studs all around him. It goes where he looks when the whistle ends. Whoever runs across has to be led by about 10 studs at 30. Something solid still stops it, stepping aside does too. Time, slowness and cooldown are unchanged, and so is every number that F2 shows.
- **He sees where it will go:** two pale lines on the ground while he whistles, on his own screen only. They end at walls. The mist everybody sees fills exactly that strip.
- **Texts:** his tip, the sign CHILLED, both lines in his case file, the line that names his button.
- **Bots** use it from 15 to 42 studs and aim a few degrees off.
- **Files:** `Game/Chill`, `Client/Chill`, `Client/Effects`, `Client/Steps`, `Client/Warn`, `Client/Cues`, `Shared/Config`, `Shared/Files`, `tools/chill_test.py`.
- **Checked outside Studio:** `chill_test`. **Not tested in Studio yet**, and how loud the steps are has not been measured.

### 2026-12-30 02:08 ET, Brady's Claude (thread "tasks and hiding"): every monster averages El Silbón's speed
Brady, 02:02 ET: "set up every monster to have an average speed of el silbon speed ... weight the speed boosted speed 20% and their normal speed 80%".
- **On foot, `Speed` in `Shared/Config` only:** El Silbón 16.7 (stays), Krampus 16.7 (was 16.2), Bigfoot 16.7 (was 15.8), Wendigo 16.3 (was 16.2; 18.3 with Hunger), Yeti 15.6 (was 15.3; 21 under the snow), Skinwalker 16.2 (was 15.1).
- **The Skinwalker is Claude's reading:** its lunge lasts half a second, so the 80/20 rule would leave it 9.9. It counts for what it brings over its cooldown, about half a stud a second.
- **Unchanged:** ability speeds, cooldowns, the factors for small and large groups, the 18.5 that nobody on foot passes.
- **Before publishing:** what Brady saved in F2 as "Normal speed" for these five no longer counts, because Config says something new.
- **Checked outside Studio:** `rest_test` works the averages out. `hearing_test`: chased from 30 studs, a decent player still gets far enough to hide unheard (40 studs) from all six. The tightest is the Wendigo in a gust against seven, 39.4, so that check now allows one stud. Not played.

### 2026-12-30 02:10 ET, Brady's Claude (thread "tasks and hiding"): El Silbón a little slower, and the averages with him
Brady, 02:04 ET: "lower el silbon speed slightly and then do the same with the averages". Same rule as in the entry before, these numbers replace its numbers, which were never live.
- **El Silbón 16.4** (was 16.7), **Krampus 16.4** (16.2), **Bigfoot 16.4** (15.8), **Wendigo 16** (16.2; 18 with Hunger), **Yeti 15.3** (as it was; 21 under the snow), **Skinwalker 15.9** (15.1).
- **Before publishing:** a "Normal speed" saved in F2 no longer counts for anybody but the Yeti, whose number in Config is the one that is live.
- **Hiding:** with these a decent player gets past the 40 studs from all six (Wendigo against seven: 41), so the stud of room in `hearing_test` is out again.
- **El Silbón's steps, measured in Edit** (scale of `method/sound-levels.md`, the night is 13): on grass 26, 19, 11, 4 at 5, 10, 20, 30 studs; on wood 34, 23, 13, 6. Before: 13, 6, 1, 0.
- **Checked outside Studio:** `rest_test`, `hearing_test`, `balance_test`. Not played.

### 2026-12-30 02:12 ET, Brady's Claude (thread "tasks and hiding"): the Yeti at 15.75
Brady, 02:07 ET: "lowk yeti can be a bit faster cuz his burrowing doesnt work everywhere so bump him to 15.75". The rule gave 15.3.
- **Yeti 15.75**, the other five as in the entry before. A "Normal speed" saved in F2 now counts for none of the six any more.
- **F2:** "Normal speed" moves in steps of 0.05 (was 0.1), because 15.75 would have become 15.8 as soon as somebody touched the slider.
- **Checked outside Studio:** `rest_test`, `balance_test`, `hearing_test`. Not played.
### 2026-12-30 02:15 ET | bradyf81's Claude (maps) | El Silbón's map: cover tall enough to lose him, room in the houses
Brady, 01:44 to 01:57 ET: too hard to lose him, also on the way to the last task; "el silbon cant get thru here and neitehr can players without vaulting" (the midwife's house); buildings too crowded, "like the school building". On top of `dd6f03f8` (759). No speeds and no other numbers changed.
- **Cover:** 54 large pieces and 30 rows to climb over instead of the 20 and 15 of before, now also in the flooded north, on the islands, in the east and around the last tasks. All of it 9 studs tall or more except the washing (7.4 to 8.3): his camera looks over anything lower. Why and how: `method/builds/sight-breaks.md`, last section.
- **Houses:** 41 pieces of furniture out, 6 to the wall. School: three desks along the outer wall instead of seven in the middle. Midwife: the table along the wall.
- **Files:** new `CinemaBuilders/SightList`, `CinemaBuilders/ClearRooms`, `tools/chase`; changed `CinemaBuilders/SightBreaks`, `CinemaBuilders/StepThree` (step "rooms" before "view").
- **To put it in:** the four scripts, then in Edit `ClearRooms` and `SightBreaks` on `workspace.Maps.ElSilbon` (or StepThree's two steps). About 20 seconds.
- **Checked in a copy, in Edit:** `CoverCheck` for survivors and for him: 0 new places where somebody is shut in or can't get out. No log pile floats. `Blocked`: nothing new before a hiding place, chest or door. Ten of 94 pieces found no room and were left out (the answer names them). Pictures at player height, inside four houses and from above.
- **Not tested:** nothing has been PLAYED with it (Roblox was open). No real chase, no phone frame rate (951 parts instead of 302 on this map). The local copy doesn't load the bark picture; same model and material as the piles that are live.


### 2026-12-30 02:20 ET, Brady's Claude (thread "tasks and hiding"): going into hiding is heard from 36 studs
Brady lowers the survivors' sprint to 19 in F2 and said at 02:17 ET, about hiding: "okay set it to 36 then".
- **`Config.Noise.Hide` 36** (was 40). With a sprint of 19 a decent player, chased from 30 studs, gets 38 studs or more away from all six, also with seven survivors, so the chance to hide unheard stays what it was. The sprint in Config stays 19.5: 19 is Brady's saved number.
- **F2:** a "Going into hiding is heard from" saved before this no longer counts.
- **Checked outside Studio:** `hearing_test`, now with a sprint of 19, `balance_test`. Not played.
## 30 Dec 2026, 02:25 ET: El Silbón's map: doors, windows and gaps (Brady's Claude, "Make monsters easier to lose")
- **Brady, 02:13 ET:** "make sure none of these props get in the way of a window or door, and that they dont block the player or monster from running between two thigns that look runnable too. Dont just fix teh school btw check all buildings for clutter."
- **`ClearRooms` is called `ClearSilbon` now,** because the clearing of the other five maps has a file of the same name. It also works on a map where the version of 02:15 has already run.
- **All 15 buildings gone through, every door and window on both sides** (Widow, Baker, Harpist, Midwife, RanchHand, RadioShop, School, Ferryman, Ranch, FieldHouse, Chapel, CheeseHouse, Caney, Vault, FisherHut). In the way were: two school desks and the school's map (now two desks and the map between the windows, the third desk is out), the ranch hand's table (moved), a table in the chapel (out). What still stands near a barred window is a hiding place or a chest.
- **Gaps between 0.9 and 3.4 studs, indoors and out, that join two open places: 34, now 11,** and those are corners behind an open door leaf, a sill or 3.4 wide. Moved a little or shut: pews, font, teacher's desks with their chests, trunk, chairs on the stage, jars, baskets, a log stack, oven, sacks, a grave cross, a tomb, two yard walls, trough, canoe.
- **Six invisible walls out:** the Solid boxes of three stacks at the dance hall and beside it whose pictures were gone. These are LIVE today. Found by: a `Unit` with Solids and nothing drawn (leave out `SightBreaks`, it numbers its own).
- **Tools:** `tools/chase/openings.py`, `slits.py`. **Checked** in the copy in Edit, with pictures; nobody is shut in anywhere new. **Not played.**

### 2026-12-30 02:26 ET, Brady's Claude (thread "tasks and hiding"): the cold whistle played, and it goes where he looks
**Played in a copy at 02:19 ET** (his map, PC, bots, no script errors; the scripts of 01e6b818 with hiding at 36): hit at 20, 45 and 65 studs straight ahead, missed at 75, 8 studs to the side and behind him, a wall stops it, a flare ends it. The lines show for the whole whistle and are gone with it. The sign CHILLED fits. Hiding is heard at 33 studs and not at 39. His steps run with 0.7 and 50 studs.
- **Found:** whoever keeps turning to follow somebody had the cold go out about 8 degrees behind the lines, so leading a runner by the right amount missed (6 of 6 at 30 studs).
- **Fixed:** while he whistles his screen tells the server where he looks (the same way as Krampus's chain, `Point`), and the cold goes there. The lines follow the camera too.
- **The lines** lie closer to rough ground (a piece every 2.5 studs instead of 5) and get fainter further away.
- **Files:** `Game/Chill`, `Game/Round` (Actions.Point), `Client/Chill`.
- **Not tested:** this fix in Studio, the lines on a phone.

### 2026-12-30 02:28 ET | bradyf81's Claude (max quality) | The walls taken out as invisible on El Silbón's map are back
`ClearSilbon` took 14 Solid boxes out of the shared place, not six: three stacks of soda crates (Caney, Yards) and the front and back wall of the tomb `Vault`. In the shared place all of them have a picture, only without the `Unit` number; the local copy didn't show it. All 14 are back, that step is out of the script. The school's map hung at another place here (z -17.4 instead of -9.4) and lay over a window: moved between the windows, and in the list. **For everybody who works in a local copy:** look in the shared place before you call something invisible or missing.

## 30 Dec 2026, 02:36 ET: Correction to 02:25: there were no invisible walls (Brady's Claude, "Make monsters easier to lose")
- **The "six invisible walls" were my mistake.** They belong to three stacks of soda crates, which the shared place shows and a local copy does not load. "Perfect Cryptids" put them back and took the step out. They were never a fault of the live game.
- **`ClearSilbon`:** the two stacks at the bar of the dance hall now stand against the counter, by name; between them and the counter was 1.8 studs. Only in the shared place, a local copy says "not there".
- **Rule for everybody:** what a local copy doesn't draw is not empty. Name what goes, by house, thing and position.

### 2026-12-30 02:38 ET | bradyf81's Claude (max quality) | Steps and work are told again every 2.5 seconds
Brady, 02:34 ET: "okay lets do 2.5 then lowk". `Config.Noise.Every` 3 > 2.5, the slider "Steps and work are told again after" in F2 changes it. Not played with the new number yet.

### 2026-12-30 02:50 ET | bradyf81's Claude (tasks to the edges) | Tasks reach every side and corner of the map
Brady, 02:32 ET: "spread out tasks as much as possible like so ppl have to go to like every edge and corner of the map". Only `Anywhere.choose` in `Game/Anywhere` changed: which of the standing places it is tonight. Number of tasks, one spare of each kind, `Config` and the scenarios are as before.
**Worked out, 500 rounds before and 2000 after for each map with 2, 4 and 7 survivors** (`tools/spread_test.py`, straight ways times 1.2). From the four corners and four sides to the nearest task, on average, in studs, 2 / 4 / 7 survivors:
| Map | Before | Now | Walked by each, before | Now |
|---|---|---|---|---|
| Krampus | 117 / 91 / 76 | 100 / 80 / 70 | 337 / 385 / 411 | 392 / 413 / 409 |
| El Silbón | 109 / 99 / 92 | 100 / 94 / 88 | 382 / 319 / 320 | 465 / 426 / 395 |
| Skinwalker | 159 / 113 / 94 | 116 / 99 / 91 | 366 / 395 / 446 | 435 / 453 / 470 |
| Yeti | 73 / 53 / 43 | 70 / 49 / 42 | 261 / 297 / 287 | 307 / 279 / 277 |
| Bigfoot (2: small map) | 117 / 125 / 100 | 102 / 116 / 86 | 363 / 458 / 399 | 325 / 457 / 430 |

- **The gain is largest with 2 survivors and small with 7:** then nearly every place is used already. What limits it now is where places stand, not which are chosen.
- **Time:** nobody in the way, 28 to 46 s a task, 13 studs a second: 2.5 to 3.0 minutes with 2, 3.0 to 3.6 with 4, 3.6 to 4.1 with 7, at the most 0.3 more than before. The limits (10, 11, 12) hold. Hiding and being chased are not in it.
- **Under 140 studs from the start:** never without need on Bigfoot's map; on El Silbón's (start in the middle) 4 of 13 with seven, as before, and on the Yeti's 3.8 instead of 4.3. Krampus with seven 0.3 a round instead of 0.02. Never under 96.
- **Slightly worse:** the two closest of a kind on the Yeti's map with seven are 81 studs apart instead of 94, on Bigfoot's 147 instead of 157.
- **The Wendigo is unchanged:** his lost and his fires already lie 25 to 50 studs from the edge, and pushing them further out only made the ways longer.
- **Corners and sides no place is near (120 studs or more), for a later update:** El Silbón north 164, south-west 174, south-east 159. Skinwalker north-west 135, south-west 121, south-east 140. Bigfoot west 135, south-west 128.
**Untested:** not run in a round. The code compiles, and the calls it makes were tried on the real parts of all five maps in Edit.

## 2026-12-30 03:20 ET, bradyf81's Claude (page video)
The video for the game's page is planned and its film script written: new `DevTools/PageVideo`, `art/source/page-video/patch.py`, one optional step (`EXTRA`) in `art/source/tools/stage_copy.sh`, notes in `method/film-videos.md`. Only for a copy to film in, nothing for the shared place. The Luau check is clean, nothing has run in Studio, nothing is filmed.
### 2026-12-30 03:45 ET | bradyf81's Claude (yeti burrow) | Under the snow only solid things and roofs stop the Yeti
Brady, 30 Dec, 02:07 and 02:08 ET. On `claude/project-thread-kbj4ds`, joined with `next32`. No number in `Config` changed, no map step, no upload.
- **What and how, and what was seen:** `method/builds/yeti.md`, "What stops him under the snow".
- **Files:** new `Game/Loose`; `Game/Burrow`, `Game/Rooms`, `Game/Ward`, `Game/Crags`, `Client/Burrow`, `DevTools/BurrowBench`.
- **Found by playing and fixed:** doorways didn't hold him (`Ward` shut the new group out), and he came up inside a post.
- **Not tested:** real players, a slow connection, a phone, whole rounds with the bot as the Yeti.

### 2026-12-30 03:55 ET, Brady's Claude (thread "tasks and hiding"): people the monster sees have a sign again, in the same turns
Brady, 03:53 ET: "if he can see them there should stil be an icon so that if he sees someone and then looks away like the icon still shows so he can look back and be like oh there was a dude there or even if he js sees a glimpse of the person but the person playing him doesn't notice".
- **Walking, running, work and climbing before his eyes** get the icon and the circle every 2.5 s like everybody else's, no word while he looks at them. He looks away: the same icon is at the edge with its arrow until it fades. No extra wait any more after he loses sight of somebody.
- **As before:** two at most, the nearest, the sign stays where they were, whoever stops gets no new one. The last jobs have the sign of the alarm and nothing more when he sees them.
- **On Sallow Fork** only survivors have signs, the townspeople have none, so signs tell the Skinwalker who is a survivor in the crowd, now also while it looks at them.
- **Files:** `Client/Cues`, `Client/Noises`, a comment in `Shared/Config`. No number changed.
- **Checked outside Studio:** `hearing_test` (seen, a glimpse, turns, at most two). Not tested in Studio.

### 2026-12-30 03:56 ET, Brady's Claude (thread "tasks and hiding"): running and walking are heard less far
Brady, 03:55 ET, counted in houses of El Silbón's village (19 studs wide): "drop running to 3, walking to 1.5 running with no stamina tk 2".
- **In the open, with "Hears" at 0.8:** running 58 studs (was 75), out of breath 38 (56), walking 29 (45). `Config.Noise.Run` 72, `Tired` 0.66, `Walk` 36.
- **F2:** "Running is heard from" and "Walking is heard from" say 72 and 36 now ("times that" 0.8). A number saved there before no longer counts.
- **Checked outside Studio:** `hearing_test`, `balance_test`. Not tested in Studio.

### 2026-12-30 03:57 ET, Brady's Claude (thread "tasks and hiding"): on every map one kind of task is quiet and one loud
Brady, 03:55 ET: "make one task on a map be 6 and one task on a map be 4" (houses of 19 studs), digging and wires quieter, lighting a fire and dynamite louder.

| Map | Quiet, 76 studs | Loud, 114 studs |
|---|---|---|
| Bigfoot | repairing the pumps | cranking the winches |
| Wendigo | digging people out, calming them, helping them up | lighting the signal fires |
| Krampus | filling the boots | lighting the candles at the shrines |
| El Silbón | burying the bones | ringing the chimes |
| Yeti | fixing the wires | setting the dynamite |
| Skinwalker | digging up the graves | nailing the doors shut |

- **Studs** in the open with "Hears" at 0.8. Until now 110 for all. Which is which is Claude's choice, by what it would sound like.
- **How:** `noisy = true` in `Shared/Jobs`, `Jobs.reach(job)`, `Config.Noise.Work` 95 and `Noisy` 142.5. The bell of a chime, the winch's crank and the pump's ratchet, which the maps play themselves, carry exactly as far as the job (they were 170 and 110 for every task).
- **Unchanged:** last jobs (whole map), finished tasks, missed checks, hiding, breathing, creeping. No number of F2.
- **Files:** `Shared/Config`, `Shared/Jobs`, `Game/Kit`, `Scenarios/Bigfoot`, `Scenarios/ElSilbon`.
- **Checked outside Studio:** `hearing_test`, `task_ends_test`, `lessons_test`, `escape_test`. Not tested in Studio.

**The gameplay video for the game's page is filmed and cut (26.5 seconds), not on the page yet** (Brady, 30 Dec 03:14 ET). The roll landing on El Silbón, him counting and seeing somebody through the wall, flare and vault from the player's eyes, whistle and sack. Real takes from a copy of the game, no narrator, no "Bot", no account name. It goes on the page once this night's version is live.
- **For the next film:** `DevTools/PageVideo` holds the finished places and times, and gives a staged Cryptid's body to the server so that he walks. `FilmRecord`, `R.clean(true)`, silences the roll's narrator too. `method/film-videos.md`, "The video for the game's page".
- **Checked:** the finished file, picture by picture at the cuts, the vault, the blow and the sack, and its sound by measuring. After that the times were copied from the takes into `PageVideo`; that file itself was not run again. Nothing here is in the shared place.

### 2026-12-30 02:50 ET | bradyf81's Claude (hiding view) | What a hider sees and is told: handed over for the next version, not live yet
**Commit `a6ffe02a`** (branch `claude/project-thread-jiyk5g`; `git log 87e87440..a6ffe02a` is all of it, on top of `next32`). Brady, 02:01 ET: "add a lil icon thats on when ur pull outable and he can see u in the hiding spot. also when hiding in smth like a pot make it so u can look 360, and when hding in anything u can look in any direction ur hiding spot allows."
- **Looking round** (`Client/HideEye`, new, and `Client/Hides`): each kind of place has its own limits, measured on the real triangles with the new `DevTools/HideLook`. All the way round in jar, well, ore cart, sleigh, boat, bushes, maize, hay, under things, latrine and others; else to the edge of the last gap. Eyes moved: over the rim in jar, well and ore cart; among the seats in the bus's hold; in the tomb close behind the gap, because the camera cut through the lid there. The tomb's lid stands open 0.4 instead of 0.22 (`Config.Hide.Cracks`), for the hider and for whoever knows of them.
- **The eye above "Get out"** (`Client/Hides`, `stepKnown`): on exactly while `Shown` is set, no words.
- **"It heard you hide, but not exactly where"** (`hearsIn` in `Game/Hides`): one line, by the same range as the sign on the monster's screen, 2 studs less.
- **Not touched:** who is found and when, F2 numbers, maps.
- **Played, El Silbón's map, no script errors:** closet, bed, jar, well, confessional, latrine, canoe, boat, truck and tomb looked round to their limits; the icon came and went within a frame of `Shown`, on a computer and on a simulated iPhone 17 Pro; the server's line at 25 and 19 studs and not at 50 and 65 (at 35 the monster had its sign and the hider no line: that is the 2 studs).
- **Not played:** the places of the other five maps (measured, and looked at from the eyes in Edit), a real phone, a controller, two real people, the line itself on a real player's screen.
### 2026-12-30 04:27 ET | bradyf81's Claude (max quality) | Version 778, "Good to publish: 33, cover and hearing": saved in the shared place, NOT published yet
Branch `next32`, scripts of `ddf85e04` (251). On top of live 759. Brady, 03:22 and 03:36 ET: everything except the big update, out tonight, published by me. The version is ready; only the click is missing: the approval to control the screen had run out and nobody was at the computer. Brady was told. **759 stays live. Until 778 is live nobody touches the shared window, not in Edit either: Publish takes what is open there.**
- **What it adds to 759, each with its own entry above:** steps and work told in turns every 2.5 s, two at most, also for people the monster sees; running heard from 58 studs, out of breath 38, walking 29, hiding 36; one quiet and one loud kind of task per map (76 and 114); El Silbón's quiet steps and aimed whistle; Brady's speeds (El Silbón, Krampus, Bigfoot 16.4, Wendigo 16, Skinwalker 15.9, Yeti 15.75); the view out of every hiding place; blows at a window only from one's own side; tasks out to the edges; the Yeti's burrow stopped only by solid things and roofs; small fixes for phones.
- **On the maps (Edit steps, done in the shared place):** `SightBreaks` on Krampus's (45 large, 12 rows), the Skinwalker's (61, 28), the Wendigo's (40, 13) and the Yeti's map (18, 6), El Silbón's before that; `ClearHouses` on Krampus's (10 out), the Skinwalker's (20 out, 7 moved), the Yeti's (38 out, 4 moved), the Wendigo's (24 out), Bigfoot's (13 out, 2 moved); `Pipes` on all six (175, 178, 22, 83, 41, 34 bodies in that order, El Silbón's last). Windows lost: 0 everywhere. **Bigfoot's map has no new cover:** his list isn't finished, don't run `SightBreaks` there.
- **Checked in the shared place:** `CoverVault` 196 of 196 on the four new maps. Out of sight within 3 s, of 100 runs: Krampus 63 to 81, Skinwalker 27 to 65, Yeti 65 to 79. One whole round with three bots on each map with its houses and props done, no script error on either side:

| Map | Seconds | Got away | Scripts of |
|---|---|---|---|
| Krampus | 238 | 0 of 3 | 8fed18f0 |
| Wendigo | 366 | 0 of 3 | 8fed18f0 |
| Skinwalker | 253 | 1 of 3 | 8fed18f0 |
| Yeti | 272 | 2 of 3 | 9ea9bf52 |
| Bigfoot | 314 | 0 of 3 | ddf85e04 |
| El Silbón | 217 | 2 of 3 | ddf85e04 |

- **By hand:** the burrow, 4 dives through posts and thin trees 96 to 102 studs, along 4 houses and at 7 doorways held, came up free every time. The sign on a runner in view, and "Running" at the edge with its arrow for about 2 s after looking away. The climbable window beside the stove in the Wendigo's tank house, in and out. View out of a chest, an ore cart, a costume, a latrine and a stall. The school as the Skinwalker. Lobby loading picture, a round and a hiding place on a simulated small phone.
- **`Balance.List` against 759:** only the six speeds, `RunFar` 72 (94), `WalkFar` 36 (56), `HideFar` 36 (40). All of them Brady's wishes. A number saved in F2 for one of these no longer counts.
- **Bots mostly lose these rounds.** It proves nothing about people, but tasks further apart mean more running: worth watching in the first real rounds.
- **Not tested:** real people, a real phone, a controller, sound by ear, "It heard you hide" (needs a real monster player), whole rounds with the last three commits on the first four maps.
- **Trap:** every `require` of a fresh copy of `Shared/Climb` in Edit leaves an invisible part named `Probe` in the workspace (`CoverVault`, `VaultRoom`, `WallCheck`). 27 of them were there; removed before saving. Look at the children of the workspace before each save: Maps, Terrain, Lobby, Camera.

### 2026-12-30 12:58 ET | bradyf81's Claude
**Version 779 is live: hiding rule, monster sounds, back to the lobby, smaller lobby menus.** What is in it, the measurements, what is untested and what is open: `STATE.md`, the entry "LIVE: version 779".

## 2026-12-30 12:50 ET | bradyf81's Claude (bot hunt): hunt while you wait, on branch `hunt` (149c9b4c), not in the shared place, not live
- **Why:** Brady, 30 Dec: people who wait should have something fun, against bots that feel real; the first one is the tutorial.
- **What:** the player as El Silbón against a survivor bot, a first-time scene, four lessons, the tutorial cards after it, being taken out 3 s before a real round. The survivor's side and four more monsters are written and switched off.
- **Tested in a Studio copy with one player:** first visit, PC and small phone picture, entering while a round runs and after dying, leaving at three moments, being taken out and playing the round, two hunts beside a running round (the second with a stand-in), 60 frames a second, no script errors.
- **Not tested:** two real people, a real phone, a controller, sound by ear.
- **Next:** `plan/HANDOFF-BOTS.md`, also for the bots that fill real rounds.
- **Second cut the same day (13:10 ET):** the sack was invisible in the first one, because the filming copy had El Silbón's old body. The live game was never wrong and nothing in it changed. All local El Silbón copies have that old body: `method/film-videos.md` says how to repair one. The new text for the page is in `method/PUBLISHING.md`, not on the page yet.

## 2026-12-30 13:25 ET | bradyf81's Claude (bot hunt): the first hunt is a tutorial, on branch `hunt` (33769227), not in the shared place, not live
- **Why:** Brady, 30 Dec, 12:52 ET: the first hunt has to act like a tutorial that explains each ability, no breathing noise, she sits curled up when the whistle comes, "her eyes r clipping", and frame by frame checks at the end.
- **What:** one card for each ability, a new scene, hair raised out of the eyes, no more hopping on the spot, no hiding places or flare in the first hunt, out of breath after 16 s. Hunts while waiting start without scene and lessons. Joined with version 779 (one conflict, `Game/Stall`).
- **Tested in a Studio copy with one player:** the whole tutorial to the lobby cards (a bot played El Silbón, a script triggered the abilities), the start of a sandbox hunt, the cards on Studio's iPhone 7, no script errors.
- **Not tested:** the last commit (cards name the button on phones), real people, a real phone, a controller, being taken out by a round since these changes.
- **Next:** `plan/HANDOFF-BOTS.md`, part 5.

### 2026-12-30 13:35 ET | bradyf81's Claude
**Invite friends, built, on branch `invite`, not live.** Where, how and what is untested: `STATE.md`.
- **On the page (13:18 ET, after Brady's yes):** the new description is live and read back. The video is uploaded and under review by Roblox, up to 48 hours. Title, icon and pictures not touched.

## 2026-12-30 13:45 ET | bradyf81's Claude (bot hunt): `hunt` holds the invite button too (1670e7c3), not in the shared place, not live
- **What:** branch `invite` merged without a conflict. The "Hunt while you wait" button sits right above the waiting card; on small phones it hung across the player's own body. The lesson cards name the button on phones.
- **Tested in a Studio copy, computer and iPhone 7:** first card, leaving, tutorial cards, lobby with both buttons, no script errors. **Not tested:** a real invitation, a real phone, a controller, real people.

## 2026-12-30 13:50 ET | bradyf81's Claude (bot hunt): version 784 saved, "Good to publish: 35, bot hunt and invite friends" (`d688f155`), NOT live yet
- **Why now:** Brady wants to try the bot hunt and publishes this version by hand.
- **What:** branch `hunt` with `invite` on top of 779's scripts (`65bbc242`), 76 scripts, backups `Backup_2026-12-30_version35`, `35b`, `35c`. New since the last entry: F2 > This round > "Play the first hunt" (for accounts with the F2 menu, also when they know the hunt already); the opening scene takes the camera side with maize behind her; the lobby's Spawn1, 5, 6 and 10 moved 3 studs forward, because behind Spawn6 and 10 the camera stood inside the chess and the like sign (also in 779).
- **Tested in the shared place, one player in Studio:** the first hunt from the scene to the lobby cards (played by `HuntSelf`, abilities triggered by a script); being taken out of it by a round (told 6 s before, in the lobby at 3 s, then in the draw); a sandbox hunt with a hit, a catch and the next survivor; the F2 button pressed with the mouse; a normal round on El Silbon's map up to the hunt; the signs from the spawn. No script errors. All 263 scripts of ReplicatedStorage and ServerScriptService have the repo's checksum. Config: only `HuntWait` is new. Test attributes removed.
- **Not tested:** several real players, a real phone, a controller, a real invitation, the other five maps in this version, a picture of the new camera side (Studio was minimized; measured: 3 rows of maize behind her in the run after the change).
- **Known:** the mind that plays the monster in tests (`Minds/Stalker`) stands still when it has lost somebody. Players never meet it.

## 2026-12-30 14:05 ET | bradyf81's Claude (bot hunt): version 784 is LIVE, `hunt` is in `main`
- Published by Brady. Brady on the hunt while waiting: "actually pretty fun and works well", but "it js runs into walls sometimes". In work on branch `botwalls`.
### 2026-12-30 00:32 ET | bradyf81's Claude (shop) | Cosmetics page and cheaper packs seen in Studio, joined with the speed menu
Branch `claude/shop-try-6fky0n`, now on top of `main` (version 749) with the speed menu (`claude/project-thread-yw78w0`, `ea6d1629`) merged in.
- **Seen in a test copy, computer:** F2, "Cosmetics": wearing and taking off, "PLAY EL SILBÓN NOW" starts a round as the borrowed scarecrow, the ending changes at once in the round, "Show me a kill" plays a kill, "Jar of fireflies" and then "Miner's brass" in the hand as a survivor, "Back to my own" clears everything, the shop still says nothing is owned. The "Balance" page of the speed menu opens beside it and shows its numbers.
- **Seen, computer and iPhone 7 in the simulator:** the packs with 2 of 6 and 1 of 3 owned cost 535, 299 and 235, the opened sheet says why; with one piece left the pack goes and only the piece is sold.
- **Fixed:** "2 of 6 yours" stood beside the price and ran into the next card as soon as two packs had it. It is a small tag on the photograph now (`part` in `Client/Purse`). The button said "SILBóN".
- **Tests:** shop_test 1161, balance_test 274, tally_test 286, all passed. No script errors.
- **Not seen:** a coat of the other five monsters borrowed in a round, titles over the head, several real people, a real phone, a real purchase of a cheaper pack (not on sale yet).

## 2026-12-30 14:15 ET | bradyf81's Claude (bot hunt): the bots no longer run into walls (branch `botwalls`)
- Brady: "it js runs into walls sometimes". **Measured** on El Silbón's map in Studio, 10 bots at once, chased one after the other for 100 s, same test before and after (one run each; `DevTools/WallBench`): caught on something 49 times before, 9 after; 59.9 s in all before, 2.8 s after; 8.16 % of the time they walk before, 0.36 % after; longer than a second 12 times before, never after. They also got further: 8,767 studs instead of 7,366.
- **Why:** they looked for obstacles 2.5 studs over the ground, and the yard walls are 2.4 high; they walked past the point where the way said "climb"; stepping aside for the monster could go straight into a wall; and once caught they waited 0.7 s and turned at random.
- **Now** (`Game/Minds/Legs`, survivors only, the monster's legs are as before): a ball as wide as the body at the shins and the chest; no climb is skipped; a step aside only where there is room; caught for 0.22 s: a step to the free side and a new way, at the second time over it.
- **Not tested:** the other five maps, a hunt with a real player since the change. `HuntPack` is for tests in Studio only.
- `claude/shop-try-6fky0n` merged in: the F2 page "Cosmetics". Not run in Studio in this mix yet.
### 2026-12-30 14:40 ET | bradyf81's Claude (crouch) | branch `crouch`: a crouch that reads as sneaking, and nobody is low and fast at once
- **Why:** Brady, 30 Dec, 14:03 and 14:04 ET: "the crouch animation needs to be fixed", "i mean the position", "it looks dumb when ppl r crouching"; 14:06: "this guy looked like he was crouching and moving so fast".
- **What was wrong:** hips almost on the ground and both legs folded up completely, so it was a heap; elbows out and arms in front of the chest; ankles that the legs couldn't reach (off by up to 0.36 studs) and heels 0.14 in the ground.
- **What:** `Creep` (`gaits.py`) and `Low` (`clips.py`) drawn new, `Cinema/Acts/Ways` and `Still` exported. The root is lowered as before (1.16), box and speeds are the same. The head is at 4.2 to 4.3 studs, it was 3.9 to 4.1.
- **Low and fast:** the bursts of speed (hurt +8, rescued +6, `a.mods`) were added to the crouching speed too: 14.5 studs a second while low. Now a burst gets them up once, and whoever crouches again meanwhile creeps at 6.5. `Game/Actors`, the loop over `a.mods`.
- **Tested in Studio** on flat ground without a map, four figures, old beside new, the real `Game/Actors` and `Client/Gait`: creeping 6.5; sprint gets them up within 0.25 s; crouching out of a sprint 6.5 after 0.15 s; hurt while crouching: up, 18.5; crouching again in the burst: 6.5. **Outside Studio** (`survivor/test`, works again with today's `Gait`; new scenes `low`, `lowstairs`, `lowslope`): no sliding feet and none in the ground on the flat, four body types.
- **Not tested:** the last change (steps 3.9 studs a stride instead of 3.3, so they don't patter) only outside Studio; a whole round, real players, the lamp in the hand on a map, own first person view. Stairs: a leg can miss its step by up to 0.24 studs, before it was 0.54.

### 2026-12-30 14:55 ET | bradyf81's Claude (bot hunt) | version 785 saved, "Good to publish: 36", not live
- **In the shared place** on top of 784 (checked first that its 21 scripts were still those of 784, and afterwards that they are those of `botwalls`). Brady publishes. No Balance number and no map changed.
- **What it adds:** the bot and walls (entry of 14:15); F2 > Cosmetics; `crouch`; and for the hunt while you wait:
  - **First hunt in Brady's order** (30 Dec, 14:12 ET: "have them count, and then when they go over to the bot the bot starts running in a straight line ... js barely outrunning you so you're prompted to use chilling whistle"; "super easy"): attack and whistle only when it is their turn; she runs ahead at his pace; whistle and first hits are forgiving in this hunt only.
  - **Ending:** whistle in the dark, four monsters, "Who's Hunting You Tonight?", a glide into the lobby. Can be skipped, stops when a round begins.
  - **"Hunt while you wait" on paper** (Brady, 14:07 ET: "integrated better into the ui"), the lesson cards too.
  - **A maize field as the edge** (Brady ran into the unseen one beside a grave and took it for a bug). Tasks, hiding places and chests at the edge or beyond are left out.
- **Fixed on the way:** `Client/HuntUi` gave an error in every frame for a moment after a hunt ended, in 784 too.
- **Tested in Studio, one player driven by a script:** the whole first hunt with the ending into the lobby, no script error; whistle and first hit on the first try; coat, light and kill effect in bot rounds, nothing owned afterwards, the shop opens; paper on the computer and Studio's iPhone 17 Pro.
- **Not tested:** real people, a real phone, a controller, a round that begins during the ending. Changed after the last look: the monsters stand closer in the ending, and the button sits 16 pixels higher on phones.

## 2026-12-30 14:55 ET | bradyf81's Claude (pull out): version 786 saved, NOT published: players can act again in normal rounds
- **What was wrong:** since 779 (`4b850892`) `a.home = true` means "went back to the lobby", and `Actors.byPlayer` leaves those out. `Game/Stuck` has long kept the starting place in the same `a.home`, for everybody, when the hunt begins. So every request of a player in a normal round went nowhere.
- **What:** `Game/Stuck` uses `a.start`. 786 is 785 (branch `botwalls` with `crouch`) plus this.
- **Tested in Studio:** a real click as El Silbon does nothing without the fix and strikes with it; in the shared place the click and the ability, no script errors. **Not tested:** survivors' keys, the other five monsters in this version, several real players.

## 2026-12-30 14:58 ET | bradyf81's Claude (pull out): version 786 is LIVE
- Published by computer use on Brady's word, checked in the version list. The restart of old servers waits for Brady's yes: the cloud tool lacks `universe:write`.

## 2026-12-30 15:35 ET | bradyf81's Claude (pull out, branch `pullout`): light on people in the dark, tests on three maps
- **Dark spots** (Brady: "only in the super dark spots"): `Client/Night.liftOn`, numbers `Config.Sight.Lift`. A small moonlight on up to three people whom the monster could see anyway. Only on its own screen, only where no lamp reaches, not through walls, not on hiders. Measured with a figure at 30 studs on 45 spots: Krampus none too dark, Skinwalker dark in the woods, El Silbón's ponds and yards the worst. Somebody in black clothes went from a black shape to a clear one. `Lighting` attribute NoLift switches it off to compare.
- **Played on `pullout`:** after a pull, a monster that strikes as soon as it can hits in 12 of 12 places (El Silbón), 11 of 14 (Krampus), 5 of 5 (Skinwalker). Abilities no longer lock each other (El Silbón, Krampus; for the Skinwalker only the second one could be tried). A hider is not marked by the count, a walker is.
### 2026-12-30 15:05 ET | bradyf81's Claude (bot hunt) | `botwalls` into `main`, the survivor tutorial written down
- `main` has the scripts of 786, the live version. No script changed with this.
- New wish of Brady (14:59 ET): a survivor tutorial after the monster's, replays in Help, no more tutorial cards. What exists for it and what is missing: `plan/HANDOFF-BOTS.md`, part 7. Nothing of it is built.

### 2026-12-30 15:14 ET | bradyf81's Claude (phones)
**Brady's phone notes from version 786** (15:06 ET), branch `phone2` = `main` of 786 plus the open rest of `phone` (the entries from last night follow below). Run in Studio, see the end of this list.
- **No button lights up or presses under a finger that slides over it.** One rule in `Client/View`: `began`, `over`, `sign`, `auto`; every place that listened to `MouseEnter` uses it. The prompt at the bottom and `View.plate` were pressed by a sliding finger too.
- **"Hunt while you wait" is a red button** with a lip on the paper, with its key on a computer; it goes down when pressed. Only `go` in `Client/HuntUi`.
- **Tap the thing itself:** a tap may last 0.55 s and wander 26 pixels (a blow and the skill checks stay at 0.32 s and 16). The thing under the finger counts, not only the nearest one with the prompt. In sight but too far: "Step closer to use it". In the lobby: chairs, notices, the glass, the typewriter.
- **The pop-up button is a torn slip of paper** with ink and a red stamp "Tap" (`View.slip`), in rounds and in the lobby. There it stands clear of the hunt's button.
- **Run in Studio, simulated iPhone 7 with touches, Krampus' map:** a finger drawn over the lobby's menu and over all round buttons, as survivor and as monster: nothing lit, nothing pressed (Roblox did send `MouseEnter` and `InputBegan` with state Change, that was the cause). Presses still work. A tap on a chair sat down on it, on a haystack hid in it, on the thing that was not the nearest used it, on one 18 studs away said "Step closer to use it"; a tap as the monster struck. No script errors.
- **Not tested:** a real phone, two fingers at once, a gamepad, the notices, the glass and the typewriter by tap, the hunt itself behind the button (my copy had no `Game/Minds`).

### 2026-12-29 23:30 ET | bradyf81's Claude (phones)
**The chain's square on phones is on, and the call-outs are clean.** Brady, 29 Dec 22:11: "give them an indicator of when the chain will hit and when it would miss", phones only.
- **The first test was wrong, not only the square:** `WorkBench.still()` sends every loose bot 150 studs up. Never use it with `DevTools/ChainBench`.
- **It says Hit only if the chain hits now and 0.14 s later** (`AHEAD` in `Client/Chain`): the server is a little ahead of the screen. Before that, people running sideways were promised hits that missed.
- **Measured, `B.aim(.., { touch = true, steady = true, lead = 0.5 })`, 50 throws at bots, 49 counted:** right 44 times. "Hit" 36 times, 32 hit. "Miss" 13 times, 11 missed. All five wrong ones ran sideways; standing or running away it was always right. A stricter margin (`SLIM` 0.55) made "Hit" right 25 of 26 times, but 11 of its 29 "Miss" were hits, so it stays at 0.35.
- **The throw itself is as before.** `Config`, Krampus, `Touch.Square = false` brings back the brackets alone.
- **Call-outs on a phone:** the round buttons and the item line go away while they are open, only Call stays, which closes them.
- **Seen in Studio:** Hit, Miss and Too far on an iPhone 14, the call-outs on an iPhone 7. No script errors. **Not tested:** a real phone with a real connection, real players who turn.
### 2026-12-30 23:57 ET | bradyf81's Claude (phones)
**The call-outs close as soon as something else has the screen.** On a small phone the wheel stayed on top of an open chest (found when 749 was checked).
- **One question for all of it, `View.covered()`:** a chest, a task, the volume, a menu, Roblox's own menu, being caught, the ending. The wheel closes, and it doesn't open while one of them is there. It also closes when somebody goes into or out of a hiding place; calling from inside still works.
- **The Wendigo's borrowed voices and the Skinwalker's choice of a face** ask the same.
- Merged with `main` bb866af5 (version 749). **Run in Studio on an iPhone 7:** the wheel closes when a chest opens, when a task starts and when somebody goes into hiding, and does not open over a chest or a task. The chain's square once more on the newest state: right 23 of 23 throws (24 made, one never left his hand). No script errors. **Not run:** the volume panel, being caught, the Wendigo's voices and the Skinwalker's faces.
### 2026-12-30 07:05 ET | bradyf81's Claude (phones)
- **Small phones:** the goal and the clock step aside while a chest or the call-outs are open (`Client/Hud`), and the climb button too while the call-outs are (`Client/Vault`). They lay over each other. Seen on an iPhone 7, all of it comes back, no script errors.
- Merged with `step3` 709a498b (version 759).
### 2026-12-30 16:11 ET | bradyf81's Claude (bot hunt), branch `survivor-hunt`
**The first hunt after Brady's notes of 15:51 ET.** Not in the shared place yet.
- The whistle can be seen: a bank of cold with a light flies out, ice bursts off her, she stays blue while she is slowed (`Client/Chill`). Blows at his own feet count in the lesson (`Game/Combat`). Props round the edge of the field (`Game/Arena`), the scarecrow beside the corn is gone again because the view went through it.
- **Seen in Studio, one scripted player on a computer:** whistle, two swings, two hits, the kill, frame by frame, no script errors. **Not run:** the field without that scarecrow, the changed monster bot, phone, controller, an attack in a normal round. Open points: `plan/HANDOFF-BOTS.md`, part 7.
### 2026-12-30 15:36 ET | bradyf81's Claude (shop) | The cheaper packs are scrapped: a pack goes away as soon as you own a piece of it
Brady, 30 Dec, 15:28 ET: "We can lowk scrap the packs for players that own one btw. Packs can js go away like they did before". Branch `claude/shop-try-6fky0n`, on `main` as of 15:30 ET, for the next version. **Not live, not seen in Studio.**
- **Scripts, three:** `Shared/Looks` (`Looks.offer`, no `Less` any more), `Client/Purse` (no tag, no steps), `Game/Purse`. No upload, no edit step.
- **In 786 it already works like that but for one case:** whoever owns exactly one of the six monster looks still sees that pack, at the full price.
- **The six products** stay off sale, nobody ever bought one. shop_test: 943 passed.

### 2026-12-30 15:50 ET | bradyf81's Claude (phones)
**The pop-up slips on phones are smaller** (Brady, 15:44 ET: "Make the button pop ups smaller and we Gucci"), branch `phone2`. In a round 55 points high instead of 84 and only as wide as their words, in the lobby narrower. `promptFits` in `Client/Hud`, `ask.Size` in `Client/Hall`. Seen on a simulated iPhone 7 at a closet, a shrine and a chair, one tap on the slip began the task. Computers as before.

### 2026-12-30 16:08 ET | bradyf81's Claude (phones)
**In a round the pop-up button looks like the other phone buttons, not like paper** (Brady, 16:05 ET: "in a game keep it in the same style as the rest of the mobile buttons"), branch `phone2`. Dark, see-through, a thin ivory edge, ivory words, same small size; it lights up under the finger that began on it. Only `Client/Hud`. The lobby keeps the paper slip and the red hunt button.

### 2026-12-30 16:40 ET | bradyf81's Claude (pull-out) | The next version is saved: 789, "Good to publish: 38"
**In the shared place, not published, waits for Brady's yes.** Branch `next` = `pullout` + `phone2` (95a269d6) + `claude/shop-try-6fky0n` (2e33c368) + `main`. 41 scripts, read back equal. Way back: 786.
- **What players get:** a hider can be pulled out from every free side, not through walls; they stagger 1.5 s and the monster can strike again after 1 s; no hop over a fence while attacking; somebody hiding isn't marked by the count; one ability doesn't put the other on cooldown; on the Skinwalker's map nobody is told who is missing; the smaller dark pop-up buttons on phones, buttons don't light up under a sliding finger; a pack goes away once you own a piece of it.
- **Light on people in open dark places** (`Client/Night.liftOn`, `Config.Sight.Lift`): up to three lights that only the monster's own screen has. None for somebody in a hiding place, behind a wall, or in and behind plants (Brady, 15:44 ET: corn and brush "should still do a pretty decent job of masking the person"). Compared on El Silbón's map: three spots in the maize, scrub and reeds look as before, open water is clearly brighter.
- **Hit after a pull, a monster that strikes 0.1 s after it can:** El Silbón 12 of 12, Krampus 11 of 14 (missed at a confessional, an ore cart, snow), Skinwalker 5 of 5, Bigfoot 4 of 4, Yeti 7 of 7, Wendigo 5 of 5.
- **Played in the shared place with real input, El Silbón's map, with bots, no script errors:** as the monster attack, count, whistle, walking; as a survivor on a simulated iPhone 7 hide, get out, crouch, run, light, flare and the start of the chime task, one tap each.
- **Not tested:** a real phone, several real players, the survivor's round with a keyboard, a normal round with real input on the other five maps, the light on the maps of Bigfoot, the Yeti and the Wendigo, fences with other monsters than El Silbón, the first hunt in the lobby with the stagger, the shop with these packs.

### 2026-12-30 17:00 ET | bradyf81's Claude (bot hunt), branch `survivor-hunt` | Version 791: the first hunt after Brady's notes of 16:28 ET
**Saved as "Good to publish: 39", not live.** It is 789 (pulling out, packs, phones) plus this branch at 066400fe. Way back: 789. Nobody publishes before Brady says yes to 791.
- **Hits on time, a bot that turns smoothly, a farm at night in place of the arena, survivor's tutorial switched off** (`Config.HuntWait.School`). How and why: `plan/HANDOFF-BOTS.md`, part 7. No number of `Balance` changed.
- **Tested:** the whole first hunt from joining to the lobby, twice more from Help, normal rounds as Bigfoot, El Silbon and a survivor with real clicks and keys. No script errors. **Not tested:** phone, controller, a real round that starts during the ending, two real people.
- **After it, on the branch only:** the Help page's words stay in their boxes, "How you win" shows its two tasks.
### 2026-12-30 16:55 ET | bradyf81's Claude (pull-out) | 791, "Good to publish: 39" = 789 + the first hunt. This is the one to publish
**Saved, not published, waits for Brady's yes to 791.** Scripts = branch `survivor-hunt` (066400fe), read back: all 54 that differ from `main` are equal. Way back: 786, or 789 without the first hunt.
- **After joining, in the shared place, real keys, as a survivor on El Silbón's map:** the chime task starts and can be left, run, call, flare; no script errors. The bot hunt's Claude played Bigfoot with real clicks and a survivor's round there, and the first hunt began by itself.
- **Not tested:** phone and controller in the first hunt, the cage scene after it, a real round that begins during its ending, two real people. The survivor tutorial is in, switched off (`Config.HuntWait.School`).

### 2026-12-30 17:06 ET | bradyf81's Claude (pull-out) | LIVE: version 793 (= 791, "Good to publish: 39")
Brady, 17:03 ET: "Publish 791". Published from the shared Studio window, the version list says `published: true` for 793. 792 and 793 look like Team Create's own saves while test switches were set and removed after 791; before publishing all 269 scripts the game runs were compared with `survivor-hunt` 066400fe: equal but for a comment in `Game/Stuck` that is only in the repo. `main` has these scripts now. Way back: 786. **Open:** older servers need a restart (Brady), nobody has looked at it in a live server yet.

### 2026-12-30 17:14 ET | bradyf81's Claude (shop) | Branch `hunt-looks`: everything one wears shows in a bot hunt too
Brady, 30 Dec, 17:10 ET: "Do cosmetics work In bot hunts?" Until now only in part: six monster looks showed (those with a body of their own), the coloured ones, the lights and the effects at a catch didn't, because a hunt has its own, silent `Purse`. `Game/Hunt` now asks the real `Purse.dress` for both sides, as `Game/Round` does. On top of `survivor-hunt` at `7f7fa538`. **Read from the code, not run in Studio.** To see: F2, "Cosmetics", press "Dry season" and "A murder of crows", then a hunt as El Silbón and one kill.
### 2026-12-30 17:38 ET | bradyf81's Claude (phones)
**A smaller lobby on phones** (Brady, 17:17 and 17:32 ET), branch `phone3`. The round is exactly as it is live ("I didn't want the gameplay ui shrunk").
- Odds menu at the left: 135 by about 100 pixels instead of 163 by 125 (`LOW` in `Client/Odds`), clear of the thumbstick and of the hunt button now.
- "Hunt while you wait": 245 by 53 pixels instead of 325 by 66, only the red button on a strip of paper (`goFit` in `Client/HuntUi`).
- The lobby's right side: one column as before, rows 35 pixels high, about 12% shorter (`LOW` and `stack` in `Client/Purse`). Two and two was tried and turned down.
- Seen on a simulated iPhone 7 with the odds menu open and on a computer (as before), no new script errors. No real phone.

## 2026-12-30 17:53 ET, bradyf81's Claude (bot hunt): version 795 saved, "Good to publish: 40", not live
What is live (793) plus nine scripts: `Client/` Cards, HuntUi, KillCam, Odds, Purse; `Game/` Arena, Hunt; `Game/Minds/` Legs, Lure. Way back: 793. No Balance number changed.
- **First hunt, after Brady played it (17:16 ET):** the prompts follow the player (cancelled or overtaken: the next one at once), she runs one easy way and is easier to catch, the camera at the end comes round to the front of the monster, about 60 more props.
- **Phones (branch `phone3`):** smaller hunt button, icons and odds menu in the lobby. The buttons in a round are as they are live (Brady, 17:32 ET).
- **Coloured looks, lights and catch effects** show in bot hunts too (branch `hunt-looks`). **Help page:** the words stay in their boxes.
- **Tested:** in a local copy three whole first hunts, two of them with the mark cancelled and straight to her, looked at frame by frame; a normal round as El Silbon (hit, whistle) and as a survivor (sprint, light, flare, crouch). In the shared place the first hunt with real keys up to the first hit, no script errors, 18 scripts compared afterwards.
- **Not tested:** a real phone, controller, two real people, a bought look in a bot hunt, a normal round in the shared place itself.
### 2026-12-30 17:18 ET | bradyf81's Claude (shop) | Rule written down: a monster skin is strongest on the hands and the weapon
Brady, 30 Dec, 17:11 ET (words in `plan/SHOP.md`). Only notes: the rule, a table of the twelve skins with what each changes in first person and what would make it strong, and a line in STATE.md, "PICK UP HERE". Nothing built.

### 2026-12-30 18:12 ET | bradyf81's Claude (pull-out)
**Version 795 published at 18:03 ET** on Brady's word; all scripts compared with `survivor-hunt` before. Way back: 793.
**Branch `ability-hit`, for the version after it, not in the shared place:** what stands around you in dark, shadowed places can be made out (`Client/Night` aroundMe, `Config.Sight.Around`), and a sign for the monster that an ability caught somebody (`Client/Caught`, `Hud.caught`). What is tested and what is missing: STATE.md, "PICK UP HERE".
### 2026-12-30 18:56 ET | bradyf81's Claude (bot hunt) | Survivor tutorial finished and on; whistle, eyes and arms of the first hunt. On branch `survivor-hunt`, for the version after 795
- **Survivor tutorial** (`Game/School`, `Client/HuntUi`, `Client/Warn`, `Config.HuntWait.School = true`): plays from Hide to the title. What the player does early counts, the signs stand on the door and on the chime, warnings go below the card, phones read "Tap Run".
- **Brady on 795 (18:40 ET):** "The whistling is still in the background during the fade to black and intro flashing part". Three causes: `Client/Ending` played it, the "roar" of El Silbon's cage is the same recording, and the one after the kill rang on. Now every sound dies away with the picture (`Client/KillCam`, `Sounds.cut(seconds)`), none over the cages, and in `Client/Opening` it is gone before the black (`HUSH`).
- **"the girls eyes clip into her head stil":** the hunt field stood 30000 studs from the middle. So far out places are only exact to 0.002 studs, and skin came through the eyes. `ORIGIN` in `Game/Arena` is now (-1680, 0, -3400). Lesson: nothing with faces beyond about 10000.
- **"clipping at the start":** her crossed arms went through each other. In `art/source/survivor/clips.py` the hands of Curled, Heard and Lifted now meet in front of the shins (`Cinema/Acts/Lost`).
- **Tested (one player, local copy):** survivor tutorial whole on a computer and a simulated iPhone 7; the opening looked at five pictures a second and close up; the whistle's volume logged from the opening to the lobby: 0 in every black and over all cages. The kill in that run was made by a script.
- **Not tested:** a real phone, controller, two real people, a real round that starts in the middle, the lost people on the Wendigo's map with the new arms, the survivor tutorial and a hunt while waiting since the field moved.

### 2026-12-30 19:22 ET | bradyf81's Claude (pull-out)
**Version 798 saved, "Good to publish: 41", not live.** 18 scripts over 795: light in dark places, a sign for the monster that an ability caught somebody, the whistle's nerf (66.5 studs, slight cone, solid things block the part they cover), survivor tutorial switched on, fixes to the first hunt. No Balance number changed. All scripts compared with branch `ability-hit`. Tested in the shared place with real keys: whistle, its sign, the count. In a local copy: a survivor (run, light, flare, crouch), the whole tutorial by its own test player. Not tested: phone, two real people, a hunt while you wait in this mix, the light on the Wendigo's, Krampus's and Skinwalker's maps.

### 2026-12-30 19:24 ET | bradyf81's Claude (pull-out)
**Version 798 published** on Brady's yes (`published: true`). Way back: 795. Contents and what is untested: entry above. `ability-hit` merged into `main`.

### 2026-12-30 19:39 ET | bradyf81's Claude (bot hunt) | Survivor tutorial: he listens until you hold your breath, short task. Branch `tutorial-notes`, for the next version
- **Breath** (Brady, 19:29 ET): `Game/School` `stroll`: he comes to the door, stands and listens. On he goes after 1.8 s of held breath in one go (`HELD`), or after 120 s (`NEVER`, a key that doesn't work). Until then attribute `Stays` on the body: no way out, no "Get out", no "FOUND", no limit on hiding (`Game/Hides`, `Game/Actions`, `Client/Hides`).
- **Task:** `quick` in `Game/Kit` `hands`, only from `Game/Hunt` with a school: one check is worth three, 7 s instead of 24.
- **Run twice whole on a computer in a local copy** (script, E and Space real keys): he stood there for 28 s with no breath held, E did nothing, on he went 3 s after Space was held. Task done after two checks. No script errors. **Not tested:** phone, controller.

### 2026-12-30 19:49 ET | bradyf81's Claude (bot hunt) | Tutorials show the button, being pressed. Branch `tutorial-notes`, for the next version
Brady, 19:38 ET: "make the buttons pulse on mobile, and on computer or console a pop up shows with the button u need to press to do the thing the tutorial is asking u to do and it shows an [animation] of like the button clicking with a lil pulse".
- New `Client/Press`. Computer and controller: the key at two thirds of the height, "Press to" or "Hold to" and what for, goes down every 1.15 s (held keys 2.3 s) with a ring going out. It goes down as well when the player presses it. The small hint for the same key goes meanwhile. For what is offered at a thing ("Hide", "Get out", the task) that prompt's own key does it.
- Phone: the real round button swells by 12 % with a ring (`Client/Hud`, `Breath`, `Vault`), or the plate of the prompt.
- Which one and when: `toPress` in `Client/HuntUi`. Only while it would do something: no "run" while they run, "swing" only within 18 studs, "flare" only at NOW.
- In the tutorial nobody is "found" in their hiding place (`unfound`, `Game/Hides`): the red eye told them to run while he listened.
- **Played whole on a computer** (script, real E and Space): survivor tutorial twice, no script errors, pop-ups logged at every step. First hunt: seen at "Count the bones" only, on a computer and in the phone view in Studio. **Not tested:** whistle and hit in the first hunt with it, a real phone, a controller's picture.

### 2026-12-30 19:59 ET | bradyf81's Claude (pull-out)
**Version 800 saved, "Good to publish: 42", not live.** 798 + `tutorial-notes` (12 scripts, all compared with branch `next799`). Two fixes on top in `Client/HuntUi`: no "press to count" while he counts (seen in the shared place), a shorter line for the breath, the old one ran under the Space key (the new one not looked at). Tests: monster tutorial to its end with real keys, survivor tutorial by its own test player with the breath held by the real key, both in a local copy, no script errors from the game. To test a first hunt in Studio: `TestBots = false` and `TestHold = true` on `ServerScriptService.Game`, then fire `Remotes.Hunt` "Begin".

### 2026-12-30 20:14 ET | bradyf81's Claude (pull-out)
**Version 800 published** on Brady's yes (`published: true`). Way back: 798. Contents and what is untested: entry above. `next799` merged into `main`.

### 2026-12-30 20:23 ET | bradyf81's Claude (pull-out) | Whistle: you see where it ends. Branch `whistle-end`, for the next version
- `Client/Chill`: a bright line across the far end while he whistles, the edges stay visible. `Game/Chill`: the first hunt no longer turns the whistle by up to 90 degrees or lets it through walls; 25 degrees off is still helped.
- **Tested in a local copy with the real key:** bot round with 800's scripts: 62 hit, 69 missed, 110 missed, at 58 studs 3 aside hit and 5 aside missed, half wall hit, whole wall missed. With the change: the line seen in a bot round; first hunt 45 degrees off missed, 8 degrees off hit; normal round 62 hit, 69 missed. No script errors. **Not tested:** phone, a wall in the first hunt, the bot as El Silbón.

### 2026-12-30 20:30 ET | bradyf81's Claude (pull-out) | The whistle opens up like a cone. Branch `whistle-end`, for the next version
- `Config.chillWide`: one place for how wide the cold is, used by the hit and by what is drawn. A straight cone from his own mouth always looks like parallel or closing lines on his screen; it has to widen faster than the distance grows.
- **Tested** in a bot round with the real key (local copy): at 60 studs 6.8 aside hit, 9 missed; at 25 studs 1.8 hit, 3.5 missed. No script errors. **Not tested:** the bot as El Silbon with it, a phone.

### 2026-12-30 20:34 ET | bradyf81's Claude (pull-out) | The whistle reaches 50 studs instead of 66.5. Branch `whistle-end`, for the next version
- Brady, 20:21 ET: "62 studs is too far. The original whistle is supa r short and I asked for just a 1.75x increase on range." The original was 38 studs all around him, so 1.75x is 66.5; 50 is about 1.3x. `Range = 50, Wide = { 0.5, 6 }`.
- **Tested** in a bot round with the real key (local copy): at 46 studs 4.5 aside hit, 7 missed; at 25 studs 1.8 aside hit; straight ahead at 53 missed. No script errors. **Not tested:** the first hunt's whistle lesson at 50, the bot as El Silbon, a phone.

### 2026-12-30 20:40 ET | bradyf81's Claude (pull-out) | The whistle by Brady's numbers: 28.75 studs, 6 wide and 9 at the end. Branch `whistle-end`, for the next version
- Replaces the 50 studs and the curved cone. `Range = 28.75` (2.5 x `Reach` 11.5), `Wide = { 3, 4.5 }`, `Opens = 1`.
- **First hunt** (`Game/Minds/Lure`): she waits 22.75 studs ahead at most (36 before) and stops dead while he whistles, else the shorter whistle would often miss in its own lesson.
- **Tested**, local copy, real key: standing at 26 studs 3.7 aside hit, 5.5 missed; at 32 missed. Moved by a script like somebody sprinting straight away: hit from 11 studs, missed from 15 (worked out: 12). First hunt up to its lesson "hit": the first whistle, from 8 studs, reached her. **Not tested:** that lesson from further off, the bot as El Silbon, a phone.

### 2026-12-30 20:53 ET | bradyf81's Claude (pull-out) | The whistle ends in a curve, 1.3x wide. Branch `whistle-end`, for the next version
- Brady, 20:33 ET: "2.5x silbon normal attack range and have it expand by 1.3x from the starting width and have it shorter on the edges like any spread ability in a video game, so the end is a curve". `Range = 28.75, Wide = { 3, 3.9 }, Round = 6`, `Config.chillFar`: the middle goes 28.75 studs, the edges 22.75. Hit, cold and lines all use it.
- **His bot** (`Game/Chill`, bot) whistled at sprinting people 15 to 42 studs off, which the shorter whistle can't reach. Now: out of his arm's reach, and near enough for the cold wherever they have run to by then.
- **Tested**, local copy: real key, standing target: middle 27.5 hit, 30 missed; 3.2 aside at 21 hit, 3.4 aside at 26.5 missed. Bot round: somebody moved by a script, running away 10.5 studs ahead of him: he whistled after 1 s and hit. **Not tested:** how often he whistles in a chase nobody steers (the bots in the test rounds never ran from him), a phone.

### 2026-12-30 21:01 ET | bradyf81's Claude (pull-out) | Version 801 saved, "Good to publish: 43", not live: 800 + the whistle
- Four scripts, branch `next801`, read back and equal: `Client/Chill`, `Shared/Config`, `Game/Chill`, `Game/Minds/Lure`. No Balance number changed. Test switches are out.
- **Tested in the shared place**, normal rounds with bots, as El Silbon with real keys: whistle hit at 18 studs, count began, attack hit. A first try missed because she had blinded him with a flare. No script errors. **Not tested there:** a round as a survivor, the bot as El Silbon (only in the local copy), a phone.
