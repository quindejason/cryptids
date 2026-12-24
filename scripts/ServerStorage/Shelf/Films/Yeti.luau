-- Himalayas, 1951. In the ninth night of the storm a climber follows the tracks round the tents.
local V3 = Vector3.new
local function yaw(d)
	return CFrame.Angles(0, math.rad(d), 0)
end

return function(f, Film)
	local ramp = Film.ramp
	f:person("Climber", "Climber")
	f:beast("It", "Yeti")
	f:prop("Lantern")
	f:prop("Drift")
	local PRINTS = 7
	for i = 1, PRINTS do
		f:prop("P" .. i, "SnowPrint")
	end
	local fire = f.props.Fires.Camp:FindFirstChildWhichIsA("ParticleEmitter", true)

	-- A tent whose mouth looks away from the fire. Places in it: x to the right, y above its floor,
	-- and -z out through the mouth.
	local TENT = CFrame.lookAlong(V3(-22, 2, 80), V3(-0.866, 0, -0.5))
	local function tent(x, y, z)
		return TENT * V3(x, y, z)
	end
	local PASS = -11.5 -- where it goes by outside
	-- the lantern that stands in that tent, a model and its bulb: seen from inside it is in the way
	local spare = {}
	for _, d in f.map:WaitForChild("Scenery", 5):GetChildren() do
		if d.Name == "Lantern" and ((d:GetPivot().Position - f.c - TENT.Position) * V3(1, 0, 1)).Magnitude < 3 then
			table.insert(spare, d)
		end
	end
	local function aside()
		for _, d in spare do
			local was = f:was(d, "Pivot")
			f:borrow(d, "Pivot", was - was.Position + f.c + tent(2.3, 0, -0.9) * V3(1, 0, 1) + V3(0, was.Y - f.c.Y, 0))
		end
	end

	-- A row of prints: the first one is the last step it took. dir is which way it went.
	-- Each lies on the slope of the snow under it, or its edge would stick out.
	local rows = {}
	local function tracks(first, dir, count)
		local key = tostring(first)
		local row = rows[key]
		if not row then
			row = {}
			rows[key] = row
			local side = V3(-dir.Z, 0, dir.X)
			for i = 1, PRINTS do
				local at = first - dir * (i - 1) * 4.5 + side * (i % 2 == 0 and 1.1 or -1.1)
				local along = f:floor(at + dir * 2.6) - f:floor(at - dir * 2.6)
				local across = f:floor(at + side * 2.6) - f:floor(at - side * 2.6)
				local up = across:Cross(along).Unit
				if up.Y < 0.9 then -- a rock beside it, not a slope
					along, up = dir, Vector3.yAxis
				end
				row[i] = { f:floor(at) - f.c - V3(0, 0.05, 0), CFrame.lookAlong(Vector3.zero, along.Unit, up) }
			end
		end
		for i = 1, count do
			f:place("P" .. i, row[i][1], row[i][2])
		end
	end
	local function burning(on)
		f:borrow(fire, "Enabled", on)
	end

	-- the open snow between the fire and the flags, where the tracks end
	local LAST = V3(0.6, 2, 35.5)
	local HERE = V3(-3.4, 2, 41) -- where he stops
	local HEAP = V3(5.6, 2, 53) -- a drift like any other
	local SOUTH = V3(0, 0, -1)
	local CALM = { snow = 0, saturation = -0.42, contrast = 0.2 }
	local function lantern()
		f:pose("Climber", "Lantern")
		f:hold("Lantern", "Climber", { hang = true })
	end

	return {
		{ -- 1. two tents and a fire, and nothing else for a hundred miles
			long = 2.6, eye = { V3(-54, 7.6, 71), V3(-50.5, 6.2, 70) }, at = V3(-4, 4.6, 60), fov = { 50, 47 }, move = "flat", hand = 0.3,
			dark = { 1 }, say = "Day nine of the <red>storm</red>", sayAt = 0.8, look = { snow = 2.2, saturation = -0.34, contrast = 0.2, exposure = 0.3 },
			lights = {
				{ at = V3(0, 5, 62), color = "flame", power = 3.8, range = 48, flicker = "flame" },
				{ at = tent(0.6, 3.2, -0.5), color = "lamp", power = 2.4, range = 24 },
				{ at = V3(-25.6, 5, 46.2), color = "lamp", power = 1.8, range = 22 },
			},
			act = function()
				burning(true)
			end,
			cues = { { 0.4, "EerieWind", 0.7, { take = 2 } } },
			loops = { Dread = 0.35 },
		},
		{ -- 2. somebody has been walking past the tent. Nobody has feet like that
			long = 2.2, eye = { tent(14.4, 5.2, -13), tent(11.4, 4.7, -12.6) }, at = { tent(4.4, 0.4, -11), tent(1.2, 0.4, -10.8) }, fov = 46, move = "flat", hand = 0.25,
			say = "Something circles <red>the tents</red>", look = { snow = 1.4, saturation = -0.4, contrast = 0.2 },
			lights = {
				{ at = tent(0.4, 2.3, -3.4), look = tent(2, -0.4, -12), angle = 88, color = "lamp", power = 1.5, range = 24 },
				{ at = tent(-14, 5, -24), look = tent(0, 0, -11), angle = 70, color = "moon", power = 0.5, range = 40 },
			},
			act = function()
				tracks(tent(7.4, 0, PASS), TENT.RightVector, 6)
			end,
			cues = { { 0.7, "StepSnow", 0.7, { speed = 0.6 } }, { 1.6, "StepSnow", 0.55, { speed = 0.56 } } },
			loops = { Dread = 0.4 },
		},
		{ -- 3. from inside. It goes by, and then it stops
			long = 2.8, eye = { tent(0.9, 2.5, 4.1), tent(0.7, 2.5, 3.4) }, at = tent(-0.1, 2.7, -6), fov = 46, hand = 0.25, bed = 0.4, look = { saturation = -0.3 },
			lights = {
				{ at = tent(-3, 8, -28), look = tent(0, 2.6, -8), angle = 70, color = "moon", power = 3, range = 52 },
				{ at = tent(1.9, 1.5, -0.4), color = "flame", power = function(t)
					return 0.7 - 0.55 * ramp(t, 0.5, 0.85)
				end, range = 9, flicker = "flame" },
			},
			act = function(t)
				local x = -8 + 7.6 * ramp(t, -0.55, 1.25) + 8 * ramp(t, 2.05, 3.6)
				local at = tent(x, 0, PASS)
				f:put("It", at, at + (TENT.Rotation * yaw(-90 + 62 * (ramp(t, 1.2, 1.7) - ramp(t, 1.95, 2.3)))).LookVector * 5)
				aside()
				f:put("Climber", tent(-2.2, 0, -1.3), tent(-0.4, 0, -8))
				f:pose("Climber", "Sit")
				f:look("Climber", tent(0, 4, PASS))
			end,
			cues = {
				{ 0.22, "StepSnow", 0.9, { speed = 0.62 } }, { 0.24, "StepHeavy", 0.8, { speed = 0.8 } },
				{ 0.85, "StepSnow", 1, { speed = 0.6 } }, { 0.87, "StepHeavy", 1, { speed = 0.76 } },
				{ 0.86, function()
					f:jolt(0.25)
				end },
				{ 1.35, "BreathIn", 0.5, { take = 3 } }, { 1.75, "YetiIdle", 0.7, { take = 2, lead = 0.4 } },
				{ 2.45, "StepSnow", 0.9, { speed = 0.6 } }, { 2.47, "StepHeavy", 0.9, { speed = 0.78 } },
			},
			loops = { Heartbeat = 0.3 },
		},
		{ -- 4. the wind takes the fire, and something was standing behind it
			long = 1.7, eye = { V3(5.2, 3.6, 56.2), V3(4.8, 3.5, 56.6) }, at = V3(-1.4, 4.3, 63.6), fov = 42, hand = 0.25,
			say = "Then the <red>fire</red> went out", sayAt = 0.15, look = { snow = 1.6, saturation = -0.38, contrast = 0.2 },
			lights = {
				{ at = V3(0, 3.9, 62), color = "flame", power = function(t)
					return 2.6 * (1 - ramp(t, 0.55, 0.95))
				end, range = 34, flicker = "flame" },
				{ at = V3(-24, 14, 92), look = V3(-6, 6, 73), angle = 60, color = "moon", power = { 0.2, 1.1 }, range = 46 },
			},
			act = function(t)
				burning(t < 0.6)
				if t > 0.9 then
					f:put("It", V3(-8.6, 2, 74.5), V3(5, 2, 56.4), { lift = -1.5 }) -- low, so that the crates hide where it is hollow
					f:pose("It", "Loom")
					f:look("It", V3(5, 6, 56.4))
					f:shine("It", ramp(t, 1.05, 1.25))
				end
			end,
			cues = { { 0.1, "EerieWind", 0.8, { take = 1 } }, { 0.72, "FireOut", 0.9 }, { 1.1, "LowHit", 0.8, { take = 1 } } },
			loops = { FireLoop = 0.4 },
		},
		{ -- 5. he follows them out into the open, past a drift like any other
			long = 2.4, eye = { V3(-2.8, 4.2, 29.4), V3(-2.6, 4.5, 29.8) }, at = V3(-0.6, 4.2, 41), fov = 50, hand = 0.25, bed = { 0.8, 0.2 }, look = { saturation = -0.4, contrast = 0.2 },
			say = "The tracks just <red>stop</red>", sayAt = 0.9,
			focus = { function(t) -- from the man to the last step
				return 15 - 8.4 * ramp(t, 1.3, 1.7)
			end, 4, 0.3, 0.45 },
			lights = {
				{ at = "Lantern", color = "flame", power = 2.4, range = 30, flicker = "flame" },
				{ at = V3(16, 15, 66), look = V3(1, 2, 42), angle = 60, color = "moon", power = 0.7, range = 60 },
			},
			act = function(t)
				tracks(LAST, SOUTH, 6)
				f:walk("Climber", V3(-0.8, 2, 53.5), HERE, t, 5.4, { step = { "StepSnow", 0.6, 60 } })
				lantern()
				f:look("Climber", LAST + V3(0, 0, 2))
				f:place("Drift", HEAP)
			end,
			loops = { Dread = 0.35 },
		},
		{ -- 6. the wind drops. The drift stands up
			long = 2.8, eye = { V3(-4.2, 4.7, 30.4), V3(-3.9, 4.9, 31.2) }, at = V3(0.6, 5.9, 50), fov = { 43, 40 }, hand = 0.12, bed = 0,
			look = CALM,
			lights = {
				{ at = "Lantern", color = "flame", power = 2, range = 19, flicker = "flame" }, -- hardly reaches the drift
				{ at = V3(14, 16, 68), look = V3(5, 6, 52), angle = 50, color = "moon", power = { 0.8, 2.2 }, range = 60 },
			},
			act = function(t)
				tracks(LAST, SOUTH, 3)
				f:put("Climber", HERE, LAST)
				lantern()
				f:look("Climber", LAST + V3(0, 0, 1))
				local up = ramp(t, 0.75, 2.25)
				f:put("It", HEAP, HERE, { lift = -3.3 * (1 - up) })
				f:pose("It", t < 1.05 and "Buried" or "Loom")
				f:look("It", HERE + V3(0, 6 * up, 0))
				f:shine("It", ramp(t, 2.2, 2.45))
				f:place("Drift", HEAP - V3(0, 3.8 * ramp(t, 0.85, 2), 0))
			end,
			cues = {
				{ 0.8, "IceCrack", 0.6, { take = 2, speed = 0.7 } }, { 0.9, function()
					f:puff("Drift", "Snow", 50)
				end },
				{ 1.4, "Rustle", 0.7, { take = 1, speed = 0.6 } }, { 1.45, function()
					f:puff("Drift", "Snow", 40)
				end },
				{ 2.45, "YetiIdle", 0.9, { take = 1, lead = 0.8 } },
			},
		},
		{ -- 7. he has heard it breathe
			long = 1.3, eye = { V3(-6.3, 6.8, 36.3), V3(-6.1, 6.8, 36.6) }, at = V3(-2.7, 7.4, 41.4), fov = { 37, 34 }, hand = 0.25, bed = 0,
			look = CALM, focus = { 5.4, 1.6, 0.35, 0.3 },
			lights = {
				{ at = "Lantern", color = "flame", power = 1.3, range = 16, flicker = "flame" },
				{ at = V3(10, 14, 58), look = V3(1, 8, 46), angle = 50, color = "moon", power = 1, range = 40 },
			},
			act = function(t)
				f:put("Climber", HERE, LAST)
				f:pose("Climber", "Lantern")
				f:hold("Lantern", "Climber", { hang = true })
				f:look("Climber", V3(-3.4, 5, 30):Lerp(V3(7, 8, 38), ramp(t, 0.3, 1.1)))
				f:put("It", V3(3.6, 2, 47.4), HERE)
				f:pose("It", "Loom")
				f:look("It", V3(-6.2, 8, 36.4))
				f:shine("It", 1)
			end,
			cues = { { 0.25, "BreathIn", 0.8, { take = 1 } }, { 0.9, "BreathOut", 0.5, { take = 2, speed = 0.6 } } },
			loops = { Heartbeat = 0.5 },
		},
		{ -- 8. it is a great deal taller than he is
			long = 1.4, eye = { V3(-1.7, 6.2, 41.2), V3(-1.5, 6.3, 41.8) }, at = V3(1.3, 9.2, 47.6), fov = { 43, 34 }, move = "flat", hand = 0.3, bed = 0,
			look = CALM,
			lights = {
				{ at = V3(-0.9, 4.2, 43.4), color = "flame", power = 1.6, range = 20, flicker = "flame" },
				{ at = V3(8, 15, 58), look = V3(1.6, 8, 48), angle = 50, color = "moon", power = 1.4, range = 40 },
			},
			act = function(t)
				f:put("It", V3(1.7, 2, 48.8), HERE)
				f:pose("It", "Loom")
				f:look("It", V3(-1.6, 7, 41.4))
				f:shine("It", 0.8)
			end,
			cues = { { 0.7, "YetiIdle", 1, { take = 2, lead = 0.6 } },
				{ 1.4 + 0.8, "YetiRoar", 1.3, { take = 2, lead = 1.11 } } }, -- loudest on the cut to black, at the end of the next shot
			loops = { Heartbeat = 0.6 },
		},
		{ -- 9
			long = 0.8, eye = V3(-1.6, 6, 41), at = { V3(1.2, 8.8, 47.6), V3(0.2, 9.9, 46) }, fov = { 56, 72 }, move = "in", hand = 0.7, bed = 0,
			look = CALM,
			lights = { { at = V3(-3, 5, 39.6), look = V3(1, 8, 47), angle = 90, color = "lamp", power = 2.6, range = 30 } },
			act = function(t)
				local k = math.clamp(t / 0.8, 0, 1)
				f:put("It", V3(1.8, 2, 49.6):Lerp(V3(-0.6, 2, 44.6), k * k), V3(-1.6, 2, 41))
				f:pose("It", "Lunge")
				f:look("It", V3(-1.6, 6.4, 41))
				f:shine("It", 1)
			end,
			cues = {
				{ 0.3, "YetiAttack", 0.9, { take = 1, lead = 0.2 } }, { 0.78, "BigHit", 1 },
				{ 0.1, function()
					f:jolt(1.4)
				end },
			},
		},
	}
end
