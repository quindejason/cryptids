--!nocheck
--[[ Closes a part of a standing map for small lobbies (Game/Fit has the why and the rules). Runs only while editing, as often as you like:
         return require(game.ServerStorage.CinemaBuilders:Clone().SmallMaps)("Wendigo")
     It moves nothing on the map itself. The banks lie in ServerStorage.SmallMaps.<Id>.<Part> and come out when a round needs them.
     It answers with what is left in every part. Look at it before you believe it: both exits, a start and a lair for it, enough of each kind of work
     (3 with 3 or 4 people, 4 with 5: Game/Anywhere. Config.SmallUpTo says how many people play small), hiding places within 65 studs of the work (method/map-strategy-check.md).
       Edge = the line of the bank, from one border of the map to the other: { x, z }, ..   Open = the side people play on: 1 = right of the way along it,
              seen from above with north up, -1 = left.   Close = the corners of the map that belong to the open part, in order, after the last point of the line
              Keep the line 20 studs and more from every house, rope end and path on the open side: whoever is chased along it must get through
       Keep = names that are never taken away or numbered again, because the scenario only uses them as patterns
       Clear = folders of the scenery whose pieces make way where the bank lies in them: a standing tree can't grow through a fallen one. They only get a tag,
              Out_<Id>_<Part>, and are gone in a round that plays on this part. So run this again whenever the map was built again. Snow needs no Clear: it lies on things
       To see a bank on the map while editing: SmallMaps("Wendigo", "North") puts a copy into workspace.Maps.<Id>.Look. SmallMaps("Wendigo", false) takes it away ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local CollectionService = game:GetService("CollectionService")
local V3, CF = Vector3.new, CFrame.new

local MAPS = {
	Wendigo = {
		kits = { "SidingBank" }, notes = { "SidingBank" }, keep = "Lost", bank = "Snow", room = 13,
		parts = {
			-- the line of the train is in both: the engine and the handcar are the two ways out
			North = { open = -1, edge = { { -262, 44 }, { -190, 36 }, { -118, 34 }, { -62, 44 }, { 0, 60 }, { 60, 76 }, { 110, 92 }, { 170, 94 }, { 262, 82 } }, close = { { 262, -262 }, { -262, -262 } } },
			South = { open = 1, edge = { { -262, -44 }, { -180, -40 }, { -110, -58 }, { -50, -62 }, { 20, -48 }, { 110, -44 }, { 190, -50 }, { 262, -44 } }, close = { { 262, 262 }, { -262, 262 } } },
		},
	},
	Bigfoot = {
		kits = { "PineWood", "PineGear" }, notes = { "PineWood", "PineGear" }, bank = "Timber", room = 13, clear = { "Forest", "Runs", "Landing", "Creek" },
		parts = {
			-- the camp, the river, his den and the way west: the truck's road and the rope bridge. North and east are closed
			West = { open = 1, edge = { { -354, 56 }, { -255, 48 }, { -212, -30 }, { -165, -70 }, { -160, -215 }, { -105, -252 }, { 20, -254 }, { 52, -205 }, { 56, -95 }, { 130, -62 }, { 236, -54 }, { 262, 40 }, { 272, 196 }, { 272, 250 }, { 236, 354 } },
				close = { { -354, 354 } } },
		},
	},
}

local Banks = {}

-- wind-blown snow, taller than he is. The pieces are 46 long and stand 32 apart, each covers the ends of its neighbours
function Banks.Snow(f, b, walk, ground)
	local n = 0
	walk(32, function(p, along, open)
		n += 1
		local back = -open
		local function high(k)
			return math.min(ground(p + along * k), ground(p + along * k + open * 11))
		end
		local a, c = high(-15), high(15)
		local right = (along * 30 + V3(0, math.clamp(c - a, -9, 9), 0)).Unit
		if (right:Cross(Vector3.yAxis)):Dot(back) < 0 then -- its front has to look at the players
			right = -right
		end
		local cf = CFrame.fromMatrix(V3(p.X, (a + c) / 2 - 0.5, p.Z), right, right:Cross(Vector3.yAxis):Cross(right).Unit)
		f:lay(n % 2 == 0 and "SnowBank1" or "SnowBank2", cf, V3(1, b:r(0.94, 1.08), 1), { shadow = false })
	end)
end

-- giants that came down in a storm, two and three over each other, with their roots, broken wood and boulders between them
function Banks.Timber(f, b, walk, ground)
	local n = 0
	local function at(p, dir, lift)
		local a, c = ground(p - dir * 14), ground(p + dir * 14)
		local right = (dir * 28 + V3(0, math.clamp(c - a, -10, 10), 0)).Unit
		return CFrame.fromMatrix(V3(p.X, math.min((a + c) / 2, ground(p)) + lift, p.Z), right, right:Cross(Vector3.yAxis):Cross(right).Unit)
	end
	walk(34, function(p, along, open)
		n += 1
		local lean = CFrame.Angles(0, math.rad(b:r(-7, 7)), 0)
		local dir = lean:VectorToWorldSpace(along) * (n % 2 == 0 and 1 or -1)
		f:lay("SawLog", at(p, dir, -1.2) * CFrame.Angles(b:r(0, 6), 0, 0), V3(b:r(1.25, 1.4), 2.5, 2.5), { shadow = false })
		f:lay("SawLog", at(p + along * 15 - open * 3, CFrame.Angles(0, math.rad(b:r(-14, 14)), 0):VectorToWorldSpace(along), 7.4) * CFrame.Angles(0, 0, math.rad(b:r(-5, 5))), V3(1.3, 2, 2), { shadow = false })
		if n % 3 == 1 then
			local q = p + along * 17 + open * 2
			f:lay("RootWall", CFrame.lookAlong(V3(q.X, ground(q) - 0.8, q.Z), open), 1.15, { shadow = false })
		elseif n % 3 == 2 then
			f:lay("NurseLog", at(p + along * 12 + open * 5.5, dir, -0.5), b:r(0.9, 1.05), { shadow = false })
		end
		for k = 1, 3 do
			local q = p + along * b:r(-16, 16) + open * b:r(6, 9)
			f:lay(k == 3 and b:pick({ "Boulder1", "Boulder2", "Boulder3" }) or "Slash", CF(q.X, ground(q) - 0.4, q.Z) * CFrame.Angles(0, b:r(0, 6.28), 0), b:r(0.8, 1.2), { shadow = false })
		end
	end)
end

return function(id, look)
	local map, def = workspace.Maps[id], MAPS[id]
	if look ~= nil then
		if map:FindFirstChild("Look") then
			map.Look:Destroy()
		end
		if look then
			local c = game.ServerStorage.SmallMaps[id][look]:Clone()
			c.Name, c.Parent = "Look", map
		end
		return look or "gone"
	end
	local shelf = game.ServerStorage:FindFirstChild("SmallMaps") or K.put("Folder", { Name = "SmallMaps" }, game.ServerStorage)
	if shelf:FindFirstChild(id) then
		shelf[id]:Destroy()
	end
	local home = K.put("Folder", { Name = id }, shelf)
	local b = K.on(map, 77)
	local notes = {}
	for _, n in def.notes do
		table.insert(notes, require(script.Parent[n]))
	end
	local f = Forge.on(b, def.kits, notes)
	local down = RaycastParams.new()
	down.FilterType, down.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local centre = b.centre
	local function ground(p)
		local hit = workspace:Raycast(V3(p.X, centre.Y + 120, p.Z), V3(0, -240, 0), down)
		return hit and hit.Position.Y or centre.Y
	end
	local said = {}
	for name, part in def.parts do
		local open = part.open
		local folder = K.put("Folder", { Name = name }, home)
		local walls, bank = K.put("Folder", { Name = "Walls" }, folder), K.put("Folder", { Name = "Bank" }, folder)
		local pts = {}
		for i, e in part.edge do
			pts[i] = centre + V3(e[1], 0, e[2])
		end
		-- the way along the line: fn(point, direction, towards the players)
		local function walk(step, fn)
			local left = step / 2
			for i = 1, #pts - 1 do
				local d = pts[i + 1] - pts[i]
				local u = d.Unit
				local side = V3(-u.Z, 0, u.X) * open
				while left < d.Magnitude do
					fn(pts[i] + u * left, u, side)
					left += step
				end
				left -= d.Magnitude
			end
		end
		b.into = bank
		Banks[def.bank](f, b, walk, ground)
		-- the wall stands where the bank gets steep. Its corners overlap
		local zone = {}
		local function shifted(i, far) -- a corner of the line, moved towards the players by the same distance on both of its sides
			local sum = Vector3.zero
			for k = math.max(1, i - 1), math.min(#pts - 1, i) do
				local u = (pts[k + 1] - pts[k]).Unit
				sum += V3(-u.Z, 0, u.X) * open
			end
			local n = sum.Unit
			local k = math.min(#pts - 1, i)
			local u = (pts[k + 1] - pts[k]).Unit
			return pts[i] + n * far / math.max(0.5, n:Dot(V3(-u.Z, 0, u.X) * open))
		end
		for i in pts do
			local z = shifted(i, def.room) - centre
			table.insert(zone, ("%.0f,%.0f"):format(z.X, z.Z))
			if pts[i + 1] then
				local p, q = shifted(i, def.room - 4), shifted(i + 1, def.room - 4)
				K.put("Part", { Name = "Wall", Anchored = true, Transparency = 1, CastShadow = false, Size = V3((q - p).Magnitude + 3, 160, 3), CFrame = CFrame.lookAlong((p + q) / 2 + V3(0, 50, 0), (q - p).Unit:Cross(Vector3.yAxis)) }, walls)
			end
		end
		for _, z in part.close do
			table.insert(zone, ("%d,%d"):format(z[1], z[2]))
		end
		folder:SetAttribute("Zone", table.concat(zone, ";"))
		folder:SetAttribute("Keep", def.keep)

		local tag, gone = "Out_" .. id .. "_" .. name, 0
		for _, d in CollectionService:GetTagged(tag) do
			d:RemoveTag(tag)
		end
		folder:SetAttribute("Out", tag)
		if def.clear then
			local look = OverlapParams.new()
			look.FilterType, look.MaxParts, look.FilterDescendantsInstances = Enum.RaycastFilterType.Include, 0, {}
			for _, n in def.clear do
				look:AddToFilter(map.Scenery[n])
			end
			folder.Parent = workspace -- parts can only be compared there
			for i, p in bank:GetDescendants() do
				if p:IsA("BasePart") and not p:FindFirstAncestor("Slash") and p.Name ~= "Slash" then
					for _, q in workspace:GetPartsInPart(p, look) do
						local seen = q.Transparency < 1
						while q.Parent.Parent ~= map.Scenery do
							q = q.Parent
						end
						if seen and not q:HasTag(tag) then
							q:AddTag(tag)
							gone += 1
						end
					end
				end
				if i % 60 == 0 then
					task.wait()
				end
			end
			folder.Parent = home
		end

		-- what is left there: the same script the round uses, on a copy
		local Fit = require(game.ServerScriptService.Game.Fit:Clone())
		local copy = Instance.new("Model")
		copy.WorldPivot = map.WorldPivot
		map.Props:Clone().Parent, map.Points:Clone().Parent = copy, copy
		Fit.new(copy, id, 1, name)
		local sets, text = {}, {}
		for _, d in copy.Props:GetChildren() do
			local n = d.Name:match("^(%a+)%d+$")
			if n then
				sets[n] = (sets[n] or 0) + 1
			end
		end
		for n, c in sets do
			table.insert(text, n .. " " .. c .. "/" .. (function()
				local all = 0
				for _, d in map.Props:GetChildren() do
					all += d.Name:match("^(%a+)%d+$") == n and 1 or 0
				end
				return all
			end)())
		end
		table.sort(text)
		for _, d in copy.Points:GetChildren() do
			table.insert(text, d.Name .. (d:IsA("Folder") and " " .. #d:GetChildren() .. "/" .. #map.Points[d.Name]:GetChildren() or "") .. (d:GetAttribute("Starts") and " with " .. d:GetAttribute("Starts") or ""))
		end
		for _, d in map.Props:GetChildren() do -- ways out have to be in every part
			if d.Name:match("^Exit") and not copy.Props:FindFirstChild(d.Name) then
				table.insert(text, "MISSING " .. d.Name)
			end
		end
		copy:Destroy()
		table.insert(said, name .. ": " .. table.concat(text, ", ") .. ". Pieces " .. #bank:GetChildren() .. (gone > 0 and ", make way " .. gone or ""))
	end
	local missing = {}
	for n in f.missing or {} do
		table.insert(missing, n)
	end
	return table.concat(said, "\n") .. "\nMissing models: " .. table.concat(missing, ", ")
end
