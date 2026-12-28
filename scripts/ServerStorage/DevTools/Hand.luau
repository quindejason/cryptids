--[[ Short commands for trying things out in a playtest in Studio. Never in a live game.
       1. Server:  require(game.ServerStorage.DevTools.Hand:Clone()).server()
       2. Client:  _G.H = require(game.ReplicatedStorage:WaitForChild("Hand"))
     H.round(id, role, bots, peace)   a round with this monster, straight to the hunt
     H.go(at, look)                   walk there (by the dev menu), and look at something
     H.press(part, seconds)           hold the button on it
     H.hide(i, true) / H.box(i, true) go to a hiding place or a chest (and use it)
     H.stand(at, look)                put your own body on the ground there, facing look (as the monster)
     H.kill(d)                        a hurt bot d studs in front of you, and a blow. Returns after the kill
     H.kills(4)                       four whole kills, at walls and on slopes it finds by itself. Film it with video_capture
     H.finisher(at, look)             one finisher (without at: in the open) and the frames in which its camera jumps most
     H.show(eye)                      as the monster: stand, walk, run, stop, turn, strike, ability, filmed from outside. H.watch(eye) = only the camera
     H.ask(what, ...)                 the server's part: "victim" d, "monster" eye d anchored, "walks" from to speed, "free" ]]
local H = {}
local FLAT = Vector3.new(1, 0, 1)

local function ground(at, without)
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = without
	return workspace:Raycast(at + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), rp)
end
local function onto(m, at, look)
	local root = m.PrimaryPart
	local p = at + Vector3.new(0, m.Humanoid.HipHeight + root.Size.Y / 2 + 0.1, 0)
	m:PivotTo(CFrame.lookAlong(p, look) * root.CFrame:ToObjectSpace(m:GetPivot()))
end

function H.server()
	local copy = script:Clone()
	copy.Name, copy.Parent = "Hand", game.ReplicatedStorage
	local f = Instance.new("RemoteFunction")
	f.Name, f.Parent = "HandAsk", game.ReplicatedStorage
	local Do = {}
	function Do.victim(player, d, whole) -- the first bot that is hurt (whole = that isn't)
		local me = player.Character
		local root = me.PrimaryPart
		local all = {}
		for _, m in workspace:GetChildren() do
			if m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") and m ~= me then
				table.insert(all, m)
			end
		end
		table.sort(all, function(a, b) -- one with a flare would use it
			local function armed(m)
				return (m:GetAttribute("Flares") or 0) + (m:GetAttribute("Charm") and 1 or 0)
			end
			return armed(a) < armed(b)
		end)
		for _, m in all do
			if (whole or m:GetAttribute("Hurt")) and not m:GetAttribute("BeingKilled") and m ~= me then
				local g = ground((root.CFrame * CFrame.new(0, 0, -d)).Position, { me, m })
				if not g then
					return "no ground"
				end
				for i, other in all do -- nobody comes to help
					if other ~= m and not other:GetAttribute("BeingKilled") then
						other.PrimaryPart.Anchored = true
						other:PivotTo(root.CFrame * CFrame.new(i * 6, 160, 90))
					end
				end
				m.PrimaryPart.Anchored = true
				onto(m, g.Position, -root.CFrame.LookVector * FLAT)
				task.delay(1.2, function()
					if m.PrimaryPart then
						m.PrimaryPart.Anchored = false
					end
				end)
				return m.Name
			end
		end
		return "nobody"
	end
	function Do.monster(_, eye, d, anchored) -- the bot monster d studs in front of eye, looking at it
		local m = workspace.Cryptid
		local look = (eye.LookVector * FLAT).Unit
		local g = ground(eye.Position + look * d - Vector3.new(0, 3, 0), { m })
		m.PrimaryPart.Anchored = anchored
		onto(m, g.Position, -look)
	end
	function Do.walks(_, from, to, speed) -- it stands at from (nil = where it is) and walks to that point, also while TestPeace keeps it still
		local m = workspace.Cryptid
		local hum, root = m.Humanoid, m.PrimaryPart
		root.Anchored = false
		if from then
			onto(m, from, ((to - from) * FLAT).Unit)
		end
		local til, c = os.clock() + 8, nil
		c = game:GetService("RunService").PreSimulation:Connect(function()
			local d = (to - root.Position) * FLAT
			local there = d.Magnitude < 0.6 or os.clock() > til or not m.Parent
			hum.WalkSpeed = speed
			hum:Move(there and Vector3.zero or d.Unit)
			if there then
				c:Disconnect()
			end
		end)
	end
	function Do.free()
		workspace.Cryptid.PrimaryPart.Anchored = false
	end
	f.OnServerInvoke = function(player, what, ...)
		return Do[what](player, ...)
	end
	return "ok"
end
if game:GetService("RunService"):IsServer() then
	return H
end

local lp = game.Players.LocalPlayer
local dev, St = game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Dev"), game.ReplicatedStorage:WaitForChild("State")
function H.ask(...)
	return game.ReplicatedStorage:WaitForChild("HandAsk"):InvokeServer(...)
end
function H.round(id, role, bots, peace)
	for _ = 1, 40 do
		if St:GetAttribute("Phase") then
			break
		end
		task.wait(0.5)
	end
	if St:GetAttribute("Phase") == "Hunt" then
		dev:FireServer("Stop", "Survivors")
		repeat
			task.wait(0.3)
		until St:GetAttribute("Phase") ~= "Hunt" and St:GetAttribute("Phase") ~= "Results"
	end
	for k, v in { TestCryptid = id, TestRole = role, TestSurvivors = bots, TestBots = true, TestSkipCutscene = true, TestQuick = true, TestPeace = peace and true or false } do
		dev:FireServer("Set", k, v)
	end
	task.wait(0.3)
	dev:FireServer("Start")
	local t = os.clock()
	repeat
		task.wait(0.3)
	until (St:GetAttribute("Phase") == "Hunt" and St:GetAttribute("Cryptid") == id and lp.Character and lp.Character:GetAttribute("Role")) or os.clock() - t > 70
	return `{St:GetAttribute("Phase")} {St:GetAttribute("Cryptid")} {lp.Character and lp.Character:GetAttribute("Role")} {math.floor(os.clock() - t)}s`
end
function H.look(at)
	-- Just before the camera's own step: as a monster, Client/MonsterView puts its picture back at the start of every frame
	local c, run = workspace.CurrentCamera, game:GetService("RunService")
	run:BindToRenderStep("HandLook", Enum.RenderPriority.Camera.Value - 1, function()
		c.CFrame = CFrame.lookAt(c.CFrame.Position, at)
	end)
	task.wait(0.15)
	run:UnbindFromRenderStep("HandLook")
end
function H.go(at, look)
	dev:FireServer("Go", at)
	local t = os.clock()
	repeat
		task.wait(0.1)
	until (lp.Character.PrimaryPart.Position - at).Magnitude < 6 or os.clock() - t > 4
	task.wait(0.8)
	if look then
		H.look(look)
		task.wait(0.4)
	end
	return tostring(lp.Character.PrimaryPart.Position)
end
function H.press(part, seconds)
	local p = part:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not p then
		return "no prompt"
	end
	p:InputHoldBegin()
	task.wait(seconds or 0.5)
	p:InputHoldEnd()
	return "pressed " .. p.ActionText
end
function H.hide(i, press)
	local b = workspace.ActiveMap.Props["Hide" .. i]
	H.go(b:GetAttribute("Out").Position + Vector3.new(0, 3.2, 0), b.Position)
	local s = press and H.press(b) or ""
	task.wait(1.6)
	return `{b.Name} {b:GetAttribute("Kind")} {s} hiding {lp.Character:GetAttribute("Hiding")}`
end
function H.box(i, press)
	local b = workspace.ActiveMap.Props["Box" .. i]
	H.go((b.CFrame * CFrame.new(0, 0, -3.5)).Position, b.Position)
	return press and H.press(b) or ""
end
function H.stand(at, look)
	local c = lp.Character
	local g = ground(at, { c })
	look = (look * FLAT).Unit
	H.look(workspace.CurrentCamera.CFrame.Position + look * 50)
	onto(c, g.Position, look)
	c.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
	task.wait(0.7)
	return `{c.PrimaryPart.Position} looks {c.PrimaryPart.CFrame.LookVector} on {g.Instance.Name}`
end
function H.strike()
	local a = game.ReplicatedStorage.Inputs.Cryptid.Attack
	a:Fire(true)
	task.wait()
	a:Fire(false)
end
function H.kill(d)
	local c = lp.Character
	local who = H.ask("victim", d or 3.5)
	task.wait(0.25)
	H.strike()
	task.wait(1)
	local k = c:GetAttribute("Killing")
	local at = c.PrimaryPart.Position
	local t = os.clock()
	while c:GetAttribute("Killing") and os.clock() - t < 9 do
		task.wait(0.05)
	end
	return `{who}: killing {k}, over after {math.round((os.clock() - t + 1) * 10) / 10}s, moved {math.round((c.PrimaryPart.Position - at).Magnitude * 10) / 10}`
end
-- Places on this map where a kill is hard to show: right at a wall, and on a slope.
function H.spots(many)
	local rng, walls, slopes = Random.new(7), {}, {}
	local mid = workspace.ActiveMap:GetPivot().Position
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	for _ = 1, 4000 do
		if #walls >= many and #slopes >= many then
			break
		end
		local at = Vector3.new(mid.X + rng:NextNumber(-220, 220), 0, mid.Z + rng:NextNumber(-220, 220))
		local g = workspace:Raycast(at + Vector3.new(0, 90, 0), Vector3.new(0, -200, 0), rp)
		if g and g.Instance:IsA("Terrain") and g.Material ~= Enum.Material.Water then
			local a = rng:NextNumber(0, math.pi * 2)
			local way = Vector3.new(math.cos(a), 0, math.sin(a))
			local hit = workspace:Raycast(g.Position + Vector3.new(0, 4, 0), way * 9, rp)
			if g.Normal.Y > 0.97 and hit and hit.Distance > 6 and math.abs(hit.Normal.Y) < 0.1 and hit.Instance.Size.Y > 6 and #walls < many then
				table.insert(walls, { g.Position, way, "wall " .. hit.Instance.Name })
			elseif g.Normal.Y < 0.86 and g.Normal.Y > 0.72 and not hit and #slopes < many then
				table.insert(slopes, { g.Position, #slopes % 2 == 0 and g.Normal or -g.Normal, "slope" })
			end
		end
	end
	return walls, slopes
end
function H.kills(many)
	local walls, slopes = H.spots(many)
	local out = {}
	for i = 1, many do
		local s = (i % 2 == 1 and walls or slopes)[math.ceil(i / 2)]
		if s then
			table.insert(out, s[3] .. " " .. H.stand(s[1], s[2]))
			H.ask("victim", 3.5, true)
			task.wait(0.2)
			H.strike()
			task.wait(3.2)
			table.insert(out, H.kill(3.5))
			task.wait(4.4) -- until it can grab again
		end
	end
	return table.concat(out, "\n")
end
function H.ready() -- until it can strike again
	local c = lp.Character
	repeat
		task.wait(0.05)
	until workspace:GetServerTimeNow() > (c:GetAttribute("AttackReadyAt") or 0) + 0.15 and not c:GetAttribute("Killing") and not c:GetAttribute("Stunned")
end
-- Level ground with nothing around it
function H.open()
	local mid, best, room, rng = workspace.ActiveMap:GetPivot().Position, nil, 0, Random.new(3)
	for _ = 1, 600 do
		local g = workspace:Raycast(Vector3.new(mid.X + rng:NextNumber(-180, 180), mid.Y + 90, mid.Z + rng:NextNumber(-180, 180)), Vector3.new(0, -200, 0))
		if g and g.Instance:IsA("Terrain") and g.Material ~= Enum.Material.Water and g.Normal.Y > 0.98 then
			local least = 30
			for i = 0, 11 do
				local h = workspace:Raycast(g.Position + Vector3.new(0, 3, 0), Vector3.new(math.cos(i * math.pi / 6), 0, math.sin(i * math.pi / 6)) * 30)
				least = math.min(least, h and h.Distance or 30)
			end
			if least > room then
				best, room = g.Position, least
			end
		end
	end
	return best
end
-- One finisher, and the frames in which its camera jumps most
function H.finisher(at, look, lines)
	dev:FireServer("Set", "TestPeace", false)
	local c, cam = lp.Character, workspace.CurrentCamera
	if not at then
		at, look = H.open(), Vector3.xAxis
	end
	local log, last, t0 = {}, nil, nil
	local con = game:GetService("RunService").RenderStepped:Connect(function(dt)
		local cf = cam.CFrame
		t0 = t0 or c:GetAttribute("Killing") and os.clock() or nil
		if last and t0 then
			local _, a = (last:Inverse() * cf).Rotation:ToAxisAngle()
			table.insert(log, { os.clock() - t0, (cf.Position - last.Position).Magnitude, math.deg(a), dt, c.UpperTorso.LocalTransparencyModifier })
		end
		last = cf
	end)
	H.ready()
	H.stand(at, look)
	if H.ask("victim", 3.5) == "nobody" then
		H.ask("victim", 3.5, true)
		task.wait(0.25)
		H.strike()
		task.wait(1.4)
		H.ready()
		H.stand(at, look)
	end
	local k = H.kill(3.5)
	task.wait(1)
	con:Disconnect()
	table.sort(log, function(a, b)
		return a[2] + a[3] * 0.2 > b[2] + b[3] * 0.2
	end)
	local out = { k }
	for i = 1, math.min(lines or 6, #log) do
		table.insert(out, string.format("%.2f s: %.2f studs, %.1f degrees in one frame of %.0f ms, body %.2f", log[i][1], log[i][2], log[i][3], log[i][4] * 1000, 1 - log[i][5]))
	end
	return table.concat(out, "\n")
end
-- As a survivor: the finisher through your own eyes. Returns how long it held you
function H.caught()
	local c = lp.Character
	dev:FireServer("Kill", true)
	local t = os.clock()
	repeat
		task.wait()
	until c:GetAttribute("BeingKilled") or os.clock() - t > 5
	local from = os.clock()
	while c:GetAttribute("BeingKilled") and os.clock() - from < 9 do
		task.wait()
	end
	return string.format("waited %.1f, held %.1f", from - t, os.clock() - from)
end
-- Films your own body from outside: eye = from where, seen from its middle and looking along +X, whatever the game's camera does. nil = back
function H.watch(eye)
	local RunService = game:GetService("RunService")
	RunService:UnbindFromRenderStep("Watch")
	workspace.CurrentCamera.FieldOfView = 70
	local gui = lp.PlayerGui
	for _, g in gui:GetChildren() do -- nothing written over the picture
		if g:IsA("ScreenGui") and (eye and g.Enabled or g:GetAttribute("Watched")) then
			g:SetAttribute("Watched", eye and true or nil)
			g.Enabled = not eye
		end
	end
	local lamp = workspace:FindFirstChild("WatchLamp")
	if lamp then
		lamp:Destroy()
	end
	if not eye then
		for _, x in workspace.CurrentCamera:GetDescendants() do
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = 0
			end
		end
		return
	end
	lamp = Instance.new("Part") -- bright enough to judge a pose
	lamp.Name, lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.Transparency, lamp.Size = "WatchLamp", true, false, false, 1, Vector3.one
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows, light.Parent = 45, 0.7, false, lamp
	lamp.Parent = workspace
	RunService:BindToRenderStep("Watch", 3000, function()
		local c, cam = lp.Character, workspace.CurrentCamera
		local f = CFrame.lookAlong(c.PrimaryPart.Position, Vector3.xAxis)
		cam.CFrame, cam.FieldOfView = CFrame.lookAt(f * eye, f * Vector3.new(0, -0.8, 0)), 50
		local mask = c:GetAttribute("Masked") and c:FindFirstChild("Mask") -- the Skinwalker as somebody else: only the copy
		for _, p in c:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = mask and not p:IsDescendantOf(mask) and 1 or 0
			end
		end
		lamp.CFrame = cam.CFrame * CFrame.new(3, 4, 0)
		for _, x in cam:GetDescendants() do -- its own arms, which only its own eyes see
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = 1
			end
		end
	end)
end
-- As the monster: stands, walks, runs, stops, turns, strikes at nothing (standing and running), uses the ability. Returns when each began
function H.show(eye, at)
	local Action = game:GetService("ReplicatedStorage").Remotes.Action
	local c = lp.Character
	local hum = c:FindFirstChildOfClass("Humanoid")
	at = at or H.open()
	H.ready()
	H.stand(at - Vector3.xAxis * 14, Vector3.xAxis)
	H.watch(eye)
	local t0, said = os.clock(), {}
	local function part(name, seconds)
		table.insert(said, string.format("%s %.1f", name, os.clock() - t0))
		task.wait(seconds)
	end
	part("stand", 1.2)
	hum:MoveTo(at)
	part("walk", 1.6)
	Action:FireServer("Sprint", true)
	hum:MoveTo(at + Vector3.xAxis * 18)
	part("run", 1.2)
	hum:MoveTo(c.PrimaryPart.Position)
	Action:FireServer("Sprint", false)
	part("stop", 0.8)
	H.strike()
	part("swing", 1.4)
	H.ready()
	hum:MoveTo(at - Vector3.xAxis * 14)
	part("turn", 1)
	H.strike()
	part("swing walking", 1.6)
	H.ready()
	H.stand(at, Vector3.xAxis)
	part("stand", 0.4)
	Action:FireServer("Ability")
	part("ability", 5)
	H.watch(nil)
	return table.concat(said, "  ")
end
return H
