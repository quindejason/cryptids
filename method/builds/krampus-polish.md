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
