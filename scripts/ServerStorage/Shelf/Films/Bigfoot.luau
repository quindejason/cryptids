-- Northern California, 1958. A logging crew finds tracks in front of the cookhouse, and laughs.
local GuiService = game:GetService("GuiService")
local V3, CF = Vector3.new, CFrame.new
local UP = V3(0, 1, 0)

return function(f, Film)
	local ramp = Film.ramp
	local still = GuiService.ReducedMotionEnabled
	f:person("Logger", "Logger")
	f:person("Mate", "Mate")
	f:person("Third", "Driver")
	f:beast("It", "Bigfoot")
	f:prop("Flashlight")
	local water = f:prop("MudPrint"):FindFirstChild("Water", true)
	if water then -- it would show the bright sky
		water.Color, water.Reflectance = Color3.fromRGB(8, 9, 11), 0.05
	end

	-- the thing with that name nearest to a place
	local function near(name, at)
		local best, far = nil, 8
		for _, d in f.map.Scenery:GetChildren() do
			if d.Name == name and d:IsA("Model") then
				local r = (d:GetBoundingBox().Position - f.c - at).Magnitude
				if r < far then
					best, far = d, r
				end
			end
		end
		return best
	end
	local pane, clear
	local furnished = false
	-- once, when the first picture needs it: by then the whole map has arrived
	local function furnish()
		if furnished then
			return
		end
		furnished = true
		-- supper: the table comes down to where a man can eat at it
		local lamp, board = near("Lantern", V3(29, 8.8, -50)), near("Table", V3(29, 5.4, -50))
		if lamp and board then
			local cf, size = lamp:GetBoundingBox()
			local down = V3(0, math.min(0, 4.5 - (cf.Y - size.Y / 2 - f.c.Y)), 0)
			for _, d in f.map.Scenery:GetChildren() do -- its flame is a part of its own
				if d.Name == "Lantern" and d:IsA("BasePart") and (d.Position - cf.Position).Magnitude < 1.5 then
					f:borrow(d, "Pivot", d:GetPivot() + down)
				end
			end
			f:borrow(lamp, "Pivot", lamp:GetPivot() + down)
			f:borrow(board, "Pivot", board:GetPivot() + down)
		end
		for _, x in { 23, 35 } do -- two empty chairs that stand in the way
			local chair = near("Chair", V3(x, 4.4, -44.8))
			if chair then
				f:borrow(chair, "Pivot", chair:GetPivot() - V3(0, 9, 0))
			end
		end
		-- the window at the front: glass from close by, a light from far away
		local house = f.map.Scenery:FindFirstChild("Cookhouse")
		for _, d in house and house:GetDescendants() or {} do
			if d:IsA("BasePart") and d.Material == Enum.Material.Glass and (d.Position - f.c - V3(26, 7.8, -37.5)).Magnitude < 3 then
				pane, clear = d, { Material = d.Material, Color = d.Color, Transparency = d.Transparency }
			end
		end
	end
	local function window(warm)
		furnish()
		if pane then
			f:borrow(pane, "Material", warm and Enum.Material.Neon or clear.Material)
			f:borrow(pane, "Color", warm and Color3.fromRGB(222, 122, 50) or clear.Color)
			f:borrow(pane, "Transparency", warm and 0.2 or math.max(0.75, clear.Transparency))
		end
	end

	local PRINT = V3(47, 2.4, -24) -- in front of the cookhouse, and its toes point at the door
	local TOES = V3(-9, 0, -14).Unit
	local WOODS = V3(39, 4, -79) -- between the two big trunks behind the cookhouse
	local MAN = V3(50, 3, -63.5) -- where he stops and does not go on
	local IT = V3(52.8, 2.4, -59.6) -- and what comes to stand behind him
	local EYES = V3(49, 8.3, -64)

	local function crew()
		window(false)
		f:put("Logger", V3(23.2, 2.3, -55), V3(27, 2.3, -44))
		f:put("Mate", V3(31, 2.3, -45), V3(29.5, 2.3, -56))
		f:put("Third", V3(27, 2.3, -45), V3(26, 2.3, -56))
		for _, who in { "Logger", "Mate", "Third" } do
			f:pose(who, "Sit")
		end
	end
	-- the way his light goes, in degrees to the left of straight ahead: past it, on along the wall, and back
	local function left(t)
		return 4 + 28 * ramp(t, 0.1, 0.8) + 50 * ramp(t, 0.72, 1.3) - 48.5 * ramp(t, 1.6, 1.88)
	end
	local function ahead(t, down)
		return CFrame.Angles(0, math.rad(left(t)), 0) * V3(0, down or 0, -1)
	end
	local SUPPER = { at = V3(29, 7.6, -50), color = "lamp", power = 1.6, range = 24, flicker = "flame" }

	return {
		{ -- 1. one warm window, seen from behind a tree
			long = 2.4, eye = { V3(64, 8.4, 33), V3(59.6, 8.5, 32.4) }, at = { V3(33, 8, -38), V3(31, 8, -38) }, fov = { 34, 31 }, move = "out", hand = 0.3,
			dark = { 0.9 }, say = "They found <red>tracks</red>", sayAt = 0.8,
			lights = { { at = V3(38, 9, -44), look = V3(41, 1, -12), angle = 80, color = "lamp", power = 5, range = 60 } },
			act = function()
				window(true)
			end,
			cues = { { 0.5, "Owl", 0.5, { at = V3(-20, 30, -70), range = 200 } }, { 1.7, "Twig", 0.6, { at = V3(66, 6, 30), range = 60 } } },
			loops = { Dread = 0.3 },
		},
		{ -- 2. the light from the door falls into it
			long = 2.2, eye = { PRINT - TOES * 4.6 + V3(0, 2.1, 0), PRINT - TOES * 3.9 + V3(0, 1.8, 0) }, at = PRINT + TOES * 1.4 + V3(0, 0.3, 0), fov = { 46, 42 }, move = "flat", hand = 0.25,
			say = "<red>Sixteen inches</red> long",
			focus = { 4.6, 2.6, 0.3, 0.3 },
			lights = {
				{ at = V3(38.6, 9.5, -41), look = V3(46.5, 2, -25), angle = 62, color = "lamp", power = 6, range = 46 },
				{ at = "Flashlight", color = "torch", power = 1.6, range = 16, angle = 56 },
			},
			act = function(t)
				f:place("MudPrint", PRINT, CFrame.lookAlong(Vector3.zero, TOES))
				f:walk("Logger", V3(41.4, 2.3, -32.6), PRINT + TOES * 3.1, t, 4.6, { step = { "StepDirt", 0.7, 50 } })
				f:pose("Logger", "Torch")
				f:look("Logger", PRINT)
				f:hold("Flashlight", "Logger", { aim = PRINT })
			end,
			loops = { Dread = 0.35 },
		},
		{ -- 3. somebody stands at the window and breathes
			long = 2.3, eye = { V3(24.4, 7.3, -33), V3(24.7, 7.4, -33.7) }, at = V3(29.3, 5.9, -50), fov = { 42, 39 }, move = "flat", hand = 0.7,
			say = "The crew <red>laughed</red>", bed = 0.5,
			lights = { SUPPER },
			act = crew,
			cues = {
				{ 0.05, "RadioVoices", 0.3, { at = V3(43, 6, -54), range = 60 } },
				{ 0.2, "Crackle", 0.35, { at = V3(43, 5, -55), range = 60 } },
				{ 0.3, function()
					f:play("Logger", "Laugh")
				end }, { 0.55, function()
					f:play("Mate", "Laugh", 1.1)
				end },
				{ 0.95, "Clank", 0.2, { speed = 1.9, at = V3(29, 5, -50), range = 50 } },
				{ 0.7, "BigfootIdle", 0.8, { speed = 0.85 } },
			},
			loops = { FireLoop = 0.2 },
		},
		{ -- 4. and walks on, past the open door behind them
			long = 2.1, eye = { V3(34.6, 6.7, -56.6), V3(34.4, 6.6, -56) }, at = V3(33.8, 6.3, -38), fov = { 47, 45 }, move = "flat", hand = 0.2, bed = { 0.4, 0 },
			lights = {
				SUPPER,
				{ at = V3(38, 15, -2), look = V3(36, 5, -40), angle = 64, color = "moon", power = 7, range = 60 },
			},
			mist = { V3(36, 6, -20), V3(40, 8, 14), 44 },
			act = function(t)
				crew()
				f:walk("It", V3(14, 2, -28.6), V3(60, 2, -28.6), t, 14.5)
				if t > 1.25 then
					f:look("It", V3(33, 9, -56))
				end
				f:shine("It", ramp(t, 1.4, 1.6))
			end,
			cues = {
				{ 0.02, function()
					f:play("Mate", "Laugh")
				end },
				{ 0.42, "StepHeavy", 0.8, { at = V3(20, 2, -29), range = 90 } }, { 1.02, "StepHeavy", 0.95, { at = V3(29, 2, -29), range = 90, speed = 0.94 } },
				{ 1.62, "StepHeavy", 1.1, { at = V3(37, 2, -29), range = 90 } },
				{ 1.03, function()
					f:jolt(0.12)
				end }, { 1.63, function()
					f:jolt(0.2)
				end },
			},
			loops = { FireLoop = 0.2 },
		},
		{ -- 5. three knocks from the trees
			long = 2.4, eye = { V3(54.6, 8.6, -74), V3(54.2, 8.6, -73.4) }, at = V3(51.4, 7, -61), fov = { 42, 38 }, move = "flat", hand = 0.3, bed = { 0.3, 0 },
			say = "Then it <red>knocked</red>", sayAt = 1.1,
			lights = {
				{ at = V3(48.6, 9, -47), look = V3(51.5, 3, -63), angle = 90, color = "lamp", power = 3, range = 44 },
				{ at = "Flashlight", color = "torch", power = 5, range = 60, angle = 40 },
				{ at = V3(50.2, 6.8, -64), color = "torch", power = 0.7, range = 7, shadow = false },
			},
			act = function(t)
				f:walk("Logger", V3(53, 2, -56), V3(51, 2, -61.6), t, 5, { step = { "StepGrass", 0.6, 50 } })
				f:pose("Logger", t > 1.05 and "TorchHigh" or "Torch")
				local up = ramp(t, 0.95, 1.5)
				f:hold("Flashlight", "Logger", { aim = V3(50, 3, -70):Lerp(V3(45.5, 8.5, -82), up) })
				f:look("Logger", t > 0.9 and V3(44, 9, -80) or V3(50, 4, -70))
			end,
			cues = {
				{ 0.85, "Knock", 1, { at = V3(38, 9, -92), range = 220 } }, { 1.25, "Knock", 1, { at = V3(38, 9, -92), range = 220 } }, { 1.65, "Knock", 1.1, { at = V3(38, 9, -92), range = 220 } },
				{ 2.1, "BreathIn", 0.5, { take = 2 } },
			},
		},
		{ -- 6. his light goes along the trunks. It has to go back
			long = 2.6, hand = 0.6, bed = 0,
			cam = function(t)
				local eye = f.c + EYES
				if still then
					return CFrame.lookAlong(eye, CFrame.Angles(0, math.rad(27), 0) * V3(0, 0, -1), UP), 50
				end
				return CFrame.lookAlong(eye, ahead(t - 0.08), UP), 38 - 7 * ramp(t, 1.9, 2.6)
			end,
			lights = { { at = function(t)
				return CFrame.lookAlong(f.c + EYES + V3(0.8, -1.5, 0), ahead(t, -0.02), UP)
			end, color = "torch", power = 6, range = 60, angle = 32, shaft = { 18, 0.2, 8, 0.22 } } },
			mist = { V3(42, 6, -76), V3(30, 8, 18), 26 },
			act = function(t)
				if t < 1.36 then -- he goes while the picture is somewhere else
					f:put("It", WOODS, EYES)
					f:pose("It", "Still")
					f:look("It", EYES + V3(0, 3, 0))
					f:shine("It", math.clamp(1.25 - math.abs(left(t) - 33.7) / 12, 0, 1))
				end
			end,
			cues = { { 0.8, "Heartbeat", 0.7 }, { 1.35, "Rustle", 0.6, { at = V3(42, 6, -80), range = 80 } }, { 1.9, "Heartbeat", 0.9 }, { 2.35, "Heartbeat", 1 } },
		},
		{ -- 7. it was never in front of him
			long = 2, eye = { V3(49, 8, -68.6), V3(49.2, 8, -67.9) }, at = V3(50.7, 8.5, -63.5), fov = { 40, 37 }, move = "flat", hand = 0.25, bed = 0,
			lights = {
				{ at = V3(49.3, 6.3, -66), color = "torch", power = 0.85, range = 9, shadow = false },
				{ at = V3(62, 16, -48), look = V3(52.6, 8, -60.4), color = "moon", power = 5, range = 44, angle = 50 },
			},
			act = function(t)
				f:put("Logger", MAN, V3(45, 3, -76))
				f:pose("Logger", "Torch")
				f:look("Logger", t < 1.3 and V3(43, 8, -80) or V3(57, 9, -64))
				f:hold("Flashlight", "Logger", { aim = V3(43, 5, -78) })
				f:put("It", IT, MAN, { lift = -6.2 + 7.2 * ramp(t, 0.5, 1.4) })
				f:pose("It", "Loom")
				f:look("It", MAN + V3(0, 9, -4))
				f:shine("It", ramp(t, 1.1, 1.4))
			end,
			cues = { { 0.25, "Heartbeat", 1 }, { 0.75, "Heartbeat", 1.1 }, { 1.05, "Twig", 0.8, { at = IT, range = 60 } }, { 1.3, "BigfootIdle", 1, { speed = 0.8 } } },
		},
		{ -- 8. the light falls, and he goes up
			long = 1.4, eye = V3(47.2, 2.8, -11.4), at = V3(51.4, 3.2, -5), fov = 50, hand = 0.35, bed = 0,
			lights = {
				{ at = "Flashlight", color = "torch", power = 5, range = 40, angle = 62, flicker = function(t)
					return t > 0.36 and t < 0.5 and 0.15 or 1
				end },
				{ at = V3(62, 16, 8), look = V3(51.6, 4, -5), color = "moon", power = 2.5, range = 44, angle = 50 },
			},
			act = function(t)
				local fall, roll = math.clamp((t + 0.05) / 0.4, 0, 1), ramp(t, 0.36, 1)
				local p = V3(50.6, 7, -8.4):Lerp(V3(49.6, 7, -8.1), roll)
				local low = f:floor(V3(p.X, 4, p.Z)).Y - f.c.Y + 0.2
				p = V3(p.X, low + (7 - low) * (1 - fall * fall), p.Z)
				local aim = V3(44, low, -19):Lerp(V3(52.4, low + 0.7, -4), roll)
				f:place("Flashlight", p, CFrame.lookAt(p, aim).Rotation * CFrame.Angles((1 - fall) * 4, 0, 0) * CFrame.Angles(0, 0, roll * 5))
				f:put("Logger", V3(51.2, 2, -6.6), V3(47, 2, -18), { lift = 8 * ramp(t, 0.12, 0.75) })
				f:pose("Logger", "Shield")
				f:put("It", V3(53.6, 2, -1.8):Lerp(V3(52.4, 2, -3.6), ramp(t, 0.95, 1.2)), V3(46.6, 2, -12.8))
				f:pose("It", "Still")
			end,
			cues = {
				{ 0.1, "BreathIn", 0.9, { take = 2 } }, { 0.35, "Clank", 0.6, { speed = 1.6 } }, { 0.3, "Rustle", 0.8 },
				{ 0.9, "BodyFall", 0.5, { at = V3(66, 4, 8), range = 90 } },
				{ 1.15, "StepHeavy", 1.2, { speed = 0.85 } }, { 1.16, function()
					f:jolt(0.6)
				end },
			},
		},
		{ -- 9. the same picture goes on: up from the feet to what stood over the light all the time
			long = 1, hand = 0.35, bed = 0,
			cam = function(t)
				if still then
					return CFrame.lookAt(f.c + V3(46.6, 2.9, -12.8), f.c + V3(51.4, 7.4, -5)), 58
				end
				local up = ramp(t, 0.04, 0.5)
				local eye = f.c + V3(47.2, 2.8, -11.4):Lerp(V3(46.6, 2.9, -12.8), up)
				return CFrame.lookAt(eye, (f.c + V3(51.4, 3.2, -5)):Lerp(f.cast.It.model.Head.Position, up)), 50 - 8 * up + 12 * ramp(t, 0.7, 1)
			end,
			lights = {
				{ at = "Flashlight", color = "torch", power = 5, range = 40, angle = 62 },
				{ at = V3(62, 16, 8), look = V3(51.6, 4, -5), color = "moon", power = 2.5, range = 44, angle = 50 },
				{ at = V3(47.6, 2.5, -11), look = V3(51.4, 9.5, -5), angle = 74, color = "torch", range = 30, power = function(t)
					return 3.6 * ramp(t, 0.05, 0.4)
				end },
			},
			act = function(t)
				f:place("Flashlight", V3(49.6, 2.2, -8.1), CFrame.lookAt(V3(49.6, 2.2, -8.1), V3(52.4, 2.9, -4)).Rotation * CFrame.Angles(0, 0, 5))
				local rush = still and 0 or math.clamp((t - 0.62) / 0.38, 0, 1)
				rush *= rush
				f:put("It", V3(52.4, 2, -3.6):Lerp(V3(49, 2, -9), rush), V3(46.6, 2, -12.8), { lift = -1.4 * rush, tilt = CFrame.Angles(math.rad(-20 * rush), 0, 0) })
				f:pose("It", t < 0.1 and "Still" or t < 0.38 and "Loom" or "Lunge")
				f:look("It", V3(46.6, 7.5, -12.8))
				f:shine("It", 0.9)
			end,
			cues = { { 0.84, "BigfootRoar", 1.3 }, { 0.98, "BigHit", 1 }, { 0.8, function()
				f:jolt(1.3)
			end } },
		},
	}
end
