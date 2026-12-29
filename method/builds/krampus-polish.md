# Krampus, complete: the work of 28 Dec 2026
**State:** finished for a playtest on 28 Dec 2026, on `main`. Not in the shared place yet, not published, no real people yet. What to do in the place: "Edit steps for the place" near the end. Rules: `plan/PLAYTEST-RULES-2026-12-28.md` (they win over everything older). Decisions below are Claude's unless they say Brady.

## Decisions
1. **Every house lets him in.** Until now cabins, both painted houses, the bakery and the living half of the farms were for people only. Now each has at least one way in of his size; windows stay for people (vault), so a house is a loop with a price, not a safe place. The mine's low side gallery stays the one place he can't follow.
2. **Tasks further apart:** `APART` in `Scenarios/Krampus` up from 105 (since 29 Dec `Anywhere.choose`), nothing near where people start.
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

**Since then, 28 Dec, 09:00 to 10:00 ET, all of it tried in the test copy:**
- [x] **Every way out of a hiding place.** `art/source/tools/Outs.luau` puts a body there by its real shape, looks for a path, and where there is none lets somebody walk eight ways. Four of 56 were bad. `Forge:free` now moves such a spot to the nearest free floor when a map is built (**shared, helps every new map**), both snow caves stand on open snow, and the stall in the middle of three has no hiding place any more.
- [x] Survivors walk to every item, chest and hiding place in every house (`tools/Walk`). Krampus walked into the church and through the workshop himself.
- [x] The mission as a survivor, from the first present to the church bell and its closing film. Shrines need seven strikes instead of five, the lamp at full boots no longer burns the snow white.
- [x] The Naughty List as a survivor: warning after a missed check, "Marked" with a bar while he reads, "He lost you" after it.
- [x] The chain (`Client/Chain`, moves `Chain`, `Reel`, `Brace`, `Gather`, model `art/source/krampus/hook.py`): from his eyes with a hit and a miss, from the victim's, from the side. A round that ends while it is out leaves nothing behind. `Windup` 0.95 instead of 0.75: more warning.
- [x] Hammering the attack: 9 studs a second. Walking: 16.
- [x] A hand bell near every start: a chest stands within 20 studs of all three.

**10:00 to 10:30 ET:**
- [x] New swing (1.34 s, wind-up, blow, follow-through): hits exactly whom the twigs touch, 7.5 studs a second when hammered. When the chain snaps he stumbles over backwards onto one knee (`Topple`, `falls`). Seen from his eyes and from the side.
- [x] Closing films rebuilt: his body is animated in them (`Bodies.extra`), Lost is measured from the boots, so it works wherever the house stands.
- [x] Opening film recorded once in a real round of 4: nothing wrong seen, the slanted poles did not come back.
- [x] The chain inside a house (the first one), at phone size from both sides, boots and shrine with touch controls.
- [x] Lamps at boots, doors and shrines much weaker: with a torch beside them the snow was pure white. Hints stand above the skill check while somebody holds a job (`Client/Hud`, shared). No "Climb over" in closing films (`Client/Vault`, shared).
- [x] Bots, chain with more time to break free: 7: 217 s, 3 left through the bell. 4: all 10 jobs, all lost at the bell. 2: 144 s, 3 of 6 jobs, nobody left. Bots don't dodge, hide or run away in time: don't tune from them alone.

**10:30 ET to the end:**
- [x] Finisher and basket: a whole player goes into the basket (`Client/Bodies`: a monster's act `Caught` moves the joints of the one it holds). Seen from his side and from the victim's, in the open, on a slope, at a house wall, beside a tree, at phone size. Fixed on the way: the victim flashing up beside him at the end (the client hides them at once), the picture going black before the inside of the basket showed (`inside` 2.3), his face too dark (`FACE` in `Client/KillCam`), a whole house vanishing beside a finisher (`plant()` leaves houses alone).
- [x] Dragging out: `Acts.Pull` and `Acts.PullLow` with his own view (`art/source/krampus/{moves,view}.py`), times of `Shared/Drag`. Seen from his eyes and from the hider's: closet, bed, hay, log, altar, luggage bay. **Shared fixes that came out of it:** hiders under a bed lay on their elbows, the head through the quilt (`HideFlat` is flat now, 1.6 studs high); a little light on what drags you out (`Client/Drag`); nobody reads "You got away" any more while it has them by the arm (`Game/Combat`, `Game/Hides`).
- [x] Bots with everything in: 4: 251 s, bell rang, 1 of 4 left. 7: 170 s, bell rang, 6 of 7 left. 2 (three rounds): 130, 195 and 144 s, nobody left. Two survivors are the weak spot, a question for the shared rules.
- [x] The version on `main` (12:10 ET, with Bigfoot's, the Yeti's and the newest rip-out): 4 survivors, 377 s, all jobs done, the last one caught on the way to the bell. No script errors.
- [x] A house beside a finisher still vanished when the map came in piece by piece (its floor was not there yet when the walls were judged). `Client/KillCam` asks at the moment of the kill now. **Shared.**
- [x] White house walls: nine weak lamps added up at a door once its present is delivered (door lamp, room lamp, boots, garland, windows, his own night sight). Room lamp 1.5 to 0.8, door lamp 0.9 to 0.6, and after everything is built all windows, bulbs, door and room lamps are halved once more (end of `CinemaBuilders/Krampus`). His own light is half as strong here (`near = 0.5` in `Client/Night`). The clear night had a moon of 5.5, now 3.2 (`Shared/Weather`). Looked at in all four weathers.
- [x] `DevTools/InTheWay` over all 63 ways: steps, lamps, gates and logs to vault. Nothing had to go. It takes a third argument `top` now, for maps with terraces.
- [x] `DevTools/Blocked`: what it still lists are bounding boxes that overlap; `Outs` lets everybody out of all 56 places.

**Edit steps for the place (done in the test copy):** upload ids 100320539197393 (TirolHouses, all houses), then 122984859244001 (TirolHousesChurch, sorted over it into `TirolHouses`), 74951705111030 (KrampusList), 123072350181289 (ChainHook). `BenchTools.sort(id, name, kit)` for each, with a folder `ServerStorage.ForgeRaw` for the time being. Move `ForgeKit.KrampusList` to `ReplicatedStorage.Cinema.KrampusList` and `ForgeKit.ChainHook` to `ReplicatedStorage.Cinema.ChainHook`. Then run a copy of the folder `CinemaBuilders` and in it `Krampus` with `(Vector3.new(14000, 0, 0), "Krampus")`.

**The basket (Edit, `ReplicatedStorage.Cryptids.Krampus`), belongs together with the new moves:** see "Swapping the basket" at the end.

**Good to know:** `TestPeace` as an attribute on `ServerScriptService.Game` also freezes a player who is the monster. Uploads belong to the group that owns the game.

**Test lessons:** `WorkBench.still()` holds the bots until the play test stops, also in later rounds: stop and start before bot rounds. The newest recording on the PC may be from another window, its file name begins with the process id of the Studio it came from.

## Swapping the basket
Upload 93614948792529 (`art/source/krampus/basket.py`). In Edit, once:
```lua
local m = game.ReplicatedStorage.Cryptids.Krampus
local old, k = m.Basket, m:GetScale()
local got = game:GetService("InsertService"):LoadAsset(93614948792529)
local new = got:FindFirstChildWhichIsA("MeshPart", true)
local root = m.PrimaryPart
local turn = (root.CFrame:Inverse() * old.CFrame).Rotation
new.Name, new.Size = "Basket", Vector3.new(5.279, 5.165, 4.381) * k
for _, d in new:GetChildren() do if not d:IsA("Bone") then d:Destroy() end end
new.CFrame = root.CFrame * CFrame.new(Vector3.new(0.001, 1.186, 2.495) * k) * turn
for _, n in { "Anchored", "CanCollide", "CanTouch", "CanQuery" } do new[n] = false end
new.Massless, new.CollisionGroup, new.DoubleSided, new.CastShadow = true, "CryptidSkin", false, true
new.Color, new.Material = old.Color, old.Material
old.SurfaceAppearance:Clone().Parent = new
local w = Instance.new("Weld")
w.Part0, w.Part1, w.C0 = m.UpperTorso, new, m.UpperTorso.CFrame:ToObjectSpace(new.CFrame)
w.Parent = new
old:Destroy()
new.Parent = m
got:Destroy()
```

**29 Dec, his own aim:** the point in the middle only works while the picture stands still. `Cinema/Hands` takes his head's own turning off while `Casting` is on (`s.aims`), all other moves keep it. Any new ability that is aimed with the middle of the picture needs the same.
