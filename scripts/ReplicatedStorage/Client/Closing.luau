--[[ The closing film: how the night ended, in a few seconds, on the map as it is (Brady, 26 Dec 2026: "a closing cinematic that shows the resolution, but it should
     be p short"). It comes between the hunt and the results. Everybody sees it, the monster too; Hud is off meanwhile (Eyes.shot).
     To give a monster one:
       1. Config.Cryptids.<Id>.Closing = 7, the seconds. Without that line the round goes straight on to the results
          ClosingLost = seconds of the one where the monster has won, if they differ
       2. the module Client/Closings/<Id>: returns { <how> = function(stage) .. end, Lost = function(stage) .. end }
          how = kit.closing, set by the scenario before it ends ("Out" if it sets nothing), "Lost" = nobody got out
       3. where it is shot: Shared/Stages. The world is loaded around that place before the picture comes (streaming)
       To look at one without playing the round, on the server: game.ReplicatedStorage.Remotes.Effect:FireAllClients("Closing", id, how)
     Brady, 29 Dec 2026, about the ones where the monster wins: "rn its js a random camera angel and the model disappears or smth". So, for all of them:
       - It begins with Config.ClosingLead seconds of black in which only sounds are heard. The film stands at t = 0 meanwhile with its camera in place: lamps
         need about 2.3 s until they burn after a jump that far (method/light-after-a-jump.md), and the ground has to come in
       - Nobody who is really on the map is in the picture: not the monster, not the dead. Only what the film puts there
       - What the monster's own player saw last (Client/KillCam) lets go of the camera at once
       - When its time is over the last picture stays, and behind the results he goes on breathing: stage.stays(). Without it the screen is black behind them
       - A monster that has won is in the picture from the first frame to the last
     stage.at(x, y, z)               a place on the map, from its middle
     stage.each(fn)                  fn(t) every frame until it is over, t = seconds. It returns the camera's CFrame. Call it last
     stage.riders(seats, floor)      pictures of whoever got away (the real ones are out of sight). seats = CFrames as in stage.at with height 0, floor = the height
                                     of the ground under them. Gives { { model, cframe }, .. }: move them with r[1]:PivotTo(..)
     stage.monster(at, facing)       a picture of tonight's monster standing there, or nil
     stage.actor(at, facing)         the same, but he moves by himself like the actors of the opening films (Client/Bodies). Its answer has .model, .high,
                                     .go(place, way), .look(place or nil), .pose(name or nil), .act(name)
     stage.caught(n)                 up to n of the people he got, as copies that anybody can see again. The last one who was caught comes first
     stage.point(size, at)           an unseen part, for smoke and sound        stage.cloud(part, color, rate, size, speed, life)    smoke or snow
     stage.lamp(color, range, power, at)    a light of the film that comes up slowly, once lamps burn there. Gives its part, its light and set(power)
     stage.floor(place, from)        the ground under a place: what you can stand on
     stage.own(thing)                is gone when the film is over ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Bodies = require(script.Parent.Bodies)
local Looks = require(ReplicatedStorage.Shared.Looks)
local V3, CF = Vector3.new, CFrame.new
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local Closing = {}
local LEAD = View.Config.ClosingLead
local WAKES, BURNS = 1.1, 2.1 -- seconds of the film: a lamp of the film begins to glow, and has its full power

local function point(size, at)
	return (View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size, Position = at }, workspace))
end
local function cloud(p, color, rate, size, speed, life)
	return View.make("ParticleEmitter", { Texture = SMOKE, Color = ColorSequence.new(color), LightInfluence = 1, Rate = rate, Lifetime = NumberRange.new(life * 0.6, life), Speed = NumberRange.new(speed * 0.5, speed), SpreadAngle = Vector2.new(26, 26), Drag = 1,
		EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), Size = NumberSequence.new(size * 0.35, size),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.62), NumberSequenceKeypoint.new(1, 1) }) }, p)
end

-- Somebody of the round as a picture: whole again, whatever became of the real one. Whoever was carried off had been made invisible by the server (Game/Actors, goLimp),
-- so in the Skinwalker's ending two flashlights hung in the air (Brady, 29 Dec 2026)
function Closing.copy(char)
	local was = char.Archivable
	char.Archivable = true
	local m = char:Clone()
	char.Archivable = was
	for name in m:GetAttributes() do -- or the other scripts take it for a player
		m:SetAttribute(name, nil)
	end
	m:SetAttribute("Copy", true) -- Client/Story doesn't write it into the list
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("Light") or d:IsA("Highlight") or d:IsA("ProximityPrompt") or d:IsA("BallSocketConstraint") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.LocalTransparencyModifier, d.CanCollide, d.CanQuery, d.CanTouch, d.Anchored = 0, false, false, false, d == m.PrimaryPart
			d.Transparency = d:GetAttribute("Whole") or d.Transparency
		elseif d:IsA("Decal") then
			d.LocalTransparencyModifier, d.Transparency = 0, d:GetAttribute("Whole") or d.Transparency
		elseif d:IsA("AnimationConstraint") then -- whoever died had let go of them
			d.Enabled = true
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.EvaluateStateMachine, hum.RequiresNeck, hum.BreakJointsOnDeath = false, false, false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	return m
end

----------------------------------------------------------------
-- Its own black over everything of the round, under the results (Story, 20)
local veil = View.make("Frame", { BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, View.screen("ClosingVeil", 19, true))
local function black(much)
	veil.BackgroundTransparency, veil.Visible = 1 - much, much > 0.002
end

-- Everybody who is really on the map, out of the picture. Other scripts show them again every frame (KillCam, Disguise, Bodies), so this comes after them, every frame
local function cast()
	local real = {}
	for _, m in workspace:GetChildren() do
		if m:IsA("Model") and (m:GetAttribute("Role") or m.Name == "Frozen" or m.Name == "ShedSkin") then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					table.insert(real, d)
				end
			end
		end
	end
	return real
end

local playing = 0
Closing.on = false
function Closing.play(id, how)
	local map, films = View.map(), script.Parent.Closings:FindFirstChild(id)
	films = films and require(films)
	local film = films and (films[how] or how ~= "Lost" and films.Out)
	if not map or not film or View.hall then -- whoever walks about in the hall didn't watch the round either
		return
	end
	playing += 1
	Closing.on, View.closing = true, true
	black(1)
	local mine, things = playing, {}
	local long, from = View.Config.closing(id, how), nil
	local real, stays = cast(), false
	local lamps = {}
	local stage = { map = map }
	function stage.stays()
		stays, View.closing = true, "stays"
	end
	function stage.ramp(t, a, b)
		local k = math.clamp((t - a) / (b - a), 0, 1)
		return k * k * (3 - 2 * k)
	end
	function stage.cues(list) -- { { second, fn }, .. }: each thing once, when its second has come
		local at = 1
		return function(t)
			while list[at] and t >= list[at][1] do
				list[at][2]()
				at += 1
			end
		end
	end
	function stage.at(x, y, z)
		return map.WorldPivot.Position + V3(x, y, z)
	end
	function stage.own(thing)
		table.insert(things, thing)
		return thing
	end
	function stage.point(size, at)
		return stage.own(point(size, at))
	end
	stage.cloud = cloud
	function stage.lamp(color, range, power, at)
		local p = stage.point(Vector3.one * 0.2, at or stage.at(0, 0, 0))
		local light = View.make("PointLight", { Color = color, Range = range, Brightness = 0, Shadows = false }, p)
		local l = { light = light, power = power }
		table.insert(lamps, l)
		return p, light, function(new)
			l.power = new
		end
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map, workspace.Terrain }
	params.RespectCanCollide, params.IgnoreWater = true, true
	function stage.floor(place, above)
		local up = above or 4
		local hit = workspace:Raycast(place + V3(0, up, 0), V3(0, -up - 16, 0), params)
		return V3(place.X, hit and hit.Position.Y or place.Y, place.Z)
	end
	function stage.actor(at, facing)
		local m = stage.monster(at, facing)
		if not m then
			return nil
		end
		m:SetAttribute("CryptidId", id)
		m:SetAttribute("Actor", true)
		Bodies.extra[m] = true -- from here on Bodies.step moves it, like the actors of the opening film
		stage.own({ Destroy = function()
			Bodies.extra[m] = nil
		end })
		local hum = m:FindFirstChildOfClass("Humanoid")
		local him = { model = m, high = (hum and hum.HipHeight or 0) + m.PrimaryPart.Size.Y / 2 }
		function him.go(place, way)
			local floor = stage.floor(V3(place.X, him.y or place.Y, place.Z))
			him.y = him.y and him.y + (floor.Y - him.y) * 0.35 or floor.Y
			m:PivotTo(CFrame.lookAlong(V3(place.X, him.y + him.high, place.Z), (way * V3(1, 0, 1)).Unit))
		end
		function him.look(place)
			m:SetAttribute("LookAt", place)
		end
		function him.pose(name)
			m:SetAttribute("Pose", name)
		end
		function him.act(name, speed)
			Bodies.play(m, name, speed)
		end
		function him.settle(seconds) -- he stands as he should when the picture comes
			Bodies.cut(m)
			for _ = 1, math.ceil(seconds * 30) do
				Bodies.one(m, 1 / 30)
			end
		end
		him.go(at, facing - at)
		return him
	end
	function stage.caught(most)
		local list, out = View.actors("Survivor"), {}
		table.sort(list, function(a, b) -- the last one first
			return (a:GetAttribute("DiedAt") or 0) > (b:GetAttribute("DiedAt") or 0)
		end)
		for _, char in list do
			if #out < most and char:FindFirstChildOfClass("Humanoid") and not char:GetAttribute("Out") then
				table.insert(out, stage.own(Closing.copy(char)))
			end
		end
		return out
	end
	function stage.monster(at, facing)
		local body = Looks.body(id, View.State:GetAttribute("Look"))
		if not body then
			return nil
		end
		local m = stage.own(body:Clone())
		local worn = View.cryptid() and View.cryptid():GetAttribute("Look") -- the look its player has chosen (Shared/Looks)
		if worn then
			pcall(Looks.wear, m, worn)
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BaseScript") or d:IsA("Sound") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CanCollide, d.CanQuery = false, false
			end
		end
		m.Name = "Shape"
		m.PrimaryPart.Anchored = true
		local hum = m:FindFirstChildOfClass("Humanoid")
		local up = V3(0, (hum and hum.HipHeight or 0) + m.PrimaryPart.Size.Y / 2, 0)
		m:PivotTo(CFrame.lookAt(at + up, V3(facing.X, at.Y + up.Y, facing.Z)))
		m.Parent = workspace
		return m
	end
	function stage.riders(seats, floor)
		local out = {}
		for _, char in View.actors("Survivor") do
			local seat = seats[#out + 1]
			if seat and (char:GetAttribute("Out") or how == "Dawn" and char:GetAttribute("Alive")) and char:FindFirstChildOfClass("Humanoid") then
				local m = Closing.copy(char)
				m.Name = "Rider"
				m.PrimaryPart.Anchored = true
				m.Parent = workspace
				local at = stage.at(0, 0, 0)
				table.insert(out, { stage.own(m), CF(at.X, floor + m:FindFirstChildOfClass("Humanoid").HipHeight + m.PrimaryPart.Size.Y / 2, at.Z) * seat })
			end
		end
		return out
	end
	-- words and keys of the hunt have no place in it. Hud goes by itself (Eyes.shot)
	local screens = {}
	for _, name in { "Calls", "Cues", "Senses", "Warn", "WarnEdge", "Faces", "HideEdge", "Breath", "Beat", "ChainLock", "Boxes", "Vault", "UsableEdges" } do
		local gui = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild(name)
		if gui then
			table.insert(screens, gui)
		end
	end
	local OPENS = { Beat = true, Boxes = true, Vault = true } -- shut until somebody uses them, and they open themselves. Switched on again here, the chest's menu stood in the next round
	local function show(on)
		for _, gui in screens do
			gui.Enabled = on and not OPENS[gui.Name]
		end
	end
	-- The film's clock stands at 0 for the seconds of black, then it runs
	function stage.each(fn)
		from = os.clock()
		local over = false
		local function done()
			RunService:UnbindFromRenderStep("CryptidsClosing")
			RunService:UnbindFromRenderStep("CryptidsClosingLast")
			Eyes.shot, Closing.on, View.closing = nil, false, nil
			show(true)
			black(0)
			for _, d in real do
				d.LocalTransparencyModifier = 0
			end
		end
		RunService:BindToRenderStep("CryptidsClosing", Enum.RenderPriority.Camera.Value - 2, function()
			local now = os.clock() - from
			local phase = View.phase()
			local results = phase == "Results"
			if mine ~= playing or not map.Parent or phase ~= "Hunt" and not results or not results and now > LEAD + long + 3 then
				if mine == playing then
					done()
				end
				for _, d in things do
					d:Destroy()
				end
				return
			end
			show(false)
			local t = math.max(0, now - LEAD)
			if over then
				return
			end
			for _, l in lamps do
				local k = math.clamp((t - WAKES) / (BURNS - WAKES), 0, 1)
				l.light.Brightness = l.power * k * k * (3 - 2 * k)
			end
			Eyes.shot = fn(t)
			local skipped = View.State:GetAttribute("SkipAt") or 0
			local gone = skipped > 0 and (workspace:GetServerTimeNow() - skipped) / (View.Config.Skip.Fade * 0.8) or 0
			local out = stays and 0 or (t - long + 0.4) / 0.35 -- a film that doesn't stay goes dark, and stays dark behind the results
			black(math.clamp(math.max(1 - (now - LEAD + 0.15) / 0.6, out, results and not stays and 1 or 0, results and 0 or gone), 0, 1))
			if results and not stays then -- nobody sees it any more
				over = true
				for _, d in things do
					d:Destroy()
				end
				table.clear(things)
			end
		end)
		RunService:BindToRenderStep("CryptidsClosingLast", Enum.RenderPriority.Last.Value - 1, function()
			for _, d in real do
				d.LocalTransparencyModifier = 1
			end
		end)
	end
	local ok, err = pcall(film, stage)
	if not ok or not from then -- something isn't where it should be: rather no film than a camera anywhere
		warn("The closing film stopped: " .. id .. " " .. tostring(how) .. ": " .. tostring(err))
		for _, d in things do
			d:Destroy()
		end
		table.clear(things)
		playing += 1
		mine = playing
		stage.each(function()
			return workspace.CurrentCamera.CFrame
		end)
		black(1)
	end
end

return Closing
