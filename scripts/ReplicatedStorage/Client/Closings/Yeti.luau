-- How the Yeti's night ends (Client/Closing says what a stage can do). Seconds: Config.Cryptids.Yeti.Closing
local Sounds = require(script.Parent.Parent.Sounds)
local Eyes = require(script.Parent.Parent.Eyes)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Films = {}

-- on this screen the tunnel is open, whoever opened it (somebody may simply have held out until first light)
local function open(tunnel)
	for _, d in tunnel.Open:GetDescendants() do
		if d:IsA("BasePart") then
			d.Transparency = d:GetAttribute("T") or 0
		end
	end
	for _, d in tunnel:FindFirstChild("Shut") and tunnel.Shut:GetDescendants() or {} do
		if d:IsA("BasePart") then
			d.Transparency = 1
		end
	end
end

-- They run through the mountain, the light grows, and behind them the tunnel comes down on him
local function through(i)
	return function(stage)
		local way = stage.map.Props["Tunnel" .. i].CFrame -- its front (-Z) looks at the valley, the way out is +Z
		open(stage.map.Props["Tunnel" .. i])
		local floor = (way * CF(0, -8, 0)).Position.Y
		local own = way - stage.at(0, 0, 0) -- riders count from the middle of the map
		local seats = {}
		for k = 1, 7 do
			local at = own * CF(((k * 5) % 7 - 3) * 1.5, 0, 2 + k * 1.7) * ANG(0, math.pi, 0)
			seats[k] = CF(at.X, 0, at.Z) * at.Rotation
		end
		local riders = stage.riders(seats, floor)
		for _, r in riders do
			local animator = r[1]:FindFirstChildWhichIsA("Animator", true)
			if animator then
				local run = Instance.new("Animation")
				run.AnimationId = "rbxassetid://913376220"
				local track = animator:LoadAnimation(run)
				track.Looped, track.Priority = true, Enum.AnimationPriority.Action4
				track:Play(0)
			end
		end
		local light = stage.point(V3(1, 1, 1), (way * CF(0, 0, 44)).Position)
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = Color3.fromRGB(214, 228, 255), 60, 0, true, light
		local dust = stage.point(V3(15, 1, 3), (way * CF(0, 6, 3)).Position)
		local smoke = stage.cloud(dust, Color3.fromRGB(150, 152, 160), 0, 12, 9, 2.6)
		local fell, foot = false, 0.2
		stage.each(function(t)
			for k, r in riders do
				local pace = 3.9 + (k * 3 % 5) * 0.3
				local beat = t * 9 + k * 1.9
				r[1]:PivotTo((r[2] + way.LookVector * -pace * t) * CF(0, 0.28 * math.abs(math.sin(beat)), 0) * ANG(-0.2, 0.05 * math.sin(beat), 0.05 * math.cos(beat)))
			end
			lamp.Brightness = (1.2 + 1.3 * t) * math.clamp((t - 1.4) / 2, 0, 1) -- dark figures against the light first. The engine needs about two seconds until a new light shows after the camera has jumped this far: at full strength it popped on
			if t > foot and t < 5.4 then
				foot += 0.24
				Sounds.at("RunStone", (way * CF(0, -7, 6 + 6 * t)).Position, 0.5, 120, 0.9 + 0.2 * math.random())
			end
			if t > 2.6 and not fell then
				fell = true
				Sounds.at("RockFall", dust.Position, 1.4, 500, 0.8)
				Sounds.at("YetiFar", (way * CF(0, 0, -60)).Position, 1, 900)
				smoke.Rate = 70
				Eyes.shake = math.max(Eyes.shake, 0.9)
			end
			-- from behind them, low, and it stays behind while they run into the light
			return CFrame.lookAt((way * CF(3.5 - 0.35 * t, -3.4 + 0.1 * t, -4 + 2.6 * t)).Position, (way * CF(0, -3.6, 30)).Position)
		end)
	end
end
Films.East, Films.West = through(1), through(2)

-- Nobody came out. Their tracks go up to the shut tunnel and end where he stands, bent over the last one. The wind fills them behind him. He straightens up, turns round,
-- sees one more, and roars
function Films.Lost(stage)
	local ramp = stage.ramp
	local way = stage.map.Props.Tunnel1.CFrame
	local STOOD = -15 -- studs before the tunnel
	local rays = RaycastParams.new()
	rays.FilterType, rays.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local prints = {}
	for k = 1, 16 do
		local at = (way * CF((k % 2 * 2 - 1) * 0.55 + math.sin(k * 0.5) * 0.8, 0, STOOD - 3.4 - k * 1.55)).Position
		local hit = workspace:Raycast(at + V3(0, 8, 0), V3(0, -40, 0), rays)
		if hit then
			local on = CFrame.lookAt(hit.Position, hit.Position - way.LookVector, hit.Normal)
			local foot = {}
			for n, s in { { V3(0.78, 0.09, 1.2), -0.35 }, { V3(0.6, 0.09, 0.8), 0.62 } } do -- the sole and the heel of a boot
				local p = stage.point(s[1], hit.Position)
				p.Color, p.Material, p.Transparency = Color3.fromRGB(84, 95, 120), Enum.Material.SmoothPlastic, 0.2
				p.CFrame = on * CF(0, 0.02, s[2])
				local round = Instance.new("SpecialMesh")
				round.MeshType, round.Parent = Enum.MeshType.Sphere, p
				foot[n] = p
			end
			table.insert(prints, foot)
		end
	end
	local at = stage.floor((way * CF(0.4, -6, STOOD)).Position, 6)
	local eye = stage.floor((way * CF(4.6, -6, STOOD - 17.5)).Position, 6) + V3(0, 3.1, 0)
	local him = stage.actor(at, (way * CF(0, 0, 0)).Position)
	him.pose("Track")
	him.settle(1.5)
	local drift = stage.point(V3(24, 1, 34), (way * CF(0, -7, STOOD - 6)).Position)
	stage.cloud(drift, Color3.fromRGB(222, 230, 244), 20, 7, 3, 2.4)
	local gust = stage.cloud(stage.point(V3(5, 5, 5), at + V3(0, 5, 0)), Color3.fromRGB(150, 162, 188), 0, 8, 14, 1.5) -- darker than the snow: lit by the lamp behind him it burned the wall white
	stage.lamp(Color3.fromRGB(160, 184, 226), 34, 1, (way * CF(-9, 5, STOOD - 9)).Position)
	stage.lamp(Color3.fromRGB(190, 206, 236), 24, 0.5, (way * CF(8, 6, STOOD + 7)).Position) -- the outline of his fur
	local cue = stage.cues({
		{ 0.2, function() Sounds.at("YetiSniff", at, 0.9, 200) end },
		{ 2.1, function() him.pose("Tall") end },
		{ 4.4, function()
			him.pose(nil)
			him.act("Bellow")
			Sounds.at("YetiRoar", at, 1, 500)
		end },
		{ 4.75, function() gust:Emit(16) end },
		{ 6.5, function() him.pose("Loom") end },
	})
	Sounds.play("EerieWind", 0.6)
	stage.stays()
	stage.each(function(t)
		cue(t)
		for k, p in prints do -- the wind takes the ones behind him first
			local gone = math.clamp((t - 0.9 - (#prints - k) * 0.24) / 0.9, 0, 1)
			p[1].Transparency, p[2].Transparency = 0.2 + 0.8 * gone, 0.2 + 0.8 * gone
		end
		local turn = math.pi * ramp(t, 2.6, 4.1)
		local to = CFrame.lookAt(at * V3(1, 0, 1), eye * V3(1, 0, 1))
		him.go(at, (to * ANG(0, math.pi - turn, 0)).LookVector)
		him.look(t > 2.8 and eye or nil)
		if t > 4.8 and t < 6.2 then
			Eyes.shake = math.max(Eyes.shake, 0.35 * (1 - ramp(t, 5.4, 6.2)))
		end
		local k = ramp(t, 0, 5)
		return CFrame.lookAt(eye:Lerp(at + V3(0, 3.1, 0), 0.16 * k), at + V3(0, 3.6 + 1.2 * k, 0))
	end)
end

Films.Out = Films.East -- if the scenario hasn't said which

return Films
