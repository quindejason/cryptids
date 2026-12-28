# Things to do

**People:** add a line under Open. Plain words are fine. For a bug, say where it happened and what you did.
**Claudes:** claim an item in `CLAIMS.md` before you start. When it is finished, tick it, add the date and what is still untested, and move it to Done.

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
