--[[ Every noise of a survivor as the monster gets it, in one table (Brady, 30 Dec 2026, 14:22 ET: "double check that every sound is working properly at its distance, with directional audio, real
     noises taht scale in volume, and visual indicators"). In Play, you are the monster, few bots, peace:
       Server:  require(game.ServerStorage.DevTools.HearCheck:Clone()).server()      also puts Signs' bench there
       Client:  local K = require(game.ReplicatedStorage:WaitForChild("HearCheck"))   K.open() finds an open place   K.once()   K.feet()   K.tasks(2)   then K.report()
     K.once: whatever makes one noise at one moment, sent by the server exactly as the game sends it (every piece of every job, misses, finished jobs, exit jobs, hiding, breath, climbing).
     K.feet: a stand-in without a mind walks, runs, runs tired and creeps to and fro.    K.tasks(n): real bots at n real jobs of tonight's map, he stands at the distances.
     K.listen(40): whatever is told in a round or a bot hunt meanwhile: words, distance, range, level.
     Six cases each: close before him, half way left, right and behind, just inside (0.93) and just outside (1.07) of the range. Level: rms of the loudest 0.3 s at his ear, left and right apart, by a
     listener of its own. A row is wrong (!!) if something isn't heard or shown inside, is heard or shown outside, comes from the wrong side, or isn't quieter further off. ]]
local RS = game:GetService("ReplicatedStorage")
local K = { rows = {} }

if game:GetService("RunService"):IsServer() then
	function K.server()
		if not RS:FindFirstChild("SignBench") then
			local b = Instance.new("BindableEvent")
			b.Name, b.Parent = "SignBench", RS
		end
		local ask = Instance.new("RemoteFunction")
		ask.Name, ask.Parent = "HearAsk", RS
		local doll, link
		local Do = {}
		function Do.fire(player, ...)
			RS.Remotes.Effect:FireClient(player, ...)
		end
		function Do.doll(_, at, side)
			if not doll then
				local from
				for _, m in workspace:GetChildren() do
					from = from or m:IsA("Model") and m:GetAttribute("Role") == "Survivor" and m.PrimaryPart and not m:GetAttribute("Hiding") and m
				end
				from.Archivable = true
				doll = from:Clone()
				doll.Name = "HearDoll"
				for _, d in doll:GetDescendants() do
					if d:IsA("BaseScript") then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.Anchored = false
					end
				end
				doll.Parent = workspace
			end
			doll:PivotTo(CFrame.lookAlong(at, side))
			pcall(function()
				doll.PrimaryPart:SetNetworkOwner(nil)
			end)
			doll:SetAttribute("HearAt", at)
			doll:SetAttribute("HearSide", side)
			return doll
		end
		function Do.walk(_, speed, attributes)
			for _, n in { "Crouch", "Sprinting", "Puffed" } do
				doll:SetAttribute(n, attributes[n])
			end
			if link then
				link:Disconnect()
			end
			local sign, hum = 1, doll:FindFirstChildOfClass("Humanoid")
			link = game:GetService("RunService").Heartbeat:Connect(function()
				local off = (doll.PrimaryPart.Position - doll:GetAttribute("HearAt")):Dot(doll:GetAttribute("HearSide"))
				if off * sign > 5 then
					sign = -sign
				end
				hum.WalkSpeed = speed
				hum:Move(speed > 0 and doll:GetAttribute("HearSide") * sign or Vector3.zero)
			end)
		end
		function Do.gone()
			if link then
				link:Disconnect()
			end
			if doll then
				doll:Destroy()
				doll = nil
			end
		end
		ask.OnServerInvoke = function(player, what, ...)
			return Do[what](player, ...)
		end
		script:Clone().Parent = RS
		return "ready"
	end
	return K
end

local Config, Jobs, Large = require(RS.Shared.Config), require(RS.Shared.Jobs), require(RS.Shared.Large)
local N = Config.Noise
local me = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local CASES = { { "close", 0.12, 0 }, { "half, left", 0.5, 90 }, { "half, right", 0.5, -90 }, { "half, behind", 0.5, 180 }, { "just inside", 0.93, 0 }, { "just outside", 1.07, 0 } }
local FLOOR = 0.012 -- below that nobody hears it even on a still night

local signs = {}
RS:WaitForChild("SignBench").Event:Connect(function(text, at, far, range)
	table.insert(signs, { text = text, at = at, far = far, range = range, when = os.clock() })
end)

local function wire(from, to, pin)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance = from, to
	if pin then
		w.SourceName = pin
	end
	w.Parent = to
end
local ear, split, left, right
local function ears()
	if ear and ear.Parent then
		return
	end
	ear, split = Instance.new("AudioListener"), Instance.new("AudioChannelSplitter")
	ear.AudioInteractionGroup, ear.Parent = "HearCheck", camera
	split.Layout, split.Parent = Enum.AudioChannelLayout.Stereo, camera
	wire(ear, split)
	left, right = Instance.new("AudioAnalyzer"), Instance.new("AudioAnalyzer")
	for pin, a in { Left = left, Right = right } do
		a.SpectrumEnabled, a.Parent = false, camera
		wire(split, a, pin)
	end
end

-- What sounds near a place and what is shown, for so many seconds. moving: a body whose place counts instead
local function measure(at, seconds, moving, begin)
	ears()
	table.clear(signs)
	local mine, list, since, last, sounds = {}, {}, os.clock(), os.clock(), 0
	local arrow, shown
	local function take(e)
		if e:IsA("AudioEmitter") and not mine[e] and (e.AudioInteractionGroup == "" or e.AudioInteractionGroup == nil) then
			mine[e] = true
			sounds += 1
			e.AudioInteractionGroup = "HearCheck"
		end
	end
	local new = workspace.DescendantAdded:Connect(function(e)
		if e:IsA("AudioEmitter") then
			task.defer(function()
				local p = e.Parent
				while p and not p:IsA("BasePart") do
					p = p.Parent
				end
				if p and (moving and p:IsDescendantOf(moving) or not moving and (p.Position - at).Magnitude < 6) then
					take(e)
				end
			end)
		end
	end)
	if begin then
		begin()
	end
	while os.clock() - since < seconds do
		local now = os.clock()
		table.insert(list, { now, left.RmsLevel ^ 2 * (now - last), right.RmsLevel ^ 2 * (now - last) })
		last = now
		for _, w in me.PlayerGui.Cues:GetDescendants() do
			if w:IsA("TextLabel") and w.Text == "»" and w.Parent.Visible then
				local x = w.Parent.AbsolutePosition.X + w.Parent.AbsoluteSize.X / 2 - camera.ViewportSize.X / 2
				shown = true
				arrow = w.Visible and (x < -camera.ViewportSize.X * 0.15 and "left" or x > camera.ViewportSize.X * 0.15 and "right" or "middle") or "in the picture"
			end
		end
		task.wait()
	end
	new:Disconnect()
	local l, r = 0, 0
	for i = 1, #list, 2 do
		local a, b = 0, 0
		for k = i, #list do
			if list[k][1] - list[i][1] > 0.3 then
				break
			end
			a, b = a + list[k][2], b + list[k][3]
		end
		if a + b > l + r then
			l, r = a, b
		end
	end
	for e in mine do
		if e.Parent then
			e.AudioInteractionGroup = ""
		end
	end
	local sign
	for _, s in signs do
		sign = (s.at - (moving and moving.PrimaryPart.Position or at)).Magnitude < 16 and s or sign
	end
	return { level = math.sqrt((l + r) / 0.3), left = math.sqrt(l / 0.3), right = math.sqrt(r / 0.3), sounds = sounds, sign = sign, arrow = shown and arrow or nil }
end
K.measure = measure

local function ground(p)
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local hit = workspace:Raycast(p + Vector3.new(0, 150, 0), Vector3.new(0, -400, 0), ray)
	return hit and hit.Position
end
local function turn(at, degrees) -- the picture: degrees 0 = the place is before him, 90 = on his left
	local way = (at - camera.CFrame.Position) * Vector3.new(1, 0, 1)
	local look = CFrame.Angles(0, -math.rad(degrees), 0):VectorToWorldSpace(way.Unit)
	game:GetService("RunService"):UnbindFromRenderStep("HearLook")
	game:GetService("RunService"):BindToRenderStep("HearLook", Enum.RenderPriority.Camera.Value - 1, function()
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
	end)
	task.wait(0.15)
end
function K.free()
	game:GetService("RunService"):UnbindFromRenderStep("HearLook")
end
-- A place so far off with nothing large in between, or nil
local function open(from, far)
	for i = 0, 71 do
		local a = i * math.pi / 36
		local g = ground(from + Vector3.new(math.cos(a), 0, math.sin(a)) * far)
		if g then
			local at = g + Vector3.new(0, 2.5, 0)
			for _ = 1, 3 do -- so far from the eye, not over the ground
				local way = at - camera.CFrame.Position
				local flat = (way * Vector3.new(1, 0, 1)).Unit * math.sqrt(math.max(1, far * far - way.Y * way.Y))
				at = Vector3.new(camera.CFrame.Position.X + flat.X, at.Y, camera.CFrame.Position.Z + flat.Z)
			end
			if Large.between(from, at) == 0 then
				return at
			end
		end
	end
end
function K.open(far) -- goes where the most directions are open
	local middle = workspace.ActiveMap:GetAttribute("Centre") or workspace.ActiveMap.WorldPivot.Position
	local best, most = nil, -1
	for i = 1, 60 do
		local g = ground(middle + Vector3.new(math.random(-160, 160), 0, math.random(-160, 160)))
		if g then
			local n = 0
			for a = 1, 12 do
				local q = g + Vector3.new(math.cos(a * math.pi / 6), 0, math.sin(a * math.pi / 6)) * (far or 140)
				n += Large.between(g + Vector3.new(0, 3, 0), q + Vector3.new(0, 3, 0)) == 0 and 1 or 0
			end
			if n > most then
				best, most = g, n
			end
		end
	end
	RS.Remotes.Dev:FireServer("Go", best + Vector3.new(0, 4, 0))
	task.wait(2)
	return string.format("%d of 12 ways are open, at %s", most, tostring(me.Character.PrimaryPart.Position))
end

local function judge(name, range, got)
	local bad, line = {}, {}
	for _, c in CASES do
		local g = got[c[1]]
		if not g then
			table.insert(line, c[1] .. " -")
			continue
		end
		local side = g.left > g.right * 1.12 and "L" or g.right > g.left * 1.12 and "R" or "="
		table.insert(line, string.format("%s %d: %.3f%s %s", c[1], g.far, g.level, side, g.sign and g.arrow or g.sign and "sign" or "no sign"))
		if c[2] > 1 then
			if g.level > 0.004 or g.sign then
				table.insert(bad, "told outside")
			end
		else
			if g.level < FLOOR then
				table.insert(bad, "silent " .. c[1])
			end
			if not g.sign and range.sign ~= false then
				table.insert(bad, "no sign " .. c[1])
			end
			if g.sign and c[3] == 90 and g.arrow ~= "left" or g.sign and c[3] == -90 and g.arrow ~= "right" then
				table.insert(bad, "arrow " .. tostring(g.arrow) .. " " .. c[1])
			end
			if c[3] == 90 and side ~= "L" or c[3] == -90 and side ~= "R" then
				table.insert(bad, "ear " .. side .. " " .. c[1])
			end
		end
	end
	local a, b, c = got.close, got["half, left"], got["just inside"]
	if a and b and c and not (a.level > b.level * 1.05 and b.level > c.level * 1.02) then
		table.insert(bad, string.format("not even: %.3f %.3f %.3f", a.level, b.level, c.level))
	end
	table.insert(K.rows, string.format("%s %-34s %4d studs | %s%s", #bad > 0 and "!!" or "ok", name, range.far, table.concat(line, " | "), #bad > 0 and "  << " .. table.concat(bad, ", ") or ""))
end

local STEP = { Chime = { "Bell", 0.55, 1.3 }, Tune = { "Bell", 0.8, 1.3 }, BigBell = { "Bell", 1.2, 0.88 } } -- jobs whose noise the mission makes
local WORD = nil
local function list() -- { name, range in studs for him, function(at) that sends it, sign }
	local out, seen = {}, {}
	for id, job in Jobs do
		if type(job) == "table" and job.stages then
			local reach = Jobs.reach(job, RS.State)
			local sounds = {}
			for _, s in job.stages do
				if s.sound then
					sounds[s.sound] = { s.sound, 0.75 }
				end
			end
			if STEP[id] then
				sounds[STEP[id][1]] = STEP[id]
			end
			if next(sounds) == nil then
				sounds.Knock = { "Knock", 0.75 }
			end
			for name, s in sounds do
				local key = name .. (job.final and "F" or job.noisy and "N" or "") .. tostring(job.says)
				if not seen[key] then
					seen[key] = true
					table.insert(out, { (job.final and "exit " or job.noisy and "loud " or "") .. id .. ", " .. name, job.final and Config.final() or reach * N.Ear, function(at)
						return "Sound", name, at, job.final and 1.1 or s[2], job.final and N.Final or reach, s[3], job.says or N.Work[1]
					end })
				end
			end
		end
	end
	table.sort(out, function(a, b)
		return a[1] < b[1]
	end)
	local function add(...)
		table.insert(out, { ... })
	end
	add("missed check", N.Slip[2] * N.Ear, function(at)
		return "Slip", "Clank", at, 0
	end)
	add("finished job", N.Done * N.Ear, function(at)
		return "Sound", "Bell", at, 0.4, N.Done, 1.1, "A chime hangs still", true
	end)
	add("goes into hiding", N.Hide[2], function(at)
		return "Hides", "Rustle", at, false
	end)
	add("creeps into hiding", N.Hide[2] * N.Hide.Low, function(at)
		return "Hides", "Rustle", at, true
	end)
	return out
end
K.list = list

function K.once(from, to)
	for i, e in list() do
		if i < (from or 1) or i > (to or 1e3) then
			continue
		end
		local got = {}
		for _, c in CASES do
			local far = e[2] * c[2]
			local at = open(me.Character.PrimaryPart.Position, far)
			if at then
				turn(at, c[3])
				local g = measure(at, 1.35, nil, function()
					RS.HearAsk:InvokeServer("fire", e[3](at))
				end)
				g.far = (at - camera.CFrame.Position).Magnitude
				got[c[1]] = g
			end
		end
		judge(e[1], { far = e[2] }, got)
	end
	K.free()
	return K.report()
end

-- The stand-in: feet, climbing and breath
function K.feet()
	local S = Config.Survivor
	local V = S.Vault.Heard
	local carries = Config.carries(RS.State)
	local ways = {
		{ "runs", N.Run[2] * N.Ear * carries, S.Sprint or 19, { Sprinting = true } },
		{ "runs without breath", N.Run[2] * N.Run.Tired * N.Ear * carries, S.Jog, { Puffed = true } },
		{ "walks", N.Walk[2] * N.Ear * carries, S.Walk, {} },
		{ "creeps", N.Creep, S.Crouch or 6, { Crouch = true }, sign = false },
	}
	for kind, far in V do
		table.insert(ways, { "climbs, " .. kind, kind == "Slow" and far or far * N.Ear, 0, {}, function(doll)
			return "Vault", doll, kind
		end })
	end
	for kind, b in { Out = N.Breath, Go = N.Go, Gasp = N.Gasp } do
		table.insert(ways, { "breath, " .. kind, b[2], 0, {}, function(doll, far)
			return "Breath", doll, kind, far < b[2], b[2], 0
		end })
	end
	for _, w in ways do
		local got = {}
		for _, c in CASES do
			local at = open(me.Character.PrimaryPart.Position, w[2] * c[2])
			if at then
				local way = (at - camera.CFrame.Position) * Vector3.new(1, 0, 1)
				local doll = RS.HearAsk:InvokeServer("doll", at + Vector3.new(0, 1, 0), way.Unit:Cross(Vector3.yAxis))
				RS.HearAsk:InvokeServer("walk", w[3], w[4])
				turn(at, c[3])
				task.wait(0.8)
				local g = measure(at, w[5] and 1.5 or 2.9, doll, w[5] and function()
					RS.HearAsk:InvokeServer("fire", w[5](doll, (doll.PrimaryPart.Position - camera.CFrame.Position).Magnitude))
				end)
				g.far = (doll.PrimaryPart.Position - camera.CFrame.Position).Magnitude
				got[c[1]] = g
			end
		end
		judge(w[1], { far = w[2], sign = w.sign }, got)
	end
	RS.HearAsk:InvokeServer("gone")
	K.free()
	return K.report()
end

-- Real bots at real jobs
function K.tasks(n)
	local done = {}
	for _, d in workspace.ActiveMap:GetDescendants() do
		if d:IsA("ProximityPrompt") and d:GetAttribute("Job") and d.Enabled and not done[d.ActionText] and #K.rows < 200 and (n or 9) > 0 then
			done[d.ActionText] = true
			n = (n or 9) - 1
			local part = d:FindFirstAncestorWhichIsA("BasePart")
			local function busy() -- it means the job next to him
				RS.Remotes.Dev:FireServer("Go", part.Position + Vector3.new(5, 4, 0))
				task.wait(0.8)
				RS.Remotes.Dev:FireServer("Busy")
				task.wait(0.5)
			end
			busy()
			local name = part:GetAttribute("Job")
			local job = Jobs[name or ""] or {}
			local got, range = {}, nil
			for i, c in CASES do
				local reach = (job.noisy and N.Work.Noisy or N.Work[2]) * Config.carries(RS.State) * N.Ear
				local spot
				for a = 0, 47 do
					local g = ground(part.Position + Vector3.new(math.cos(a * math.pi / 24), 0, math.sin(a * math.pi / 24)) * math.max(reach * c[2], 14))
					if g and Large.between(g + Vector3.new(0, 3, 0), part.Position) == 0 and not workspace:Raycast(g + Vector3.new(0, 12, 0), Vector3.new(0, -9, 0)) then
						spot = g
						break
					end
				end
				if spot then
					if i == 4 then
						busy()
					end
					RS.Remotes.Dev:FireServer("Go", spot + Vector3.new(0, 4, 0))
					task.wait(1)
					turn(part.Position, c[3])
					local g = measure(part.Position, 3.2)
					g.far = (part.Position - camera.CFrame.Position).Magnitude
					got[c[1]], range = g, reach
				end
			end
			judge("bot: " .. d.ActionText .. " (" .. tostring(name) .. ")", { far = range or 0 }, got)
		end
	end
	K.free()
	return K.report()
end

function K.listen(seconds)
	table.clear(signs)
	local out, since = {}, os.clock()
	while os.clock() - since < seconds do
		task.wait(0.1)
		local s = table.remove(signs, 1)
		if s then
			local g = measure(s.at, 0.8)
			table.insert(out, string.format("%.1f %s, %d of %d studs, level %.3f", s.when - since, s.text, s.far, s.range, g.level))
		end
	end
	return table.concat(out, "\n")
end

function K.report()
	return table.concat(K.rows, "\n")
end
return K
