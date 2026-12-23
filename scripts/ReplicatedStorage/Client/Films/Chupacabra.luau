-- Mexico, 1940. A rancher goes to see why his goats have stopped calling.
local V3 = Vector3.new
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	f:person("Rancher", "Rancher")
	f:beast("It", "Chupacabra")
	f:prop("Lantern")
	f:goat("Dead", "Grey")
	f:goat("Prey", "Brown")
	f:mark("Dead", "Side", -1) -- which way they fell
	f:mark("Prey", "Side", 1)
	local herd = { "G1", "G2", "G3", "G4", "G5" }
	for i, name in herd do
		f:goat(name, i % 2 == 0 and "Brown" or "Grey", 0.9 + 0.07 * i)
	end
	local rotor = f.props.Rotor
	local hub = f:was(rotor, "Pivot")

	-- the corral: where it feeds, where he stops, and where the goats have gone to stand
	local LAIR = V3(-101, 2, 69)
	local HERE = V3(-91.4, 2, 63.8)
	local FOLD = { V3(-80, 2, 52), V3(-77.5, 2, 56.5), V3(-83.5, 2, 49), V3(-75.5, 2, 50.5), V3(-79, 2, 47) }
	local STARE = LAIR + V3(0, 3, 0)
	local BACK = LAIR + V3(-3.2, 0, -2.4) -- where it is facing while it eats: nearly away from him
	local function goats(shine)
		for i, name in herd do
			f:put(name, FOLD[i], LAIR)
			f:look(name, STARE)
			f:shine(name, shine or 0)
		end
	end
	local function lantern(high)
		f:pose("Rancher", high and "LanternHigh" or "Lantern")
		f:hold("Lantern", "Rancher", { hang = true })
	end
	local LAMP = { at = "Lantern", color = "flame", power = 2.6, range = 30, flicker = "flame" }

	return {
		{ -- 1. the windmill has no water to lift
			long = 2.8, eye = { V3(118, 3.2, 67), V3(116.6, 3.6, 65.5) }, at = V3(95, 31, 46), fov = { 60, 56 }, move = "flat", hand = 0.15,
			dark = { 1.1 }, say = "No rain for <red>200 days</red>", sayAt = 0.9,
			act = function(t)
				f:borrow(rotor, "Pivot", hub * CFrame.Angles(0, 0, t * 0.5))
			end,
			cues = { { 0.5, "GateSqueal", 0.5, { speed = 0.7 } }, { 2, "MetalGroan", 0.35, { speed = 0.8 } } },
			loops = { Windmill = 0.35, Dread = 0.35 },
		},
		{ -- 2. he comes out with a lantern, a shadow in his own doorway
			long = 2.6, eye = { V3(25.6, 3.4, 65), V3(25.2, 3.6, 67) }, at = V3(29.2, 5.9, 92), fov = { 38, 36 }, hand = 0.25,
			say = "Every night, <red>another goat</red>",
			lights = {
				{ at = V3(30.6, 7.6, 103), look = V3(29, 1.5, 78), angle = 74, color = "lamp", power = 6, range = 46 },
				{ at = "Lantern", color = "flame", power = 1.5, range = 24, flicker = "flame" },
			},
			mist = { V3(28, 4, 80), V3(24, 5, 16), 26 },
			act = function(t)
				f:walk("Rancher", V3(30.6, 2.5, 96), V3(26.4, 2, 74), t, 5.4, { step = { "StepWood", 0.5, 60 } })
				lantern()
			end,
			loops = { Dread = 0.35 },
		},
		{ -- 3. from outside the fence, beside him all the way. Who is looking?
			long = 2.6, hand = 0.35,
			cam = function(t)
				local x = -61.5 - 6.4 * t
				return CFrame.lookAt(f.c + V3(x, 3.62, 87.4), f.c + V3(x - 1.4, 4.3, 62)), 33
			end,
			focus = { 25, 9, 0.35, 0.8 },
			lights = { { at = "Lantern", color = "flame", power = 2.4, range = 34, flicker = "flame" } },
			mist = { V3(-74, 4, 70), V3(44, 5, 22), 44 },
			act = function(t)
				f:walk("Rancher", V3(-62, 2, 62), V3(-92, 2, 62), t, 6.4, { step = { "StepDirt", 0.55, 60 } })
				lantern()
				goats()
			end,
			cues = { { 0.2, "Goat", 0.5, { at = V3(-80, 4, 52), range = 120 } }, { 1.1, "Goat", 0.55, { at = V3(-78, 4, 55), range = 120, speed = 1.1 } }, { 2, "Goat", 0.4, { at = V3(-83, 4, 49), range = 120, speed = 0.92 } } },
			loops = { Dread = 0.4 },
		},
		{ -- 4. eyes in the dark, and then the lantern shows whose they are
			long = 2.8, eye = { V3(-89.2, 4.2, 59), V3(-87.8, 4.1, 57.8) }, at = V3(-79.4, 3.9, 51.4), fov = { 46, 42 }, move = "flat", hand = 0.2,
			say = "Then they went <red>quiet</red>", sayAt = 0.8, bed = { 0.5, 0 },
			lights = { { at = V3(-90, 7.5, 64), color = "flame", power = function(t)
				return 1.5 * ramp(t, 0.8, 2.2)
			end, range = 32, flicker = "flame" } },
			act = function(t)
				goats(ramp(t, 0, 0.35) * (1 - 0.55 * ramp(t, 1.4, 2.4)))
			end,
			loops = { Dread = 0.5 },
		},
		{ -- 5. one of them did not get away
			long = 2.4, eye = { V3(-99, 2.8, 62.5), V3(-98.6, 2.7, 62.8) }, at = { V3(-92.6, 3.3, 63.6), V3(-93.2, 2.55, 64.2) }, fov = { 40, 37 }, hand = 0.2, bed = 0,
			focus = { function(t) -- from the man to what he is about to see
				return 9 - 6 * ramp(t, 1.2, 1.6)
			end, 2.2, 0.32, 0.5 },
			lights = { LAMP, { at = V3(-100.4, 4.6, 60.8), color = "moon", power = 0.5, range = 9, shadow = false } },
			act = function(t)
				f:put("Dead", V3(-94.9, 2, 65.6), V3(-97.6, 2, 60.6))
				f:mark("Dead", "Dead", "lying")
				f:walk("Rancher", V3(-84.5, 2, 61.8), HERE, t, 4.2, { step = { "StepDirt", 0.7, 50 } })
				lantern()
			end,
			cues = { { 1.2, "Flesh", 0.5, { speed = 0.8 } } },
		},
		{ -- 6. the light reaches further
			long = 2.8, eye = { V3(-85.4, 6.5, 64.2), V3(-86.4, 6.4, 64.3) }, at = V3(-99.6, 4.4, 67), fov = { 40, 35 }, hand = 0.35, bed = 0,
			lights = { { at = "Lantern", color = "flame", power = { 1.6, 3.2 }, range = 32, flicker = "flame" } },
			act = function(t)
				f:put("Rancher", HERE, LAIR)
				lantern(t > 0.4)
				f:look("Rancher", LAIR)
				f:put("It", LAIR, BACK)
				f:pose("It", "Feed")
				f:put("Prey", LAIR + (BACK - LAIR).Unit * 2.6, LAIR + V3(4, 0, -6))
				f:mark("Prey", "Dead", "lying")
			end,
			cues = { { 0.7, "Flesh", 0.6, { speed = 0.7, at = LAIR, range = 90 } }, { 1.7, "Bones", 0.5, { take = 2, speed = 0.8, at = LAIR, range = 90 } } },
		},
		{ -- 7. he knows he should not have come
			long = 1.6, eye = { V3(-94.3, 5.5, 65.6), V3(-94, 5.6, 65.4) }, at = V3(-91.4, 6.75, 63.8), fov = 38, hand = 0.3, bed = 0,
			lights = { { at = "Lantern", color = "flame", power = 1.8, range = 26, flicker = "flame" } },
			act = function(t)
				f:put("Rancher", HERE, LAIR)
				f:pose("Rancher", "Fear")
				f:hold("Lantern", "Rancher", { hang = true })
				f:look("Rancher", LAIR + V3(0, 2, 0))
			end,
			cues = { { 0.15, "BreathIn", 0.7, { take = 2 } }, { 1.15, "Twig", 1 } },
		},
		{ -- 8. it has stopped eating
			long = 2.2, eye = { V3(-94.6, 3.9, 65.2), V3(-95.1, 3.8, 65.5) }, at = V3(-101.2, 4, 68.2), fov = { 44, 36 }, move = "flat", hand = 0.15, bed = 0,
			lights = { { at = V3(-92.4, 6.4, 65.6), color = "flame", power = 2.4, range = 30, flicker = "flame" } },
			act = function(t)
				local turn = ramp(t, 1.05, 1.3)
				local dir = (CFrame.Angles(0, math.rad(-62 * turn), 0) * (BACK - LAIR)).Unit
				f:put("It", LAIR, LAIR + dir * 4)
				f:put("Prey", LAIR + (BACK - LAIR).Unit * 2.6, LAIR + V3(4, 0, -6))
				f:mark("Prey", "Dead", "lying")
				f:pose("It", t < 0.4 and "Feed" or "Loom")
				if t < 1.02 then
					f:look("It", LAIR + (BACK - LAIR).Unit * 9 + V3(0, t < 0.4 and -2 or 6, 0))
				else
					f:look("It", V3(-94.6, 9, 65.2))
				end
				f:shine("It", ramp(t, 1.15, 1.3))
			end,
			cues = { { 1.05, "ChupacabraIdle", 0.9, { take = 3 } } },
		},
		{ -- 9. the lantern falls
			long = 1.6, eye = V3(-89.6, 2.35, 61.6), at = V3(-95, 3.3, 64.3), fov = 50, hand = 0.35, bed = 0,
			lights = { { at = "Lantern", color = "flame", power = function(t)
				return t < 0.42 and 2.2 or math.max(0, 1 - (t - 0.42) / 0.62) * 2 * (0.75 + 0.45 * math.noise(t * 9, 4))
			end, range = 24 } },
			act = function(t)
				local fall = math.clamp((t + 0.05) / 0.45, 0, 1)
				local roll = math.clamp((t - 0.4) / 0.5, 0, 1)
				roll = 1 - (1 - roll) * (1 - roll)
				-- it lands on its side and rolls a little way towards us
				f:place("Lantern", V3(-92.7, 5.4 - 2.95 * fall * fall, 62.7) + V3(0.9, 0, -0.45) * roll, deg(0, 27, 0) * deg(88 * fall, 0, 0) * deg(0, 150 * roll, 0))
				f:put("Rancher", V3(-93.5, 2, 64.1) + V3(0.63, 0, -0.38) * roll, LAIR)
				f:pose("Rancher", "Fear")
				-- the light goes, the eyes stay, and then they go as well
				f:put("It", V3(-101.4, 2, 64.8), V3(-90, 2, 61.7))
				f:pose("It", "Loom")
				f:look("It", V3(-89.6, 7, 61.6))
				f:shine("It", t < 1.4 and 0.3 + 0.7 * ramp(t, 0.6, 0.95) or 0)
			end,
			cues = { { 0.42, "Clank", 0.7, { speed = 1.5 } }, { 0.44, "Slam", 0.4, { take = 1, speed = 1.8 } }, { 0.95, "FireOut", 0.7 }, { 1.42, "StepClaw", 1, { speed = 0.95 } } },
		},
		{ -- 10
			long = 0.8, eye = V3(-90.8, 4.4, 63.6), at = V3(-101, 4.4, 66.4), fov = { 58, 72 }, move = "in", hand = 0.6, bed = 0,
			lights = { { at = V3(-90, 6.4, 61.6), color = "torch", power = 3.4, range = 30, look = V3(-96, 3.6, 66), angle = 90 } },
			act = function(t)
				local k = math.clamp(t / 0.8, 0, 1)
				f:put("It", V3(-101, 2, 66.4):Lerp(V3(-93, 2, 64.2), k * k), V3(-90.8, 2, 63.6), { lift = 1.5 * math.sin(k * 2) })
				f:pose("It", "Lunge")
				f:look("It", V3(-90.8, 12, 63.6))
				f:shine("It", 1)
			end,
			cues = { { 0.78, "BigHit", 1 }, { 0.12, "ChupacabraAttack", 1.2 }, { 0.12, "Screech", 0.6 }, { 0.1, function()
				f:jolt(1.4)
			end } },
		},
	}
end
