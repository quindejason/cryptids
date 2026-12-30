# Game guide: what Cryptids is and how it plays

> **Newest rules, they win over everything older here: [Brady's playtest, 28 Dec 2026](plan/PLAYTEST-RULES-2026-12-28.md).** 

This is the design as it stands now. Edit it in place when the design changes, and put the history in `CHANGELOG.md`. The look and sound are in `ART_DIRECTION.md`.

**The wider plan** Brady shared is in [`plan/`](plan/README.md). It disagrees with this page in places, and `plan/COMPARISON.md` lists where. **Since 24 Dec 2026 Brady's design decisions count for both:** quindejason agrees with them (Brady: "assume he agrees with ewvrrthing I say").

**Decided** means quindejason said it. **Built** means it exists in the Studio place; where quindejason didn't choose the detail, it is Claude's default and easy to change. **Proposed** means Claude suggested it and quindejason hasn't confirmed it: move it to Decided once they say yes.

On 23 Dec 2026 quindejason asked for "a rough draft of cryptids" with "the maps and all the mechanics", so the proposals below were built as that draft. They have not been confirmed one by one.

## In one paragraph
A one-against-many horror game. Players wait together in a lobby. One is picked at random to be the monster and rolls which cryptid to play. The cryptid decides the map, a real-feeling place and year. Everyone else has to solve that map's own scenario to win, while the cryptid hunts them.

## Decided (quindejason, 23 Dec 2026)
| Topic | Decision |
|---|---|
| Kind of game | Horror and player against player: "like dead by daylight" |
| Lobby | Players wait together in a lobby before a round |
| Choosing the monster | One player is picked at random |
| Choosing the cryptid | The picked player rolls for the cryptid they will play as |
| Choosing the map | The cryptid decides it. Example: chupacabra, Mexico, 1940 ("or something like that") |
| How the others win | Each map has its own unique scenario that the rest of the players must solve or fix |
| Fighting back | "at maximum u can stun them": the cryptid can be stunned, never killed |
| Getting caught | "the cryptid kills u": no capture and no rescue from a lair |
| Players | "u can do upwards of 10": plan for 10 in a round, one cryptid against nine |
| The roll | Every cryptid is equally likely |
| Light | It is dark, and players use flashlights |
| Start of a round | "each night starts with a cutscene" |

**Added by Brady, 25 Dec 2026 (he speaks for both):**
| Topic | Decision |
|---|---|
| Objectives | **Straightforward.** "its a player playing as the hunter so i think the big foot mission is a bit too complicated". One goal somebody understands at once, because a real hunter makes every round harder than bots do. |
| Camping | "a straightforward mission that cant be easily camped by the monster": spares of everything, more than one place to finish, and waiting has to cost the monster something |
| Balance | "we need a bigger map, more nerfs for the monster" |
| Size of the job | It follows the lobby at the start and doesn't shrink when somebody dies. **Two kinds of work, together 3, 5, 6, 8, 9, 11 for 2 to 7 survivors**, more of the important one: 2+1, 3+2, 4+2, 5+3, 6+3, 7+4 (Brady, 29 Dec: "1.5x tasks times the number of playres ... not including the monster", "more of the more important task"), **one spare of each**, then **two final places**, 45 s of work with one survivor alive to 75 s with seven (Brady, 29 Dec) (Brady, 26 Dec: "slightly less than flee the facility would have", "only have 1 spare for each task"). `plan/TASKS-ANYWHERE.md` |
| Size of the lobby | 3 to 8, the monster counted (Brady, 26 Dec) |
| Size of the map | It follows the lobby: "make the map grow with the size of the lobby so it's not too big of a map for like 3 ppl" (Brady, 26 Dec). With 3 or 4 players a part of it is open, decided before the round, closed by something that belongs there. From 5 on the whole map. `method/map-strategy-check.md` |
| How a round ends | Everybody escapes on their own and then watches. A closing film of 5 to 8 s, then the list: escaped or missing (Brady, 26 Dec) |
| Order of work | "before u make cutscenes run the objective by me": **Brady approves the objective first, then the film is made** |

Dead by Daylight is the reference for the format only. Don't copy its characters, names, maps, powers, art or sounds.

## Proposed: the story that ties it together
**The Archive.** The lobby is the reading room of an old archive that keeps case files on cryptid attacks nobody ever solved. When a file is opened, everyone in the room is pulled into that place, on that night. A case can't replay without its monster, so the file takes one of the players and makes them into it. The others get home only by finishing what the people back then couldn't.

This gives every rule a reason: why players wait together, why one is taken at random, why the cryptid decides the place and year, and why each map has a job to finish.

## Proposed: how a round goes
| Step | What happens |
|---|---|
| 1. Lobby | Up to 8 players explore the archive. A countdown starts when the third player is there: 75 seconds with 3 people, shorter with each one more, 10 when full (29 Dec). |
| 2. The pick | The lights go out and one player is gone. Everyone has the same chance at first, and it rises each round a player isn't picked, so nobody waits forever. |
| 3. The roll | Case files spin past and one opens: the cryptid, the place and the year. Everybody sees it. |
| 4. Cutscene | About 15 seconds, watched together. It shows the place, the year and what went wrong. The cryptid player's version ends through the monster's eyes. After it, the others get about 30 seconds before the cryptid is released. |
| 5. The scenario | Three stages: **find** what is wrong, **fix** it, then **finish** with a tense last event. Item locations change each round, and the amount of work grows with the number of players. |
| 6. Getting caught | The kill takes about 2 seconds. A teammate who stuns the cryptid in that time saves the player. Otherwise they are dead for the round and can spectate. |
| 7. The end | The others win by finishing the scenario. The cryptid wins by killing everyone, or if time runs out (10 minutes with 2 survivors, 11 with 3 to 5, 12 with 7; everybody sees the clock, survivors small and faint until the last minute; Brady, 29 Dec 18:06 ET). |

**Stuns** come from things found on the map. They are scarce and last a few seconds, so they save a life but don't win the round.

**Flashlights** help the others search, but the cryptid can see the beam. Turning it off is safer and leaves you nearly blind.

## Proposed: the first cases
Each cryptid has one twist that links how it hunts to what the others have to do.

| Cryptid | Place and year | Scenario | Twist |
|---|---|---|---|
| Chupacabra | Ranch village, Mexico, 1940 | A drought, and something is draining the herd. Save the village before sunrise. | It gets stronger by draining goats, so the others must protect the herd as well as themselves. |
| Mothman | River town, West Virginia, 1966 | The bridge is going to fall. Get the power and radio station working and warn the town in time. | It is drawn to light: flashlights, and every lamp the repairs turn back on. |
| Bigfoot | Logging camp, northern California, 1958 | Something has dammed the creek, and the road is under water. Winch the log jams loose, mend the pumps, then get away by truck or over the rope bridge. | It hunts by sound, and winches and engines are loud. |
| Yeti | Khangri Pass, Himalayas, 1951 | The survey crew had packed the tunnels with dynamite, then rockslides cut the blasting wires. Clear the line, blow a tunnel open, run. | It follows footprints in the snow. |

All four cases are built. Their details are under **Built** below.

### Chupacabra, Mexico, 1940
- **Place:** a small ranch village in the desert at night, with a church, a windmill, a corral, a dry well and a few houses.
- **Cutscene:** a rancher goes out with a lantern because his goats have stopped calling. He finds one dead in the corral, and then the thing that is feeding on another. The lantern falls and goes out, two red eyes stay in the dark, and it jumps at the camera. Then the title. Built as a film: see **The opening films** below.
- **Find:** the windmill that pumps the water has been wrecked. Search the village for its missing parts while the first dead goats turn up.
- **Fix:** repair the windmill so the trough fills, then lead the surviving goats into the corral, where the chupacabra can't reach them.
- **Finish:** ring the church bell and hold out until sunrise.
- **Cryptid's choice:** draining a goat makes it faster for a while, but gives away where it is. It can feed first or hunt players straight away.

### Things to know about the legends
- **Chupacabra:** the first famous reports are from Puerto Rico in 1995, not Mexico in 1940. The story can use that: this is the earlier case that somebody buried.
- **Mothman:** the real bridge collapse in Point Pleasant in 1967 killed 46 people. Use a made-up town and bridge.

## Built: how it works now
Numbers and texts live in `ReplicatedStorage.Shared.Config`. Change them there, not in the scripts that use them.

### The round
| Step | Length | What happens |
|---|---|---|
| Lobby | 75, 65, 55, 45, 35 s with 3 to 7 people, 10 when full (6 in Studio, `Config.Wait`) | Starts with the third player. Each one who joins adds 15 s, never more than the time for the new number. Below 3 it stops. The same between two rounds (Brady, 29 Dec 2026, 18:14 ET) |
| Pick | 4.6 s | The archive loses its power and one player is taken |
| Roll | 13.6 s | See below |
| Cutscene | The film + 3.4 s of title | A short film made for that cryptid, then the year, the name and the place. See **The opening films**. |
| Head start | 17 s (10 in Studio), tasks can be begun at once | The cryptid is held back |
| Hunt | 10 to 12 minutes at the most, by lobby size (`Config.Length`, 29 Dec) | Three objectives per map. The amount of work grows with the number of players. |
| Results | 12 s (8 in Studio) | A report on how the night ended |

- **Survivors** (28 Dec): walk 10.5, sprint 19.5 for 8 seconds, winded 13.5. A fresh sprint beats every monster, a walk beats none. Monsters have one steady speed (15.1 to 16.7, Brady, 29 Dec) and no sprint; with every bonus together never more than 18.5 on foot (`Config.Fastest`). **The rule for monster speeds** (Brady, 30 Dec, 00:07 ET, a guide for the speed menu, not yet what is in the game): "top speed ... should always be at most equal to the player's top speed"; without a movement ability the top is 2 under a sprint, "not including when u get hit and get a speed boost" (17.5); with one it is 0.5 under (19) and the normal speed 2 under (17.5); a normal speed may lie 1.5 to 3 under a sprint, "depending on how op they are" (16.5 to 18). In the game now: normal 15.1 to 16.7, so all but El Silbón are slower than that, and the Yeti's burrow, 21, is above it. `Config.Group.Pace` takes another 2.5 to 6 % off with two or three survivors. Nobody jumps, low things are vaulted, much slower when winded. Items are carried one at a time.
- **Hiding, vaulting, breath** (Brady, 29 Dec 2026): 25 s in one place, a warning, then pushed out and 16 s without hiding (`Config.Hide`). The first breath is heard after about 2.6 s, getting in included. Holding it lasts about 7 s. The monster can pull somebody out from any side it stands next to, never through a wall (`Game/Pull`, 30 Dec). Whoever is pulled out staggers for 1.5 s and can't vault, hide or flare meanwhile; the monster can strike again 1 s after the pull. The bone count and Krampus's list never mark somebody who hides. On the Skinwalker's map nobody is told who is missing, so it can go about as them. No limit on vaulting the same thing, no stamina comes back during a vault. Crouching brings stamina back no faster (Brady, 30 Dec; `Config.Survivor.Low` = 1).
- **Two hits:** the first hurts. The survivor gets 7 extra speed for 1.5 seconds and then breathes loudly, and the monster can't hit again for 3 seconds. The second hit starts the kill. Numbers: `Config.Hurt`.
- **Kill:** range 8, takes 2 seconds, and a teammate's stun in that time saves the victim.
- **Stun:** a flare, range 26, lasts 4.5 seconds, then 7 seconds of immunity. Flares on the map: 7, 9, 11, 13, 15, 17 for 2 to 7 survivors (Brady, 29 Dec 18:24 ET), a third of them in the open, the rest in chests and closets; with two or three everybody also begins with one.
- **Pull down** (switched off, for the update after the next version, pushing over dead trees too): shelves, carts, crates, log stacks, hay men and dead trees, 60 to 75 studs from one to the next over the whole map, each with a red rag and nothing else with one. They light up while you run at them, one tap in passing, and it falls behind you. From half way down no blow gets through, and it stuns him 2.5 seconds if it hits him (never twice within 7 seconds, flares count too). It lies in his way; survivors climb it, he smashes it in 2.4 seconds, Bigfoot in 1.3.
- **Two places to carry things** (29 Dec, not live yet): any mix of flares (Q) and bandages (R). Full: picking up the other kind swaps it. A bandage heals the first hit once a night, 10 seconds alone, 5 with a friend, and he hears it. The items against single monsters and the string of cans are switched off, nothing is deleted (`Config.Charms.On`, `Config.Helpers.Strings`).
- **Rewards** (branch `rewards`): after each round both sides earn Evidence for what they did. It buys looks, never an advantage. Levels show how much somebody plays. `plan/REWARDS.md`.
- **Bots** fill empty places in Studio only. They use the same task list as players.

### The four cases
| Cryptid | Speed | Ability | Sense | Objectives |
|---|---|---|---|---|
| Chupacabra | 17.5 | Pounce: leaps forward (12 s) | Drains goats to run faster, and everyone hears it | Mend the windmill, pen the goats, ring the bell until sunrise |
| Mothman | 17 | Glide: rises over walls (16 s) | Sees every flashlight, however far | Fit fuses, reconnect relay boxes and broadcast the warning, close both bridge barriers within 15 s of each other |
| Bigfoot | 16.4 | Ground slam: whoever the shake reaches can't run for 4.5 s; whatever is at least 1.6 studs high and 2 wide stops it, so a log or a rock is cover and a pole isn't (30 s). Second (28 Dec): **Scent**, he sees a pair of footprints here and there (40 to 55 studs), they lie there for 60 to 90 s and fade. Never two pairs within sight of each other: they say somebody was here, not where they went (Brady, 29 Dec, 14:31 ET). If he looks at one and sniffs, that person's way lights up in their colour for 8 s, from the print to where they are now (29 Dec; 20 s, 32 s against 2). No print in view: nothing is spent. None in water, while creeping or climbing, nor the last 24 studs to a hiding place | Hears anyone who runs, and any engine | Winch log jams loose and mend pumps in any order, the water falls with each; then crank the truck or let the rope bridge down |
| Yeti | 15.75 | Whiteout: driving snow blinds the climbers for 9 s, they make him out to about 22 studs, he sees as far as before (32 s). Second (28 Dec): **Snow Burrow**, he swims under the snow and bursts out of it. Posts, wires and thin trees don't stop him, whatever has to be climbed and everything under a roof does (30 Dec). Not on ice and rock: the ridge he pushes up gives him away, step onto those | Follows fresh footprints. None on ice, rock and floors | Blast small slides off the line (throws down whoever stands close, him too) and join the wires on the poles, in any order; then push the plunger at one of two tunnels and run through, everybody for themselves |

### The roll
A row of glass bays runs past a thin line, a black shape in each. It creeps one too far, is pulled back, and stays on the one that was chosen. Then the light comes on over it, the picture goes in, its name fills the screen and a narrator calls it. After that its case file is stamped. The moments are listed at the top of `Cinema/Reel`. Brady's side builds it: `method/CINEMATICS.md`, part 1.

### The opening films
Each cryptid opens its night with its own short film, shot on its own map: actors, camera moves, one strong light per shot, sounds on exact moments. This replaces the three plain camera moves. **So far it has only been looked at as still pictures in the editor. No film has run in a game yet.**
- **Chupacabra:** done as pictures, 10 shots, 22.2 seconds. See `art/films/`.
- **Mothman, Bigfoot, Yeti:** being made now. Until they are in, those openings should be black and silent and then show the title (read from the code, not tried).
- Everybody sees the same frame at the same time, because the film follows the server's clock. The players' characters are hidden while it runs.
- Players who turn on reduced motion get a camera that stands still in nearly every shot, with the same length and captions.
- **For the four cryptids there are no films since 24 Dec 2026.** A round shows only the title. The old ones are in `ServerStorage.Shelf`; Brady's side makes the new ones. El Silbón's is in, but he can't be rolled yet.
- **Skipping:** from 1.5 seconds in, everybody in the round can vote with X, the X button of a controller, or a tap. At 90% yes the picture goes dark and the hunt starts (`Game/Skip`, `Client/Skip`, `Config.Skip`). Tried with one player.
- **To change a film:** edit the list of shots in `Client/Films/<Id>`, then put its total length in `Config.Cryptids.<Id>.Film`. How a shot is written is explained at the top of `Client/Film`, and in `method/builds/roll-and-cutscenes.md`.

### Signs in the dark
Claude's own ideas, built but not tried in a running game:
- **The goats know first.** When the cryptid comes within 52 studs, they stop and all stare at it. Survivors can read from the goats where it is.
- **Eyes shine back.** When a survivor's own flashlight lands on the cryptid or on a goat, its eyes light up like a cat's in headlights. Only the person holding that light sees it. Mothman's eyes also glow by themselves.

### The sounds
- `Shared/Audio` lists every take as asset id, gain, silence to skip, and seconds to its loudest moment. The gains were measured, so volume 1 is equally loud for every sound of a kind.
- `Client/Sounds` plays them through one limiter. `Sounds.hit` lands a sound's loudest moment at an exact time: use it for every scare. `Sounds.cut` gives real silence.
- `Client/Score` decides ambience and music, `Client/Steps` picks footsteps from the ground under each foot.

### Where everything is in the place
| Place | What it holds |
|---|---|
| `ServerScriptService.Game` | `Round` (the whole night), `Skip` (counts the vote to skip a film), `Actors` (everyone in it, and how the dead go limp), `Combat` (kills, stuns, abilities), `Kit` (carry, deliver and work tasks), `Bots`, and one module per map in `Scenarios` |
| `ReplicatedStorage.Shared` | `Config`, `Moves` (every pose, step and kill of each cryptid), `Art` (picture ids), `Audio` (sound ids), `Impact` (what a blow does to the body and the view, numbers for each monster: `method/hits.md`) |
| `ReplicatedStorage.Cryptids` | The four finished bodies the game copies from |
| `ReplicatedStorage.Goats`, `People`, `FilmProps` | The two goats, the five actors in the films, and the things they hold |
| `ReplicatedStorage.Client` | `Start` runs the rest: `View`, `Lens`, `Hud`, `Story` (full-screen moments and titles), `Roll`, `Film` (plays the opening films), `Films/<Id>` (one list of shots each), `Skip` (the button for the vote), `Night` (light and weather), `Eyes` (camera), `Bodies` (who is animated), `Motion` (turns `Moves` into a body every frame), `Herd` (goats), `Glint` (eyes that shine back, used only by the roll), `Senses`, `Effects`, `Controls`, `Sounds`, `Steps`, `Score` |
| `ServerStorage.MapBuilders` | `BuildKit` and one builder each for the lobby, the corridor and the four maps. They run only while editing and rebuild a map from code. `Clipping` finds and fixes surfaces that flicker against each other, on every rebuild. |
| `ServerStorage.CreatureBuilders` | Builds the cryptids from the generated models: `Make`, `Recipes`, `Paint`, `Fur`, `Maw`, `Extras`, and `SelfClip`, which checks every move for body parts passing through each other. `Goats`, `People` and `FilmProps` build the animals, the actors and their props. Editing only. |
| `ServerStorage.DevTools` | `Preview`: tools for whoever works in Studio. The game never uses them. |
| `ServerStorage.ArtKit` | Props, trees and materials the builders place |
| `Workspace.Lobby`, `Workspace.Maps` | The built results |

The server owns every rule. Clients only ask, and read attributes on `ReplicatedStorage.State` and on each character.

**To rebuild a map:** clone `MapBuilders`, name the clone `BuildNow`, put it in `ServerStorage`, `require` the map's module in the clone and call it, then delete the clone. Without the clone, Studio runs the old cached code.

**To test alone,** set attributes on `ServerScriptService.Game`: `TestRole`, `TestCryptid`, `TestSurvivors`, `TestWatch`, `TestHold` (stay in the lobby), `TestSkipCutscene`, `TestPeace` (cryptid stands still). Remove them afterwards. In Studio, the attribute `TestEye` (a CFrame) on `workspace.CurrentCamera` holds the camera still while the game runs, for pictures.

**To look at a film while editing,** run `require(game.ServerStorage.DevTools.Preview:Clone())()` in the command bar, then for example `_G.film("Chupacabra", 8, 1.2)`: shot 8, 1.2 seconds in. `_G.tidy()` puts everything back. The other tools are listed at the top of that script.

### The lobby: what there is to do while you wait (28 Dec 2026, on `main`)
- **Left edge:** Looks and voice [Z], Shop [X], Case files [C], Settings [V] (`Client/Purse`; the words of the files: `Shared/Files`; what a player has set: `Client/Prefs`).
- **How loud (29 Dec 2026, written, not run yet):** two sliders, Sound and Music, 0 to 100%, first in the settings. **Also during a round:** the small gear beside Roblox's own buttons, V, or left on the D-pad (`Client/Volume`). Music is only mood (`MUSIC` in `Client/Sounds`): heartbeat, sting, whistle and steps are sounds, so whoever turns the music off misses nothing.
- **In the hall** (`Game/Hall` checks, `Client/Hall` asks and shows): sit on any chair, play chess at one of two tables or four in a row at a rack, against the house or a second person (`Shared/Chess`, `Shared/Four`; Brady, 28 Dec: "chess boards in the lobby and connect 4 that ppl can actually play with their friends and if no one sits on the other side u can play with a bot"; on screen it is called "four in a row", the other name is a trademark), type a line at the typewriter, knock on a glass case, read three notices. One key does all of it: E, or a tap on the line at the bottom.
- **Whoever comes while a round runs** chooses: watch it, or walk the hall.
- **First picture:** `ReplicatedFirst/Loading`.

### Cryptid models and animation
How each body was made, and its numbers: `method/builds/creatures.md`.
- **Bodies:** sculpted, skinned models with real fur, eyes, teeth, tongues and jaws that open. One hidden hull bumps into walls, the detailed body doesn't.
- **Movement is posed in code:** numbers in `Shared/Moves`, played by `Client/Motion`. Feet are planted by a solver, so they never slide.
- **How each moves:** the chupacabra gallops on all fours and pounces; Mothman's head snaps about, its wings fold, spread and beat; Bigfoot takes heavy strides and slams the ground; the Yeti roars the whiteout down.
- **Four different kills,** 2 seconds each: throat (Chupacabra), wings closing (Mothman), lifted and slammed (Bigfoot), lifted up to his face, sniffed at and squeezed (Yeti, new 28 Dec, 4 seconds). The victim sees it from their own eyes.
- **To change a pose:** edit `Shared/Moves`, then run `CreatureBuilders.SelfClip` on that cryptid to see whether anything passes through anything.
- **To change a skin or fur:** edit `CreatureBuilders.Recipes`, then `Make.dress(id, { paint = true })` or `{ fur = true }`, then `Make.body(id)`. Look at the result in a running game, not only in the editor.

### El Silbón since 26 Dec 2026
- **His swing can't be ducked. You sprint out of it** while he winds up. **Every body in his sack makes it wider, never slower** (Brady, 29 Dec 2026: "dont make his sack slower as he gains bodies, just make his swing wider cuz making it slower makes it worse"; this replaces his rule of 26 Dec, slower and longer): 126 degrees with an empty sack, 10 more for each body, 176 with five or more, half a circle in front of him. Wind-up 0.95 s and reach 11.5 studs stay the same. So stepping aside works less and less, sprinting straight away works as before: 0.4 to 0.5 s to start (measured with the old numbers, to be measured again). Out of breath you get hit.
- **No blow and no catch goes through a wall** (Brady, 29 Dec 2026: "i shouldnt be able to get someone thru a wall if they vaulted thru a window and were at the end of the vault"). All six monsters, swing, leap and pulling somebody out of a hide. Whoever is over the sill of a window is on the other side, whoever is still on it can be reached from both sides. He reaches over crates, logs and fences as before. The line ("Into the sack") asks the same question. `Shared/Between`, tried on every window with `DevTools/WallCheck`.
- **His sack stays full of bones all round** (Brady: "he still needs to have bones in his sack or it doesn't make sense how he has a full sack and does his ability"). Only his father's bones keep him cursed, and those are the ones on the doorsteps.
- **The mission:** `plan/our-four/2-el-silbon.md`.

## Being built now
### Opening cutscenes
**Follow `method/CINEMATICS.md`, which Brady asked for. It has no creature in the opening.** The earlier plan was: four new scenes in place of the current three plain camera moves: film-style camera work, one strong light source per shot, faster pacing, sound timed to each cut, silence before the scare, and the new model in the last shot.

**Where it stands (quindejason's Claude, 23 Dec 2026):** see **The opening films** above. The chupacabra's film shows the creature and ends on a scare, so it does not follow the line above. quindejason and Brady haven't settled this yet.

## Open questions for quindejason
Claude's suggestion is in brackets. When a question is answered, move it to Decided.
1. Is The Archive the right story? (Yes.)
2. Are the first four cases right, starting with the chupacabra? (Yes.)
3. Can a teammate's stun save someone who is being killed? (Yes, as in step 6.)
4. Does "upwards of 10" mean at most 10, or more than 10? (10 for now, because larger rounds need larger maps.)

**Answered:** it is a Roblox game. quindejason had it built in Roblox Studio (23 Dec 2026).
