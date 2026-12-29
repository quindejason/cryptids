-- How the night in Glockenau ends (Client/Closing says what a stage can do). The upper lane, with the church over it
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bodies = require(script.Parent.Parent.Bodies)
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
local function actor(stage, at, facing, pose)
	local m = stage.monster(at, facing)
	if not m then
		return nil
	end
	m:SetAttribute("CryptidId", "Krampus")
	m:SetAttribute("Actor", true)
	m:SetAttribute("Pose", pose)
	Bodies.extra[m] = true -- from here on Bodies.step moves it, like the actors of the opening film
	stage.own({ Destroy = function()
		Bodies.extra[m] = nil
	end })
	for _ = 1, 45 do -- he stands as he should when the picture comes
		Bodies.one(m, 1 / 30)
	end
	return m
end
local function hide(m, k)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = k
		end
	end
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
	local glow = shine:Clone() -- the same light on his face, or he is a black shape
	glow.Range, glow.Shadows, glow.Parent = 24, false, stage.point(V3(1, 1, 1), stands + V3(-9, 7, 1))
	local monster = actor(stage, stands, from)
	if monster then
		monster:SetAttribute("LookAt", from + V3(0, 6, 0))
	end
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
		glow.Brightness = 1.5 * ramp(t, -0.4, 1.1) * (1 - ramp(t, 1.7, 3))
		if monster then
			local pull = 9 * math.max(0, t - 1.1) ^ 2 -- something drags him away from it, backwards
			if t > 0.75 and not monster:GetAttribute("Stunned") then -- the light hurts him: down on one knee, an arm before his eyes
				monster:SetAttribute("Stunned", true)
				Sounds.at("KrampusBreath", stands, 0.9, 200)
			end
			monster:PivotTo((rest + V3(math.min(pull, 13), 0, 0)) * ANG(0, 0.02 * math.sin(t * 31) * ramp(t, 0.9, 1.7), 0))
			snow.Position = monster:GetPivot().Position - V3(0, 1 - 2.4 * ramp(t, 1.2, 2.4), 0)
			whirl.Rate = t > 0.9 and t < 2.7 and 70 or 0
			if t > 2.25 and not gone then
				gone = true
				Sounds.at("WindGust", snow.Position, 0.9, 400, 1.3)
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
				hide(monster, 1)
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
		if t < 1.75 then -- his face first, and the light that grows on it
			return CFrame.lookAt(stands + V3(-12.5 + 0.7 * t, 3, 5.4), stands + V3(0.5, 6.3 - 2.6 * ramp(t, 0.75, 1.35), 0))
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

-- Nobody rang it. The boots at a door stand empty, the lights along the lane go out. One of the costumes at the well has feet. The lantern flickers, and he
-- stands beside the boots. Everything is measured from the boots, so that it still works when the house is turned.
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
	local out = (boots.CFrame.LookVector * V3(1, 0, 1)).Unit -- away from the wall
	local side = V3(-out.Z, 0, out.X) -- along it, to the lane
	if side.Z < 0 then
		side = -side
	end
	local at, middle = boots.Position - V3(0, 1.1, 0), stage.at(0, 0, 0)
	local function floor(p)
		return ground(stage, p.X - middle.X, p.Z - middle.Z)
	end
	local far, near = floor(at + out * 5.5 + side * 16), floor(at + out * 4.6 + side * 4.6)
	local eye, look = at + out * 3 - side * 7.4 + V3(0, 2.7, 0), at + out * 3.3 + side * 12 + V3(0, 3.4, 0)
	flame.Transparency, flame.PointLight.Enabled, flame.PointLight.Range, flame.PointLight.Brightness = 0, true, 22, 1.5
	local lamps = {}
	for _, d in stage.map:GetDescendants() do -- what burns down there, the furthest first
		if d:IsA("PointLight") and d.Enabled and d.Parent ~= flame and d.Parent:IsA("BasePart") then
			local off = d.Parent.Position - eye
			if off.Magnitude < 170 and off:Dot(side) > 0 then
				table.insert(lamps, d)
			end
		end
	end
	table.sort(lamps, function(a, b)
		return (a.Parent.Position - eye).Magnitude > (b.Parent.Position - eye).Magnitude
	end)
	local moon = stage.point(Vector3.one, far + V3(0, 9, 0) - side * 5) -- a little light on him, or nobody finds him down there
	local pale = Instance.new("PointLight")
	pale.Color, pale.Range, pale.Brightness, pale.Shadows, pale.Parent = Color3.fromRGB(150, 176, 220), 18, 0.9, false, moon
	local monster = actor(stage, far, eye, "Still")
	local gone, came, dark = 0, false, false
	Sounds.at("BellsWalk", far, 0.35, 300)
	stage.each(function(t)
		while gone < #lamps and gone < #lamps * math.clamp((t - 0.6) / 2.6, 0, 1) do
			gone += 1
			lamps[gone].Enabled = false
			lamps[gone].Parent.Transparency = 1
			if gone % 4 == 1 then
				Sounds.at("FireOut", lamps[gone].Parent.Position, 0.4, 200)
			end
		end
		pale.Brightness = 0.9 * (1 - ramp(t, 3, 3.5))
		local lit = t < 6.2 and not (t > 3.7 and t < 4.15) and not (t > 3.45 and t < 3.52)
		flame.Transparency, flame.PointLight.Enabled = lit and 0 or 1, lit
		if t > 3.8 and not came then
			came = true
			Sounds.at("BellsStop", near, 0.8, 300)
			if monster then
				monster:SetAttribute("Pose", "Loom")
				monster:SetAttribute("LookAt", eye)
				monster:PivotTo(CFrame.lookAt(near, V3(eye.X, near.Y, eye.Z)) + V3(0, monster:GetPivot().Position.Y - far.Y, 0))
				Bodies.cut(monster)
				for _ = 1, 30 do
					Bodies.one(monster, 1 / 30)
				end
			end
		end
		if t > 6.2 and not dark then
			dark = true
			Sounds.at("FireOut", flame.Position, 0.8, 200)
			Sounds.at("KrampusBreath", at, 1, 200)
		end
		if monster and dark then
			hide(monster, 1)
		end
		local k = 0.09 * t
		return CFrame.lookAt(eye + side * k * 2, look:Lerp(near + V3(0, 4.4, 0), came and 1 or 0.25 * ramp(t, 0, 3.6)))
	end)
end

return Films
