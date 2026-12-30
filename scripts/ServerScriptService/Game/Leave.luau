--[[ The last part of a mission: leave, and win. (Brady, 26 Dec 2026: "primary objective followed by a secondary objective followed by leave and win".)
     The map has several ways out, far apart: parts Exit1, Exit2 .. in Props, as big as the zone you walk into. They look out of the map.
       Title = what is read over it ("the south track"), Seats = true: whoever is out stands there and can be seen (a barge). Otherwise the dark has them.
       Exit1's lamp, if there is one: a model ExitLamp1 with a part Flame. It lights up by itself when the way opens. Bar1: what stands in the way until then.
     Opening a way takes nobody out: each of them has to walk into it, and the goal on the screen says so.
     A mission where they open the ways themselves gives its own list, calls leave:unlock(way) for each, and leave:go({ .., shut = true }) once the first is open.
     The monster is a person, and nothing here counts on them doing anything:
       - several ways are open, or can be opened, at the same time, so nobody can stand at every one of them
       - whoever waits at one of them is seen by everybody, and the way is named
       - once somebody is out the others have `holds` seconds. Whoever is out by then has won ]]
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local Tally = require(script.Parent.Tally)
local State = game:GetService("ReplicatedStorage").State

local NEAR, PATIENCE, SEEN, REST = 45, 7, 6, 12 -- waiting at a way out
local TOLD = 6

local Leave = {}
Leave.__index = Leave

local function gone(a) -- sheltered = he can't touch them where they stand, but they aren't away yet (the train and the fires in Scenarios/Wendigo)
	return a.aboard and not a.sheltered
end

local function flat(v)
	return (v * Vector3.new(1, 0, 1)).Magnitude
end

local function inside(part, p)
	local q, half = part.CFrame:PointToObjectSpace(p), part.Size / 2
	return math.abs(q.X) < half.X and math.abs(q.Y) < half.Y and math.abs(q.Z) < half.Z
end

local function light(way, on)
	for _, d in way.lamp and way.lamp:GetDescendants() or {} do
		if d.Name == "Flame" then
			d.Transparency = on and 0 or 1
		elseif d:IsA("Light") then
			d.Enabled = on
		end
	end
end

-- early = what somebody reads who tries it before it is time, or nil. ways = a list of { exit, title, lamp, bar }, or nothing: Exit1, Exit2 .. of the map
function Leave.new(kit, early, ways)
	local self = setmetatable({ kit = kit, early = early, ways = {}, out = 0, told = {} }, Leave)
	for _, way in ways or {} do
		way.near, way.rest, way.gone = 0, 0, 0
		table.insert(self.ways, way)
		light(way, false)
	end
	while not ways and kit.props:FindFirstChild("Exit" .. #self.ways + 1) do
		local i = #self.ways + 1
		local exit = kit.props["Exit" .. i]
		local way = { exit = exit, title = exit:GetAttribute("Title"), lamp = kit.props:FindFirstChild("ExitLamp" .. i), bar = kit.props:FindFirstChild("Bar" .. i), near = 0, rest = 0, gone = 0 }
		table.insert(self.ways, way)
		light(way, false)
	end
	kit:everyTick(function(dt)
		for _, way in self.ways do
			for _, a in Actors.survivors() do
				if not gone(a) and inside(way.exit, a.root.Position) then
					if way.open then
						self:getOut(way, a)
					elseif self.early and os.clock() > (self.told[a] or 0) then
						self.told[a] = os.clock() + TOLD
						kit:hint(a, self.early)
					end
				end
			end
			if way.open then
				self:watch(way, dt)
			end
		end
	end)
	return self
end

function Leave:getOut(way, a)
	if gone(a) or a.beingKilled or not a.alive then
		return
	end
	local kit, exit = self.kit, way.exit
	self.out += 1
	a.aboard, a.frozen, a.sheltered = true, true, nil
	kit:letGo(a, true)
	a.root.Anchored = true
	a.char:SetAttribute("LightOn", false)
	Tally.away(a)
	a.char:SetAttribute("Out", true) -- Client/Eyes: from here on they watch the others
	if exit:GetAttribute("Seats") then
		local x, z = way.gone % 4, way.gone // 4
		a.char:PivotTo(exit.CFrame * CFrame.new(-4.5 + 3 * x, a.root.Position.Y - exit.Position.Y, -2.5 + 2.5 * z))
	else
		a.char:SetAttribute("Below", true) -- nothing to see down there: Client/Eyes looks at the others at once
		a.char:PivotTo(exit.CFrame * CFrame.new(3 * way.gone, -60, 0))
	end
	way.gone += 1
	if self.onOut then -- there are other ways too: the scenario counts
		self.onOut(a)
	else
		kit:progress(self.out)
	end
	kit:announce(a.name .. " is out")
	if not self.leaves and self.holds then
		self.leaves = os.clock() + self.holds
		if #Actors.survivors() > 1 then
			task.delay(3, function()
				kit:announce(self.closing .. " " .. self.holds .. " seconds")
			end)
		end
	end
end

-- Waiting at a way out shows everybody where they wait
function Leave:watch(way, dt)
	local c, now = Actors.cryptid(), os.clock()
	if not (c and c.alive and Combat.live) or c.killing or now < way.rest or now < c.stunnedUntil then
		return
	end
	way.near = flat(c.root.Position - way.exit.Position) < NEAR and way.near + dt or math.max(0, way.near - 2 * dt)
	if way.near >= PATIENCE then
		way.near, way.rest = 0, now + REST
		c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN) -- Client/Senses
		self.kit:hint(c, "They can see you waiting here")
		self.kit:announce("Danger at " .. way.title)
	end
end

-- What bars it goes: a barrier with the attribute Gone (a CFrame) swings there, anything else is taken away
local function clear(bar)
	local to = bar:GetAttribute("Gone")
	if not to then
		bar:Destroy()
		return
	end
	local from = bar:GetPivot()
	task.spawn(function()
		for k = 1, 30 do
			bar:PivotTo(from:Lerp(to, (k / 30) ^ 1.6))
			task.wait(0.05)
		end
	end)
	for _, d in bar:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
end

function Leave:unlock(way)
	if way.open then
		return
	end
	local kit = self.kit
	if way.bar then
		clear(way.bar)
	end
	light(way, true)
	kit:marker(way.exit, string.upper(string.sub(way.title, 1, 1)) .. string.sub(way.title, 2), nil, "Escape", true, { kind = "Final" })
	-- players only have to walk in. This one is for the bots
	local t = kit:task(way.exit, { action = "Get out", object = way.title, range = 6, urgent = true, done = function(a)
		self:getOut(way, a)
	end })
	t.prompt.Enabled = false
	way.open = true
	if self.shut and State:GetAttribute("Stage") == self.stage then -- the work is done, but nobody is out: each of them has to get there (Brady, 29 Dec 2026, 23:43 ET)
		local names = {}
		for _, w in self.ways do
			if w.open then
				table.insert(names, w.title)
			end
		end
		State:SetAttribute("Objective", "Get to " .. table.concat(names, " or ") .. " to escape")
	end
	kit.opened = true -- Game/Clock: whoever runs for it may still make it when the time is up
end

-- Opens the ways and waits until everybody is out, or the time is over. o = { stage, text, holds, closing, of = how many parts the mission has (3), shut = true: only those that are open already }
function Leave:go(o)
	local kit = self.kit
	self.holds, self.closing, self.shut, self.stage = o.holds, o.closing, o.shut, o.stage or 3
	kit:objective(o.stage or 3, o.text, #Actors.survivors(), o.of or 3)
	for _, way in o.shut and {} or self.ways do
		self:unlock(way)
	end
	while true do
		local left = 0
		for _, s in Actors.survivors() do
			left += gone(s) and 0 or 1
		end
		if self.out > 0 and (left == 0 or os.clock() > self.leaves) then
			break
		end
		State:SetAttribute("ProgressMax", left + self.out)
		task.wait(0.1)
	end
	for _, way in self.ways do
		way.open = false
	end
end

return Leave
