--[[ Sallow Fork, Kentucky, 1962: whoever leaves the hollow comes back into it. Only light shows the true way (plan/our-four/5-the-double.md).
     Pull the sheets off the mirrors, hang them on the empty stands, turn each one until its light falls on the next. Crank the lamp on the big
     wheel: every finished line burns a path through the fog, and whoever reaches the end of it is out.
     The Skinwalker is a person, and nothing here counts on it doing anything:
       - three lines to three roads. There are enough stands for all of them, so when enough mirrors hang one line is always whole
       - a finished line stays. Before that it can pull a mirror out, twice a round, and everybody hears it
       - in the light it has no borrowed face, is slow, and after a while everybody sees it
     A mirror in somebody's hands is also the test: the light key holds it up (Actions.Light). ]]
local Scenarios = script.Parent
local Game = Scenarios.Parent
local Actors = require(Game.Actors)
local Combat = require(Game.Combat)
local Disguise = require(Game.Disguise)
local Kit = require(Game.Kit)
local Ward = require(Game.Ward)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Art = require(ReplicatedStorage.Shared.Art)
local Config = require(ReplicatedStorage.Shared.Config)
local State = ReplicatedStorage.State

local TITLES = { "Gate road", "Tipple road", "Ford" }
local RIPS, RIP = 2, 5 -- how many mirrors it can pull out in a round, and how long it stands there for one
local OFF, GAIN, TRUE, STILL = { 26, 58 }, 1.5, 3, 0.35 -- a new mirror hangs so many degrees wrong. How far it turns with you, when it is right, and for how long
local CRANK, GOOD, KICK = 16, 1.6, 1.2 -- seconds at the generator. A push at the right moment is worth so many more, and a bad one costs some: it kicks back, and is heard
local HOLDS = 75 -- how long the others have, once somebody is out
local WIDE, SLOW, SEEN = 6, 12, 5 -- the lit path: how near its middle, how fast the monster is in it, and after how long everybody sees it
local SHOW = { Far = 14, Look = 1.2, Stagger = 1.5, Fog = 25, Pace = 0.5 } -- a mirror held up at somebody
local PALE, GOLD = Color3.fromRGB(176, 200, 232), Color3.fromRGB(255, 216, 148)

local function flat(v)
	return v * Vector3.new(1, 0, 1)
end
local function beside(p, a, b) -- how far p is from the line a to b, seen from above
	p, a, b = flat(p), flat(a), flat(b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
	return (p - a - ab * t).Magnitude
end
local function yaw(cf)
	local l = cf.LookVector
	return math.atan2(-l.X, -l.Z)
end
local function ghost(at, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Anchored, p.Transparency = "Light", Vector3.one * 0.2, at, true, 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Parent = parent
	return p
end
local function ray(from, to, wide, color, clear, parent) -- a beam of light. Returns its far end
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = from, to
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = a, b, wide, wide
	beam.Color, beam.Transparency = ColorSequence.new(color), NumberSequence.new(clear)
	beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments = 0.7, 0, true, 1
	beam.Texture, beam.TextureMode, beam.TextureLength = Art.Shaft, Enum.TextureMode.Stretch, 1 -- soft at its edges, as in fog
	beam.Parent = parent
	return beam
end

return function(kit)
	local props, map = kit.props, kit.map
	local c = Actors.cryptid()
	Ward.join(c.char)
	for _, d in map:GetDescendants() do -- blue doors: houses it doesn't get into, in no shape
		if d:GetAttribute("Keep") then
			Ward.wall(map, d:GetAttribute("Keep"), d:GetAttribute("KeepSize"))
		end
	end
	Disguise.start(kit)

	local each = math.clamp(math.ceil(kit:need(6, 15) / 3), 2, 5)
	local need = each * 3

	---------------------------------------------------------------- the stands
	local shelf = {} -- how a stand looks, taken from one that stands there
	for _, q in props.Stands:GetChildren() do
		if #q:GetChildren() > 0 then
			for _, d in q:GetChildren() do
				table.insert(shelf, { d, q.CFrame:ToObjectSpace(d:GetPivot()) })
			end
			break
		end
	end
	local lines = {}
	for i = 1, 3 do
		lines[i] = { i = i, title = TITLES[i], exit = props["RoadEnd" .. i], stands = {}, right = 0, done = false }
	end
	for _, q in props.Stands:GetChildren() do
		if q:GetAttribute("Set") ~= each then
			q:Destroy()
			continue
		end
		if #q:GetChildren() == 0 then
			for _, d in shelf do
				local m = d[1]:Clone()
				m:PivotTo(q.CFrame * d[2])
				m.Parent = q
			end
		end
		local l = lines[q:GetAttribute("Line")]
		local st = { part = q, line = l, hang = q:GetAttribute("Hang"), place = q:GetAttribute("Place") }
		l.stands[st.place] = st
	end
	for _, l in lines do
		for n, st in l.stands do
			local after = l.stands[n + 1]
			st.to = after and after.hang.Position or l.exit.Position
		end
	end

	---------------------------------------------------------------- the mirrors in the houses
	local walls = {}
	for _, p in props:GetChildren() do
		if p.Name:match("^Mirror%d+$") then
			table.insert(walls, p)
		end
	end
	local look = {} -- what a mirror is made of: { part, where }
	for _, p in walls[1]:GetChildren() do
		if p.Name == "Frame" or p.Name == "Glass" then
			table.insert(look, { p:Clone(), walls[1].CFrame:ToObjectSpace(p.CFrame) })
		end
	end
	Kit.own.Mirror = function(s)
		local out = {}
		for _, d in look do
			local p = d[1]:Clone()
			p.Size *= s
			p.CFrame = CFrame.new(d[2].Position * s) * d[2].Rotation
			if p.Name == "Glass" then -- no lamp while it is in your arms: the glass gathers what light there is
				local shine = Instance.new("PointLight")
				shine.Color, shine.Range, shine.Brightness, shine.Shadows = PALE, 22, 0.9, false
				shine.Parent = p
			end
			table.insert(out, p)
		end
		return out
	end
	kit.rng:Shuffle(walls)
	local chosen = {}
	while #chosen < math.min(need + math.max(2, math.ceil(need / 3)), #walls) do -- the one furthest from those already chosen
		local best, score
		for i, p in walls do
			local s = 1e4
			for _, q in chosen do
				s = math.min(s, (p.Position - q.Position).Magnitude)
			end
			if not table.find(chosen, p) and (not best or s > score) then
				best, score = i, s
			end
		end
		table.insert(chosen, walls[best])
	end
	local function hangs(p) -- under its sheet, then bare, then in somebody's arms
		kit:task(p, { action = "Pull the sheet off", object = "Mirror", hold = 0.5, range = 8, done = function()
			for _, t in kit.tasks do
				if t.part == p then
					t.remove()
					break
				end
			end
			for _, d in p:GetChildren() do
				if d.Name == "Sheet" then
					d:Destroy()
				end
			end
			kit:sound("SheetPull", p, 1, 60)
			local t
			t = kit:task(p, {
				action = "Take it down", object = "Mirror", hold = 0.8, range = 8, why = "Your hands are full",
				can = function(a)
					return a.carrying == nil
				end,
				done = function(a)
					t.remove()
					kit:sound("Pickup", p, 0.9, 60)
					p:Destroy()
					kit:carry(a, "Mirror")
					kit:hint(a, "Hold it up at somebody to see who they are")
				end,
			})
			t.item = "Mirror"
		end })
	end
	for _, p in walls do
		if table.find(chosen, p) then
			hangs(p)
		else
			p:Destroy()
		end
	end

	---------------------------------------------------------------- hanging and turning them
	local right, stage, rips = 0, 1, RIPS
	local lit = false
	local path -- burns a finished line, further down
	local function tell()
		local out = {}
		for _, l in lines do
			table.insert(out, l.done and l.title .. (lit and " open" or " ready") or string.format("%s %d/%d", l.title, l.right, each))
		end
		State:SetAttribute("Missing", table.concat(out, "   "))
	end
	local function turnTo(st, off) -- off = how far it is wrong
		st.off = off
		local cf = CFrame.new(st.hang.Position) * CFrame.Angles(0, off, 0) * st.hang.Rotation
		for _, d in st.pieces do
			d[1].CFrame = cf * d[2]
		end
		local way = CFrame.Angles(0, 2 * off, 0):VectorToWorldSpace(st.to - st.hang.Position) -- light turns twice as far as the glass
		st.far.Position = st.hang.Position + way.Unit * math.min(way.Magnitude, 60)
	end
	local hang
	local function dropRips()
		for _, l in lines do
			for _, st in l.stands do
				if st.rip then
					st.rip.remove()
					st.rip = nil
				end
			end
		end
	end
	local function clear(st)
		for _, d in st.pieces do
			d[1]:Destroy()
		end
		st.near:Destroy()
		st.far:Destroy()
		st.pieces = nil
		if st.turn then
			st.turn.remove()
			game:GetService("CollectionService"):RemoveTag(st.part, "Station")
			st.turn = nil
		end
		if st.right then
			st.right = false
			st.line.right -= 1
			right -= 1
		end
	end
	local function finished(l)
		l.done = true
		for _, st in l.stands do
			if st.rip then
				st.rip.remove()
				st.rip = nil
			end
		end
		kit:announce("The mirrors to the " .. l.title .. " are in line")
		if lit then
			path(l)
		end
	end
	local function turn(st)
		local held = {} -- who has it in their hands: which way they looked, and how it stood
		local still = 0
		local from = st.off
		st.turn = kit:station(st.part, {
			action = "Turn the mirror", object = st.line.title, seconds = 4, hold = 60, range = 9, sound = "MirrorTurn",
			by = function(t, dt)
				local person = false
				for a in t.workers do
					if a.player then
						person = true
						local now = yaw(a.root.CFrame)
						held[a] = held[a] or { now, st.off }
						local by = (now - held[a][1] + math.pi) % (2 * math.pi) - math.pi
						turnTo(st, math.clamp(held[a][2] + by * GAIN, -1.6, 1.6))
					end
				end
				for a in held do
					if not t.workers[a] then
						held[a] = nil
					end
				end
				if person then
					still = math.abs(math.deg(st.off)) < TRUE and still + dt or 0
					return still >= STILL and 1 or math.clamp(1 - math.abs(st.off) / 1.1, 0, 0.98)
				end
				local f = math.min(1, t.fraction + dt / 4) -- a bot has no hands
				turnTo(st, from * (1 - f))
				return f
			end,
			onProgress = function(f)
				if f >= 1 and not st.right then
					turnTo(st, 0)
					st.right = true
					st.turn = nil
					st.line.right += 1
					right += 1
					kit:sound("MirrorSet", st.part, 1, 120)
					if stage == 1 then
						kit:progress(right)
					end
					if st.line.right >= each then
						finished(st.line)
					end
					tell()
				end
			end,
		})
	end
	local function ripper(st)
		if rips <= 0 then
			return
		end
		st.rip = kit:task(st.part, {
			action = "Pull it out", object = rips == 1 and "Mirror, the last time" or "Mirror", hold = RIP, range = 13, lift = 4, role = "Cryptid",
			can = function(a)
				return Combat.live and st.pieces ~= nil and not st.line.done and rips > 0 and not a.mask
			end,
			done = function(a)
				rips -= 1
				st.rip.remove()
				st.rip = nil
				clear(st)
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 4)
				kit:sound("MirrorFall", st.part, 1, 260)
				kit:announce("It pulled out a mirror at the " .. st.line.title)
				kit:item("Mirror", st.part.CFrame * CFrame.new(3.4, -3.9, 0))
				if stage == 1 then
					kit:progress(right)
				end
				tell()
				hang(st)
				if rips <= 0 then
					dropRips()
				end
			end,
		})
	end
	function hang(st)
		st.task = kit:task(st.part, {
			action = "Hang the mirror", object = st.line.title, hold = 0.8, range = 9, needs = "Mirror", why = "Bring a mirror",
			can = function(a)
				return a.carrying == "Mirror"
			end,
			done = function(a)
				kit:letGo(a, true)
				st.task.remove()
				st.task = nil
				kit:sound("MirrorHang", st.part, 1, 90)
				st.pieces = {}
				for _, d in look do
					local p = d[1]:Clone()
					p.Anchored, p.CanCollide = true, false
					p.Parent = st.part
					table.insert(st.pieces, { p, d[2] })
				end
				st.near, st.far = ghost(st.hang.Position, st.part), ghost(st.hang.Position, st.part)
				ray(st.near, st.far, 0.35, PALE, 0.2, st.near) -- a thin bright line, and a haze round it
				ray(st.near, st.far, 1.5, PALE, 0.72, st.near)
				a.char:SetAttribute("LightOn", true) -- a hand for the lamp again
				turnTo(st, math.rad(kit.rng:NextNumber(OFF[1], OFF[2])) * (kit.rng:NextInteger(0, 1) * 2 - 1))
				turn(st)
				ripper(st)
				tell()
			end,
		})
	end
	for _, l in lines do
		for _, st in l.stands do
			kit:marker(st.part, l.title, "Mirror")
			hang(st)
		end
	end

	---------------------------------------------------------------- the lamp and the lit paths
	local burning = {}
	local start = props.ArcLamp
	function path(l)
		if l.lit then
			return
		end
		l.lit = true
		if #burning == 0 then
			kit:sound("ArcLamp", start, 1, 320)
		end
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Path" .. l.i, map
		local points = { start.Position }
		for _, st in l.stands do
			table.insert(points, st.hang.Position)
			if st.near then
				st.near:ClearAllChildren()
			end
		end
		table.insert(points, l.exit.Position)
		table.insert(burning, points)
		task.spawn(function() -- it runs from mirror to mirror
			for i = 1, #points - 1 do
				local a, b = points[i], points[i + 1]
				ray(ghost(a, folder), ghost(b, folder), 1.4, GOLD, 0.25, folder)
				ray(ghost(a, folder), ghost(b, folder), 6, GOLD, 0.72, folder)
				local far = (b - a).Magnitude
				if i > 1 then
					for d = 10, far, 24 do
						local lamp = Instance.new("PointLight")
						lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows = GOLD, 20, 1.6, false
						lamp.Parent = ghost(a + (b - a).Unit * d, folder)
					end
				end
				kit:sound("Clank", b, 0.8, 160, 1.5)
				task.wait(0.3)
			end
		end)
		kit:marker(l.exit, l.title .. ", get out")
		local t = kit:task(l.exit, { action = "Get out", object = l.title, range = 8, urgent = true, done = function(a)
			l.out(a)
		end })
		t.prompt.Enabled = false -- people only have to walk in. This one is for the bots
		tell()
	end

	---------------------------------------------------------------- getting out
	local out, leaves = 0, nil
	local function inside(l, p)
		local q, s = l.exit.CFrame:PointToObjectSpace(p), l.exit.Size / 2
		return math.abs(q.X) < s.X and math.abs(q.Y) < s.Y and math.abs(q.Z) < s.Z
	end
	kit.safe = function(p)
		for _, l in lines do
			if l.lit and inside(l, p) then
				return true
			end
		end
		return false
	end
	for _, l in lines do
		l.out = function(a)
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
						kit:announce("The lamp is dying. " .. HOLDS .. " seconds")
					end)
				end
			end
		end
	end

	---------------------------------------------------------------- every tick
	local light, back = 0, {}
	local cranks = {}
	kit.heave = function(a, good) -- at the generator (Actions.Heave)
		for _, t in cranks do
			if t.active and t.workers[a] and os.clock() > (a.heaveAt or 0) then
				a.heaveAt = os.clock() + 0.35
				t.fraction = math.clamp(t.fraction + (good and GOOD or -KICK) / CRANK, 0, 0.99)
				if not good then
					kit:sound("Clank", t.part, 1, 200, 0.7)
				end
			end
		end
	end
	local function shows(a, dt, now) -- somebody holds a mirror up
		if a.showing and (a.carrying ~= "Mirror" or a.beingKilled or a.aboard) then
			a.showing, a.pace, a.looked = nil, nil, nil
			a.char:SetAttribute("Showing", nil)
		end
		if not a.showing or now < (a.fogUntil or 0) then
			return
		end
		local best, near
		for _, o in Actors.list do
			local to = o.root.Position - a.root.Position
			if o ~= a and o.alive and to.Magnitude < SHOW.Far and to.Unit:Dot(a.root.CFrame.LookVector) > 0.9 and (not near or to.Magnitude < near) and Combat.clearView(a, o) then
				best, near = o, to.Magnitude
			end
		end
		if not best or best ~= a.looked then
			a.looked, a.lookedFor = best, 0
			return
		end
		a.lookedFor += dt
		if a.lookedFor < SHOW.Look then
			return
		end
		a.looked, a.fogUntil = nil, now + SHOW.Fog
		a.char:SetAttribute("FogUntil", workspace:GetServerTimeNow() + SHOW.Fog)
		if best ~= c then
			kit:hint(a, best.name .. " looks back at you. It's really them")
			return
		end
		kit:hint(a, "The glass goes black")
		kit:sound("Clank", a.root, 1, 120, 0.6)
		if c.mask then
			Disguise.drop(c, "glass")
		end
		if not c.killing and now >= c.immuneUntil then
			c.stunnedUntil = math.max(c.stunnedUntil, now + SHOW.Stagger)
			c.mods = {}
		end
		kit:hint(c, "They saw you in the glass")
	end
	kit:everyTick(function(dt)
		local now = os.clock()
		for _, a in Actors.survivors() do
			shows(a, dt, now)
			local at = false
			for _, t in cranks do
				at = at or t.active and t.workers[a] == true
			end
			if a.player and (a.char:GetAttribute("Cranking") == true) ~= at then
				a.char:SetAttribute("Cranking", at or nil)
			end
			for _, l in lines do
				if inside(l, a.root.Position) and not a.aboard then
					if l.lit then
						l.out(a)
					elseif now > (back[a] or 0) then
						back[a] = now + 12
						kit:hint(a, "This road leads back into the hollow. Only light shows the way out")
					end
				end
			end
		end
		if not (c.alive and Combat.live) or c.killing then
			return
		end
		local seen = false
		for _, points in burning do
			for i = 2, #points - 1 do -- not up at the wheel
				seen = seen or beside(c.root.Position, points[i], points[i + 1]) < WIDE
			end
		end
		if seen then
			light += dt
			if c.mask then
				Disguise.drop(c, "light")
				kit:hint(c, "You can't hide in the light")
			end
			c.pace = SLOW / Config.Cryptids.Double.Speed
			if light > SEEN then
				c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 1.5)
			end
		elseif light > 0 then
			light, c.pace = 0, nil
		end
	end)

	---------------------------------------------------------------- the round
	local marks = {}
	local function unmark()
		for _, fn in marks do
			fn()
		end
		marks = {}
	end
	kit:objective(1, "Hang mirrors and turn their light to the next stand", need)
	tell()
	kit:announce("Whose lamp is in the left hand?")
	local function whole()
		return lines[1].done or lines[2].done or lines[3].done
	end
	local told = false
	while not whole() do
		if not told and need - right <= 2 then -- the last ones are never a long search
			told = true
			for _, p in chosen do
				if p.Parent then
					kit:marker(p, "Mirror", "")
				end
			end
		end
		task.wait(0.25)
	end

	stage = 2
	kit:objective(2, "Crank a generator. Any of the three", 0, 3)
	for n = 1, 3 do
		local part = props["Crank" .. n]
		table.insert(marks, kit:marker(part, "Generator"))
		cranks[n] = kit:station(part, { action = "Crank it", object = "Generator", seconds = CRANK, sound = "Winch", range = 9 })
	end
	repeat
		task.wait(0.1)
	until cranks[1].complete or cranks[2].complete or cranks[3].complete
	unmark()
	for n = 1, 3 do
		if not cranks[n].complete then
			cranks[n].remove()
			game:GetService("CollectionService"):RemoveTag(props["Crank" .. n], "Station")
		end
	end
	lit = true
	kit:announce("The lamp burns. Follow the light")
	kit:objective(3, "Follow the light out of the hollow", #Actors.survivors())
	for _, l in lines do
		if l.done then
			path(l)
		end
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
	State:SetAttribute("Missing", "")
	if c.alive and c.mask then
		Disguise.drop(c, "back")
	end
	task.wait(3)
end
