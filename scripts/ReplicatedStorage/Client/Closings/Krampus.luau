-- How the night in Glockenau ends (Client/Closing says what a stage can do). The upper lane, with the church over it
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bodies = require(script.Parent.Parent.Bodies)
local Sounds = require(script.Parent.Parent.Sounds)
local Glint = require(script.Parent.Parent.Glint)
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

-- Nobody rang it. He goes up the lane past a pair of boots that nobody will fill, everybody he caught in the basket on his back, and house after house goes dark as he
-- passes. He stops, turns and looks back at the last lamp. Everything is measured from the boots, so that it still works when the house is turned.
local WALK, SPEED = 3.9, 3.7 -- how long he walks, studs a second
function Films.Lost(stage)
	local ramp = stage.ramp
	local boots = stage.map.Props.Boots2
	for _, d in boots:GetDescendants() do
		if d.Name == "Given" then
			d.Transparency = 1
		end
	end
	local flame = stage.map.Props.BootLight2
	local out = (boots.CFrame.LookVector * V3(1, 0, 1)).Unit -- away from the wall
	local side = V3(-out.Z, 0, out.X) -- along it, up the lane
	if side.Z < 0 then
		side = -side
	end
	local at = boots.Position - V3(0, 1.1, 0)
	local function on(t) -- where he is
		local gone = SPEED * (math.min(t, WALK) - 0.5 * math.clamp(t - WALK + 0.6, 0, 0.6) ^ 2 / 0.6)
		return at + out * 6.4 + side * (3.5 + gone)
	end
	local eye = at + out * 2.7 - side * 6.6 + V3(0, 2.6, 0)
	flame.Transparency, flame.PointLight.Enabled, flame.PointLight.Range, flame.PointLight.Brightness = 0, true, 22, 1.5
	local lamps = {}
	for _, d in stage.map:GetDescendants() do -- what burns along his way
		if d:IsA("PointLight") and d.Enabled and d.Parent ~= flame and d.Parent:IsA("BasePart") then
			local off = d.Parent.Position - eye
			if off.Magnitude < 170 and off:Dot(side) > 0 then
				table.insert(lamps, { d, (d.Parent.Position - at):Dot(side) })
			end
		end
	end
	table.sort(lamps, function(a, b)
		return a[2] < b[2]
	end)
	local him = stage.actor(on(0), on(1))
	local basket = him.model:FindFirstChild("Basket", true)
	him.settle(1)
	-- they look over its rim. Only the head and what is on it: the body lay limp when it was copied and straightens itself afterwards, so a head measured on it hung in the air
	-- beside the basket (29 Dec 2026)
	local inside = {}
	for i, m in basket and stage.caught(3) or {} do
		local head = m:FindFirstChild("Head")
		if head then
			local pieces = { { head, CFrame.identity } }
			for _, d in m:GetChildren() do
				local handle = d:IsA("Accessory") and d:FindFirstChild("Handle")
				local weld = handle and handle:FindFirstChildWhichIsA("Weld")
				if weld and (weld.Part0 == head or weld.Part1 == head) then
					table.insert(pieces, { handle, head.CFrame:ToObjectSpace(handle.CFrame) })
				elseif d ~= head and (d:IsA("BasePart") or d:IsA("Accessory")) then
					d:Destroy()
				end
			end
			for _, one in pieces do
				one[1].Anchored = true
			end
			local w = basket.Size
			local seat = CF((i - 2) * w.X * 0.24, w.Y * 0.5 + head.Size.Y * (0.25 + 0.12 * (i % 2)), (i % 2 - 0.5) * w.Z * 0.22) * ANG(math.rad(14), math.rad(180 + (i - 2) * 24), math.rad((i - 2) * 12))
			table.insert(inside, { pieces, seat, i })
			m.Parent = workspace
		end
	end
	local moon, _, shine = stage.lamp(Color3.fromRGB(150, 176, 220), 26, 1.1, eye)
	local rim = stage.lamp(Color3.fromRGB(160, 186, 230), 22, 1.2, eye)
	local dead, step = 0, 0
	local cue = stage.cues({
		{ WALK + 0.1, function()
			Sounds.at("BellsStop", on(WALK), 0.8, 300)
		end },
		{ WALK + 1.1, function()
			him.pose("Loom")
			Sounds.at("KrampusBreath", on(WALK), 1, 200)
		end },
		{ 6.1, function() -- the last lamp
			flame.Transparency, flame.PointLight.Enabled = 1, false
			Sounds.at("FireOut", flame.Position, 0.8, 200)
			shine(1.5)
		end },
	})
	Sounds.at("BellsWalk", on(0), 0.6, 300)
	stage.stays()
	stage.each(function(t)
		cue(t)
		local p = on(t)
		local far = (p - at):Dot(side)
		while lamps[dead + 1] and (lamps[dead + 1][2] < far + 6 or t > 1 + dead * 0.16) do -- those he passes, and then all down the lane
			dead += 1
			local d = lamps[dead][1]
			d.Enabled, d.Parent.Transparency = false, 1
			if dead % 3 == 1 then
				Sounds.at("FireOut", d.Parent.Position, 0.4, 200)
			end
		end
		if t > step and t < WALK - 0.3 then
			step = t + 0.62
			Sounds.at("StepSnow", p, 0.7, 160, 0.8)
		end
		-- he turns with his whole body until he stands sideways, the basket still in the picture, and his head goes on to us
		local turn = math.rad(118) * ramp(t, WALK + 0.15, WALK + 1.35)
		local way = CFrame.fromAxisAngle(Vector3.yAxis, side:Cross(out).Y > 0 and turn or -turn):VectorToWorldSpace(side)
		him.go(p, way)
		him.look(t > WALK + 0.3 and eye or nil)
		Glint.set(him.model, ramp(t, 6.1, 6.7))
		moon.Position = p - side * 7 + out * 4 + V3(0, 8, 0)
		rim.Position = p + side * 6 + out * 5 + V3(0, 9, 0)
		for _, m in inside do
			local place = basket.CFrame * m[2] * ANG(0.05 * math.sin(t * 5 + m[3]), 0, 0.07 * math.sin(t * 2.6 + m[3] * 2))
			for _, one in m[1] do
				one[1].CFrame = place * one[2]
			end
		end
		local k = ramp(t, 0, 5.6)
		local near = ramp(t, 2.6, 5.6) -- and after him, so that his face is big enough when he turns round
		return CFrame.lookAt(eye + side * (2.4 * k + 8 * near) + out * 0.5 * k + V3(0, 0.6 * near, 0), at + out * (4.6 + 0.7 * k + 0.4 * near) + side * (12 + 3 * near) + V3(0, 4 + 0.7 * k + 0.6 * near, 0))
	end)
end

return Films
