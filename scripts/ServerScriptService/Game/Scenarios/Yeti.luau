--[[ A survey camp in the Himalayas, 1951: rock slides have shut all three tunnels out of the valley. Find dynamite, plant it, push a detonator, get out.
     (Brady: "It should be that a tunnel or road is blocked and you need to plant dynamite to open thee way out.")
     The Yeti is a person, and nothing here counts on him doing anything:
       - you choose where every stick goes. A slide opens if enough of them are in it when the box is pushed, so one way always opens, often two
       - he hears every stick that is set, and at which tunnel. Twice a round he can pull one out again
       - three boxes, far apart, and any of them fires everything. Whoever stands in front of a slide when it blows is thrown down
       - the slides that are still shut can be charged and blown afterwards: waiting at one open tunnel never ends a round,
         and if he does wait there, everybody sees him ]]
local Scenarios = script.Parent
local Actors = require(Scenarios.Parent.Actors)
local Combat = require(Scenarios.Parent.Combat)
local TweenService = game:GetService("TweenService")
local Effect = game:GetService("ReplicatedStorage").Remotes.Effect
local State = game:GetService("ReplicatedStorage").State

local RIPS, RIP = 2, 5 -- how many charges he can pull out in a round, and how long he stands there for one
local LAST, FAR = 2, 110 -- when so few are missing everybody sees where the dynamite lies, and more turns up this far from him
local AWAY = 50 -- no dynamite lies closer to a tunnel than this
local HOLDS = 75 -- how long the others have, once somebody is out
local BLOWN, THROWN = 34, 4 -- this close to a slide he is thrown down, and for how long
local NEAR, PATIENCE, SEEN, REST = 45, 7, 6, 12 -- waiting at an open tunnel

local function flat(v)
	return (v * Vector3.new(1, 0, 1)).Magnitude
end

return function(kit)
	local props = kit.props
	local need = kit:need(3, 21)
	local enough = math.ceil(need / 3) -- in one slide
	local room = math.min(7, enough + 2)

	local ways, planted, stage, rips = {}, 0, 1, RIPS
	for i = 1, 3 do
		local model = props["Slide" .. i]
		ways[i] = { i = i, model = model, title = model:GetAttribute("Title"), exit = props["Exit" .. i], lamp = props["ExitLamp" .. i], set = 0, holes = {}, open = false, near = 0, rest = 0 }
	end
	for _, d in props:GetChildren() do
		local w = ways[d:GetAttribute("Exit") or 0]
		if w then
			table.insert(w.holes, { part = d })
		end
	end

	local function tell() -- how each of them stands, for the top of the screen and for whoever carries a stick
		local out = {}
		for _, w in ways do
			local line = w.open and w.title .. " open" or string.format("%s %d/%d", w.title, w.set, enough)
			table.insert(out, line)
			w.lamp:SetAttribute("Label", w.open and w.title .. ", get out" or line)
		end
		State:SetAttribute("Missing", table.concat(out, "   "))
	end
	local function armed() -- would something open if the box were pushed now?
		if stage == 1 then
			return false
		end
		for _, w in ways do
			if not w.open and w.set >= enough then
				return true
			end
		end
		return false
	end
	local function show(hole, on)
		for _, d in hole.part.Charge:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency = on and 0 or 1
			end
		end
	end

	---------------------------------------------------------------- the dynamite
	local free = {}
	for _, p in kit.points.Items:GetChildren() do
		local ok = true
		for _, w in ways do
			ok = ok and flat(p.Position - w.exit.Position) > AWAY
		end
		if ok then
			table.insert(free, p)
		end
	end
	kit.rng:Shuffle(free)
	local lying = {}
	local function put(from)
		local best, score
		for i = 1, math.min(#free, from and #free or 6) do -- the spot furthest from what lies there already, or from him
			local s = 1e4
			for _, q in lying do
				s = math.min(s, (free[i].Position - q).Magnitude)
			end
			if (not from or flat(free[i].Position - from) > FAR) and (not best or s > score) then
				best, score = i, s
			end
		end
		if not best then
			return
		end
		local p = table.remove(free, best)
		table.insert(lying, p.Position)
		kit:item("Dynamite", p.CFrame)
		table.insert(free, p) -- it can be used again, much later
	end
	for _ = 1, need + 3 do -- so that the last one is never a long search
		put()
	end
	local told = false
	local function supply(missing) -- there is always one more than is needed, and the last ones are marked
		local loose = 0
		for _, t in kit.tasks do
			if t.item == "Dynamite" then
				loose += 1
				if missing <= LAST and not t.part:GetAttribute("Label") then
					kit:marker(t.part, "Dynamite", "")
				end
			end
		end
		if missing > 0 and loose <= missing then
			local c = Actors.cryptid()
			put(c and c.root.Position)
		end
		if missing > 0 and missing <= LAST and not told then
			told = true
			kit:announce("The last dynamite is marked")
		end
	end

	---------------------------------------------------------------- the drill holes
	local function hears(text)
		local c = Actors.cryptid()
		if c and c.alive then
			kit:hint(c, text)
		end
	end
	local plant
	local function dropRips()
		for _, w in ways do
			for _, h in w.holes do
				if h.rip then
					h.rip.remove()
					h.rip = nil
				end
			end
		end
	end
	local function ripper(w, h)
		if rips <= 0 then
			return
		end
		h.rip = kit:task(h.part, {
			action = "Tear it out", object = rips == 1 and "Dynamite, the last time" or "Dynamite", hold = RIP, range = 13, lift = 6, role = "Cryptid",
			can = function()
				return Combat.live and h.on and not w.open and not w.lit and rips > 0
			end,
			done = function(c)
				rips -= 1
				h.on = false
				h.rip.remove()
				h.rip = nil
				show(h, false)
				w.set -= 1
				planted -= 1
				c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 4)
				kit:sound("RockFall", h.part, 1, 160)
				kit:sound("YetiAttack", h.part, 1, 200)
				kit:announce("He tore a charge out at the " .. w.title)
				if stage == 1 then
					kit:progress(planted)
				end
				tell()
				plant(w, h)
				if rips <= 0 then
					dropRips()
				end
			end,
		})
	end
	function plant(w, h)
		h.task = kit:task(h.part, {
			action = "Plant the dynamite", object = w.title, job = "Dynamite", range = 9, needs = "Dynamite", why = "There is enough in this one",
			can = function(a)
				return a.carrying == "Dynamite" and not w.open and not w.lit and w.set < room
			end,
			done = function(a)
				kit:letGo(a, true)
				h.on = true
				h.task.remove()
				h.task = nil
				show(h, true)
				w.set += 1
				planted += 1
				kit:sound("DynamiteSet", h.part, 1.3, 240)
				hears("You hear them at the " .. w.title)
				if stage == 1 then
					kit:progress(math.min(planted, need))
				end
				tell()
				ripper(w, h)
			end,
		})
	end
	for _, w in ways do
		kit:marker(w.lamp, w.title, "Dynamite")
		for _, h in w.holes do
			plant(w, h)
		end
	end

	---------------------------------------------------------------- getting out
	local out, leaves = 0, nil
	kit.safe = function(p) -- bots leave whoever is out alone
		for _, w in ways do
			if w.open then
				local q = w.exit.CFrame:PointToObjectSpace(p)
				if math.abs(q.X) < 9 and q.Z > -5 and q.Z < 14 then
					return true
				end
			end
		end
		return false
	end
	local function getOut(w, a)
		if a.aboard or a.beingKilled or not a.alive then
			return
		end
		out += 1
		a.aboard, a.frozen = true, true
		kit:letGo(a, true)
		a.root.Anchored = true
		a.char:SetAttribute("LightOn", false)
		a.char:SetAttribute("Out", true) -- Client/Eyes: from here on they watch the others
		local seat = w.gone or 0
		w.gone = seat + 1
		a.char:PivotTo(w.exit.CFrame * CFrame.new(-6 + 4 * (seat % 4), a.root.Position.Y - w.exit.Position.Y, 4.5 + 3 * (seat // 4)) * CFrame.Angles(0, math.pi, 0))
		kit:progress(out)
		kit:announce(a.name .. " is out")
		if not leaves then
			leaves = os.clock() + HOLDS
			if #Actors.survivors() > 1 then
				task.delay(3, function()
					kit:announce("The rock won't hold. " .. HOLDS .. " seconds")
				end)
			end
		end
	end

	kit:everyTick(function(dt)
		local c, now = Actors.cryptid(), os.clock()
		for _, w in ways do
			if not w.open then
				continue
			end
			for _, a in Actors.survivors() do
				local q = w.exit.CFrame:PointToObjectSpace(a.root.Position)
				if not a.aboard and math.abs(q.X) < w.exit.Size.X / 2 and math.abs(q.Y) < w.exit.Size.Y / 2 and math.abs(q.Z) < w.exit.Size.Z / 2 then
					getOut(w, a)
				end
			end
			if c and c.alive and Combat.live and not c.killing and now > w.rest and now >= c.stunnedUntil then
				w.near = flat(c.root.Position - w.exit.Position) < NEAR and w.near + dt or math.max(0, w.near - 2 * dt)
				if w.near >= PATIENCE then
					w.near, w.rest = 0, now + REST
					c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN) -- Client/Senses
					kit:hint(c, "They can see you waiting here")
					kit:announce("He is waiting at the " .. w.title)
				end
			end
		end
	end)

	---------------------------------------------------------------- the blast
	local function blow(w)
		w.lit = true
		for _, h in w.holes do
			for _, key in { "task", "rip" } do
				if h[key] then
					h[key].remove()
					h[key] = nil
				end
			end
		end
		Effect:FireAllClients("Blast", w.i)
		task.wait(1.1) -- five charges, one after the other. The third one brings it down
		local at = w.exit.CFrame * CFrame.new(0, 0, -18)
		local c = Actors.cryptid()
		if c and c.alive and not c.killing and (c.root.Position - at.Position).Magnitude < BLOWN then
			c.stunnedUntil = math.max(c.stunnedUntil, os.clock() + THROWN)
			c.mods = {}
			kit:hint(c, "The blast throws you down")
		end
		for _, h in w.holes do
			show(h, false)
		end
		w.model.Shut:Destroy()
		for _, d in w.model.Open:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency, d.CanCollide = d:GetAttribute("T"), d:GetAttribute("C")
			end
		end
		w.lamp.Color = Color3.fromRGB(190, 255, 200)
		w.lamp.PointLight.Color = w.lamp.Color
		w.lamp.PointLight.Range = 50
		kit:marker(w.lamp, w.title .. ", get out")
		w.open = true
		tell()
		-- players only have to walk in. This one is for the bots
		local t = kit:task(w.exit, { action = "Get out", object = w.title, range = 6, urgent = true, done = function(a)
			getOut(w, a)
		end })
		t.prompt.Enabled = false
	end

	local fired = false
	local function box(n)
		local part = props["Plunger" .. n]
		local handle = part:FindFirstChild("Handle")
		local rest = handle and handle:GetPivot()
		if handle then
			handle:SetAttribute("Rest", rest)
		end
		kit:noise(part, false)
		while part:IsDescendantOf(workspace) do -- until the round is over
			part:SetAttribute("Work", 0)
			local pushed = false
			local t = kit:task(part, {
				action = "Push the detonator", object = "Blasting box", job = "Detonator", range = 9, why = stage == 1 and "The line is not finished" or "No tunnel has enough dynamite",
				can = function()
					return armed() and not fired
				end,
				step = function(n, all)
					part:SetAttribute("On", true)
					if handle and n < all then
						handle:PivotTo(rest * CFrame.new(0, 0.5 * n / (all - 1), 0)) -- they pull it up first (Shared/Jobs, Detonator)
					end
				end,
				done = function()
					pushed = true
				end,
			})
			while not pushed do
				task.wait(0.1)
				if not part:IsDescendantOf(workspace) then
					return
				end
			end
			t.remove()
			fired = true
			part:SetAttribute("On", false)
			kit:sound("Plunger", part, 1.3, 200)
			if handle then
				handle:PivotTo(rest * CFrame.new(0, -1.7, 0))
			end
			task.wait(0.5)
			local names = {}
			for _, w in ways do
				if not w.open and w.set >= enough then
					table.insert(names, w.title)
					blow(w)
					task.wait(0.6)
				end
			end
			if #names > 0 then
				kit:announce(#names == 1 and "The " .. names[1] .. " is open" or "Open: " .. table.concat(names, ", "))
			end
			fired = false
			task.wait(2)
			if handle then
				handle:PivotTo(rest)
			end
		end
	end
	local boxes = {}

	---------------------------------------------------------------- the round
	local clear = {}
	local function set(new)
		stage = new
		for _, fn in clear do
			fn()
		end
		clear = {}
		if new == 1 then
			kit:objective(1, "Plant dynamite in the blocked tunnels", need)
			kit:progress(planted)
		elseif new == 2 then
			kit:objective(2, "Push a detonator. Any of the three", 0, 3)
			for n = 1, 3 do
				table.insert(clear, kit:marker(props["Plunger" .. n], "Detonator"))
			end
		else
			kit:objective(3, "Get out through the open tunnel", #Actors.survivors())
			kit:progress(out)
		end
		tell()
	end
	set(1)
	for n = 1, 3 do
		boxes[n] = task.spawn(box, n)
	end

	local function opened()
		return ways[1].open or ways[2].open or ways[3].open
	end
	while not opened() do
		if stage == 1 and planted >= need then
			kit:announce("That's enough. Push a detonator")
			set(2)
		elseif stage == 2 and planted < need and not fired then
			set(1)
		end
		supply(math.max(0, need - planted))
		task.wait(0.25)
	end
	set(3)

	local shown = false
	while true do
		local left, most, shut = 0, 0, false
		for _, s in Actors.survivors() do
			left += s.aboard and 0 or 1
		end
		if out > 0 and (left == 0 or os.clock() > leaves) then
			break
		end
		for _, t in kit.tasks do -- bots go for the way out now, people do as they like
			t.o.extra = not t.o.urgent
		end
		for _, w in ways do
			if not w.open then
				shut, most = true, math.max(most, w.set)
			end
		end
		-- another way out is worth it when he sits in front of this one
		if shut then
			supply(math.max(0, enough - most))
		end
		local ready = armed()
		if ready ~= shown then
			shown = ready
			for _, fn in clear do
				fn()
			end
			clear = {}
			if ready then
				for n = 1, 3 do
					table.insert(clear, kit:marker(props["Plunger" .. n], "Detonator"))
				end
			end
		end
		task.wait(0.25)
	end

	for _, t in boxes do
		pcall(task.cancel, t)
	end
	State:SetAttribute("Missing", "")
	local c = Actors.cryptid()
	if c and c.alive then -- he has lost them, and he says so
		c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 5)
		kit:sound("YetiRoar", c.root, 1, 700)
	end
	task.wait(3.5)
end
