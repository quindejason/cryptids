-- Himalayas, 1951: keep the fires alive, build the beacon, hold the light.
-- Away from a fire you slowly freeze, and the Yeti follows footprints.
local Actors = require(script.Parent.Parent.Actors)

local WARM_RANGE = 26
local COLD_SECONDS = 110

return function(kit)
	local props, points = kit.props, kit.points
	local fires = {}
	local beaconFire

	local function show(fire)
		local lit = fire.fuel > 0
		if fire.lit ~= lit then
			fire.lit = lit
			fire.pit:SetAttribute("Lit", lit)
			for _, d in fire.pit:GetDescendants() do
				if d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Fire") then
					d.Enabled = lit
				end
			end
		end
	end

	local function feed(fire, name, seconds, max)
		return kit:task(fire.pit, {
			action = "Add firewood", object = name, hold = 0.8, why = "Take firewood from a wood pile",
			can = function(a)
				return a.carrying == "Firewood" and fire.fuel < max - seconds * 0.4
			end,
			done = function(a)
				kit:letGo(a, true)
				kit:sound("FireWhoosh", fire.pit, 0.7, 80)
				fire.fuel = math.min(max, fire.fuel + seconds)
				show(fire)
			end,
		})
	end

	local clears = {}
	for i, pit in props.Fires:GetChildren() do
		local fire = { pit = pit, fuel = 0 }
		fires[i] = fire
		show(fire)
		feed(fire, "Campfire", 55, 110)
		table.insert(clears, kit:marker(pit, "Campfire"))
	end

	local function wanted()
		if beaconFire and beaconFire.fuel < 40 then
			return true
		end
		for _, f in fires do
			if f.fuel < 60 then
				return true
			end
		end
		return false
	end
	for _, pile in props.WoodPiles:GetChildren() do
		kit:task(pile, {
			action = "Take firewood", object = "Wood pile", hold = 0.6, why = "Your hands are full, or the fires are fine",
			can = function(a)
				return a.carrying == nil and wanted()
			end,
			done = function(a)
				kit:sound("LogDrop", pile, 0.35, 50, 1.2)
				kit:carry(a, "Firewood")
			end,
		})
	end

	local allLit = 0
	kit:everyTick(function(dt)
		local lit = 0
		for _, f in fires do
			f.fuel = math.max(0, f.fuel - dt)
			show(f)
			if f.lit then
				lit += 1
			end
		end
		if lit == #fires then
			allLit += dt
		end
		for _, a in Actors.survivors() do
			local warm = false
			for _, f in fires do
				if f.lit and (f.pit.Position - a.root.Position).Magnitude < WARM_RANGE then
					warm = true
				end
			end
			if beaconFire and beaconFire.lit and (beaconFire.pit.Position - a.root.Position).Magnitude < WARM_RANGE then
				warm = true
			end
			a.warmth = math.clamp(a.warmth + (warm and dt / 5 or -dt / COLD_SECONDS), 0, 1)
			local shown = math.round(a.warmth * 50) / 50
			if a.char:GetAttribute("Warmth") ~= shown then
				a.char:SetAttribute("Warmth", shown)
			end
		end
	end)

	-- Stage 1
	kit:objective(1, "Light all the campfires and keep them burning", 100)
	while allLit < 12 do
		task.wait(0.1)
		kit:progress(100 * math.min(1, allLit / 12))
	end
	for _, clear in clears do
		clear()
	end
	kit:announce("The camp is warm again. Build the signal beacon on the ridge.")

	-- Stage 2
	local need = math.clamp(math.ceil(kit.n / 2) + 1, 2, 6)
	kit:objective(2, "Find the signal parts and take them up to the beacon", need)
	kit:scatter("Signal part", need + 1, points.Items)
	kit:deliver(props.Beacon, "Signal part", need, "Fit the part")

	-- Stage 3
	local total, elapsed, live = 60, 0, true
	kit:objective(3, "Feed the beacon until the plane sees it", 100)
	beaconFire = { pit = props.Beacon, fuel = 0 }
	show(beaconFire)
	local feeding = feed(beaconFire, "Beacon", 18, 54)
	local clear = kit:marker(props.Beacon, "Beacon")
	kit:everyTick(function(dt)
		if not live then
			return
		end
		beaconFire.fuel = math.max(0, beaconFire.fuel - dt)
		show(beaconFire)
		if beaconFire.lit then
			elapsed += dt
			kit:progress(100 * math.min(1, elapsed / total))
		end
	end)
	while elapsed < total do
		task.wait(0.1)
	end
	live = false
	feeding.remove()
	clear()
end
