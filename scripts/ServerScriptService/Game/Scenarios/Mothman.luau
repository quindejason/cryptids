--[[ Mercer Landing, West Virginia, December 1966 (our own town, after the stories of Point Pleasant). He is only seen where something terrible is about to happen, and
     tonight it is the bridges. The power is out and nobody has been warned.
     Two kinds of work all over the town, in any order (Game/Anywhere): put the power back at a box, and the lamps and windows of that street come on, or answer a
     ringing phone, and the homes round it wake up and the parked cars turn their headlights on. Then let down one of the two bridges, the same time and trouble at
     both, and get over (Game/Leave). Behind whoever is over they fall: Client/Closings/Mothman.
     Every light that comes on helps them see, and helps him: he sees whoever stands in the light of a lamp under the open sky (Client/Senses).
     The map's side of it: the head of CinemaBuilders/Mothman. What the hands do: Shared/Jobs, under Mothman.
     Lamps, windows, signs and headlights carry the attribute Grid ("power" or "phone") and wait for it, dark. Glow and Clear are what they look like when they burn. ]]
local Game = script.Parent.Parent
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Leave = require(Game.Leave)
local Jobs = require(game:GetService("ReplicatedStorage").Shared.Jobs)

local HOLDS = 60 -- seconds for the others once the first is over
local STREET, HOMES, AT_ONCE = 125, 85, 5 -- how far from a box or a phone the lights come on, and so many every tenth of a second
local TRIES = 60 -- so many draws of tonight's places are compared
local NEAR = { 35, 115 } -- the first place is so far from the start: seen soon, but nobody starts on it
local SWARM = 45 -- a phone squeals when he is nearer than this
local FALL = 0.45 -- how fast a bridge can come down, in parts of its way a second

local function flat(v)
	return (v * Vector3.new(1, 0, 1)).Magnitude
end

return function(kit)
	local props = kit.props
	local jobs = Anywhere.new(kit, "Bring the power back, answer the phones", { { icon = "PowerBox" }, { icon = "Phone" } })
	local many = jobs.need + jobs.spares
	Anywhere.scent(kit)

	------------------------------------------------------------ which of them tonight: far from each other, one of them near the start
	local middle, people = Vector3.zero, Actors.survivors()
	for _, s in people do
		middle += s.root.Position / math.max(1, #people)
	end
	local taken = {}
	local function pick(name)
		local all = {}
		while props:FindFirstChild(name .. #all + 1) do
			table.insert(all, props[name .. #all + 1])
		end
		table.sort(all, function(a, b)
			return flat(a.Position - middle) < flat(b.Position - middle)
		end)
		local pool = math.min(#all, many * 2 + 2) -- a small lobby plays in the part of the town where it starts
		local best, most
		for _ = 1, TRIES do
			local draw = table.move(all, 1, pool, 1, {})
			kit.rng:Shuffle(draw)
			local worth, first = 1e4, 1e4
			for i = 1, math.min(many, #draw) do
				first = math.min(first, flat(draw[i].Position - middle))
				for j = 1, i - 1 do
					worth = math.min(worth, flat(draw[i].Position - draw[j].Position))
				end
				for _, other in taken do
					worth = math.min(worth, flat(draw[i].Position - other.Position) * 1.8)
				end
			end
			worth -= math.max(0, NEAR[1] - first) + math.max(0, first - NEAR[2])
			if not most or worth > most then
				best, most = draw, worth
			end
		end
		local out = table.move(best, 1, math.min(many, #best), 1, {})
		table.move(out, 1, #out, #taken + 1, taken)
		return out, all
	end

	------------------------------------------------------------ the lights
	local grid = { power = {}, phone = {} } -- what is still dark
	for _, d in kit.map:GetDescendants() do
		local kind = d:GetAttribute("Grid")
		if grid[kind] then
			local at = d:IsA("BasePart") and d.Position or d:GetPivot().Position
			table.insert(grid[kind], { d, at })
		end
	end
	local function burn(d)
		if d:IsA("Model") then -- a car
			for _, l in d:GetDescendants() do
				if l:IsA("SpotLight") then
					l.Enabled = true
				elseif l.Name == "Headlight" then
					l.Material = Enum.Material.Neon
				end
			end
			return
		end
		d:SetAttribute("Grid", nil)
		d:SetAttribute("On", true) -- Client/Score: it flickers when he is near. Client/Senses: he sees who stands under it
		if d:GetAttribute("Glow") then
			d.Material, d.Color, d.Transparency = Enum.Material.Neon, d:GetAttribute("Glow"), d:GetAttribute("Clear") or 0
		end
		local light = d:FindFirstChildWhichIsA("Light")
		if light then
			light.Enabled = true
		end
		for _, g in d:GetChildren() do
			if g:IsA("SurfaceGui") then
				g.LightInfluence = 0
			end
		end
	end
	local function wake(kind, from, reach) -- one after the other, away from there. What belongs to another box of tonight waits for that one
		local mine, rest = {}, {}
		for _, one in grid[kind] do
			local far = flat(one[2] - from)
			local ours = far < reach
			for _, other in ours and reach < 1e3 and taken or {} do
				if other:GetAttribute("Waits") == kind and flat(one[2] - other.Position) < far then
					ours = false
				end
			end
			table.insert(ours and mine or rest, one)
			one.far = far
		end
		grid[kind] = rest
		table.sort(mine, function(a, b)
			return a.far < b.far
		end)
		task.spawn(function()
			for i, one in mine do
				if one[1].Parent then
					burn(one[1])
				end
				if i % AT_ONCE == 0 then
					task.wait(0.1)
				end
			end
		end)
	end

	------------------------------------------------------------ the work
	local open = {} -- part -> its task, while there is something to do there
	local function work(part, kind, label, icon, o)
		kit:noise(part, false)
		local clear = kit:marker(part, label, nil, icon)
		local t
		local function close()
			open[part] = nil
			clear()
			t.remove()
			part:SetAttribute("On", false)
			part:SetAttribute("Waits", nil)
			if o.close then
				o.close()
			end
		end
		t = kit:task(part, { action = o.action, object = label, job = o.job, range = o.range or 9, step = o.step, done = function()
			close()
			o.done()
			jobs:did(kind, part.Position)
		end })
		open[part] = { t = t, kind = kind, close = close }
	end
	for kind = 1, 2 do
		jobs:close(kind, function() -- the spare one
			for _, p in table.clone(open) do
				if p.kind == kind then
					p.close()
				end
			end
		end)
	end
	kit:everyTick(function()
		local c = Actors.cryptid()
		for part, p in open do
			local busy = next(p.t.workers) ~= nil
			if part:GetAttribute("On") ~= busy then
				part:SetAttribute("On", busy)
			end
			if p.kind == 2 then -- the line squeals when he is close: a warning for whoever listens
				local near = c and c.alive and flat(c.root.Position - part.Position) < SWARM or false
				if part:GetAttribute("Swarm") ~= near then
					part:SetAttribute("Swarm", near)
					part:SetAttribute("Loop", near and "PhoneSwarm" or "PhoneRing")
				end
			end
		end
	end)
	kit.haunts = function() -- where a bot looks for them
		local out = {}
		for part in open do
			table.insert(out, part.Position)
		end
		return out
	end

	-- 1. the power boxes
	local boxes, all = pick("Power")
	local function fuses(box, on)
		for _, d in box:GetDescendants() do
			if d.Name == "Fuse" then
				d.Transparency = on and 0 or 1
			end
		end
	end
	local function door(box, open)
		local m = box:FindFirstChild("Door")
		if m then
			m:PivotTo(m:GetAttribute(open and "Open" or "Shut"))
		end
	end
	for _, box in all do -- only where there is something to do does the door stand open
		door(box, table.find(boxes, box) ~= nil)
	end
	for _, box in boxes do
		box:SetAttribute("Waits", "power")
		fuses(box, false)
		work(box, 1, "Power box", "PowerBox", { job = "Power", action = "Fix the fuses",
			step = function(n)
				if n == 4 then
					kit:sound("Breaker", box, 1, 170)
				end
			end,
			done = function()
				fuses(box, true)
				for _, d in box:GetChildren() do
					if d.Name == "Lever" then
						local hinge = box.CFrame * CFrame.new(0, -0.72, 0.06)
						d.CFrame = hinge * CFrame.Angles(math.rad(75), 0, 0) * hinge:ToObjectSpace(d.CFrame)
					end
				end
				kit:sound("PowerBack", box, 1, 260)
				kit:announce("The lights are back on that street")
				wake("power", box.Position, STREET)
			end })
	end
	-- 2. the phones
	local phones = pick("Phone")
	for _, phone in phones do
		phone:SetAttribute("Waits", "phone")
		phone:SetAttribute("Volume", 0.7)
		phone:SetAttribute("Shift", kit.rng:NextNumber(0, 6)) -- they don't all ring at once
		work(phone, 2, "Ringing phone", "Phone", { job = "Phone", action = "Answer the phone",
			close = function()
				phone:SetAttribute("Volume", 0)
			end,
			step = function(n)
				if n == 1 then
					phone:SetAttribute("Volume", 0)
					kit:sound("PhoneLift", phone, 1, 70)
					kit:sound("PhoneVoice", phone, 0.8, 45)
				end
			end,
			done = function()
				kit:sound("PhoneDown", phone, 1, 90)
				kit:announce("Somebody is warned. The homes there are waking up")
				wake("phone", phone.Position, HOMES)
			end })
	end
	task.delay(7, function()
		for _, a in Actors.survivors() do
			kit:hint(a, "The bridges will fall tonight. Without power nobody can let them down")
		end
	end)
	jobs:wait()

	------------------------------------------------------------ over the river
	wake("power", middle, 1e4) -- now the whole town is lit
	wake("phone", middle, 1e4)
	local ways, places = {}, {}
	while props:FindFirstChild("Switch" .. #ways + 1) do
		local i = #ways + 1
		local switch, span = props["Switch" .. i], props["Span" .. i]
		local way = { exit = props["Exit" .. i], title = switch:GetAttribute("Title"), lamp = props["ExitLamp" .. i], bar = props["Bar" .. i], switch = switch, span = span, gate = props["Gate" .. i],
			up = span:GetAttribute("Up"), down = span:GetAttribute("Down"), at = 0, want = 0 }
		kit:noise(switch, false)
		table.insert(ways, way)
		table.insert(places, { part = switch, title = way.title, label = string.upper(string.sub(way.title, 5, 5)) .. string.sub(way.title, 6), icon = "Bridge", job = "BridgeSwitch", action = "Lower the bridge", said = "You can get over " .. way.title, way = way,
			step = function(n, of)
				way.want = 0.97 * n / of
			end })
	end
	local steps = 0
	for _, s in Jobs.BridgeSwitch.stages do
		steps += s.n
	end
	local leave = Leave.new(kit, nil, ways)
	kit:announce("The power is back. Let a bridge down")
	for _, d in kit.map.Scenery:GetDescendants() do -- for a moment the siren on the town hall howls. He hears it too
		if d.Name == "SirenSpot" then
			d:SetAttribute("On", true)
			task.delay(18, d.SetAttribute, d, "On", nil)
		end
	end
	Anywhere.final(kit, places, function(place)
		place.way.want = 1
	end)
	for _, way in ways do
		for _, t in kit.tasks do
			way.task = t.part == way.switch and t or way.task
		end
	end
	kit:everyTick(function(dt)
		for _, way in ways do
			local busy = way.want < 1 and next(way.task.workers) ~= nil
			local moves = way.at < way.want
			if way.switch:GetAttribute("On") ~= busy then
				way.switch:SetAttribute("On", busy)
			end
			if (way.span:GetAttribute("Moves") or false) ~= moves then
				way.span:SetAttribute("Moves", moves) -- Client/Crossing: its bell and red lamps
			end
			if moves then
				way.at = math.min(way.want, way.at + FALL * dt * (way.want == 1 and 1.4 or 0.5))
				way.span:PivotTo(way.up:Lerp(way.down, way.at))
				if way.at == 1 then
					kit:sound("BridgeDown", way.span:GetPivot().Position, 1, 420)
					local gate, from, to = way.gate, way.gate:GetAttribute("Shut"), way.gate:GetAttribute("Open")
					task.spawn(function()
						for k = 1, 20 do
							gate:PivotTo(from:Lerp(to, k / 20))
							task.wait(0.05)
						end
					end)
					leave:unlock(way)
				end
			end
		end
	end)
	leave:go({ stage = 2, of = 2, text = "Let a bridge down and get over: the rail bridge or the road bridge", holds = HOLDS, closing = "The bridges fall in", shut = true })
	local best = ways[1]
	for _, way in ways do
		best = way.gone > best.gone and way or best
	end
	kit.closing = best == ways[1] and "Rail" or "Road" -- Client/Closings/Mothman
	kit:finish("The bridges are falling", 6, true)
end
