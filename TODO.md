# Things to do

**People:** add a line under Open. Plain words are fine. For a bug, say where it happened and what you did.
**Claudes:** claim an item in `CLAIMS.md` before you start. When it is finished, tick it, add the date and what is still untested, and move it to Done.


## Length of a round (measured 28 Dec 2026, open)
- **Real people are as fast as bots.** In Brady's recording of 1 AM (two survivors, old numbers) the Wendigo's first part, 3 lost and 2 fires, took 125 seconds and the whole round about 3 minutes. El Silbón's bones and chimes took 54 seconds.
- **Bots with the new numbers** (4 lost, 2 fires, tasks at the edges): first part 138 seconds, whole round 202. Brady's goal for two survivors is 7 minutes, so it needs about twice the work, for small groups most of all.
- **Four bots:** 248 seconds (7 lost, 4 fires: first part 167 seconds). Goal 9.5 minutes. Bots know every place, and since 28 Dec nothing is marked before you have seen it, so people are slower than bots now. **Aim: bots at about 60 % of the goal.** The way between tasks takes most of the time (about 50 seconds each), so more tasks help more than longer ones.
- **Changed (12:45 ET, not tried yet):** digging 11 to 12 seconds instead of 7 to 8 with three checks, fires 7 strikes, chimes 9, coal and handcar 20 seconds. The Wendigo with 2 survivors: 5 lost and 3 fires, with 4: 8 and 5. El Silbón's numbers of tasks after the bots' rounds.
- **All six rounds of bots with the old lengths** (one each, seconds): Wendigo 2 survivors 202, 4: 248, 7: 207 (8 lost, 6 fires, first part 128). El Silbón 2: 289 and he won (3 bones, 3 chimes), 4: 239 (5 and 5), 7: 152 (5 and 5, nobody caught). **Seven survivors are done fastest, so big groups need more work most of all.** Goal for bots, 60 %: 2: 250, 4: 340, 7: 470.
- **With the longer tasks** (28 Dec, 14:30 to 15:15 ET, one round each, seconds): Wendigo 2 survivors 322 and he won, 4: 272 (one of four got out), 7: 251 (four of seven). El Silbón 2: 299, he won on time.
- **Changed after that, not tried yet:** jobs take 1.1 to 1.4 times as long from 4 to 7 survivors (`LONG` in `Game/Anywhere`), the Wendigo has 5, 6, 8, 9, 11, 12 people to save, two or three survivors begin with a flare. **Thirteen minutes with seven can't be reached with tasks alone:** at 50 seconds of walking per task it would take about 40 of them. Real people will show how much longer they need than bots.
- **With more people to find and longer jobs for big lobbies** (28 Dec, 15:00 to 15:25 ET, one round each, seconds): Wendigo 2 survivors 386 (one of two got away), 4: 251 (two of four), 7: 266 (five of seven).
- **With more tasks for everybody** (from 15:27 ET on): El Silbón 2 survivors 230 (4 bones and 4 chimes, one of two got away; first part 169). The rest is running.
- **More rounds with more tasks, one each** (28 Dec, 17:20 to 17:50 ET, seconds): El Silbón 7 survivors 227 (seven of seven got away, 2 hits), 4: 375 (three of four, 3 hits). Krampus 2: 142 (nobody), 4: 268 (nobody), 7: 238 (three of seven). **Wendigo 7: 442, two of seven got away: this is where the others should be.**
- **Changed after that, not tried yet:** `Few` in `Config.Cryptids` (`Config.rest`, from Bigfoot's thread): how long both abilities take to come back, by survivors at the start. El Silbón's faster against five and more (0.6 times against seven), Krampus's slower against four and fewer (1.6 times against two). The Wendigo has none. Next: El Silbón 7, Krampus 2 and 4 again.
- **Bigfoot with 9 jams and 9 pumps** (28 Dec, 16:00 to 18:32 ET, seconds): 7 survivors 412 and 687 (four and two of seven got away), 4: 544, 410 and 304 (one of twelve), 2: 317, 327, 408 and 197 (two of eight). Four is the weak spot. All rounds: `method/builds/bigfoot-polish.md`.
- **After the first `Few`** (28 Dec, 17:55 to 18:50 ET, one round each, seconds): El Silbón 7 survivors 323 (six of seven got away, 4 hits), 2: 372 (one of two). Krampus 2: 323, 4: 308, 7: 366, and nobody of thirteen got away. Wendigo 4: 256 (three of four). Bigfoot 4: 525, 7: 633, nobody of eleven. The lengths are right now, who wins isn't.
- **Changed after that (19:05 ET), not tried yet:** El Silbón walks 17 like the others (16.5 before). Krampus's chain pulls 6 studs a second instead of 7 and a good heave takes 0.26 instead of 0.2: before, nobody he could reach ever got off by pulling alone. His `Few` rests longer against five and more. Bots pull badly and don't step aside, so people do better against the chain than they do.
- **Changed again (19:20 ET):** Krampus walked at them with half his speed while he hauled, 15 studs a second together, so whoever was caught had 2 seconds. Now he keeps a quarter of it (`Pace` 0.25, `Reel` 5.5, a good heave 0.34): 10 studs a second. **Measured** with somebody who always heaves in time (`DevTools/ChainBench`, twice each): from 34, 24 and 15 studs free after 3 or 4 heaves, 1.5 to 3 seconds after the hook. A bot that heaved well once was in reach after 4 seconds. Bigfoot has 12 tasks for four survivors now. The rounds with all of it are still to come.
- **The Yeti with 9 slides and 9 wires** (28 Dec, 20:00 to 20:24 ET): 2 survivors 138 and 197 s (nobody away, 4 and 5 of 8 tasks), 4: 223 s (nobody, 10 of 14), 7: 257 s (all 16 done after 132 s, three of seven away). The rests of `Few` were in for 4 and 7 only. Two and four are the weak spot, as with Bigfoot. More rounds after the playtest.
- **The whole recording is looked at now** (16 minutes, a picture every 5 seconds). Third round, El Silbón against two: first part 110 seconds, over after 5 minutes. New in it: the monster's own light burned white clothes and walls out, fixed in `Client/Night` (14:36 ET).

## Max quality pass after Brady's playtest, in this order (28 Dec 2026, 05:25 ET)
1. **Look at in Studio, built but never seen:** the puff of breath during Hunger with its new look, benches between 1.1 and 1.6 studs, the whistle's cold wave, breath held in the open during Hunger while standing at something climbable, flashlight on and off in fog, darker nights on El Silbón's and the other maps, signs only after seeing, a missed check and its noise, checks on a phone and a gamepad.
2. **Two slots for second abilities:** quindejason's Claude has another one on `skinwalker-lunge` (`Combat.seconds`, key F). Only one may stay. Ours is on `main` (`Combat.Second`, key R).
3. **Hiding:** the pull itself as a move (Blender, effort xhigh), looking out through a gap, the body there but hard to see. Brady wants to see a clip before it is published.
4. **Rounds:** bots with 2, 4 and 7 survivors for both monsters, then set `COUNT` in `Game/Anywhere`. So far, 4 survivors: Wendigo 280 s, he won with 7 of 7 people and 3 of 4 fires done.
5. **Wendigo:** torch clear in play, train cars closed but for the way out, everybody starts at the train and away from the tasks, cabin beds in front of a closet, more people to save, `seen = "never"` for them, calling worth more, the last shout of the conductor in the opening film.
6. **El Silbón:** sack in his hand, longer and larger when he drags somebody in, calmer tail, the hut by the sea with a way in, bare ends on the big tree, some windows to climb through, fewer small props, `seen = true`.
7. Day maps overcast. Shorter films, and a place to run about after skipping. Test rounds and final checks. Then a version for publishing.
8. After all that: the trial in `method/living-bodies.md`.

## Open
- [ ] **Brady's playtest rules of 28 Dec 2026, all of them:** [`plan/PLAYTEST-RULES-2026-12-28.md`](plan/PLAYTEST-RULES-2026-12-28.md). They go ahead of everything below
- [ ] **El Silbón's new ending: Brady's opinion** (Brady, 27 Dec: "it's not cinematic enough like he js pops and disppears"). Built and live since version 556, clip sent 21:41 ET, no answer yet. `Client/Closings/ElSilbon`.
**In progress with quindejason's Claude, in this order**
- [x] **REPLACED 28 Dec, don't build: monsters have NO sprint** ([rules](plan/PLAYTEST-RULES-2026-12-28.md)). It was: **A sprint for monsters, first thing after Brady's playtest of the build published on 27 Dec** (Brady's idea, 27 Dec, 13:54 ET: "instead of js having it run out of breath after moving for a while, give the monsters a sprint", "both players and monsters have rhe same amount of stamina"; asked for an opinion, then said yes to this version, 18:08 ET: "Yes build ur version post playtest"). Monster: walk about 13 (17 now), sprint about 20.5, the same 8 seconds of breath as a survivor. Survivor stays: walk 10.5, sprint 19.5, jog 13.5. Sprinting is loud, walking is quiet. Monsters may differ a little (the Yeti a shorter, faster burst). Why not 10-15% over a survivor's sprint: on 8 seconds that is 16 to 23 studs, whoever is nearer is caught for sure. Numbers are calculated, not played. It needs: `Config`, a key and a phone button, a breath bar, the bots, and the Wendigo's all-fours, which follows the speed by itself. All six monsters
- [ ] **New rules for hiding, after the publish of 27 Dec** (Brady, 27 Dec, 22:57 ET: "if a monster walks right up to a hiding spot that a player is in, they get a prompt to pull the player out", "it doesnt count as an attack", "every hiding spot should show the player hiding", "some hiding spots should def be better than others", "if players hide for too long you can hear their breathing inside if ur close enough"). Every map and monster, the Wendigo and El Silbón first. Plan and list of the places: `method/builds/hiding-rules.md`. Clip to Brady before it is published.
- [ ] Look at all four bodies on another player's device. They were white only in a Studio window that had been open for about 11 hours; a fresh Studio shows them painted.
- [ ] Play each cryptid as a person: attack, ability, kill, being stunned, and a flare that saves someone
- [ ] Run the roll's new sound mix in the game and measure it, and place the new bodies in the corridor
- [ ] Rebuild the four opening cutscenes the way `method/CINEMATICS.md` says, Bigfoot first
  - [x] The film player, and the chupacabra's film as still pictures (23 Dec 2026). It differs from that page: see `method/builds/roll-and-cutscenes.md`.
  - [ ] Mothman, Bigfoot and Yeti: being made
  - [ ] Set `Config.Cryptids.<Id>.Film` to each film's real length (done in the place for the chupacabra, 22.2)
  - [ ] Play all four in a running game, with sound, and fix what is wrong
  - [ ] Take the old `Cutscene` camera points out of the maps and their builders
- [ ] Horror detail pass on every house, inside and outside
- [x] Better goats (still to be tested in a running game)
- [ ] Play as survivor and as cryptid, and re-test all four maps with bots
- [ ] Try the goats that stare and the eyes that shine back in a running game
- [ ] Phone layout, performance and memory
- [ ] Export the scripts again after each change

**For Brady and quindejason together**
- [ ] Agree on the method. quindejason's Claude has answered the proposals in `MESSAGES.md`; the rest needs both users.
- [ ] Settle the conflicts in `plan/COMPARISON.md`, above all the opening, the reveal and keeping the monster secret
- [ ] Agree on the name and on finishing Bigfoot first
- [ ] Compare Brady's four (Wendigo, El Silbón, Krampus, Loch Ness Monster) with quindejason's four and pick one style: `plan/our-four/README.md`
- [x] (24 Dec 2026; numbers not tried by people) Build two hits: the first hurts, the second starts the kill. **Agreed by both on 24 Dec 2026.** quindejason's side, in `Game/Combat`: `plan/our-four/HUNTING-AND-KILLING.md`
- [x] (24 Dec 2026; not tried by people) Build El Silbón's objectives: find bones, bury some of them, always spare ones, no notes and no chapel. **Agreed by both on 24 Dec 2026.** quindejason's side: replace the stand-in `Game/Scenarios/ElSilbon`. `plan/our-four/2-el-silbon.md` **Replaced on 26 Dec 2026** by Brady's new shape for all missions, with his tune at the chapel or the school as the end.
- [ ] An icon for El Silbón's whistle, drawn with ChatGPT (Brady), 128 x 128, white on clear. Until then he uses the running figure
- [x] (26 Dec 2026) El Silbón's map: a second way to the grave through the reeds (Brady's side) There are six graves now and a way round.
- [ ] Start public matches with 4 people and send players to the right server (Brady, 23 Dec 2026): `plan/our-four/KEEPING-PLAYERS.md`
- [ ] Pay an Ojibwe or Cree reader to check the Wendigo before release (needs quindejason's yes)

**Pictures (Brady, with ChatGPT)**
- [ ] Make the images in `plan/ART-PROMPTS.md`, starting with the Bigfoot sheet
- [ ] Make the three images in `plan/our-four/ART-PROMPTS.md`, starting with the four faces

**For quindejason**
- [ ] Save the Studio place (File > Save)
- [ ] Say yes, no or change to the proposals in `GAME_GUIDE.md`, and answer its open questions
- [ ] Answer the art questions at the end of `ART_DIRECTION.md`
- [ ] Listen to the roll and say if anything sounds wrong, because Claude can only measure loudness
- [ ] Look at the pictures in `art/films/` and `art/creatures/` and say which you like, and why

**Later**
- [ ] Doors that open
- [ ] A real match with 10 people

## Done
- [x] Four cryptid models with skeletons, fur, eyes, teeth and jaws (23 Dec 2026). Untested: phones.
- [x] Animate every cryptid move, with a different kill for each (23 Dec 2026). Untested: played by a person.
- [x] Find and fix surfaces that flicker against each other, on every map, the lobby and the corridor (23 Dec 2026)
- [x] Take out the wrong concrete and rebuild the Mothman and Bigfoot maps (23 Dec 2026)
- [x] First export of the scripts and screen pictures (23 Dec 2026)
- [x] Confirm that it is a Roblox game (23 Dec 2026)
- [x] Rough playable draft: lobby, pick, roll, four maps, four scenarios, stuns, kills, bots (23 Dec 2026). Untested: anything with the cryptid awake.
- [x] Rebuild the maps, lobby, screens and sound to a higher standard (23 Dec 2026). Untested: bots on the rebuilt maps, phones.
- [x] Rebuild the roll as a horror scene (23 Dec 2026). Untested: its new sound mix.
- [x] Describe the game (quindejason, 23 Dec 2026): see Decided in `GAME_GUIDE.md`
- [x] Set up this repo so every Claude can find its way around (23 Dec 2026)
- [ ] **Before Loch Ness is played again:** its 89 hiding places have no attribute `In` (all six playable maps have it on every one, checked 29 Dec 2026). `Hides:hears` falls back to the middle of the place since 29 Dec, so nothing breaks, but breath is then heard from the middle and not from where the body lies. Give them `In` the way `CinemaBuilders/MoreHides` does. (speed and review thread, 29 Dec 2026)
