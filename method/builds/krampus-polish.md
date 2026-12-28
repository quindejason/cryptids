# Krampus, complete: the work of 28 Dec 2026
**State:** in work, branch `krampus-polish`. Rules: `plan/PLAYTEST-RULES-2026-12-28.md` (they win over everything older). Decisions below are Claude's unless they say Brady.

## Decisions
1. **Every house lets him in.** Until now cabins, both painted houses, the bakery and the living half of the farms were for people only. Now each has at least one way in of his size; windows stay for people (vault), so a house is a loop with a price, not a safe place. The mine's low side gallery stays the one place he can't follow.
2. **Tasks further apart:** `APART` in `Scenarios/Krampus` up from 105, nothing near where people start.
3. **Presents, boots and shrines are unmarked until somebody has seen them,** and then only for that person. He keeps seeing where work is open.
4. **The bowls of sweets go** (off since 26 Dec, now out of the code and the map's props). He has: birch, chain, Naughty List, costume/bells, hand bell against him.
5. **The Naughty List** (second ability): Brady's list of 28 Dec says build it. Whoever slipped at a task last stands on it, always one name. They are told at once. For six seconds he sees them through walls, and his bells ring so loud that everybody knows where he is. Nobody has slipped yet = the button is grey. Cooldown 32 s to start with.
6. **No water:** stream and pond are frozen, nothing to change for the water rules.

## Done / open
See the list at the end, newest first.

### 28 Dec, 04:22 ET
**Written, none of it run in Studio yet:**
- [x] Houses: every entrance and every way between two rooms is 8.4 x 12.9, looked at from outside in Blender. Export running, not uploaded.
- [x] Tasks 125 to 165 studs apart, nothing to do within about 85 studs of the start (worked out with 200 to 300 draws for each lobby size). First start beside the last bus.
- [x] A chest in sight of each of the three starts, for the first hand bell.
- [x] Signs only once a player has seen the thing (`Client/Seen`, on `main` for everybody). Logic checked outside Studio.
- [x] The church clock shows how far they are. No timer for survivors.
- [x] Night slightly darker, sweets taken out, fewer and larger props.
- [x] The Naughty List, server side (`Game/Naughty`, `Config.Cryptids.Krampus.Second`).

- [x] Furniture: 27 small pieces out (chairs, stools, crates, sacks, cradle, font), beds, tables and stoves away from doors and vault windows. Checked on floor plans worked out from the real walls: he gets to 83 to 94 % of the floor of every house.

**Open:**
- [ ] Looks inside, light strings against the taller houses, upload, new ids in `krampus-map.md`
- [ ] The Naughty List: scroll, animation, sound (in work). Its button waits for the shared slot for second abilities
- [ ] Chain, attack, finisher (after the list)
- [ ] From the shared pieces: skill check in filling the boots, loud bells, round times, hand bell in the containers
- [ ] Short opening film: the seven costumes, a gift for the boots, a shrine and the bell. The film of today still tells half of the old mission
- [ ] Studio: pictures from both sides, phone size, bots with 2, 4 and 7

### 28 Dec, 05:35 ET: stopped at the usage limit. Carry on here
**Everything is on branch `krampus-polish`** (main merged at 05:25, with the lead's skill checks). Nothing of it is in the shared place yet, nothing is published. The half-finished new chain is on branch `krampus-chain-wip`.

**Tried in Studio (a test copy, Claude as Krampus or as a survivor, 3 bots, he or they standing still):**
- [x] Opening film, 33 s, shot by shot in the preview, not yet recorded in a real round. In one early preview two dark slanted poles crossed the clock shot; not seen again, look for them.
- [x] The Naughty List from his own eyes: scroll, name written in red, "On the list" with a bar, cooldowns 32 s and 8 s apart. **Written after that and not tried:** the sign that goes along with whoever is on it (`Cues.heard` with `part`, `stay`), bells quieter for himself, the roll loaded early (the first time its rod hung there without paper).
- [x] Every way in (`tools/Doors`), every room (`tools/Rooms`). The Moon house was turned by 90 degrees: he could not get in. Church: a pillar stood in its vault window, moved.
- [x] All 56 hiding places looked at. **Fixed and not built or tried yet:** the beds in Fish and Mill let you out through the wall, both empty mine carts let you out into rock or a frame, five kinds had no proper name on the prompt (`Game/Hides`, Names).

**Next, in this order:**
1. Build the map again (Edit steps below) and look at hiding places 9, 18, 36, 37. An overlap test also named the way out of 21, 22, 29, 35, 43, 45, 52, 53 (a solid touches it): use each once and get out.
2. `tools/Walk` in a play test. Then the tasks as a survivor: boots, shrines, bell, signs only after seeing them, skill checks, and the list from the survivors' side. Phone size.
3. Chain (visible flow from the hand, hook, drag, reel back), attack never faster than walking (measure 20 s of attacks), finisher and basket for a whole player. In Blender, with real weight.
4. Hand bell in the lead's containers, one near each start, once they are on `main`.
5. Closing films shot by shot. Pictures from both sides, PC and phone. Rounds with 2, 4 and 7 bots and a moving monster. With 3 bots and a monster that stands still everything was done in about 3 minutes, before the longer jobs and skill checks.
6. Hand over: `CHANGELOG`, `STATE`, `MESSAGES`, `krampus-map.md`, release the claim.

**Edit steps for the place (done in the test copy):** upload ids 100320539197393 (TirolHouses, all houses), then 122984859244001 (TirolHousesChurch, sorted over it into `TirolHouses`), 74951705111030 (KrampusList). `BenchTools.sort(id, name, kit)` for each, with a folder `ServerStorage.ForgeRaw` for the time being. Move `ForgeKit.KrampusList` to `ReplicatedStorage.Cinema.KrampusList`. Then run a copy of `CinemaBuilders.Krampus` with `(Vector3.new(14000, 0, 0), "Krampus")`.

**Good to know:** `TestPeace` as an attribute on `ServerScriptService.Game` also freezes a player who is the monster. Uploads belong to the group that owns the game.
