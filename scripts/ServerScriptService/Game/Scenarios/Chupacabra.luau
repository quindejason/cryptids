--[[ Pozo Seco ("dry well", our own village), northern Mexico, 1940. A year without rain, and something comes at night that won't cross water.
     (Brady, 26 Dec 2026: "the chupacabra doesnt eat the goats the goats should just be somehting you need to collect and save or smth. the chupacabras goal
     should still be to kill the players".)
       1. Bring in any N goats. A rope over its head (Shared/Jobs, Goat), then it walks behind you, and you can't run. Whoever starts to run lets go, and it waits there.
          Several pens, any will do.
       2. Open any 3 of the sluices. Each fills its stretch of the ditch, and he can't cross it.
       3. The water runs all the way round. The bell rings, and he has to go.
     Nothing here counts on him doing anything: goats, pens and sluices have spares and lie far apart, and whoever waits at a pen is seen by everybody.
     The map: Points.Goats (where they stand), Props.Pen1..n (unseen parts as big as the fenced ground), Props.Sluice1..n (parts with the wheel as their child Lever,
     its front along -X, as at Bigfoot's winch), Props.Ditch1..n (models with parts called Water, unseen until then), Props.BellRope. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Actors = require(script.Parent.Parent.Actors)
local State = require(script.Parent.Parent.World).State
local Effect = require(script.Parent.Parent.World).Effect
local FLAT = Vector3.new(1, 0, 1)

local WALK, HURRY = 13, 19 -- how fast a goat follows
local NEAR, PATIENCE, SEEN, REST = 34, 7, 6, 12 -- he waits at a pen: how close to its middle, how long, how long they see him, how long until it counts again

-- Goats of two breeds, no two quite the same size or shade. Client/Herd moves them.
local SIZES = { 1, 0.92, 1.05, 0.86, 0.97, 1.08, 0.9, 1.02 }
local TONES = { 255, 214, 190, 236, 168, 226, 204, 246 }
local function goatModel(cf, i)
	local breeds = ReplicatedStorage.Goats:GetChildren()
	table.sort(breeds, function(a, b)
		return a.Name < b.Name
	end)
	local model = breeds[(i - 1) % #breeds + 1]:Clone()
	model.Name = "Goat"
	model:ScaleTo(SIZES[(i - 1) % #SIZES + 1])
	local tone = TONES[(i - 1) % #TONES + 1]
	local coat = model:FindFirstChildWhichIsA("SurfaceAppearance", true)
	if coat then -- only a shade: never let a missing coat stop the night
		coat.Color = Color3.fromRGB(tone, tone, tone * 0.98)
	end
	model:PivotTo(cf + Vector3.new(0, 3, 0))
	model:AddTag("Goat")
	return model, model.PrimaryPart, model.Humanoid
end

return function(kit)
	local props, points = kit.props, kit.points
	local pens, sluices, ditches = {}, {}, {}
	for name, list in { Pen = pens, Sluice = sluices, Ditch = ditches } do
		while props:FindFirstChild(name .. #list + 1) do
			table.insert(list, props[name .. #list + 1])
		end
	end
	local function within(pen, p, edge)
		local at = pen.CFrame:PointToObjectSpace(p)
		return math.abs(at.X) < pen.Size.X / 2 - edge and math.abs(at.Z) < pen.Size.Z / 2 - edge
	end
	local parts = #sluices > 0 and 3 or 2

	---------------------------------------------------------------- 1. the goats
	local goats, brought = {}, 0
	local spots = points.Goats:GetChildren()
	local need = kit:need(3, math.max(3, #spots - 2))
	local function meet(spot, i)
		local model, root, hum = goatModel(spot.CFrame, i)
		model.Parent = kit.map
		root:SetNetworkOwner(nil)
		local g = { model = model, root = root, hum = hum, home = spot.Position, trail = {}, wanderAt = 0, bleat = 0 }
		table.insert(goats, g)
		function g.free(quiet) -- whoever leads it lets go
			local a = g.leader
			if a then
				g.leader, a.leading = nil, nil
				g.home, g.wanderAt = g.root.Position, os.clock() + 20
				g.hum:MoveTo(g.root.Position)
				model:SetAttribute("LedBy", nil)
				a.char:SetAttribute("Leading", nil)
				if not quiet and a.alive then
					kit:hint(a, "You let go. It waits there")
				end
			end
		end
		local function take(a)
			g.leader, a.leading, g.trail = a, g, {}
			root.Anchored = false
			root:SetNetworkOwner(nil)
			model:SetAttribute("LedBy", a.char.Name)
			a.char:SetAttribute("Leading", true)
			kit:hint(a, "It follows you. Bring it to any pen. Run, and you let go")
		end
		local function may(a)
			return not g.penned and g.leader == nil and a.leading == nil
		end
		g.rope = kit:task(root, {
			action = "Rope the goat", object = "Goat", job = "Goat", range = 9, why = "You are leading one already",
			can = may,
			done = function(a)
				g.rope.remove()
				g.roped = true
				take(a)
				g.again = kit:task(root, { action = "Take the rope", object = "Goat", hold = 0.4, range = 9, why = "You are leading one already", can = may, done = take })
			end,
		})
	end
	for i, spot in spots do
		meet(spot, i)
	end

	kit:objective(1, "Bring in any " .. need .. " goats", need, parts)
	local clear, gates = {}, {}
	for _, pen in pens do
		table.insert(clear, kit:marker(pen, "Pen"))
		local gate = kit:task(pen, { -- walking in is enough: this one only shows the bots where to go
			action = "", hold = 0, range = 4,
			can = function(a)
				return a.leading ~= nil
			end,
			done = function() end,
		})
		gate.prompt.Enabled = false
		table.insert(gates, gate)
	end
	local waits = {}
	kit:everyTick(function(dt)
		local now = os.clock()
		local c = Actors.cryptid()
		for _, pen in brought < need and pens or {} do -- whoever sits at a pen is seen, as at the ways out (Game/Leave)
			local w = waits[pen] or { near = 0, rest = 0 }
			waits[pen] = w
			local here = c and c.alive and ((c.root.Position - pen.Position) * FLAT).Magnitude < NEAR + math.max(pen.Size.X, pen.Size.Z) / 2
			w.near = here and w.near + dt or 0
			if w.near > PATIENCE and now > w.rest then
				w.near, w.rest = 0, now + REST
				c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SEEN)
				kit:announce("He is waiting at a pen. Take another")
			end
		end
		for _, g in goats do
			local a = g.leader
			if a and (not a.alive or a.beingKilled or a.hidden or a.frozen or not a.player and a.chaseFrom) then
				g.free(true)
				a = nil
			end
			if g.rope.active then -- it holds still while somebody has the rope over it
				local held = next(g.rope.workers) ~= nil
				if g.root.Anchored ~= held then
					g.root.Anchored = held
					if not held then
						g.root:SetNetworkOwner(nil)
					end
				end
				if held then
					continue
				end
			end
			if a then
				local at = a.root.Position -- it walks where they have walked, so that it doesn't get stuck on walls
				local last = g.trail[#g.trail]
				if not last or (last - at).Magnitude > 3 then
					table.insert(g.trail, at)
				end
				while #g.trail > 1 and ((g.trail[1] - g.root.Position) * FLAT).Magnitude < 3 do
					table.remove(g.trail, 1)
				end
				local gap = (at - g.root.Position).Magnitude
				local inside
				for _, pen in pens do
					inside = inside or within(pen, at, -4) and pen
				end
				g.hum.WalkSpeed = gap > 16 and HURRY or WALK
				g.hum:MoveTo((gap > 7 or inside) and g.trail[1] or g.root.Position)
				if g.root.AssemblyLinearVelocity.Magnitude < 1 and gap > 10 then
					g.stuck = g.stuck or now
					if now - g.stuck > 2 then
						g.stuck = nil
						g.model:PivotTo(CFrame.new(g.trail[1] + Vector3.new(0, 1, 0)))
					end
				else
					g.stuck = nil
				end
				if now > g.bleat then
					g.bleat = now + kit.rng:NextNumber(7, 13)
					kit:sound("Goat", g.root, 0.8, 95, kit.rng:NextNumber(0.9, 1.1))
				end
				for _, pen in pens do
					if not g.penned and within(pen, g.root.Position, 2) then
						g.penned = pen
						g.free(true)
						g.again.remove()
						brought += 1
						kit:progress(brought)
						kit:sound("GateSqueal", pen, 0.7, 120, 1.2)
						kit:hint(a, "It is safe in here")
						if need - brought == 1 then
							kit:announce("One more goat")
						end
						break
					end
				end
			elseif now > g.wanderAt then
				g.wanderAt = now + kit.rng:NextNumber(4, 9)
				g.hum.WalkSpeed = 4
				local around = g.penned and g.penned.Position or g.home
				local r = g.penned and math.min(g.penned.Size.X, g.penned.Size.Z) / 2 - 4 or g.roped and 3 or 9
				g.hum:MoveTo(around + Vector3.new(kit.rng:NextNumber(-r, r), 0, kit.rng:NextNumber(-r, r)))
			end
		end
	end)
	while brought < need do
		task.wait(0.1)
	end
	for _, g in goats do
		g.free(true)
		if g.rope.active then
			g.rope.remove()
			g.root.Anchored = false
		end
		if g.again and g.again.active then
			g.again.remove()
		end
	end
	for _, gate in gates do
		gate.remove()
	end
	for _, done in clear do
		done()
	end

	---------------------------------------------------------------- 2. the water
	local function fill(ditch, time) -- it rises from the bottom, and from then on he can't get past
		for _, w in ditch and ditch:GetDescendants() or {} do
			if w.Name == "Water" and w:IsA("BasePart") and not w:HasTag("Wet") then
				local full = w.CFrame
				w.CFrame, w.Transparency = full - Vector3.new(0, 1.6, 0), 0.3
				w:AddTag("Wet")
				TweenService:Create(w, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = full }):Play()
			end
		end
	end
	if #sluices > 0 then
		local open = math.min(#sluices, #Actors.survivors() < 3 and 2 or 3)
		kit:announce("The goats are in. Now let the water run round the village")
		kit:objective(2, "Open any " .. open .. " of the " .. #sluices .. " sluices", open, parts)
		for _, s in sluices do
			if s:FindFirstChild("Lever") then
				s.Lever:SetAttribute("Rest", s.Lever.CFrame) -- Client/Work turns it
			end
		end
		kit:several(sluices, {
			need = open, label = "Sluice", action = "Open the sluice", object = "Sluice", job = "Sluice", ring = { "Crank", 0.8, 150 },
			done = function(s, got)
				kit:sound("GateSqueal", s, 0.9, 170, 0.75)
				kit:sound("RunWater", s, 1.2, 170, 0.6)
				fill(ditches[table.find(sluices, s)], 4)
				if got < open then
					kit:announce(open - got == 1 and "One more sluice" or open - got .. " more sluices")
				end
			end,
		})
	end

	---------------------------------------------------------------- 3. it runs all the way round, and he can't stay
	kit:finish("The water runs all the way round", 11)
	kit:announce("The water runs all the way round. He can't cross it")
	local c = Actors.cryptid()
	c.stunnedUntil = os.clock() + 9
	kit:hint(c, "Water, everywhere! You can't stay")
	for _, d in ditches do
		fill(d, 3)
	end
	State:SetAttribute("Dawn", true)
	for i = 1, 4 do
		if props:FindFirstChild("BellRope") and i % 2 == 1 then
			Effect:FireAllClients("Bell", props.BellRope)
		end
		if i == 3 then
			State:SetAttribute("Objective", "He is gone")
			c.char:SetAttribute("Rest", workspace:GetServerTimeNow())
			Effect:FireAllClients("DrivenOut", c.char)
		end
		task.wait(1.8)
	end
end
