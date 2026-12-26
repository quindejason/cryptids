-- Mexico, 1940: mend the windmill, pen the goats, ring the bell until sunrise.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Parent.Actors)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

-- Eight goats of two breeds, no two quite the same size or shade. Client/Herd moves them.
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
	local pen = props.CorralArea

	local function inPen(p)
		local at = pen.CFrame:PointToObjectSpace(p)
		return math.abs(at.X) < pen.Size.X / 2 - 2 and math.abs(at.Z) < pen.Size.Z / 2 - 2
	end

	local goats = {}
	for i, spot in points.Goats:GetChildren() do
		local model, root, hum = goatModel(spot.CFrame, i)
		model.Parent = kit.map
		root:SetNetworkOwner(nil)
		local goat = { model = model, root = root, hum = hum, home = spot.Position, alive = true, trail = {}, wanderAt = 0 }
		table.insert(goats, goat)

		-- The chupacabra can feed on any goat outside the corral.
		goat.drain = kit:task(root, {
			action = "Drain", object = "Goat", hold = 2.2, role = "Cryptid", pose = "Feed",
			begin = function()
				goat.heldUntil = os.clock() + 2.4 -- too frightened to run
				hum:MoveTo(root.Position)
				kit:sound("Goat", root, 1, 110, 1.25)
				kit:sound("Flesh", root, 0.5, 45, 0.9)
			end,
			can = function()
				return goat.alive and not goat.penned
			end,
			done = function(c)
				goat.alive = false
				if goat.leader then
					goat.leader.leading = nil
				end
				if goat.lead then
					goat.lead.remove()
				end
				goat.drain.remove()
				root.Anchored, root.CanCollide = true, false
				model:SetAttribute("Dead", true) -- Client/Herd lets it fall over
				c.mods.fed = { add = 3, untilTime = os.clock() + 20 }
				Effect:FireAllClients("Ping", root.Position, "A goat has been drained")
			end,
		})
	end

	kit:everyTick(function()
		local now = os.clock()
		for _, g in goats do
			if not g.alive or now < (g.heldUntil or 0) then
				continue
			end
			if g.leader then
				if not g.leader.alive then
					g.leader.leading = nil
					g.leader = nil
					continue
				end
				-- Walk the leader's own path, so goats don't get stuck on walls.
				local at = g.leader.root.Position
				local last = g.trail[#g.trail]
				if not last or (last - at).Magnitude > 3 then
					table.insert(g.trail, at)
				end
				while #g.trail > 1 and ((g.trail[1] - g.root.Position) * Vector3.new(1, 0, 1)).Magnitude < 3 do
					table.remove(g.trail, 1)
				end
				local gap = (at - g.root.Position).Magnitude
				local leaderInside = inPen(at)
				g.hum.WalkSpeed = gap > 22 and 19 or 13
				if gap > 7 or leaderInside then
					g.hum:MoveTo(g.trail[1])
				else
					g.hum:MoveTo(g.root.Position)
				end
				if g.root.AssemblyLinearVelocity.Magnitude < 1 and gap > 10 then
					g.stuck = (g.stuck or now)
					if now - g.stuck > 2 then
						g.stuck = nil
						g.model:PivotTo(CFrame.new(g.trail[1] + Vector3.new(0, 1, 0)))
					end
				else
					g.stuck = nil
				end
			elseif now > g.wanderAt then
				g.wanderAt = now + kit.rng:NextNumber(4, 9)
				g.hum.WalkSpeed = 4
				local around = g.penned and pen.Position or g.home
				local r = g.penned and math.min(pen.Size.X, pen.Size.Z) / 2 - 5 or 9
				g.hum:MoveTo(around + Vector3.new(kit.rng:NextNumber(-r, r), 0, kit.rng:NextNumber(-r, r)))
			end
		end
	end)

	-- Stage 1: find the missing parts
	local need = math.clamp(math.ceil((kit.n / 2 + 1) * kit.ease), 2, 6)
	kit:objective(1, "Find the missing windmill parts and bring them to the windmill", need)
	kit:scatter("Windmill part", need + 1, points.Items)
	kit:deliver(props.WindmillBase, "Windmill part", need, "Fit the part")

	-- Stage 2: mend it, then save the herd
	kit:objective(2, "Repair the windmill to bring the water back", 100)
	kit:jobs({ props.WindmillBase }, { action = "Repair", object = "Windmill", seconds = 14, sound = "WorkMetal" })
	kit.map:SetAttribute("MachineOn", true)
	props.TroughWater.Transparency = 0.35
	kit:announce("The water is running. Lead the goats into the corral.")

	local function count(what)
		local c = 0
		for _, g in goats do
			if g[what] and (what ~= "alive" or not g.penned) then
				c += 1
			end
		end
		return c
	end
	local wanted = math.clamp(math.round(kit.n * kit.ease), 2, 5)
	kit:objective(2, "Lead goats into the corral before it drains them", wanted)
	for _, g in goats do
		if not g.alive then
			continue
		end
		g.lead = kit:task(g.root, {
			action = "Lead", object = "Goat", hold = 0.6, why = "You are already leading a goat",
			can = function(a)
				return g.alive and not g.penned and g.leader == nil and a.leading == nil
			end,
			done = function(a)
				g.leader, a.leading = a, g
				g.trail = {}
				kit:hint(a, "The goat is following you. Walk into the corral.")
			end,
		})
	end
	local clear = kit:marker(pen, "Corral")
	local gate = kit:task(pen, {
		action = "", hold = 0,
		can = function(a)
			return a.leading ~= nil
		end,
		done = function() end,
	})
	gate.prompt.Enabled = false -- walking in is enough; bots use this to know where to go
	while true do
		task.wait(0.1)
		for _, g in goats do
			if g.alive and not g.penned and g.leader and inPen(g.root.Position) then
				g.penned = true
				g.leader.leading = nil
				g.leader = nil
				g.wanderAt = 0
				g.lead.remove()
				g.drain.remove()
			end
		end
		local penned = count("penned")
		kit:progress(penned)
		if penned >= wanted or count("alive") == 0 then
			break
		end
	end
	gate.remove()
	clear()
	for _, g in goats do
		if g.leader then
			g.leader.leading = nil
			g.leader = nil
		end
		if g.lead and g.lead.active then
			g.lead.remove()
		end
	end

	-- Stage 3: every goat you lost makes the night longer
	local missing = math.max(0, wanted - count("penned"))
	if missing > 0 then
		kit:announce("The herd is thin. The night will be longer.")
	end
	local total = 55 + 12 * missing
	local elapsed, ringUntil, running = 0, 0, true
	kit:objective(3, "Ring the church bell and keep it ringing until sunrise", 100)
	local clearBell = kit:marker(props.BellRope, "Church bell")
	local bell = kit:task(props.BellRope, {
		action = "Ring", object = "Church bell", hold = 1.4, why = "It is still ringing",
		can = function()
			return os.clock() > ringUntil - 5
		end,
		done = function()
			ringUntil = os.clock() + 13
			Effect:FireAllClients("Bell", props.BellRope)
		end,
	})
	kit:everyTick(function(dt)
		if running and os.clock() < ringUntil then
			elapsed += dt
			kit:progress(100 * math.min(1, elapsed / total))
			if elapsed > total * 0.6 then
				State:SetAttribute("Dawn", true)
			end
		end
	end)
	while elapsed < total do
		task.wait(0.1)
	end
	running = false
	bell.remove()
	clearBell()
	State:SetAttribute("Dawn", true)
end
