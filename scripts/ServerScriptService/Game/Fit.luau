--[[ A map that fits the lobby (Brady, 26 Dec 2026: "make the map grow with the size of the lobby so it's not too big of a map for like 3 ppl").
     With up to Config.SmallUpTo people, him included, only a part of the map is open tonight. Banks of snow, fallen trees or whatever belongs there close the
     rest. It is decided once, before anybody stands on the map, and never changes during the round. Which part it is changes from round to round.

       ServerStorage.SmallMaps.<Id>.<Part>      made by CinemaBuilders/SmallMaps. In it: Walls (nobody gets through), Bank (what you see), and the attribute
                                                Zone = "x,z;x,z;.." the corners of the open part, from the middle of the map
       local fit = Fit.new(map, id, people)     nil = the whole map is open. Takes away everything outside: places to work and to hide, chests, items, flares,
                                                trees to push over, starts and lairs. What is numbered (Hide1, Hide2 ..) is numbered again without gaps, so a
                                                scenario that counts its places finds those of tonight and doesn't have to know about this
       fit.inside(position)                     also as kit.fit.inside in a scenario. Game/Spots asks it for every place it finds
       fit.at, fit.half                         the middle of the open part, and half its size
       fit:close()                              puts the banks there. After the opening film, so that they don't stand in a shot
     A map without a folder in SmallMaps is always open. F2 > Map size, or the attribute TestMap ("Full", "Small", or the name of a part), overrules the count. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Fit = {}
Fit.__index = Fit

local FAR = 200 -- studs between him and the survivors at the start, at least, when the pairs the map names are gone
local LINKED = { Ropes = true } -- folders of Points that stay whole
local last = {} -- map -> the part of the last round there
local rng = Random.new()

local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end
local function where(d)
	return d:IsA("BasePart") and d.Position or d:IsA("Model") and d:GetPivot().Position or nil
end

function Fit.new(map, id, people, wish)
	local parts = ServerStorage:FindFirstChild("SmallMaps") and ServerStorage.SmallMaps:FindFirstChild(id)
	if not parts or wish == "Full" or not wish and people > Config.SmallUpTo then
		return nil
	end
	local list = parts:GetChildren()
	local part = wish and parts:FindFirstChild(wish)
	if not part then
		for i = #list, 1, -1 do
			if #list > 1 and list[i].Name == last[id] then
				table.remove(list, i)
			end
		end
		part = list[rng:NextInteger(1, #list)]
	end
	last[id] = part.Name

	local centre, corners = map.WorldPivot.Position, {}
	local lo, hi = Vector3.one * 1e6, -Vector3.one * 1e6
	for x, z in string.gmatch(part:GetAttribute("Zone"), "(%-?[%d.]+),(%-?[%d.]+)") do
		local p = centre + Vector3.new(tonumber(x), 0, tonumber(z))
		table.insert(corners, p)
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local self = setmetatable({ map = map, part = part, name = part.Name, at = (lo + hi) / 2, half = (hi - lo) / 2 }, Fit)
	function self.inside(p)
		local odd, b = false, corners[#corners]
		for _, a in corners do
			if (a.Z > p.Z) ~= (b.Z > p.Z) and p.X < (b.X - a.X) * (p.Z - a.Z) / (b.Z - a.Z) + a.X then
				odd = not odd
			end
			b = a
		end
		return odd
	end
	function self.beyond(p) -- how far past the edge of the open part: 0 inside. The walls stand 4 studs behind that edge
		if self.inside(p) then
			return 0
		end
		local best, b = math.huge, corners[#corners]
		for _, a in corners do
			local way, to = (a - b) * Vector3.new(1, 0, 1), (p - b) * Vector3.new(1, 0, 1)
			local t = way.Magnitude > 0.01 and math.clamp(to:Dot(way) / way:Dot(way), 0, 1) or 0
			best = math.min(best, (to - way * t).Magnitude)
			b = a
		end
		return best
	end
	self:props(string.split(part:GetAttribute("Keep") or "", ","))
	self:points()
	map:SetAttribute("Part", part.Name)
	return self
end

-- Work, hiding places, chests, trees to push over. Names with a number belong together. What has none stays, wherever it is.
function Fit:props(keep)
	local sets = {}
	for _, d in self.map.Props:GetChildren() do
		local name, n = string.match(d.Name, "^(%a+)(%d+)$")
		if name and where(d) and not table.find(keep, name) then
			sets[name] = sets[name] or {}
			table.insert(sets[name], { tonumber(n), d })
		end
	end
	for name, set in sets do
		table.sort(set, function(a, b)
			return a[1] < b[1]
		end)
		local n = 0
		for _, e in set do
			if self.inside(where(e[2])) then
				n += 1
				e[2]:SetAttribute("Was", e[1]) -- its number on the whole map
				e[2].Name = name .. n
			else
				e[2]:Destroy()
			end
		end
	end
end

function Fit:points()
	local points = self.map.Points
	local dens, first = {}, nil
	for _, d in points:GetChildren() do
		if string.match(d.Name, "^CryptidSpawn") then
			if self.inside(d.Position) then
				dens[d.Name] = d
				first = first or d
			else
				d:Destroy()
			end
		elseif d:IsA("Folder") and not LINKED[d.Name] then
			local starts, out = string.match(d.Name, "^SurvivorSpawns") ~= nil, 0
			for _, c in d:GetChildren() do
				local p = where(c) or c:IsA("Folder") and c:FindFirstChildWhichIsA("BasePart") and c:FindFirstChildWhichIsA("BasePart").Position
				if p and not self.inside(p) then
					out += 1
					if not starts then
						c:Destroy()
					end
				end
			end
			if starts and out > 0 then
				d:Destroy()
			end
		end
	end
	if first and not points:FindFirstChild("CryptidSpawn") then -- some scripts ask for this one by name
		local d = first:Clone()
		d.Name, d.Parent = "CryptidSpawn", points
	end
	for _, d in points:GetChildren() do -- which lair goes with which start
		if string.match(d.Name, "^SurvivorSpawns") then
			local good = {}
			for name in string.gmatch(d:GetAttribute("Starts") or "CryptidSpawn", "[%w_]+") do
				if dens[name] then
					table.insert(good, name)
				end
			end
			if #good == 0 then
				for name, den in dens do
					if flat(den.Position, d:GetChildren()[1].Position) > FAR then
						table.insert(good, name)
					end
				end
			end
			if #good == 0 then
				d:Destroy()
			else
				d:SetAttribute("Starts", table.concat(good, ","))
			end
		end
	end
end

function Fit:close()
	for _, d in CollectionService:GetTagged(self.part:GetAttribute("Out") or "") do -- trees that stand where the bank lies
		if d:IsDescendantOf(self.map) then
			d:Destroy()
		end
	end
	for _, d in self.part:GetChildren() do
		d:Clone().Parent = self.map
	end
end

return Fit
