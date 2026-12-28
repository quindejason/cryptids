-- How the Wendigo's night ends (Client/Closing says what a stage can do)
local Sounds = require(script.Parent.Parent.Sounds)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Films = {}

-- the engine has steam and breaks through the drift that stopped it
function Films.Train(stage)
	local parts, floor, west = {}, nil, stage.at(-43, 0, 0).X
	for _, d in stage.map.Scenery:GetDescendants() do
		if d:IsA("BasePart") and d.Position.X < west and (d.Name == "Headlight" or d:IsDescendantOf(stage.map.Scenery.Train)) then
			d.CanCollide = false
			table.insert(parts, { d, d.CFrame })
			floor = d.Name == "Floor" and d.Position.Y + d.Size.Y / 2 or floor
		end
	end
	local riders = stage.riders({ CF(-66, 0, 2.2) * ANG(0, math.pi, 0), CF(-68.8, 0, 2.4) * ANG(0, 2.6, 0) }, floor)
	local stack, drift = stage.point(V3(2, 1, 2), stage.at(-90.6, 17, 0)), stage.point(V3(3, 7, 12), stage.at(-97, 7, 0))
	stage.cloud(stack, Color3.fromRGB(58, 58, 64), 22, 11, 16, 3)
	local flakes = stage.cloud(drift, Color3.fromRGB(226, 234, 246), 0, 13, 30, 1.6)
	Sounds.at("TrainWhistle", stack.Position, 1, 900)
	-- The drift is ground, and the engine went through it as if it weren't there (Brady, 27 Dec 2026: "the train drives thru a rock"). Now it goes
	-- to pieces in front of the engine, on this screen only, and is back when the film is over
	local ground, dug = workspace.Terrain, -84
	local where = Region3.new(stage.at(-132, -4, -12), stage.at(-80, 20, 20))
	local what, full = ground:ReadVoxels(where, 4)
	stage.own({ Destroy = function()
		ground:WriteVoxels(where, 4, what, full)
	end })
	local puff = 0.5
	stage.each(function(t)
		local go = V3(-2.6 * math.max(0, t - 0.5) ^ 2, 0, 0)
		for _, p in parts do
			p[1].CFrame = p[2] + go
		end
		for _, r in riders do
			r[1]:PivotTo(r[2] + go)
		end
		stack.Position, drift.Position = stage.at(-90.6, 17, 0) + go, stage.at(-97, 7, 0) + go
		while dug > -126 and dug > -101 + go.X do
			ground:FillBlock(CF(stage.at(dug - 2, 8.7, 3.5)), V3(4, 14, 19), Enum.Material.Air)
			dug -= 4
		end
		flakes.Rate = go.X < -0.5 and go.X > -30 and 170 or 0
		if t > puff then -- quicker and quicker
			puff = t + math.max(0.2, 0.85 - t * 0.13)
			Sounds.at("Steam", stack.Position, 0.5, 260, 1.5)
		end
		return CFrame.lookAt(stage.at(-96 - 1.2 * t, 12, 29 - 1.1 * t), -- in front of the pine that stands at z 31
			 stage.at(-79, 9, 0) + go * 0.62)
	end)
end
-- the handcar rolls east into the storm, with everybody who reached it
function Films.Cart(stage)
	local parts = {}
	local lever = stage.map.Props.Cart:FindFirstChild("Lever") -- it rocks with the two who pump. At rest it tips by 9 degrees (CinemaBuilders/Handcar)
	local hub = lever and lever:GetPivot()
	for _, d in stage.map.Props.Cart:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			table.insert(parts, { d, d.CFrame, lever and d.Parent == lever and hub:ToObjectSpace(d.CFrame) or nil })
		end
	end
	-- two pump, the other two stand at the sides with their backs to them and keep watch: four people take all four sides of the deck, or they stand inside each other
	local riders = stage.riders({ CF(229.2, 0, 0) * ANG(0, -math.pi / 2, 0), CF(234.8, 0, 0) * ANG(0, math.pi / 2, 0), CF(232, 0, 2.7) * ANG(0, math.pi, 0), CF(232, 0, -2.7) }, stage.at(0, 4.1, 0).Y)
	local moon = stage.point(Vector3.one, stage.at(238, 9, 5)) -- on their faces, they come toward us
	local fill = Instance.new("PointLight")
	fill.Color, fill.Range, fill.Brightness, fill.Shadows, fill.Parent = Color3.fromRGB(186, 200, 224), 22, 0.8, false, moon
	local creak = 0.4
	stage.each(function(t)
		local go = V3(0.4 * math.max(0, t - 0.4) ^ 2, 0, 0)
		for _, p in parts do
			p[1].CFrame = (p[3] and hub * ANG(0, 0, 0.22 * math.sin(t * 6) - 0.157) * p[3] or p[2]) + go
		end
		for i, r in riders do -- up and down, as they pump
			r[1]:PivotTo((r[2] + go) * CF(0, i <= 2 and -0.25 + 0.25 * math.sin(t * 6 + i * math.pi) or 0, 0) * ANG(i <= 2 and -0.16 + 0.16 * math.sin(t * 6 + i * math.pi) or 0, 0, 0))
		end
		if t > creak then
			creak = t + math.max(0.35, 0.8 - t * 0.08)
			Sounds.at("Winch", stage.at(232, 4, 0) + go, 0.5, 200, 1.3)
		end
		moon.Position = stage.at(238, 9, 5) + go
		-- from ahead: the other way the rails run into the hill at the edge of the map
		return CFrame.lookAt(stage.at(246.5 + 1.2 * t, 6.4, 7 + 0.35 * t), stage.at(232, 6, 0) + go)
	end)
end
Films.Dawn = Films.Train -- the last one held out: the crew came back for them
-- nobody came back. The lamps of the train go out one after another, something stands beside it, and somebody inside is still calling
function Films.Lost(stage)
	local windows = {}
	for _, d in stage.map.Scenery.Train:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Window" or d.Name == "Flame") then
			table.insert(windows, d)
		end
	end
	local middle = stage.at(36, 0, 0).X
	table.sort(windows, function(a, b)
		return math.abs(a.Position.X - middle) > math.abs(b.Position.X - middle)
	end)
	stage.monster(stage.at(48.4, 1.2, 17), stage.at(36, 1.2, 40))
	local out, called = 0, 0
	stage.each(function(t)
		while out < #windows and out < #windows * math.clamp((t - 0.6) / 3.6, 0, 1) do
			out += 1
			local w = windows[out]
			w.Material, w.Transparency = Enum.Material.Glass, w.Name == "Flame" and 1 or 0.5
			w.Color = Color3.fromRGB(26, 28, 34)
			for _, d in w:GetDescendants() do
				if d:IsA("Light") then
					d.Enabled = false
				end
			end
			if out % 5 == 1 then
				Sounds.at("FireOut", w.Position, 0.5, 200)
			end
		end
		if called == 0 and t > 1.2 or called == 1 and t > 4.7 then -- the second time nobody is left who could be calling
			called += 1
			Sounds.voice("LostClara" .. (called == 1 and "Hello" or "HelpMe"), stage.at(36, 8, 0), { range = 400, wrong = called == 2 })
		end
		return CFrame.lookAt(stage.at(19 + 0.6 * t, 6.4 + 0.12 * t, 30 - 0.7 * t), stage.at(39 + 0.4 * t, 8.2, 3))
	end)
end

return Films
