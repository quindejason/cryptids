--[[ A flood that falls: the real water of the ground, higher than it was built, and lower with everything the survivors get done. For Scenarios/Bigfoot.
       local flood = Flood.new(centre, { x0, x1, z0, z1 }, { { x, z }, .. }, top)
     The area is in steps of 4 studs from the middle of the map. The water starts at these places and runs wherever the ground is lower than `top`,
     so a dry hollow somewhere else stays dry. Water that was there already stays (a brook higher up).
       flood:set(level)                at once.   flood:fall(level, seconds)   little by little, in a thread of its own
       flood:reset()                   as the map was built. The ground belongs to the place and not to the map of one round, so every round has to end with this
     It only shows where it is more than a stud deep.
     Flood.watch(), from the script ServerScriptService/Flood: whichever map has the attribute Floods stands under water as soon as it is there, and the ground is
     put back when it goes, however the round ended. Floods = "x0,x1,z0,z1,x,z,top,low;.." one for each water: the area, where it starts, how high it stands, how
     low it can fall. Flood.now = those of this round: Flood.sink(f, seconds), f = 0 the whole flood, 1 nothing left of it ]]
local Terrain = workspace.Terrain
local V3 = Vector3.new
local BOTTOM, ROWS = -16, 7 -- layers of 4 studs, up to 12
local STEP = 0.35 -- seconds between two pictures of falling water
-- A layer with only a little water in it is drawn lower than none at all over a full one: the falling water went down, and jumped up again as soon as the layer was
-- empty (seen in Bigfoot's film, 29 Dec 2026: at 0.04 a dry bank, at 0 water over it). So a layer with less than this gets nothing
local LEAST = 0.1

local Flood = {}
Flood.__index = Flood

function Flood.new(centre, area, from, top)
	local self = setmetatable({ turn = 0 }, Flood)
	local corner = centre + V3(area[1], BOTTOM, area[3])
	self.region = Region3.new(corner, corner + V3(area[2] - area[1], ROWS * 4, area[4] - area[3]))
	local was = Terrain:ReadVoxelChannels(self.region, 4, { "SolidOccupancy", "LiquidOccupancy" })
	self.solid, self.was = was.SolidOccupancy, was.LiquidOccupancy
	local wide, deep = (area[2] - area[1]) / 4, (area[4] - area[3]) / 4
	local ground = table.create(wide)
	for i = 1, wide do
		ground[i] = table.create(deep)
		for k = 1, deep do
			local y = BOTTOM
			for j = ROWS, 1, -1 do
				local fill = self.solid[i][j][k]
				if fill > 0 then
					y = BOTTOM + (j - 1) * 4 + fill * 4 + 2 -- the engine draws the ground two studs above what is written (MapKit)
					break
				end
			end
			ground[i][k] = y
		end
	end
	local seen, open = {}, {}
	local function look(i, k)
		if i >= 1 and k >= 1 and i <= wide and k <= deep and not seen[i * 4096 + k] and ground[i][k] < top then
			seen[i * 4096 + k] = true
			table.insert(open, { i, k })
		end
	end
	for _, p in from do
		look((p[1] - area[1]) // 4 + 1, (p[2] - area[3]) // 4 + 1)
	end
	self.cells = {}
	while #open > 0 do
		local c = table.remove(open)
		table.insert(self.cells, c)
		for a = -1, 1 do
			for b = -1, 1 do
				look(c[1] + a, c[2] + b)
			end
		end
	end
	-- one more cell all round: the edge of the water lies under the bank, or you see where it ends
	for _, c in table.clone(self.cells) do
		for a = -1, 1 do
			for b = -1, 1 do
				local i, k = c[1] + a, c[2] + b
				if i >= 1 and k >= 1 and i <= wide and k <= deep and not seen[i * 4096 + k] then
					seen[i * 4096 + k] = true
					table.insert(self.cells, { i, k })
				end
			end
		end
	end
	self.level = nil
	return self
end

local function copy(grid)
	local out = table.create(#grid)
	for i, rows in grid do
		out[i] = table.create(#rows)
		for j, row in rows do
			out[i][j] = table.clone(row)
		end
	end
	return out
end

function Flood:write(level)
	local liquid = copy(self.was)
	local under = self.low ~= nil and level < self.low - 0.01 -- lower than the water that was built (only a film does that): then that goes down too, or patches of it stay behind
	for _, c in self.cells do
		local i, k = c[1], c[2]
		for j = 1, ROWS do
			local low = BOTTOM + (j - 1) * 4
			local fill = (level - low) / 4 > LEAST and self.solid[i][j][k] < 1 and math.min((level - low) / 4, 1) or 0
			liquid[i][j][k] = under and fill or math.max(liquid[i][j][k], fill)
		end
	end
	self.level = level
	Terrain:WriteVoxelChannels(self.region, 4, { LiquidOccupancy = liquid })
end
function Flood:set(level)
	self.turn += 1
	self:write(level)
end
function Flood:fall(level, seconds)
	self.turn += 1
	local turn, from = self.turn, self.level or level
	local n = math.max(1, math.round(seconds / STEP))
	task.spawn(function()
		for i = 1, n do
			if self.turn ~= turn then
				return -- the next one has begun, from where this one was
			end
			local f = i / n
			self:write(from + (level - from) * f * f * (3 - 2 * f))
			task.wait(STEP)
		end
	end)
end
function Flood:reset()
	self.turn += 1
	Terrain:WriteVoxelChannels(self.region, 4, { LiquidOccupancy = self.was })
	self.level = nil
end

Flood.now = {}
local whose
-- While it falls the whole water is restless, so that whoever stands beside it sees that something happens before they see how much lower it is.
local calm, stirred = nil, 0
local function still()
	stirred += 1
	if calm then
		Terrain.WaterWaveSize, Terrain.WaterWaveSpeed, calm = calm[1], calm[2], nil
	end
end
local function stir(seconds)
	calm = calm or { Terrain.WaterWaveSize, Terrain.WaterWaveSpeed }
	stirred += 1
	local mine = stirred
	Terrain.WaterWaveSize, Terrain.WaterWaveSpeed = 0.5, 20
	task.delay(seconds + 0.8, function()
		if stirred == mine then
			still()
		end
	end)
end
function Flood.sink(f, seconds)
	if #Flood.now > 0 then
		stir(seconds)
	end
	for _, w in Flood.now do
		w.flood:fall(w.top + (w.low - w.top) * f, seconds)
	end
end
function Flood.watch()
	local function dry()
		still()
		for _, w in Flood.now do
			w.flood:reset()
		end
		Flood.now, whose = {}, nil
	end
	local function up(map)
		local text = map:GetAttribute("Floods")
		if map.Name ~= "ActiveMap" or not text then
			return
		end
		dry()
		whose = map
		for one in string.gmatch(text, "[^;]+") do
			local n = {}
			for v in string.gmatch(one, "[^,]+") do
				table.insert(n, tonumber(v))
			end
			local flood = Flood.new(map:GetAttribute("Centre") or map.WorldPivot.Position, { n[1], n[2], n[3], n[4] }, { { n[5], n[6] } }, n[7])
			flood.low = n[8]
			flood:set(n[7])
			table.insert(Flood.now, { flood = flood, top = n[7], low = n[8] })
		end
		map.Destroying:Once(function()
			if whose == map then
				dry()
			end
		end)
	end
	workspace.ChildAdded:Connect(up)
	local map = workspace:FindFirstChild("ActiveMap")
	if map then
		up(map)
	end
end

return Flood
