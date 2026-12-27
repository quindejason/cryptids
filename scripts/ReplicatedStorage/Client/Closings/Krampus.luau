-- How the night in Glockenau ends (Client/Closing says what a stage can do). The upper lane, with the church over it
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sounds = require(script.Parent.Parent.Sounds)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Films = {}
local LANE = 14 -- its height

local function ground(stage, x, z)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain, stage.map }
	rp.RespectCanCollide = true
	local at = stage.at(x, LANE + 9, z)
	local hit = workspace:Raycast(at, V3(0, -20, 0), rp)
	return hit and hit.Position or stage.at(x, LANE, z)
end
local function ramp(t, a, b)
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end

-- The bell rings, a light comes down the lane, and the snow takes him. His basket stays. tower = whether it is the church bell, over their heads
local function driven(stage, tower)
	local cinema = ReplicatedStorage:FindFirstChild("Cinema")
	local saint = cinema and cinema:FindFirstChild("SaintNicholas")
	local from, to = ground(stage, -62, -58), ground(stage, -36, -59.5)
	if saint then
		saint = stage.own(saint:Clone())
		saint.Parent = workspace
	end
	local light = stage.point(V3(1, 1, 1), from + V3(0, 6, 0))
	local shine = Instance.new("PointLight")
	shine.Color, shine.Range, shine.Brightness, shine.Shadows, shine.Parent = Color3.fromRGB(255, 200, 128), 60, 0, true, light
	local stands = ground(stage, -14, -56.5)
	local monster = stage.monster(stands, from)
	local rest = monster and monster:GetPivot()
	local basket = monster and monster:FindFirstChild("Basket", true)
	local left, lies, falls
	local snow = stage.point(V3(5, 2, 5), stands + V3(0, 1, 0))
	local whirl = stage.cloud(snow, Color3.fromRGB(104, 112, 130), 0, 7, 12, 1.5)
	whirl.LightInfluence = 0 -- so near a string of bulbs it would be one white ball
	for _, d in stage.map:GetDescendants() do -- Effects.DrivenOut has just made every lamp brighter, and here is a lot of snow
		if d:IsA("PointLight") and d.Enabled and d.Parent:IsA("BasePart") and (d.Parent.Position - stands).Magnitude < 90 then
			d.Brightness *= 0.45
		end
	end
	local bells, gone = { 0.1, 1.9, 3.7, 5.5 }, false
	for _, name in { "Home2", "Lamp2" } do -- behind him somebody lights a lamp
		local lamp = stage.map.Props:FindFirstChild(name)
		if lamp then
			lamp.Transparency, lamp.PointLight.Enabled = 0, true
		end
	end
	stage.each(function(t)
		if bells[1] and t > bells[1] then
			table.remove(bells, 1)
			Sounds.at("Bell", tower and stage.at(-60, 70, -118) or stage.at(168, 60, -212), 1.2, 1200, tower and 0.8 or 0.88)
		end
		local k = ramp(t, 0, 7.4)
		local at = from:Lerp(to, k) + V3(0, 0.07 * math.abs(math.sin(t * 3.4)), 0)
		if saint then
			saint:PivotTo(CFrame.lookAt(at, V3(to.X + 30, at.Y, to.Z)) * ANG(0, 0, 0.03 * math.sin(t * 3.4)))
		end
		light.Position = at + V3(-2.6, 7, -1)
		shine.Brightness = 1.3 * ramp(t, 0, 1.6)
		if monster then
			local pull = 9 * math.max(0, t - 1.1) ^ 2 -- something drags him away from it, backwards
			local lean = ramp(t, 0.9, 1.7)
			monster:PivotTo((rest + V3(math.min(pull, 13), 0, 0)) * ANG(-0.2 * lean, 0.05 * math.sin(t * 31) * lean, 0))
			snow.Position = monster:GetPivot().Position - V3(0, 1 - 2.4 * ramp(t, 1.2, 2.4), 0)
			whirl.Rate = t > 0.9 and t < 2.7 and 70 or 0
			if t > 2.25 and not gone then
				gone = true
				Sounds.at("Wind", snow.Position, 0.9, 400, 1.3)
				Sounds.at("KrampusRoar", snow.Position, 0.7, 400, 1.15)
				whirl:Emit(34)
				if basket then
					left = stage.own(basket:Clone())
					for _, d in left:GetDescendants() do
						if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
							d:Destroy()
						end
					end
					left.Anchored, left.CanCollide, left.CanQuery = true, false, false
					falls = basket.CFrame
					local floor = ground(stage, falls.X - stage.at(0, 0, 0).X, falls.Z - stage.at(0, 0, 0).Z)
					lies = CF(floor + V3(0, math.min(left.Size.X, left.Size.Z) * 0.42, -3.5)) * ANG(0, 0.7, 0) * ANG(math.rad(86), 0, math.rad(9))
					left.CFrame, left.Parent = falls, workspace
				end
			end
			if gone then
				for _, d in monster:GetDescendants() do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = 1
					end
				end
			end
		end
		if left then
			local f = math.min(1, (t - 2.25) / 0.6)
			left.CFrame = CF(falls.Position:Lerp(lies.Position, f * f)) * falls.Rotation:Lerp(lies.Rotation, f * f)
			if f == 1 and lies and not left:GetAttribute("Down") then
				left:SetAttribute("Down", true)
				Sounds.at("LogDrop", lies.Position, 0.8, 200, 0.9)
			end
		end
		local down = ramp(t, 2.6, 6.4)
		local eye = stands + V3(27 - 1.6 * down, 5.6 - 3.2 * down, 1.5 + 1.2 * down)
		return CFrame.lookAt(eye, stands + V3(0 - 8 * down, 5.4 - 1.6 * down, 0.6 * down))
	end)
end
function Films.Church(stage)
	driven(stage, true)
end
function Films.Mine(stage)
	driven(stage, false)
end
Films.Out, Films.Dawn = Films.Church, Films.Church

-- Nobody rang it. The boots at a door stand empty, the lights go out along the lane, and one of the costumes over there has feet
function Films.Lost(stage)
	local boots = stage.map.Props:FindFirstChild("Boots2")
	if not boots then
		return
	end
	for _, d in boots:GetDescendants() do
		if d.Name == "Given" then
			d.Transparency = 1
		end
	end
	local flame = stage.map.Props.BootLight2
	flame.Transparency, flame.PointLight.Enabled, flame.PointLight.Range, flame.PointLight.Brightness = 0, true, 20, 1.5
	local at = boots.Position - V3(0, 1.1, 0)
	local lamps = {}
	for _, d in stage.map:GetDescendants() do -- what burns along the lane, the furthest first
		if d:IsA("PointLight") and d.Enabled and d.Parent ~= flame and d.Parent:IsA("BasePart") then
			local off = d.Parent.Position - at
			if off.X > 4 and off.X < 150 and math.abs(off.Z) < 60 and math.abs(off.Y) < 30 then
				table.insert(lamps, d)
			end
		end
	end
	table.sort(lamps, function(a, b)
		return a.Parent.Position.X > b.Parent.Position.X
	end)
	local stands = at + V3(17, 0, 8)
	stands = ground(stage, stands.X - stage.at(0, 0, 0).X, stands.Z - stage.at(0, 0, 0).Z)
	local monster = stage.monster(stands, at + V3(-7, 0, 3))
	local out, said, dark = 0, false, false
	Sounds.at("BellsWalk", stands, 0.35, 300)
	stage.each(function(t)
		while out < #lamps and out < #lamps * math.clamp((t - 0.8) / 3.6, 0, 1) do
			out += 1
			lamps[out].Enabled = false
			lamps[out].Parent.Transparency = 1
			if out % 4 == 1 then
				Sounds.at("FireOut", lamps[out].Parent.Position, 0.4, 200)
			end
		end
		if t > 4.5 and not said then
			said = true
			Sounds.at("BellsStop", stands, 0.8, 300)
		end
		if t > 5.5 and not dark then
			dark = true
			flame.Transparency, flame.PointLight.Enabled = 1, false
			Sounds.at("FireOut", flame.Position, 0.8, 200)
			Sounds.at("KrampusBreath", at, 1, 200)
		end
		if monster and dark then
			for _, d in monster:GetDescendants() do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = 1
				end
			end
		end
		return CFrame.lookAt(at + V3(-9.5 + 0.45 * t, 3.4 - 0.1 * t, 4.2 - 0.16 * t), at + V3(4, 2.4, 1.6))
	end)
end

return Films
