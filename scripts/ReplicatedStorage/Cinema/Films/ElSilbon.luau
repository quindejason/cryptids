--[[ Venezuela, June 1974. The players are the band at the last dance before the water. Then somebody whistles.
     Nobody ever sees him: a shadow on a wall, and a window that goes dark.
     22 seconds. Config.Cryptids.ElSilbon.Film = 22
     Sounds it asks for: SilbonLoud, SilbonSoft (our seven notes), Joropo (the band), Bones. ]]
local Cinema = script.Parent.Parent
local People = require(Cinema.People)
local Card = require(Cinema.Card)
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad = math.sin, math.cos, math.rad
local function deg(x, y, z)
	return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0))
end

return function(f, Film)
	local ramp = Film.ramp
	local mix, add, breath = People.mix, People.add, People.breath
	local Stand, Sit = People.Poses.Stand, People.Poses.Sit

	-- who is here
	People.castAll(f, { Midwife = "Midwife", Man1 = "Baker", Woman1 = "Dancer", Man2 = "Hand", Woman2 = "Sister", Widow = "Widow" })
	local players = People.players(f, 10)
	for _, id in { "Candle", "Bone", "Cuatro", "HatShadow", "Door" } do
		People.prop(f, id)
	end
	People.prop(f, "Maraca1", "Maraca")
	People.prop(f, "Maraca2", "Maraca")
	local card = Card.new(f.folder, { { "Find", "the bones he left at the doors" }, { "Lay", "them in the chapel, lowest note first" }, { "Bury", "them under the lone tree" } })

	-- the coloured bulbs of the map, which can fail
	local bulbs = {}
	for _, d in f.map:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Bulb" and d.Position.Y - f.c.Y < 40 then
			table.insert(bulbs, { part = d, color = d.Color, light = d:FindFirstChildOfClass("PointLight"), n = #bulbs })
		end
	end
	local function burn(power) -- a number, or function(n) for each bulb
		for _, b in bulbs do
			local p = type(power) == "function" and power(b.n) or power
			f:borrow(b.part, "Color", Color3.new(b.color.R * p, b.color.G * p, b.color.B * p))
			if b.light then
				f:borrow(b.light, "Brightness", f:was(b.light, "Brightness") * p)
			end
		end
	end

	------------------------------------------------ the band and the dancers
	local STAGE = CF(36, 1.35, 2) * deg(0, 90)
	local BEAT = 2.4 -- how many times a second they stamp
	local NORTH = V3(14, 8, -150)
	local function on(x, y, z)
		return (STAGE * CF(x, y, z)).Position
	end
	local SEATS = { { -2, 0, "cuatro" }, { -6.5, 1, "harp" }, { 2.4, 1, "maracas" }, { 6.8, 0 } }
	-- play = 1 while there is music; heard = 0..1, how far they have turned towards the whistle
	local function band(t, play, heard)
		for i, seat in SEATS do
			local who = players[i]
			if who then
				local at, toward = on(seat[1], 0, seat[2]), on(seat[1] * 0.7, 0, -20)
				local p = t * BEAT * math.pi * 2
				local pose = add(Sit, breath(t, i))
				if seat[3] == "harp" then -- on the right shoulder: one hand high, one low, plucking against each other
					pose = add(pose, { RightShoulder = { 30 + 5 * sin(p) * play, 0, 24 }, LeftShoulder = { 34 - 6 * sin(p * 0.5) * play, 0, 26 }, RightElbow = { 30 + 9 * cos(p) * play }, LeftElbow = { 26 }, Neck = { -4, -12 } })
				elseif seat[3] == "cuatro" then
					pose = add(pose, { RightShoulder = { -16, 0, 6 }, RightElbow = { 34 }, RightWrist = { 0, 0, 24 * sin(p * 2) * play }, LeftShoulder = { -4, 0, -16 }, LeftElbow = { 40 + 5 * sin(p / 2) * play }, Neck = { -10, -16 + 4 * sin(p / 2) * play } })
				elseif seat[3] == "maracas" then
					pose = add(pose, { RightShoulder = { 22 + 13 * sin(p) * play, 0, 2 }, LeftShoulder = { 22 - 13 * sin(p) * play, 0, -2 }, RightElbow = { 52 }, LeftElbow = { 52 }, Neck = { 4 * sin(p / 2) * play } })
				else -- claps along
					local c = math.max(0, sin(p)) * play
					pose = add(pose, { RightShoulder = { 34, 0, -16 + 13 * c }, LeftShoulder = { 34, 0, 16 - 13 * c }, RightElbow = { 40 }, LeftElbow = { 40 }, Neck = { 6 * sin(p / 2) * play } })
				end
				pose = add(pose, { Waist = { 2 * sin(p) * play, 0, 3 * sin(p / 2) * play } })
				if heard > 0 then
					pose = add(pose, mix({}, People.look(at, toward, NORTH, 80), heard))
				end
				People.stand(f, who, at, toward, pose, { seat = 2.05 })
				if seat[3] == "cuatro" then
					local m = f.cast[who].model
					local body = m.UpperTorso.CFrame
					f:place("Cuatro", (body * CF(0.12, -0.72, -1.02)).Position - f.c, body.Rotation * deg(0, 180, 0) * deg(8, 0, 20))
				elseif seat[3] == "maracas" then
					f:hold("Maraca1", who, { hand = "Right", turn = deg(-100) })
					f:hold("Maraca2", who, { hand = "Left", turn = deg(-100) })
				end
			end
		end
	end

	local COUPLES = { { V3(1, 1.35, 6), "Man1", "Woman1" }, { V3(13, 1.35, -4), "Man2", "Woman2" } }
	for i = 5, #players, 2 do -- whoever is not in the band dances
		table.insert(COUPLES, { V3(({ 14, 0, 7 })[(i - 3) / 2] or 7, 1.35, ({ 8.5, -5.5, -8 })[(i - 3) / 2] or 10), players[i], players[i + 1] })
	end
	local function dance(t, play, heard)
		for i, c in COUPLES do
			local spin = (t * 84 + i * 100) * play + i * 100 * (1 - play)
			for side = 1, 2 do
				local who = c[side + 1]
				if who then
					local dir = (deg(0, spin + (side == 2 and 180 or 0)) * CF(0, 0, 1.45)).Position
					local at, toward = c[1] + dir, c[1] - dir * 3
					local n = t * BEAT * 2 + side + i * 0.5
					-- they hold each other by one hand; the other is on the hip or at the skirt
					local up = { RightShoulder = { 58, 0, 6 }, RightElbow = { 34 }, LeftShoulder = side == 1 and { -14, 0, -34 } or { 22, 0, -42 }, LeftElbow = { side == 1 and 78 or 30 }, Neck = { 4, 0, 5 * sin(n) } }
					local pose = mix(add(Stand, breath(t, i + side)), add(People.step(n, 0.95), up), play)
					if heard > 0 then -- all of them, the same way
						toward = at + (toward - at).Unit:Lerp((NORTH - at).Unit, heard) * 10
						pose = add(pose, { Neck = { 6 * heard } })
					end
					People.stand(f, who, at, toward, pose)
				end
			end
		end
	end

	------------------------------------------------ the midwife's house
	local floor = f.map:FindFirstChild("House4", true).Floor.CFrame
	local home = floor * CF(0, 1.5, 0)
	local function inside(x, y, z)
		return (home * CF(x, y, z)).Position - f.c
	end
	local HER, FRONT = inside(-10, 0, -2.5), inside(-3, 0, 0.6)
	local WINDOW = inside(-15.6, 10.2, 0.4) -- the gap between two houses, where the moon gets in
	local function midwife(t, pose, o)
		People.stand(f, "Midwife", HER, FRONT, add(add(Stand, breath(t, 1, 0.8)), pose), o)
		f:hold("Candle", "Midwife", { hand = "Right", turn = CFrame.identity })
		f.cast.Candle.held = nil
		f.cast.Candle.model.Glow.Transparency = 0
		local hand = f.cast.Midwife.model.RightHand
		f:place("Candle", (hand.CFrame * CF(0, -hand.Size.Y * 0.3, -0.42)).Position + V3(0, 0.1, 0) - f.c)
	end
	local dim = false -- the candle is about to go out
	local FILL = { at = inside(-5, 7.5, 3), color = "lamp", power = function(t, k)
		return dim and 0.22 - 0.17 * ramp(t, 1.42, 1.6) or 0.22
	end, range = 14, shadow = false } -- so that nothing is only black
	local HOLDS = { RightShoulder = { 26, 0, 4 }, RightElbow = { 62 }, LeftShoulder = { 30, 0, 14 }, LeftElbow = { 74 } }

	local STEP = (f.map.Props.Doorstep4.CFrame * CF(0, 0.12, 0)).Position - f.c
	local GRAVE = f.map.Props.Grave.Position - f.c

	return {
		{ -- 1. where: lights in the middle of the black plain
			long = 2.6, eye = { V3(-66, 5.4, -40), V3(-59, 5.4, -36) }, at = V3(6, 9.4, 4), fov = { 38, 36 }, move = "flat", hand = 0.1,
			dark = { 1.1 }, say = "The plains of Venezuela, <red>1974</red>", sayAt = 0.9,
			act = function(t)
				card(0)
				burn(1)
				band(t, 1, 0)
				dance(t, 1, 0)
			end,
			loops = { Joropo = 0.35 },
		},
		{ -- 2. shoes on wet tiles
			long = 1.5, eye = { V3(-6.5, 2.1, 12.5), V3(-5.6, 2.1, 11.6) }, at = V3(3, 2.6, 4.6), fov = 32, move = "flat", hand = 0.3,
			focus = { 9, 4, 0.5, 0.3 },
			lights = { { at = V3(-3, 9, 2), look = V3(1, 1.4, 6), angle = 70, color = "lamp", power = 1.6, range = 22 } },
			act = function(t)
				burn(1)
				dance(t + 2.6, 1, 0)
				band(t, 1, 0)
			end,
			loops = { Joropo = 0.6 },
		},
		{ -- 3. who you are
			long = 2.1, eye = { V3(24.5, 5.3, 6.5), V3(24.5, 5.1, 0) }, at = { V3(37, 4.9, 4.6), V3(37, 4.9, 0.6) }, fov = 40, move = "flat", hand = 0.25,
			say = "Tonight <red>you</red> are the band", sayAt = 0.25,
			lights = { { at = V3(26, 13, 2), look = V3(37, 3, 1.5), angle = 90, color = "lamp", power = 1.25, range = 32 } },
			act = function(t)
				burn(1)
				band(t, 1, 0)
			end,
			loops = { Joropo = 0.8 },
		},
		{ -- 4. the music stops
			long = 1.8, eye = { V3(16.5, 6.6, -17.6), V3(16.3, 6.4, -16.8) }, at = V3(11, 3.7, 4), fov = 58, move = "flat", hand = 0.2, bed = { 0.6, 0 },
			lights = { { at = V3(9, 15, 3), color = "lamp", power = function(t)
				return 1.5 - 1.25 * ramp(t, 0.5, 0.62)
			end, range = 40 } },
			act = function(t)
				local stop = ramp(t, 0.5, 0.72)
				burn(1 - 0.72 * ramp(t, 0.5, 0.62))
				band(math.min(t, 0.72), 1 - stop, ramp(t, 0.8, 1.15))
				dance(math.min(t, 0.72), 1 - stop, ramp(t, 0.75, 1.2))
			end,
			cues = { { 0.5, "Breaker", 0.5, { speed = 0.7 } }, { 0.6, "SilbonLoud", 0.8, { at = V3(14, 8, -150), range = 400 } } },
		},
		{ -- 5. the same picture, and nobody in it
			long = 1.7, eye = { V3(24.5, 5.3, 3.4), V3(24.5, 5.1, 0) }, at = { V3(37, 3.7, 2.6), V3(37, 3.7, 0.6) }, fov = 40, move = "flat", hand = 0.1, bed = 0.3,
			say = "Then somebody <red>whistled</red>", sayAt = 0.2,
			look = { saturation = -0.4 },
			lights = { { at = V3(20, 14, 12), look = V3(37, 2, 1), angle = 70, color = "moon", power = 1.6, range = 38 } },
			act = function(t)
				burn(0.06)
				-- one of them left in a hurry
				local r = math.exp(-t * 1.6) * sin(t * 9)
				f:place("Maraca1", on(3.6, 0.3, -2.2), deg(90, 30 + 26 * r, 0))
				f:place("Maraca2", on(2.1, 0.3, -1.2), deg(90, -50, 0))
				f:place("Cuatro", on(-2, 0.24, -1.9), deg(-90, 0, 24))
			end,
			cues = { { 0, "Wood", 0.3 } },
		},
		{ -- 6. what he leaves behind, and all that you see of him
			long = 2.2, eye = { STEP + V3(-0.9, 1.5, -5), STEP + V3(-0.8, 1.45, -4.6) }, at = STEP + V3(0.1, 1.12, 0.6), fov = 50, move = "flat", hand = 0.15, bed = 0,
			say = "He leaves <red>a bone</red> at every door", sayAt = 0.25,
			look = { saturation = -0.3 },
			lights = {
				{ at = STEP + V3(10, 13, -24), look = STEP + V3(0, 1.5, 0), angle = 40, color = "cold", power = 5, range = 60 },
				{ at = STEP + V3(0, 0.35, 0.75), color = "flame", power = 0.8, range = 4, flicker = "flame", shadow = false }, -- the light under the door: somebody is at home
			},
			act = function(t)
				burn(0.06)
				f:place("Bone", STEP + V3(0.1, 0.17, -0.1), deg(0, 24, 0))
				f:place("Door", STEP + V3(0, 5.4, 1.7))
				-- between the moon and the door: the shadow comes over the step, over the bone and up the wood
				f.cast.HatShadow.model:ScaleTo(0.43)
				f:place("HatShadow", STEP + V3(2.7, 5.7 + 0.05 * sin(t * 3), -11.5 + 5.3 * ramp(t, 0.35, 1.8)))
			end,
			cues = { { 0.7, "Bones", 0.5, { take = 2, speed = 0.8 } } },
		},
		{ -- 7. loud, and she can breathe again
			long = 2.3, eye = { inside(-3, 5.3, 1.9), inside(-3.3, 5.3, 1.7) }, at = HER + V3(0, 4.3, 0.9), fov = { 40, 38 }, move = "flat", hand = 0.15, bed = 0,
			say = "Loud? He is <red>far away</red>", sayAt = 0.4,
			focus = { 7, 2.5, 0.25, 0.3 },
			lights = {
				{ at = "Candle", color = "flame", power = 1.9, range = 17, flicker = "flame" },
				{ at = WINDOW, color = "cold", power = 0.7, range = 16 },
				FILL,
			},
			act = function(t)
				dim = false
				local out = ramp(t, 1.1, 1.7) -- she lets go of her breath
				midwife(t, add(HOLDS, { Neck = { 8 - 20 * out, 10 * (1 - out) }, Waist = { 3 - 7 * out }, RightShoulder = { 0, 0, 5 * (1 - out) }, LeftShoulder = { 7 * (1 - out), 0, -4 * (1 - out) } }))
			end,
			cues = { { 0.05, "SilbonLoud", 0.9, { at = V3(14, 8, -150), range = 400 } }, { 1.15, "BreathOut", 0.6 } },
		},
		{ -- 8. soft, and she knows better than to turn round
			long = 2.6, eye = { inside(-4.6, 5.2, 0.4), inside(-5.1, 5.2, 0.2) }, at = HER + V3(-0.4, 4.4, 0.8), fov = 38, move = "flat", hand = 0.12, bed = 0,
			say = "Soft? <red>Don't turn around</red>", sayAt = 0.3,
			lights = {
				{ at = "Candle", color = "flame", power = function(t)
					return 1.7 * (1 - ramp(t, 1.42, 1.5))
				end, range = 15, flicker = "flame" },
				{ at = WINDOW, color = "cold", power = { 0.8, 1.5 }, range = 16 },
				{ at = inside(-6.5, 8, 2.5), color = "cold", power = function(t)
					return 0.4 * ramp(t, 1.45, 1.6)
				end, range = 14, shadow = false },
				FILL,
			},
			act = function(t)
				local blow = ramp(t, 1.15, 1.4) * (1 - ramp(t, 1.5, 1.75))
				dim = true
				if t > 1.55 then -- something too tall for the window goes past it
					f.cast.HatShadow.model:ScaleTo(1.25)
					f:place("HatShadow", inside(-16.6, 11.6, 5.6 - 9.5 * (t - 1.55)), deg(0, 90, 0))
				end
				midwife(t * 0.3, add(HOLDS, { Neck = { -2 - 9 * blow, 0 }, Waist = { -2 - 7 * blow }, RightShoulder = { 12 * blow }, RightElbow = { 14 * blow }, LeftShoulder = { 6, 0, 4 } }), { face = { Pucker = blow } })
				local lit = 1 - ramp(t, 1.42, 1.5)
				f.cast.Candle.model.Glow.Transparency = lit > 0.3 and 0 or 1
			end,
			cues = { { 0.1, "SilbonSoft", 0.35 }, { 1.2, "BreathIn", 0.5, { take = 2 } }, { 1.42, "FireOut", 0.4 }, { 1.95, "Bones", 0.4, { take = 1, speed = 0.7 } } },
		},
		{ -- 9. what to do: the chapel, and seven places for them
			long = 1.6, eye = { V3(-112, 6.4, -22), V3(-114, 6.5, -22) }, at = V3(-131, 8.6, -16.5), fov = 52, move = "flat", hand = 0.1, bed = 0.4,
			act = function(t)
				burn(0.06)
				card(ramp(t, 0.1, 0.4) + ramp(t, 0.9, 1.2))
			end,
			cues = { { 0.1, "Bell", 0.3, { speed = 0.6 } } },
		},
		{ -- 10. the grave under the only tree
			long = 1.6, eye = { GRAVE + V3(7, 3, 21), GRAVE + V3(6, 3, 19) }, at = GRAVE + V3(-5, 5.5, 0), fov = 46, move = "flat", hand = 0.15, bed = 0.6,
			lights = { { at = GRAVE + V3(-22, 26, -26), look = GRAVE, angle = 70, color = "moon", power = 5, range = 60 } },
			act = function(t)
				burn(0.06)
				card(2 + ramp(t, 0.1, 0.4))
			end,
		},
		{ -- 11. where you wake up: the plaza, and the dark houses
			long = 2, eye = { V3(6, 6.2, 5), V3(6, 6.1, 6) }, at = V3(-12, 5, 70), fov = { 62, 70 }, move = "flat", hand = 0.35, bed = 1, dark = { 0, 0.25 },
			act = function(t)
				burn(function(n) -- the last bulbs give up one after another
					return (n * 7 % 11) / 11 > t / 1.5 and 1 or 0.05
				end)
				card(3)
			end,
			cues = { { 1, "SilbonLoud", 0.6, { at = V3(14, 8, -150), range = 400 } } },
		},
	}
end
