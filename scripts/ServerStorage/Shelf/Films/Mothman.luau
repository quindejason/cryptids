-- One bridge, one man on his way home, and something that has been sitting up there for days.
local V3 = Vector3.new
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	f:person("Driver", "Driver")
	f:beast("It", "Mothman")
	f:prop("Car")
	f:prop("Joint")
	f.cast.Joint.model:ScaleTo(0.5)

	-- The street lamps. Those nearer to the middle of the bridge than reach are burning.
	local BULB, OUT = Color3.fromRGB(255, 214, 150), Color3.fromRGB(70, 66, 58)
	local lamps = {}
	for _, b in f.props.Lamps:GetDescendants() do
		if b.Name == "Bulb" then
			table.insert(lamps, { bulb = b, light = b:FindFirstChildWhichIsA("Light", true), far = (b.Position - f.c - V3(0, 15, -55)).Magnitude })
		end
	end
	local function town(reach)
		for _, l in lamps do
			local on = l.far < reach
			if l.on ~= on then
				l.on = on
				f:borrow(l.bulb, "Material", on and Enum.Material.Neon or Enum.Material.Glass)
				f:borrow(l.bulb, "Color", on and BULB or OUT)
				f:borrow(l.light, "Enabled", on)
			end
		end
	end

	-- The car drives south, towards the town.
	local STOP = -66
	local function car(z, power)
		f:place("Car", V3(-0.6, 0.8, z), deg(0, 180, 0))
		f:glow("Car", power)
	end
	local function beams(power, shaft)
		return { at = function()
			return f:spot("Car", "Flame")
		end, color = "car", power = power, range = 60, angle = 64, shaft = shaft }, { at = function()
			return f:spot("Car", "Flame2")
		end, color = "car", power = power, range = 60, angle = 64, shaft = shaft }
	end

	-- Its eyes: 0 is shut.
	local skin = {}
	for _, d in f.cast.It.model:GetDescendants() do
		if d:IsA("SurfaceAppearance") and d.EmissiveStrength > 1 then
			skin[d] = d.EmissiveStrength
		end
	end
	local function eyes(k, shine)
		for d, full in skin do
			d.EmissiveStrength = full * k
		end
		f:shine("It", shine or k)
	end
	local SOUTH, NORTH = V3(0, 34.8, -41), V3(0, 34.8, -83) -- the tops of the towers
	local MAN = V3(-0.1, 0.8, -55)
	local cracks = { 0.7, 1.05, 1.4, 1.65, 1.85 }
	local chain = {}
	for _, d in f.props.Bridge:GetDescendants() do
		local p = d:IsA("BasePart") and d.Name == "Chain" and d.Position - f.c
		if p and p.X > 0 and math.abs(p.Z + 62) < 4 then
			table.insert(chain, d)
		end
	end
	-- the hour when the moon stands behind the tower
	local MOON = { clock = 23.70, lat = 62, moonSize = 26, cover = 0.35, density = 0.3, haze = 2.4 }

	return {
		{ -- 1. headlights on the bridge. Who looks up?
			long = 2.8, eye = { V3(4.2, 3.2, 4), V3(3.6, 3.5, 1) }, at = V3(0, 13, -62), fov = 56, move = "flat", hand = 0.15,
			dark = { 0.9 }, say = "Everybody saw the <red>red eyes</red>", sayAt = 0.9,
			lights = { beams(3.2, { 34, 1.2, 11, 0.3 }) },
			mist = { V3(0, 8, -55), V3(50, 14, 60), 40 },
			act = function(t)
				town(1e9)
				car(-93 + 9 * t, 1)
				f:put("It", NORTH, V3(0, 0, 0))
				f:pose("It", "Perch")
				eyes(0)
			end,
			cues = { { 1.9, "MetalGroan", 0.4, { speed = 0.75 } } },
			loops = { Engine = { 0.1, 0.35 }, River = 0.3, Wind = 0.4, Dread = 0.3 },
		},
		{ -- 2. it hangs from this
			long = 2.3, eye = { V3(5.2, 8.7, -60.6), V3(5.6, 8.4, -61) }, at = V3(8.6, 7.8, -61.9), fov = { 38, 32 }, move = "flat", hand = 0.25,
			say = "Nobody checked the <red>bridge</red>",
			focus = { 3.1, 1.2, 0.8, 0.2 },
			lights = {
				{ at = { V3(2.5, 9.5, -70), V3(2.5, 9.5, -54) }, look = V3(8.6, 8, -62), color = "car", power = function(t)
					return 0.12 + 1.15 * math.exp(-((t - 1.15) / 0.7) ^ 2)
				end, range = 40, angle = 60 },
				{ at = V3(5, 11, -64.5), look = V3(8.6, 8, -62), color = "moon", power = 0.22, range = 20, angle = 70, shadow = false },
			},
			act = function(t)
				town(1e9)
				for _, d in chain do
					f:borrow(d, "Transparency", 1)
				end
				local j = 0.003 + 0.012 * ramp(t, 0.3, 2)
				f:place("Joint", V3(8.6, 8.1, -62) + V3(math.noise(t * 23, 1), math.noise(t * 27, 5), math.noise(t * 25, 9)) * j, deg(0, 90, 0))
				for i, at in cracks do
					f.cast.Joint.model["Crack" .. i].Transparency = t < at and 1 or 0
				end
			end,
			cues = {
				{ 0.1, "MetalGroan", 0.9 }, { 0.7, "IceCrack", 0.6, { speed = 0.8 } }, { 1.4, "IceCrack", 0.8, { speed = 0.7 } }, { 1.85, "Clank", 0.8, { speed = 0.6 } },
				{ 0.7, function() f:puff("Joint", "Dust", 5) end }, { 1.4, function() f:puff("Joint", "Dust", 9) end }, { 1.85, function() f:puff("Joint", "Dust", 16) end },
			},
			loops = { Engine = { 0.45, 0.2 }, Wind = 0.3, Dread = 0.35 },
		},
		{ -- 3. he has stopped in the middle of it
			long = 2.4, eye = { V3(-3.4, 2.1, -43.4), V3(-3, 2, -44.6) }, at = V3(0.1, 4.6, -56), fov = { 42, 38 }, hand = 0.25,
			lights = { beams(1.7, { 24, 1, 8, 0.16 }) },
			mist = { V3(0, 3, -54), V3(18, 4, 14), 7 },
			act = function(t)
				town(0)
				car(STOP, 1)
				f:walk("Driver", V3(1, 0.8, -58.4), MAN, t, 2.6, { step = { "StepWood", 0.6, 50 } })
				f:look("Driver", t > 1.15 and V3(0, 40, -41) or V3(0, 5, -20))
			end,
			cues = { { 1.2, "Flap", 0.5, { speed = 0.6 } } },
			loops = { Engine = 0.3, Wind = 0.4, Dread = 0.4 },
		},
		{ -- 4. the dark comes up the road
			long = 1.6, eye = { V3(5.4, 5.8, -63.4), V3(5.1, 5.8, -62.6) }, at = V3(-1, 7.6, -20), fov = 44, move = "flat", hand = 0.25, bed = { 0.8, 0.2 },
			say = "Then the lights went <red>out</red>", sayAt = 0.1,
			lights = { beams(1.6) },
			mist = { V3(0, 8, -20), V3(40, 10, 40), 30 },
			act = function(t)
				town(t < 0.3 and 1e9 or t < 0.6 and 100 or t < 0.9 and 80 or t < 1.2 and 40 or 0)
				car(STOP, 1)
				f:put("Driver", MAN, V3(0, 1, 0))
				f:look("Driver", V3(0, 8, 0))
			end,
			cues = { { 0.3, "Breaker", 0.35 }, { 0.6, "Breaker", 0.5 }, { 0.9, "Breaker", 0.7 }, { 1.2, "Breaker", 1 } },
			loops = { Engine = 0.3, Dread = 0.45 },
		},
		{ -- 5. and takes his headlights too
			long = 1.8, eye = { V3(-5.4, 2.2, -50.6), V3(-5, 2.3, -51.4) }, at = V3(0, 3.6, -60), fov = { 44, 40 }, hand = 0.3, bed = 0,
			lights = {
				{ at = V3(12, 26, -48), look = V3(0, 3, -56), color = "moon", power = 0.9, range = 60, angle = 50 },
				beams(function(t)
					return t < 0.35 and 2.4 or t < 0.48 and 0.5 or t < 0.95 and 2 or math.max(0, 1 - (t - 0.95) / 0.22) * 1.2
				end, { 20, 1, 8, 0.3 }),
			},
			act = function(t)
				town(0)
				car(STOP, t < 0.35 and 1 or t < 0.48 and 0.25 or t < 0.95 and 0.9 or math.max(0, 1 - (t - 0.95) / 0.3) * 0.6)
				f:put("Driver", MAN, t < 0.4 and V3(0, 1, 0) or V3(0, 1, -66))
				f:pose("Driver", t > 1 and "Fear" or nil)
			end,
			cues = { { 0.36, "BulbBuzz", 0.6 }, { 0.95, "Switch", 0.8 }, { 1.25, "BreathIn", 0.7 } },
			loops = { Heartbeat = { 0, 0.8 } },
		},
		{ -- 6. up there
			long = 2, eye = { V3(1.6, 4.4, -67), V3(1.4, 4.4, -66) }, at = V3(0, 38, -41), fov = { 34, 28 }, move = "out", hand = 0.3, bed = 0,
			act = function(t)
				town(0)
				f:put("It", SOUTH, V3(1.5, 0, -67))
				f:pose("It", "Perch")
				f:look("It", V3(1.5, 6, -67))
				eyes(ramp(t, 0.95, 1.1))
			end,
			cues = { { 0.95, "LowHit", 0.8 }, { 1.05, "MothmanIdle", 0.8 } },
			loops = { Heartbeat = 0.9 },
		},
		{ -- 7. it opens
			long = 2.2, eye = { V3(-3, 4, -70), V3(-2.6, 4, -69.4) }, at = V3(0, 41, -41), fov = { 26, 23 }, move = "flat", hand = 0.2, bed = 0, look = MOON,
			act = function(t)
				town(0)
				f:put("It", SOUTH, V3(1.5, 0, -67))
				f:pose("It", t < 0.35 and "Perch" or "Loom")
				f:look("It", V3(1.5, 6, -67))
				eyes(1)
			end,
			cues = { { 0.4, "Flap", 1, { speed = 0.55 } }, { 1.1, "MothmanIdle", 1 }, { 0.3, "Riser", 0.6 } },
			loops = { Heartbeat = 0.9 },
		},
		{ -- 8. he runs, and it lets go
			long = 1.8, eye = { V3(-2.6, 3.4, -8), V3(-2.4, 3.4, -9) }, at = V3(0.4, 8, -40), fov = { 44, 40 }, move = "flat", hand = 0.7, bed = 0,
			lights = { { at = V3(9, 40, -78), look = V3(0, 4, -28), color = "moon", power = 1.5, range = 110, angle = 44, shaft = { 80, 4, 30, 0.12 } } },
			mist = { V3(0, 5, -34), V3(24, 8, 34), 34 },
			act = function(t)
				town(0)
				car(STOP, 0)
				f:walk("Driver", V3(1.6, 0.8, -46), V3(0.4, 1, -10), t, 17, { step = { "StepWood", 0.8, 70 } })
				local fall = math.clamp((t - 0.3) / 0.75, 0, 1)
				local on = math.max(0, t - 1.12)
				f:put("It", V3(0, 0.8, -41 + 26 * on * on), V3(0.4, 0, 0), { lift = 34 * (1 - fall * fall) + 1.6 * ramp(t, 1.15, 1.6) })
				f:mark("It", "Gliding", t > 0.3)
				f:look("It", V3(0, 5, 0))
				eyes(1)
			end,
			cues = { { 0.32, "Flap", 1 }, { 1.05, "LowHit", 0.9 }, { 1.05, "Slam", 0.7, { take = 1 } }, { 1.05, function() f:jolt(0.7) end }, { 1.3, "Flap", 1, { speed = 0.9 } } },
			loops = { Heartbeat = 1 },
		},
		{ -- 9
			long = 0.9, eye = V3(0.4, 5.2, -13), at = { V3(0, 6.4, -34), V3(0, 12, -34) }, fov = { 56, 74 }, move = "in", hand = 0.6, bed = 0,
			lights = { { at = V3(1.6, 2.4, -14), look = V3(0, 7, -28), color = "cold", power = { 3, 9 }, range = 40, angle = 100 } },
			act = function(t)
				town(0)
				local k = math.clamp(t / 0.88, 0, 1)
				f:put("It", V3(0, 1, -36):Lerp(V3(0.3, 1, -17.4), k ^ 1.5), V3(0.4, 0, -13), { lift = 1.4 * (1 - k) - 1.2 * k })
				f:pose("It", "Lunge")
				f:look("It", V3(0.4, 7, -13))
				eyes(1)
			end,
			cues = { { 0.88, "BigHit", 1 }, { 0.05, "MothmanAttack", 1.2 }, { 0.1, "Screech", 0.8 }, { 0.1, function() f:jolt(1.3) end } },
		},
	}
end
