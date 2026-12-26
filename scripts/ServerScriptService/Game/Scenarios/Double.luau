--[[ Sallow Fork, Kentucky, 1962: it came to supper, and as long as one house lets it in, every road leads back into the hollow
     (plan/our-four/5-the-double.md). Find a can of blue paint, paint the front door of any house: from then on it can't get in there, in no shape.
     Then burn its nests: heaps of branches and its black hair, out in the open. Each one makes it scream and show itself, wherever it is, and its
     borrowed face lasts less long from then on. When they burn it has nowhere left to go, and all three roads are open.
     Brady's order for every monster (26 Dec 2026): a first job, a second job, then leave and win.
     Brady, 26 Dec 2026, about the mirrors that were here before: too complicated, and "objectives that keep players kind of all in one area are unfair".
     So nothing here has one place, and nothing counts on the monster doing anything:
       - ten doors all over the map, never more than seven needed, and any of them will do. A door is seven seconds for one person alone
       - whatever is painted makes the map safer: people rest there, and a friend who can't follow you in isn't your friend
       - it can claw the paint off a door, twice a round. That takes time, everybody hears it, and everybody sees it
       - the houses are safe by then, so the second job is outside. Three nests more than needed, over the whole map, five seconds each
       - three roads, over 300 studs apart ]]
local Scenarios = script.Parent
local Game = Scenarios.Parent
local Actors = require(Game.Actors)
local Combat = require(Game.Combat)
local Disguise = require(Game.Disguise)
local Kit = require(Game.Kit)
local Ward = require(Game.Ward)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Art = require(ReplicatedStorage.Shared.Art)
local State = ReplicatedStorage.State

local NAMES = {
	Church = "Church", StockBarn = "Stock barn", Store = "Store", Barn = "Barn", Tipple = "Tipple", Homestead = "Homestead", Mill = "Mill", School = "School",
	MinerHouse1 = "Torn house", MinerHouse2 = "Miner's house", MinerHouse3 = "Miner's house",
}
local ROADS = { "Gate road", "Tipple road", "Ford" }
local LEAST, MOST, SPARE = 4, 7, 3 -- how many doors, and how many cans more than that
local CLAWS, CLAW = 2, 6 -- how many doors it can claw bare in a round, and how long it stands there for one
local NESTS, SHOWN = 6, 3 -- so many seconds less of every borrowed face for each nest, and for how long everybody sees it when one burns
local HOLDS = 75 -- how long the others have, once somebody is out
local INSIDE, SEEN = 6, 1.5 -- somebody paints a house while it is in there: how fast it still is, and for how long it stays in sight
local GOLD = Color3.fromRGB(255, 216, 148)

local function ghost(at, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Anchored, p.Transparency = "Light", Vector3.one * 0.2, at, true, 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Parent = parent
	return p
end
local function ray(from, to, wide, clear, parent)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = from, to
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = a, b, wide, wide
	beam.Color, beam.Transparency = ColorSequence.new(GOLD), clear
	beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments = 0.7, 0, true, 1
	beam.Texture, beam.TextureMode, beam.TextureLength = Art.Shaft, Enum.TextureMode.Stretch, 1 -- soft at its edges, as in fog
	beam.Parent = parent
end
local function within(cf, size, p, more)
	local q, s = cf:PointToObjectSpace(p), size / 2 + Vector3.one * (more or 0)
	return math.abs(q.X) < s.X and math.abs(q.Y) < s.Y and math.abs(q.Z) < s.Z
end

return function(kit)
	local props, map = kit.props, kit.map
	local c = Actors.cryptid()
	Ward.join(c.char)
	Disguise.start(kit)

	---------------------------------------------------------------- the doors
	local doors = {}
	while props:FindFirstChild("Door" .. #doors + 1) do
		local part = props["Door" .. #doors + 1]
		local d = { part = part, name = NAMES[part:GetAttribute("House")] or "House", keep = part:GetAttribute("Keep"), size = part:GetAttribute("KeepSize"), strokes = 0 }
		d.wall = Ward.wall(map, d.keep, d.size + Vector3.new(2, 0, 2)) -- a stud before the wall, or it would stand in the door
		d.wall.CanCollide = false
		table.insert(doors, d)
	end
	local need = math.min(kit:need(LEAST, MOST), #doors - 2)
	local blue, claws, painted, open = 0, CLAWS, false, false -- painted: the first job is done. open: the roads are

	local function show(d, n) -- so many of the six strokes are there
		d.strokes = n
		for i, name in { "BlueL", "BlueR", "BlueTop" } do
			local k = math.clamp(n - (i - 1) * 2, 0, 2)
			for _, p in d.part:GetChildren() do
				if p.Name == name then
					p.Transparency = k == 2 and 0 or k == 1 and 0.55 or 1
				end
			end
		end
		for _, p in d.part:GetChildren() do
			if p.Name == "Blue" then
				p.Transparency = n >= 6 and 0 or 1
			end
		end
	end
	local paintable
	local function unclaw(d)
		if d.claw then
			d.claw.remove()
			d.claw = nil
		end
	end
	local function clawable(d)
		if claws <= 0 or open then
			return
		end
		d.claw = kit:task(d.part, {
			action = "Claw the paint off", object = claws == 1 and "The last time" or d.name, hold = CLAW, range = 11, role = "Cryptid",
			can = function(a)
				return Combat.live and d.blue and claws > 0 and not open and not a.mask
			end,
			done = function(a)
				claws -= 1
				unclaw(d)
				d.blue, d.wall.CanCollide = false, false
				show(d, 0)
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 4)
				kit:sound("Collapse", d.part, 0.9, 260)
				kit:announce("It clawed the paint off: " .. d.name)
				if not painted then
					blue -= 1
					kit:progress(blue)
					paintable(d)
				end
				if claws <= 0 then
					for _, o in doors do
						unclaw(o)
					end
				end
			end,
		})
	end
	function paintable(d)
		local clear = kit:marker(d.part, d.name, "Blue paint")
		local t
		t = kit:task(d.part, {
			action = "Paint it blue", object = d.name, job = "Paint", range = 10, needs = "Blue paint", why = "Find a can of blue paint first",
			can = function(a)
				return a.carrying == "Blue paint" and not painted
			end,
			step = function(n)
				show(d, n)
			end,
			done = function(a)
				kit:letGo(a, true)
				t.remove()
				clear()
				d.paint = nil
				d.blue = true
				blue += 1
				show(d, 6)
				kit:sound("DinnerBell", d.part, 0.5, 200, 1.2)
				kit:progress(blue)
				if blue < need then
					kit:announce(d.name .. " is blue. " .. (need - blue == 1 and "One more door" or need - blue .. " more doors"))
				end
				clawable(d)
			end,
		})
		d.paint = function()
			t.remove()
			clear()
			d.paint = nil
		end
	end
	for _, d in doors do
		show(d, 0)
	end
	for i, d in doors do -- the miners' houses stand 40 studs apart: the middle one stays as it is, or one monster could guard three doors (plan/DEAD-BY-DAYLIGHT.md, 1.3)
		if d.part:GetAttribute("House") == "MinerHouse2" then
			d.wall:Destroy()
			table.remove(doors, i)
			break
		end
	end
	for _, d in doors do
		paintable(d)
	end

	---------------------------------------------------------------- which nests lie there tonight. They do from the start, so that people wonder
	local left, nests = {}, {}
	while props:FindFirstChild("NestAt" .. #left + 1) do
		table.insert(left, props["NestAt" .. #left + 1])
	end
	local burn = math.min(math.clamp(math.round(kit.n / 2) + 1, 2, 5), #left)
	table.insert(nests, table.remove(left, kit.rng:NextInteger(1, #left)))
	while #nests < burn + SPARE and #left > 0 do -- always the one furthest from those that are in already
		local best, score = 1, -1
		for i, p in left do
			local far = 1e4
			for _, q in nests do
				far = math.min(far, (p.Position - q.Position).Magnitude)
			end
			if far > score then
				best, score = i, far
			end
		end
		table.insert(nests, table.remove(left, best))
	end
	for _, p in left do
		for _, d in props:GetChildren() do
			if d.Name:match("^Nest%a*(%d+)$") == p.Name:match("%d+$") then
				d:Destroy()
			end
		end
	end

	---------------------------------------------------------------- the paint
	Kit.own["Blue paint"] = function(s)
		local out = {}
		for _, p in ReplicatedStorage.WorkKit.PaintCan:GetChildren() do
			if p.Name ~= "Grip" then
				local q = p:Clone()
				q.Size *= s
				q.CFrame = CFrame.new(p.Position * s) * p.CFrame.Rotation
				table.insert(out, q)
			end
		end
		return out
	end
	local spots, cans = kit.points.Items:GetChildren(), {}
	kit.rng:Shuffle(spots)
	local function can() -- the place furthest from the cans that lie there already
		local best, score
		for _, s in spots do
			local far = 1e4
			for _, t in kit.tasks do
				if t.item == "Blue paint" then
					far = math.min(far, (t.part.Position - s.Position).Magnitude)
				end
			end
			if not best or far > score then
				best, score = s, far
			end
		end
		table.insert(cans, kit:item("Blue paint", best.CFrame))
	end
	for _ = 1, need + SPARE do
		can()
	end

	---------------------------------------------------------------- getting out
	local out, leaves = 0, nil
	local exits = {}
	for i = 1, 3 do
		exits[i] = { part = props["RoadEnd" .. i], title = ROADS[i] }
	end
	local function leave(a)
		if a.aboard or a.beingKilled or not a.alive then
			return
		end
		out += 1
		a.aboard, a.frozen = true, true
		kit:letGo(a, true)
		a.root.Anchored = true
		a.char:SetAttribute("LightOn", false)
		a.char:SetAttribute("Out", true)
		kit:progress(out)
		kit:announce(a.name .. " is out of the hollow")
		if not leaves then
			leaves = os.clock() + HOLDS
			if #Actors.survivors() > 1 then
				task.delay(3, function()
					kit:announce("The roads are closing. " .. HOLDS .. " seconds")
				end)
			end
		end
	end
	kit.safe = function(p) -- bots leave them alone there, and the clock of the last survivor stands still (Game/Last)
		for _, d in doors do
			if d.wall.CanCollide and within(d.keep, d.size, p) then
				return true
			end
		end
		for _, e in exits do
			if open and within(e.part.CFrame, e.part.Size, p) then
				return true
			end
		end
		return false
	end

	---------------------------------------------------------------- every tick
	local back, nextCan, bumped, slowed = {}, 0, 0, false
	kit:everyTick(function()
		local now = os.clock()
		if not painted and now > nextCan then -- a can that somebody carried off for good is no reason to lose
			nextCan = now + 5
			local there = 0
			for _, t in kit.tasks do
				there += t.item == "Blue paint" and 1 or 0
			end
			for _, a in Actors.survivors() do
				there += a.carrying == "Blue paint" and 1 or 0
			end
			if there < need - blue + 1 then
				can()
			end
		end
		for _, a in Actors.survivors() do
			for _, e in exits do
				if not a.aboard and within(e.part.CFrame, e.part.Size, a.root.Position) then
					if open then
						leave(a)
					elseif now > (back[a] or 0) then
						back[a] = now + 12
						kit:hint(a, "This road leads back into the hollow. First paint the doors and burn its nests")
					end
				end
			end
		end
		if not (c.alive and Combat.live) or c.killing then
			return
		end
		local caught = false
		for _, d in doors do
			if d.blue and not d.wall.CanCollide then
				if within(d.keep, d.size, c.root.Position, 3.5) then -- painted while it was in there: it can't stay what it was, and everybody sees it until it is out
					caught = true
					if c.mask then
						Disguise.drop(c, "blue")
					end
					c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN)
					if now > bumped then
						bumped = now + 6
						kit:hint(c, "They painted the door. Get out of here")
					end
				else
					d.wall.CanCollide = true
				end
			elseif d.blue and now > bumped and (d.part.Position - c.root.Position).Magnitude < 7 then
				bumped = now + 14
				kit:hint(c, c.mask and "A blue door. You can't follow them in" or claws > 0 and "A blue door. You can't go in, but you can claw the paint off" or "A blue door. You can't go in")
			end
		end
		if caught ~= slowed then
			slowed = caught
			c.pace = caught and INSIDE / 17 or nil
		end
	end)

	---------------------------------------------------------------- the round
	kit:objective(1, "Find blue paint and paint the doors, so it can't come in", need, 3)
	kit:announce("Whose lamp is in the left hand?")
	local told = false
	while blue < need do
		if not told and need - blue <= 2 then -- the last ones are never a long search
			told = true
			for _, t in cans do
				if t.active then
					kit:marker(t.part, "Blue paint", "")
				end
			end
		end
		task.wait(0.25)
	end

	painted = true
	for _, d in doors do
		if d.paint then
			d.paint()
		end
	end
	for _, t in table.clone(kit.tasks) do -- no use for paint any more
		if t.item == "Blue paint" then
			local model = t.part.Parent
			t.remove()
			model:Destroy()
		end
	end
	for _, a in Actors.survivors() do
		if a.carrying == "Blue paint" then
			kit:letGo(a, true)
		end
	end

	---------------------------------------------------------------- its nests
	kit:objective(2, "Burn its nests. Any of them", burn, 3)
	kit:announce("Now burn its nests, and it can't hide for long")
	kit:several(nests, {
		need = burn, label = "Nest", action = "Burn the nest", object = "It sleeps here", job = "Burn", range = 11, ring = { "FireWhoosh", 0.7, 90 },
		done = function(part, got)
			local i = part.Name:match("%d+$")
			local fire = props["NestFire" .. i]
			fire.PointLight.Enabled = true
			for _, e in fire:GetChildren() do
				if e:IsA("ParticleEmitter") then
					e.Enabled = true
				end
			end
			for _, p in props:GetChildren() do
				local skin = p.Name == "Nest" .. i and p:FindFirstChildOfClass("SurfaceAppearance")
				if skin then
					skin.Color = Color3.fromRGB(70, 60, 56)
				end
			end
			c.burnt = got * NESTS
			if c.alive then
				kit:sound("DoubleRoar", c.root, 1, 500)
				c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SHOWN)
				kit:hint(c, "They burned a nest. Everybody saw you, and your next face lasts " .. NESTS .. " seconds less")
				if c.mask then
					Disguise.drop(c, "burnt")
				end
			end
			if got < burn then
				kit:announce("The nest burns. Somebody screamed")
			end
		end,
	})

	---------------------------------------------------------------- the roads
	open = true
	for _, d in doors do
		unclaw(d)
	end
	kit:sound("ArcLamp", props.ArcLamp, 1, 500)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = GOLD, 60, 3, false, ghost(props.ArcLamp.Position, map)
	kit:announce("It has nowhere left to go. The roads are open")
	kit:objective(3, "Get out by any road", #Actors.survivors(), 3)
	for _, e in exits do
		local foot = e.part.Position - Vector3.new(0, 6, 0)
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Way out", map
		ray(ghost(foot, folder), ghost(foot + Vector3.new(0, 90, 0), folder), 11, NumberSequence.new(0.55, 1), folder) -- to be seen over the trees
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = GOLD, 40, 2.4, false, ghost(foot + Vector3.new(0, 7, 0), folder)
		kit:marker(e.part, e.title .. ", get out")
		local t = kit:task(e.part, { action = "Get out", object = e.title, range = 8, urgent = true, done = leave })
		t.prompt.Enabled = false -- people only have to walk in. This one is for the bots
	end

	while true do
		local left = 0
		for _, s in Actors.survivors() do
			left += s.aboard and 0 or 1
		end
		if out > 0 and (left == 0 or os.clock() > leaves) then
			break
		end
		for _, t in kit.tasks do -- bots go for the way out now, people do as they like
			t.o.extra = not t.o.urgent
		end
		task.wait(0.25)
	end
	if c.alive and c.mask then
		Disguise.drop(c, "back")
	end
	task.wait(3)
end
