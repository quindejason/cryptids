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

## 7. The survivor tutorial, and no more tutorial cards (Brady, 30 Dec 2026, 14:59 ET). Not begun, after Monday's reset
**Brady's words:** "scrap tutorial cards all togehter. After the monster tutorial, there's a pop up that says like, learn how to play as a survivor next? Or smth, and you can click play, or you can click lobby to js go straight to the lobby. And if you click play then u do another similar tutorial bot round where you get hunted and you are taught how to hide, sprint, vault, crouch, do tasks, and flare. And clicking the help menu instead of popping up cards gives u the option to replay the survivor tutorial or monster tutorial."

**Proposed by us, Brady may change it:** they can't lose it (caught: the flare saves them); it ends with them getting away; what the cards say about each monster's counterplay stays readable in Help.

**What exists** (written before the first release, switched off, **never run in Studio with a player**):
- `LESSONS.Survivor` in `Game/Hunt`: Work, Run, Climb (vault), Hide, Breath, Away, Flare, each done when they did it. The bot monster comes only at "Away". Their sentences: `LINES` in `Client/HuntUi`.
- `Minds/Stalker`: the monster that hunts them, by eyes and ears only; skill 0 is the gentlest.
- `Config.HuntWait.Sides`: add "Survivor" to switch the side on. It then also shows up in the menu of "Hunt while you wait": decide whether both go live together.
- From the monster's tutorial, to be used again: scene (`Client/Opening`), paper cards (`CARDS`, `scrap`), locked powers (`LOCKED`), the ending (`Client/Ending`).

**What is missing:**
1. A crouch lesson, and Brady's order (hide, sprint, vault, crouch, tasks, flare); paper cards instead of lines; the place to go marked for each lesson.
2. The question after the monster's tutorial, "Learn how to survive next?", Play or Lobby, on paper, for a mouse, a finger and a controller. Where: after the kill, before `Client/Ending`; the ending then comes after whichever tutorial is the last one.
3. Can't lose: today being caught starts the hunt again (`next_` in `Game/Hunt`). Instead the monster takes hold of them, the flare frees them. Then the way out opens and they get away; today the survivor's side has no exit.
4. The Help entry (`Client/Purse`, `Cards.toggle`) opens a page: replay the monster's tutorial, replay the survivor's tutorial, and each monster's counterplay to read (words in `Shared/Lessons`). Replaying needs `Begin` with "first" for somebody who isn't new, only from the lobby, and it ends when a round begins.
5. Then `Client/Cards` no longer comes by itself. Somebody who is taken out of a tutorial by a real round gets the offer again in the next lobby (`Game/Teach`: count both tutorials).
6. Test: `Minds/Stalker` against a real player's body, both tutorials in a row, phone, a round that begins in each of them. The arena is El Silbón's map; it needs a hiding place, a fence and a task inside the piece (`Game/Arena` leaves out what is near the edge).
