# The shop: where it stands and how to go on (29 Dec 2026, 03:46 ET)
Goes into the game tonight, together with everything else that is new (Brady, 29 Dec, 03:45 ET). **Nothing of it has ever run in the game.** Branch `claude/project-thread-6fky0n`, no pull request yet.

## Done
- **Code:** shop with a page of small pictures and a large view you can turn (`Client/Purse`, `Client/Inspect`), odds menu at the bottom left (`Client/Odds`), group reward as a spot in the lobby, bigger signs, tickets back to 1 on a new server while paid boosts stay. Tested outside Studio: `tools/shop_test.py` 143 passed, `tools/odds_test.py` passed. `tools/pack_test.py` fails until the second monster is back in.
- **Models, all from Blender:** six monster looks, three lights, three endings. How each was made: `method/builds/shop-epics.md`. The glb files, their pictures and the finished `.blend` of the scarecrow and the drowned one are in the project's shared folder, `cryptids-looks/`.
- **Products on Roblox: all made, off sale, and right as of 03:46 ET** (`tools/products_check.py`: "all right"). The scarecrow's product (3755016000, was Moth-eaten) already has its new name, text and picture, so do the pack of six and the drowned one. Roblox may still be checking the new pictures.

## Next, in this order
1. **The test copy** `shop3.rbxl` is current with main as of 03:55 ET. Build it again with `tools/test_place.py` when main has moved.
2. **Studio, in our own copy:** check that nobody is playing, write yourself into the slots file. Shop, large view, odds menu, group spot and signs first, on a phone, a laptop and with a gamepad.
3. **Then the items.** Everything is uploaded (`plan/SHOP-UPLOADS.md`) and the ids are in the scripts. Once in Edit: `return require(game.ServerStorage.CinemaBuilders.ShopThings:Clone())()`. It puts in the signs, lights, endings and all six looks, and says for each whether it worked. `ReplicatedStorage/Cinema/Acts` must exist. Look at each look from 40, 60 and 100 studs next to the free one. Check in the shop's window that the scarecrow's crow turns its head there.
4. Clips for Brady. He hasn't judged the scarecrow or the new eels yet.
5. **Never merge this branch into `main`** (max quality, 29 Dec, 05:45 ET): ten older commits carry a private address. The max quality Claude has it as one clean commit on branch `step3` and joins what is fixed later the same way. Test with the scripts of `step3` (test copy `shop5.rbxl`). Then hand over: the tested commit, the steps for the real place in order with the asset ids, what was seen working.
6. **The second monster is scrapped for now** (Brady, 29 Dec, 04:06 ET). It is whole in commit `45f06e1346991f212b53a79acdfc993e769cb524`.

## Added at 05:10 ET, to be tested with the rest
- **Pick your monster** (`Client/Choice`, `Client/Menu`, `Game/Choice`, a card in `Client/Purse`; `tools/choice_test.py`): the row without the pass opens Roblox's window, with the pass the page; the shop's card likewise ("Pick one"). In Studio, while `Config.Choice.Selling` is false, a press on the price gives it for nothing until you leave. Outside Studio the row and the card aren't there until it is for sale.
- **Watching a round from the lobby:** the waiting card stays while a round runs, with a large eye, "Watch" (B, cross up on a gamepad). The first question to whoever comes late has two large pictures. **Test with streaming on** (`workspace.StreamingEnabled = true` in Edit): whoever chose the lobby must be able to walk (`InHall`, `Game/Round`), and see people again after "Watch".
- **A fourth sign, PLAY CHESS** (`HallSigns`, kit uploaded again: 105626073459237), and a line on the waiting card.

## The steps in Edit, in this order (06:30 ET, not run yet)
Test copy `shop6.rbxl`: the scripts of `step3` at 5ec8f637, one map (El Silbón). For the real place the same steps, for all six maps.

| Step | Asset |
|---|---|
| Backup of `ReplicatedStorage.Cryptids.Double`, then `Body("Double", asset)` | 74151800100957 |
| `ReplicatedStorage.YetiBurrow` (names without `_Snow0`, `Forge.wear` Snow, at the origin) | 76546599714023 |
| `Forge.sort(asset, "PullKit")` | 119167627605937 |
| `HelperKit(asset)` | 104197188084739 |
| Per map: `PropMends`, `Limbs`, Wendigo `TrainGaps`, Bigfoot `ShoreMarks`, `MoreHides(name)`, `PullDowns(map)` | none |
| `ShopThings()`, last: the drowned one needs the haired body | `CinemaBuilders/ShopIds` |

```lua
-- Edit, once, in the shop's test copy (one map: El Silbón). Says for every step whether it worked.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local B = SS.CinemaBuilders
local out = {}
local function step(name, f)
	local ok, r = pcall(f)
	table.insert(out, name .. ": " .. (ok and "ok " or "WRONG ") .. (type(r) == "table" and game:GetService("HttpService"):JSONEncode(r) or tostring(r)):sub(1, 400))
	task.wait()
end
local function load(id) return game:GetObjects("rbxassetid://" .. id)[1] end
local function run(n, ...) return require(B[n]:Clone())(...) end
local Forge = require(B.Forge)

step("backup of the bare Skinwalker", function()
	if SS:FindFirstChild("Backup_1229_DoubleBare") then return "was there" end
	local c = RS.Cryptids.Double:Clone()
	c.Name, c.Parent = "Backup_1229_DoubleBare", SS
end)
step("haired Skinwalker", function() return #run("Body", "Double", load(74151800100957)):GetChildren() .. " children" end)
step("burrow kit", function()
	local new = Instance.new("Folder")
	new.Name = "YetiBurrow"
	for _, q in load(76546599714023):GetDescendants() do
		if q:IsA("MeshPart") then
			local p = q:Clone()
			p:ClearAllChildren()
			p.Name = p.Name:gsub("_Snow%d*$", "")
			Forge.wear(p, "Snow")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CFrame, p.Parent = true, false, false, false, CFrame.new(), new
		end
	end
	local names = {}
	for _, p in new:GetChildren() do table.insert(names, p.Name) end
	assert(new:FindFirstChild("BlockA") and new:FindFirstChild("Pit"), table.concat(names, " "))
	local old = RS:FindFirstChild("YetiBurrow")
	if old then old:Destroy() end
	new.Parent = RS
	return #names
end)
step("pull-downs, kit", function() return Forge.sort(load(119167627605937), "PullKit") end)
step("second pocket, kit", function() return run("HelperKit", load(104197188084739)) end)
for _, map in workspace.Maps:GetChildren() do
	step(map.Name .. " PropMends", function() return run("PropMends", map) end)
	step(map.Name .. " Limbs", function() return run("Limbs", map) end)
	if map.Name == "Wendigo" then step("TrainGaps", function() return run("TrainGaps", map) end) end
	if map.Name == "Bigfoot" then step("ShoreMarks", function() return run("ShoreMarks", map) end) end
	step(map.Name .. " MoreHides", function() return run("MoreHides", map.Name) end)
	step(map.Name .. " PullDowns", function() return run("PullDowns", map) end)
end
step("shop", function() return run("ShopThings") end)
workspace.StreamingEnabled = true
return table.concat(out, "\n")
```

## Waits for Brady
- Whether the four odds boosts go on sale before the next publish. Nothing goes on sale without his yes. Steps: `plan/ROBUX-PRODUCTS.md`.
