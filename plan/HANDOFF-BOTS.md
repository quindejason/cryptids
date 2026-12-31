# Handover: the bots (30 Dec 2026)

**For a Claude that knows nothing of this.** Two pieces of work: **the hunt while you wait** (live since version 784) and **bots that fill real rounds** (not begun). First `git pull`, `CLAUDE.md`, `STATE.md`, `CLAIMS.md`. Design and reasons in full: `plan/BOT-HUNT.md` on branch `hunt`.

## 1. What Brady wants
**The hunt while you wait.** Whoever has to wait (in the lobby, came late, dead) hunts a bot in a small piece of map.
- "A fun sandbox type area to test out monsters", never too hard or frustrating for new players. The bots have to feel real.
- A new player's first hunt works like a tutorial. The tutorial cards still come once, in the lobby after it.
- A real round always goes first: they are told, and taken out.
- The first hunt opens with a short scene, by itself, once everything is loaded: a survivor crouched and frightened in the corn, the whistle, black, then you are El Silbón, are told what your powers do and whom you hunt, and it is clear where to go. Short, and it should make them excited.
- **First release, kept small because usage is short:** only the player as El Silbón against a survivor bot. The survivor's side and the other four monsters are written, untested and switched off (`Config.HuntWait.Sides`, `.Monsters`).
- If it isn't solid, it doesn't go live.

## 2. What is built, and where
Branch `hunt`, joined with `main` as of version 779 (30 Dec, 13:03 ET). Everything is code; no uploads, no change to a map.

| File (`scripts/`) | What it does |
|---|---|
| `ServerScriptService/Game/Hunt` | One hunt a player: begin, lessons, catch, next survivor, being taken out |
| `Game/World`, `Game/Quiet` | A clone of the Game modules for every hunt, with its own `State`. `Quiet` stands in for what a hunt may not reach (Evidence, statistics) |
| `Game/Arena` | Cuts a piece of map (radius 84) and puts it far away, in slices |
| `Game/Minds/Legs` | Walking: paths, turning, getting unstuck, keeping clear of the other body |
| `Game/Minds/Senses` | What a bot can know: only what it sees and hears |
| `Game/Minds/Prey` | The survivor: calm, wary, flee, hide, sneak |
| `Game/Minds/Stalker` | The monster: roam, check, chase, search |
| `ReplicatedStorage/Client/Worlds` | Which world this screen shows: map, bodies, marks |
| `Client/HuntUi`, `Client/Opening` | Buttons, lines and marks; the opening scene |
| Small additions | `Round`, `Teach`, `Tally`, `Config`, `Cards`, `Hud`, `Controls`, `View` |

**The numbers:** `Config.HuntWait`. `Skill = { first, most, step }`: 0.1 in somebody's first hunt, 0.06 more for each one caught, never above 0.55. `Tell` 12 and `Back` 3 are the seconds before a round in which they are told and taken out. `Least` 20: no hunt begins with less than that left. Inside the bots everything hangs on `skill` (0 to 1): how fast they notice, how good their second thoughts are, how much breath they waste.

**What a bot may never do:** know where somebody is without having seen or heard them.

## 3. How to run it
1. `py tools/test_place.py <base.rbxlx> <new.rbxlx>` puts the scripts of this branch into a copy of the place. The base is any local copy of the shared place. Never work in the shared place itself, and never open it twice.
2. Open the copy in Studio. In Edit: `workspace.StreamingEnabled = true` (a file has it off), and attributes on `ServerScriptService.Game`:
   - `TestHold`: the lobby waits for ever. `TestBots`: a real round with bots starts. `TestWatch`: only bots play it. `TestRole` = `Survivor` or `Cryptid`: what you are in it.
   - `HuntSelf`: the other mind plays the player's body too, so two bots play each other.
   - A copy keeps the attributes of whoever made it. Read them first: an old `TestWatch` cost an hour here.
3. Play. The first hunt begins by itself; the button is N. `Mood` and `Dbg` on the bots' bodies tell what they think (Studio only).
4. After each edit run the Luau check. One finding is old and not ours: `Purse.luau:65`, `s.chaser`.
5. A Studio picture doesn't show marks that lie on top of everything (`AlwaysOnTop`). Ask for their place on the screen instead.

## 4. Tested so far (one player, El Silbón, on a computer)
- A first visit from loading to the hunt; the button and its card; entering while a round runs, and after dying in one.
- About four minutes of bot against bot: a catch, the next survivor, all four lessons to the end, no stuck moment, no script error.
- A hunt beside a running bot round: the other world's bodies lose role and map on this screen and get them back. The server keeps 60 frames a second.
- Being taken out 3 s before a round, and playing that round. Somebody who joins right before a round goes into the round.
- Leaving while it loads, in the scene and in the hunt; the tutorial cards come after it.
- Two hunts at once beside a running bot round, the second with a stand-in for its player: 50 s, two bodies each that never got mixed up, one caught and replaced, 60 frames a second, longest pause 27 ms.
- The notice "A real round is starting. You're in it!" stays up from the call until they are taken out, nothing else in its place.
- The off switch `Config.HuntWait.Sides = {}`: no scene, no button, the tutorial cards come as before.
- Studio's small phone (iPhone 7): scene, buttons, marks. The game is landscape only.

**Not tested:** two real people, a real phone, a controller, weak devices with streaming, sound by ear.

## 5. Open, in this order
**Now (30 Dec, 15:05 ET). Version 786 is live: 785 plus `7e64f08d`** (players could not act in normal rounds in 779, 784 and 785; the hunts were not affected, so the tests of a hunt did not show it. After a change to `Game/`, also press attack once by hand in a normal round). `main` has its scripts, `botwalls` is in `main`. Next to build, after the usage reset of Mon 4 Jan, 04:00 ET: **part 7, the survivor tutorial**.
- **A. In 785 and so in 786, tested in Studio with one player on El Silbón's map:**
  - The bot and walls (`Legs`, `CHANGELOG.md` 14:15).
  - F2 > Cosmetics: a coat ("Dry season"), a light ("Jar of fireflies") and a kill effect ("Burnt to ash") worn in rounds; what the player owns stayed empty; the shop opens.
  - **The first hunt in Brady's order:** count, walk up, she runs just ahead (`Minds/Lure`, gap 7 to 21 studs), whistle, first hit, then the normal gentle hunt. What he can't do yet is locked (`LOCKED`, `lock` in `Game/Hunt`, attribute `Locked`, `Client/Hud` hides the button). Made easy only there: the whistle goes to her if he looks roughly her way (`c.easy`, `Game/Chill`), a blow beside her counts within 11 studs (`c.near`, `finish` in `Game/Combat`). Last run: whistle and first hit both on the first try, 47 s from waking to the lobby.
  - **The ending** (`Client/Ending`, 7.6 s, Skip): his whistle in the dark, Wendigo, Krampus, Bigfoot, Skinwalker, the title, down into the lobby. It is built right under the lobby on purpose: after a jump of the camera to somewhere far away Studio showed no light for about two seconds. `View.ending` hides the lobby's column meanwhile.
  - **Hunt while you wait on paper** (`scrap`, `inked` in `Client/HuntUi`), computer and iPhone 17 Pro.
  - **The edge you can see** (`hedge` in `Game/Arena`): maize all round; tasks, hiding places and chests beyond 76 studs are left out. Only El Silbón's map has it, the only one a hunt uses.
  - `crouch` (5d1af420). Brady, 30 Dec, 14:31 ET: "Crouch is better".
- **B. Written since the last run, not looked at again:** the monsters closer and one at a time in the ending (played through without an error, the pictures not looked at); on a phone the hunt button 16 pixels higher, so it doesn't cover the line of the waiting card.
- **C. Not tested in 786:** real people, a real phone, a controller; the bot on the other five maps (no hunt is there); a real round that begins during the ending.
- **D. Next version, each one when its thread says it has passed:** `pullout` (pulling out from any side, marks, fence hop, dark spots), `hear` (silent chime), `gaps`. Waiting for Brady: what they think of the first hunt, the ending and the paper card (picture sent 14:55 ET).
- **Driving a test by script:** the whistle goes where the player looks, so send `Action "Point"` { eye, look } while `Casting`; a blow is judged by the player's own screen, which a script leaves out. Without both it looks as if they missed.
- Bench for the bots: `DevTools/WallBench` (its head says how), attribute `HuntPack`.

1. **Brady's opinion of the second clip** (sent 30 Dec, 13:19 ET). His notes on the first one are built, commit `33769227`:
   - **The first hunt is a tutorial, hunts while waiting are a sandbox.** `Hunt.begin(..., first)` with State `First`; `LESSONS` in `Game/Hunt`, `CARDS` in `Client/HuntUi`: one card for each ability, the next one once it was tried. She sits (`Curled`) until the abilities are done, he is within 13 studs, or she is hit. No hiding places, no flare, skill 0, out of breath after 16 s of a chase. "That's how you hunt!", then the lobby. A sandbox hunt has no scene and no lessons and is there after 2 s.
   - **Scene:** no breathing, 7.4 s, clips `Curled` and `Heard` (`art/source/survivor/clips.py`).
   - **Eyes:** the fringe hung through them. `Lift` in `Bots.Builds`, applied by `Bots.hair` after `Avatars.fit`. This place holds hair with a RigidConstraint, not with an AccessoryWeld.
   - **Frame by frame:** she hopped on the spot where a path wanted a jump that nobody can climb; `Legs` now looks for a way without a jump first (`noJump`).
   - **Tested in Studio with one player:** the whole tutorial from the scene to the lobby cards, played by `HuntSelf`; the abilities were triggered by a script. A sandbox hunt starting. The cards on Studio's iPhone 7.
   - **Also in the branch since 13:45 ET (`1670e7c3`):** branch `invite` (4c511cd2), the friend invite button. The hunt button sits right above the waiting card on every screen. Seen in Studio on the computer and on the iPhone 7: first card, leaving, tutorial cards, lobby with both buttons, no script errors.
   - **Not tested:** real people, a real phone, a controller, being taken out by a round since these changes.
2. If the PC has the memory for three Studios: two real clients, Test > Server & Clients.
3. A controller: the card, the button and Skip.
4. **Done, 30 Dec, 13:47 ET: in the shared place as version 784, saved, waits for Brady's click on Publish** (`CHANGELOG.md`, 13:50 ET). Then: see in the version list that 784 is live, `hunt` into `main`, `STATE.md`, the description on the page if needed, release the claim. Brady sees the tutorial with F2 > This round > "Play the first hunt". Test copies from h1.rbxlx have an old lobby with four signs in front: no pictures of the lobby from them.
5. After it is live and checked: the update notification (`method/PUBLISHING.md`). Ask Brady before sending; proposed text "Be the monster right now. New bot hunts are here!"

## 6. Next: bots that fill real rounds (Brady, 30 Dec 2026). Not begun
**Order: the bot hunt, then the monster bot, then filling rounds.** Brady tries the bots in the hunt first. No bot goes into a real round before Brady says they are good. The bar is "immaculate".
- **Why:** somebody alone on a server mostly never got to play (3 of 14 did).
- Bots fill a round up to 5 when too few people are there. Real people take their places from the next round on.
- All bots vote "Start now" by themselves, so starting is up to the real players.
- **As survivors they never hide** (`hides = false` in `Prey.run`), so that the monster can finish when only bots are left. They make mistakes, and the real players have to matter.
- They move, act and look like people: ordinary, varied avatars and believable made-up names. Check that no real Roblox account has the name. Never the name or avatar of a real person without their yes. No tag over the head, no notice in the round, no pretended chat.
- One honest line at the very end of the Help menu, readable: "*Empty spots may be filled by bots."
- **A bot can be the monster.** Bots are in the draw for real (`Game/Odds`), and the percentage shown is the true one, never made up: Boosts on that number are sold. The Boost button stays hidden while only one real player is there.
- Bots get no Evidence, statistics, leaderboard places or badges, and don't count as players in `Game/Tally` (our addition).
- Three bots are modelled on people of the team; details with Brady.
- **Where to begin:** today's round bots are `Game/Bots` (`Bots.survivor`, `Bots.cryptid`), started in `Game/Round`. The new minds take an actor, a kit and the other body, and know nothing of the hunt. Missing for a real round: a survivor mind that does tasks over a whole map with others beside it, a monster mind that chooses between several people and knows all six monsters' abilities, both sides of the mission's end. Known weakness: `Stalker` stands still too long while it searches.

## 7. The survivor tutorial, and no more tutorial cards (Brady, 30 Dec 2026, 14:59 and 15:02 ET). In work, branch `survivor-hunt`
**Brady's words:** "scrap tutorial cards all togehter. After the monster tutorial, there's a pop up that says like, learn how to play as a survivor next? Or smth, and you can click play, or you can click lobby to js go straight to the lobby. And if you click play then u do another similar tutorial bot round where you get hunted and you are taught how to hide, sprint, vault, crouch, do tasks, and flare. And clicking the help menu instead of popping up cards gives u the option to replay the survivor tutorial or monster tutorial." And: "same thing at the end of the survivor tutorial u should feel excited to play the game. Nah please build this new tutorial IMMEDIATELY and perfect the monster and bot ai, and then build bots that fill real rounds. And make sure the bots that fill real rounds act like real players in the lobby and stuff too."

### FIRST: Brady played the live first hunt (30 Dec 2026, 17:16 ET). All four are in version 795, saved 17:52 ET, waits for Brady's yes
**Brady's words:** "Make the third person zoom out in front of the monster instead of behind. Also make a note for all tutorials and make the change for this one that the prompts need to update as the player does stuff. Like when u first mark her I canceled the ability and ran over before waiting for the ability to end, and by the time I got to her the dam prompt hadn't updated and it was buggy. Have the prompt update when u cancel the ability or like when I get over to the bot and as soon as you get close to the bot she starts running and the prompt updates to use chilling whistle and stuff Ykwim? Like have the tutorial lace itself with the player rather than forcing the player into a specific pace. Also the map needs more props and stuff still. Also the bot still moves like a damn idiot and idk why just make her run liek the bots in hunt while u wait those move pretty well, but js make her like easier to catch and more simple so she doesn't like run around she js runs in an easy path"

**RULE FOR ALL TUTORIALS, also the survivor's: the tutorial follows the player.** A lesson is over the moment what it teaches is done, cancelled or overtaken by what the player does. No lesson waits for a time to pass or for an ability to end.
1. **Prompts** (`Game/Hunt`, `LESSONS`, words in `Client/HuntUi`): DONE. No minimum time any more; within CLOSE (32 studs) she runs and the whistle card comes, whatever the card was; a count that still runs is broken off. The survivor's tutorial (`Game/School`) has NOT been gone through for this rule yet
2. **She runs** with the movement of the hunt while you wait, one easy path, easier to catch (`Minds/Lure`, new; `Legs:straight`): DONE. Straight on, wide bend along the edge; 1.07 of his speed, after his first blow 1.1 s dash and then 0.74
3. **Zoom out at the end** from the front of the monster (`Client/KillCam`, `leave`): DONE. His body has to stand still for it (AutoRotate off): it turns to where the camera looks, and the camera went round and round after his face
4. **More props** (`Game/Arena`, `field`): DONE, about 60, `near` = inside the fence with something solid in it

### START HERE (30 Dec 2026, 18:56 ET). Everything under this one is older
**DONE and on: the survivor tutorial** (`Config.HuntWait.School = true`), and Brady's notes on 795 (whistle, eyes, arms; `CHANGELOG.md`, 18:56 ET). Handed over for the next version to the thread that pulls hiders out; Brady hasn't played it yet.
**Done 19:13 ET:** the tutorial and a hunt while you wait run with the field at its new place. **Begun, branch `better-bots`:** the monster bot no longer gets stuck in houses and prowls while it searches (`CHANGELOG.md`, 19:13 ET). To measure: hunt as a survivor (`Config.HuntWait.Sides` with "Survivor" in a local copy), a script on the server that keeps `s.hidden` set and counts how long the monster stands.
**Next, in this order:** (1) merge `better-bots` (the tutorial has been played whole with it, 19:16 ET); the lost people on the Wendigo's map (new arms). (2) The monster bot in a chase (houses, fences, whistle), then the survivor bot. (3) Bots that fill real rounds, part 6; not in real rounds before Brady has tested them.

### Older: (30 Dec 2026, 17:10 ET). The bot hunt thread stopped here, usage was at 97 %
**Where it is:** live since 30 Dec 2026, 17:06 ET as version 793 (= 791), everything up to 066400fe. `main` is merged into this branch. Not live, on this branch only: the Help page's widths and task pictures (`Client/Cards`), seen in Studio, fine.

**The survivor's tutorial now plays to its end.** Twice by its own test player on a computer: Hide, Breath, Run, Climb, Low, Work, Flare, Now, Out, Free, black, cages. About 40 s, no error of the game. Nobody fell through the ground.

**Exact next step: play it once with a player's own controls, then switch it on.**
1. Copy: `py tools/test_place.py <any newer local copy>.rbxlx <new>.rbxlx`. In Edit: clear the attributes on `ServerScriptService.Game`, set `TestHold`, `workspace.StreamingEnabled = true`. Play. The first hunt begins by itself: send `Hunt "Leave"`, wait 12 s, then `Hunt:FireServer("Begin", "Survivor", "ElSilbon", true)`.
2. Do each lesson with real keys: E at the wardrobe, Space for breath, Shift, Space at the wall, Ctrl, E at the task, Q for the flare. **To look for: after the game's own climb (`Client/Vault`) and then crouching nobody may fall** (`DevTools/SchoolSelf` goes over the wall another way, so this is still open), the task's skill checks count (the test player only says it is done), the flare hits.
3. **To mend:** the sign "YOU WERE HEARD" (`Client/Warn`, `high = true`) lies under the lesson's card at the top (`HuntUi`, `lesson`, 62 px down, 96 high). Move the warning below the card while a lesson is up.
4. Harmless: `SchoolSelf` line 14 throws once when the tutorial is over (asks for the owner of a body that has left the world). Check `a.root:IsDescendantOf(workspace)` first.
5. The same on a phone (iPhone in the device simulator, landscape) and with a controller; a real round that starts in the middle of it and during the cages.
6. `Config.HuntWait.School = true`, the question card after the first hunt and "Play as a survivor" in Help are back by themselves. Look at both. Then a version for Brady.

**Then, in this order:** the monster bot and the survivor bot (`Minds/Stalker`: whistle while chasing and shorter pauses are in 791, only seen in the tutorial, not in a hunt while you wait; measure with `HuntSelf`), then part 6: bots that fill real rounds and act like real players in the lobby too. Not in real rounds before Brady has tried them.

**State 30 Dec, 17:00 ET: the monster's tutorial is in version 791, "Good to publish: 39" (= 789 + this branch at 066400fe), saved, NOT live, waits for Brady's yes. The survivor's tutorial is in it but switched off: `Config.HuntWait.School = false`.** With it off there is no question after the hunt, Help shows only "Play as the monster", and the server takes nobody as a survivor (in Studio it still does, for tests).
- **Brady, 16:28 ET, on the uncut clip:** "It seems very laggy rn like the bot slides around and the hits are delayed and don't look like they hit at the proper time. Again try to make the area look less like a tutorial arena and more like a real scenery just the rest of it is decoration. Tru to fix up any glitchy parts or messy bot ai or movement and lemme see wsp in game I'll try it out myself".
- **Late hits:** the test player sent `Attack` itself and skipped the click, so the server waited half a second longer. Always call `require(ReplicatedStorage.Client.Taps).strike()`. What was left is the way to the server and back: in the first hunt `Effects.touched` shows stumble, sound and mark at once when the sack crosses her (`Controls`, 0.07 s before `strike`), the server's "Hurt" then only adds what is missing.
- **Sliding:** `Minds/Legs` wrote the body's CFrame every step, which arrives on screens as tiny jumps. Now an `AlignOrientation` ("Turns") turns survivor bots. Monsters and players' bodies as before.
- **Place:** `Game/Arena`, `field()`: a farm at night, low swells, a cart track, ragged corn, the neighbours' fields, wire fence, a yard with two houses in the east, graves in the north-west. No ring of corn. Walls you can't see still end it.
- **Checked on 791's scripts, one scripted player, computer, 16:9:** joining to lobby whole (whistle, hits, kill, black, cages, title), Help replay twice, a normal round as Bigfoot, El Silbon and survivor with real clicks. With 90 ms of delay too. **Not tested:** phone, controller, a real round that starts during the ending, two real people.
- After 791, on the branch only: Help page, words stay in their boxes, "How you win" has the pictures of its two tasks (`Client/Cards`).
- The mouse tool of the Studio MCP counts y from below the top bar: 58 less than on the picture. The first click into a window only gives it focus.

**State 30 Dec, 16:15 ET (older):**
- Monster's tutorial, played in Studio on a computer by one scripted player and looked at frame by frame: field, corn, whistle, both swings and hits, the kill in third person, camera drawing back (`Client/KillCam`, `leave`), question card, cages (`Client/Ending`). About 47 s from the first ability to the kill.
- Survivor's tutorial (`Game/School`, steps Hide, Breath, Run, Climb, Low, Work, Flare, Out): Hide, Breath, Run, Climb played, with cards. At Low the test player fell through the ground; it had been put over the fence with the bots' climb (`w.Bots.climb`), which is probably the cause. The test player now goes over another way, NOT RUN. Still to check by hand: a real player vaults, then crouches, and must not fall. Low, Work, Flare, Out not played to their end.
- Not looked at: the Help page (`Client/Cards`), all of it on a phone and with a controller, a round that starts during a tutorial or the ending, an attack in a normal round with this branch.
- To mend: "Hunt while you wait" already stands on the black screen before the lobby fades in.
- How it hangs together: hooks `me.spare` in `Game/Combat` (no blow, a flare from any side counts), `me.near` there (a blow close to her counts in the lesson, also at his feet), `told` in `Minds/Stalker`, `work(h, near)` in `Game/Hunt`. State `Mark` and `MarkSays`: the sign one follows. Words: `SCHOOL` in `Client/HuntUi`. Phase `Ask` = the question, 25 s without an answer: lobby.
- Test: attribute `SchoolSelf` = true (or "Lazy": never throws the flare) on `ServerScriptService.Game`, then F2 > This round > "Survivor tutorial". It plays itself and prints the steps.
- A script that plays the monster turns the camera in a render step at priority 199 (Camera - 1): earlier ones are undone by `MonsterViewBefore` (197). Turning the camera without the body looks broken (bag and arms fill the view, blows miss) and is not the game's fault.
- Monster bot: El Silbon now uses his whistle while he chases, shorter pauses when he searches (`Minds/Stalker`), NOT RUN.

### Brady on the clip of the first hunt (30 Dec 2026, 15:51 ET). Mended, new uncut clip sent, waits for Brady
"the back is all messed up, I didn't even see the chilling whistle fire, and there's no swing", and "Add some more props to the tutorial map too. Just around the edges not that u actually interact" with.
- **Back:** the test player turned only the camera. **No swing:** the clip was joined from two runs. A clip for Brady is one uncut run at 16:9 and normal speed.
- **Whistle:** `Client/Chill`: a bank of cold with a light flies out, ice bursts off her, she is blue as long as she is slowed.
- **Blows at his feet** did not count in the lesson, now they do (`Game/Combat`, `finish`).
- **Props** at the edge, 88 to 112 studs out (`Game/Arena`). The scarecrow beside the corn was taken out after the clip: the view went straight through it. NOT RUN since.

**Next, in this order:** 1. run it (copy: `tools/test_place.py`), fix, look at every card on the computer and a phone. 2. A version for Brady. 3. Both bots better: measure `HuntSelf` rounds of the monster bot against the survivor bot on all lessons of part 3. 4. Part 6, bots that fill real rounds, also acting like players in the lobby. The one line of small print about bots belongs at the end of the new Help page.

### Brady's verdict on the first hunt in 786 (30 Dec 2026, 15:12 ET): better, three changes. DONE on the branch, played 15:40 ET
"The first bot hunt is better but try to make the area u do it in more open, with like a pretty open map and a corn field the bot is hiding in that she runs out of once u mark her and start chasing. Also the transition should be less abrupt after the hunt ends like the kill is good but instead of going back to first person, it should stay in third person and after he bags up the bot the camera starts slowly zooming out and it fades to black. And instead of js flashing the models, each cage from the roulette should be flashed, with a spotlight overhead that flashes on, shows the cage with the monster inside shadowed, and then flashes off and on again and the cage has a new monster and does so in a cinematic way fast for all of them and then it shuts off again and it's like who's hunting you tonight?"
1. (second) **After the kill:** `Client/Ending` and the kill's camera: stay in third person, he bags her, the camera draws back slowly, black.
2. (third) **Ending:** the roulette's own glass cages, a spotlight from above, the monster in shadow, off, on with the next, quickly through all, dark, "Who's hunting you tonight?". At most three flashes a second (seizures), the light swells and dies a little, no white over the whole screen, can be skipped. The survivor's tutorial ends with the same scene.
3. (first in importance for play) **Area:** open field, she hides in a corn field and runs out of it once she is marked and he comes. Easy to follow.

