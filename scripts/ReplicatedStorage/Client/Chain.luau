--[[ What you see of Krampus's chain (Game/Combat decides, Shared/Chain is the flight).
     For him: brackets around whoever it would fly at. They close when he throws.
     For everybody: he whirls it over his head, it flies out link by link after the one he locked on to, and then either it wraps round
     them and pulls tight, or it hits a wall or falls short, drops, and rattles back to him over the ground. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Flight = require(ReplicatedStorage.Shared.Chain)
local A = View.Config.Cryptids.Krampus.Ability
local V3, CF, pi = Vector3.new, CFrame.new, math.pi

local Chain = {}
local GAP = 0.86 -- from one link to the next

---------------------------------------------------------------- the links
local Link = nil
local function pool()
	Link = Link or ReplicatedStorage.Cinema:FindFirstChild("ChainLink")
	return { used = 0 }
end
local function put(links, cf, scale)
	links.used += 1
	local p = links[links.used]
	if not p then
		if not Link then
			return
		end
		p = Link:Clone()
		p.CastShadow, p.Parent = false, workspace
		links[links.used] = p
		Debris:AddItem(p, 6)
	end
	p.Transparency = 0
	p.Size = Link.Size * (scale or 1)
	p.CFrame = cf
end
local function done(links)
	for i = links.used + 1, #links do
		links[i].Transparency = 1
	end
	links.used = 0
end
local function clear(links)
	for i, p in links do
		if type(i) == "number" then
			p:Destroy()
		end
	end
	table.clear(links)
	links.used = 0
end
-- Links on a line of points, one after the other, every second one turned.
local function lay(links, points)
	local n, rest = 0, 0
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local long = (b - a).Magnitude
		local at = rest
		while at < long and n < 70 do
			n += 1
			local dir = (b - a) / long
			put(links, CFrame.lookAlong(a + dir * at, dir, math.abs(dir.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis) * CFrame.Angles(0, pi / 2, 0) * CFrame.Angles(n % 2 * pi / 2, 0, 0))
			at += GAP
		end
		rest = at - long
	end
end

local function handOf(monster)
	local bone
	for _, d in monster:GetDescendants() do
		if d:IsA("Bone") and d.Name == "LeftHand" then
			bone = d
		end
	end
	return function()
		if monster == View.char() then -- his own hand, as he sees it
			return (workspace.CurrentCamera.CFrame * CF(-1.5, -0.7, -2.4)).Position
		end
		local root = monster.PrimaryPart
		return bone and bone.TransformedWorldCFrame.Position or root and (root.CFrame * CF(-1.6, 1.4, -1.6)).Position or Vector3.zero
	end
end

-- In a night that is almost black, black iron is not seen at all: the hook glows like something fresh from a forge, and leaves a streak.
local function glow(at)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.CFrame = "ChainGlow", true, false, false, false, 1, V3(0.4, 0.4, 0.4), CF(at)
	local top, low = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, low.Position, top.Parent, low.Parent = V3(0, 0.28, 0), V3(0, -0.28, 0), p, p
	local tail = Instance.new("Trail")
	tail.Attachment0, tail.Attachment1, tail.Lifetime, tail.LightEmission, tail.LightInfluence, tail.FaceCamera = top, low, 0.4, 0.8, 0, true
	tail.Color = ColorSequence.new(Color3.fromRGB(255, 190, 120), Color3.fromRGB(190, 60, 20))
	tail.Transparency, tail.WidthScale, tail.Parent = NumberSequence.new(0.35, 1), NumberSequence.new(1, 0.1), p
	View.make("PointLight", { Color = Color3.fromRGB(255, 160, 90), Range = 16, Brightness = 2.4, Shadows = false }, p)
	p.Parent = workspace
	Debris:AddItem(p, 1.9)
	return p, tail
end

---------------------------------------------------------------- the throw
local flying = {} -- monster -> what is known of its throw

function Chain.whirl(monster, seconds)
	local links, hand, t0 = pool(), handOf(monster), os.clock()
	flying[monster] = nil
	while monster.Parent and monster.PrimaryPart and os.clock() - t0 < seconds and not flying[monster] and not monster:GetAttribute("Stunned") do
		local t = (os.clock() - t0) / seconds
		local a, turn = hand(), 26 * t * (0.6 + 0.6 * t)
		local r = 1 + 1.3 * math.min(1, t * 2.4)
		local flat = monster == View.char() and workspace.CurrentCamera.CFrame.Rotation or monster.PrimaryPart.CFrame.Rotation
		local points = { a }
		for i = 0, 5 do -- an arc that drags behind the hand
			local w = turn - i * 0.42
			table.insert(points, a + V3(0, 0.7 + 0.12 * i, 0) + flat * V3(math.cos(w) * r * (0.35 + 0.13 * i), 0, math.sin(w) * r * (0.35 + 0.13 * i)))
		end
		lay(links, points)
		done(links)
		task.wait()
	end
	clear(links)
end

function Chain.stop(monster) -- he took it back
	flying[monster] = {}
end

function Chain.throw(monster, target, from, dir)
	local info = {}
	flying[monster] = info
	local links, hand = pool(), handOf(monster)
	local at, t0, last, trail = from, os.clock(), os.clock(), 0
	Sounds.at("Flap", monster.PrimaryPart, 1, 110)
	local own = monster == View.char()
	if own then
		at = hand()
	end
	local spark, tail = glow(at)
	-- out
	repeat
		local now = os.clock()
		local dt = math.min(now - last, 0.05)
		last = now
		local body = target and target.PrimaryPart
		if not (body and (body.Position - at).Magnitude < 1.4) then
			at, dir = Flight.step(at, dir, body and body.Position, dt, A)
		end
		trail = math.max(0, 1 - (now - t0) * 3)
		local a = hand()
		local way = at - a
		local points = {}
		for i = 0, 10 do -- it snakes behind the hook and hangs through
			local k = i / 10
			table.insert(points, a + way * k + V3(0, math.sin(k * 11 - now * 34) * 0.5 * (1 - k) * k * 3 - 1.2 * k * (1 - k), 0))
		end
		lay(links, points)
		put(links, CFrame.lookAlong(at, dir) * CFrame.Angles(0, pi / 2, 0), 1.9) -- the hook end
		spark.CFrame = CFrame.lookAlong(at, dir)
		done(links)
		task.wait()
	until info.over or os.clock() - t0 > (A.Range + A.Far) / A.Speed + 0.6 or not monster.PrimaryPart
	tail.Enabled = false
	if not monster.PrimaryPart then
		clear(links)
		return
	end
	local victim = info.victim
	if victim and victim.PrimaryPart then
		-- round them, and tight
		Sounds.at("ChainHit", victim.PrimaryPart, 1.3, 150)
		if victim == View.char() then
			Eyes.shake = math.max(Eyes.shake, 1.2)
		elseif own then
			Eyes.shake = math.max(Eyes.shake, 0.4)
		end
		local t1 = os.clock()
		while os.clock() - t1 < 0.95 and victim.PrimaryPart and monster.PrimaryPart do
			local t = os.clock() - t1
			local cf = victim.PrimaryPart.CFrame
			local a = hand()
			local knot = cf.Position + (a - cf.Position).Unit * 1.1
			local slack = 0.8 * math.max(0, 1 - t * 9)
			lay(links, { a, a:Lerp(knot, 0.5) - V3(0, slack, 0), knot })
			for i = 0, 8 do
				local w = i / 9 * 2 * pi
				put(links, cf * CF(math.cos(w) * 1.35, 0.25 + 0.3 * math.sin(w), math.sin(w) * 0.95) * CFrame.Angles(0, -w, 0))
			end
			done(links)
			task.wait()
		end
	else
		-- nobody: it drops, and he pulls it in
		at = info.at or at
		if info.wall then
			Sounds.at("ChainHit", at, 0.8, 120)
		end
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, Bodies.crowd()
		local ground = workspace:Raycast(at + V3(0, 0.5, 0), V3(0, -30, 0), ray)
		local low = ground and ground.Position.Y + 0.15 or at.Y - 4
		local t1, fell = os.clock(), false
		local start = at
		while os.clock() - t1 < 1 and monster.PrimaryPart do
			local t = os.clock() - t1
			local a = hand()
			local y = math.max(low, start.Y - 60 * t * t)
			if y == low and not fell then
				fell = true
				Sounds.at("ChainHit", V3(start.X, low, start.Z), 0.45, 80)
			end
			local back = math.clamp((t - 0.32) / 0.62, 0, 1) ^ 1.6
			local tip = V3(start.X, y, start.Z):Lerp(V3(a.X, low, a.Z), back * 0.94)
			local mid = a:Lerp(tip, 0.3)
			lay(links, { a, V3(mid.X, math.max(low, mid.Y - 3.4 * math.min(1, t * 4)), mid.Z), tip })
			done(links)
			task.wait()
		end
	end
	clear(links)
	if flying[monster] == info then
		flying[monster] = nil
	end
end

function Chain.over(monster, victim, at, wall)
	local info = flying[monster]
	if info then
		info.over, info.victim, info.at, info.wall = true, victim, at, wall
	end
	Chain.result = { victim ~= nil, os.clock() }
end

---------------------------------------------------------------- the lock, for the one who throws
local gui = View.screen("ChainLock", 4)
gui.IgnoreGuiInset = true
local box = View.frame(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
local corners = {}
for i = 0, 3 do
	local x, y = i % 2, i // 2
	for k = 0, 1 do
		local f = View.frame(box, { AnchorPoint = Vector2.new(x, y), Position = UDim2.fromScale(x, y), Size = k == 0 and UDim2.new(0.28, 0, 0, 3) or UDim2.new(0, 3, 0.28, 0), BackgroundTransparency = 0 })
		View.make("UIStroke", { Color = View.Black, Transparency = 0.5 }, f)
		table.insert(corners, f)
	end
end
local word = View.small(box, 17, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.fromOffset(200, 20), TextWrapped = false })
local tight, held = 0, nil

local function wants()
	local char = View.char()
	return View.phase() == "Hunt" and View.playing() and View.role() == "Cryptid" and char and char:GetAttribute("CryptidId") == "Krampus" and not char:GetAttribute("Killing") and char or nil
end

function Chain.value() -- what goes to the server with the throw
	return wants() and { who = Chain.target, look = workspace.CurrentCamera.CFrame.LookVector } or nil
end

function Chain.step(dt)
	local char = wants()
	local ready = char and (char:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow()
	if char and ready then
		local camera = workspace.CurrentCamera
		local eye = camera.CFrame.Position
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, View.actors(), true
		local people = {}
		for _, s in View.actors("Survivor") do
			if not s:GetAttribute("BeingKilled") and not s:GetAttribute("Out") and s:GetAttribute("Alive") ~= false then
				table.insert(people, { s, s.PrimaryPart.Position })
			end
		end
		Chain.target = Flight.pick(eye, camera.CFrame.LookVector, people, A, function(p)
			return workspace:Raycast(eye, p[2] - eye, ray) == nil
		end, Chain.target)
		held = nil
	elseif char and (Chain.target or held) then -- thrown: the brackets stay on them until it is over
		held = held or { Chain.target, os.clock() }
		Chain.target = nil
		local over = Chain.result and Chain.result[2] > held[2]
		if os.clock() - held[2] > (over and 0 or A.Windup + 0.9) then
			held = nil
		end
	else
		Chain.target, held = nil, nil
	end
	local who = Chain.target or held and held[1]
	local root = who and who.Parent and who.PrimaryPart
	box.Visible = false
	if root then
		local camera = workspace.CurrentCamera
		local p, seen = camera:WorldToViewportPoint(root.Position + V3(0, 0.3, 0))
		if seen then
			tight = View.ease(tight, held and 1 or 0, 9, dt)
			local size = math.clamp(6.4 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView / 2))), 34, 420) * (1.12 - 0.22 * tight)
			box.Visible, box.Position, box.Size = true, UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(size * 0.66, size)
			local color = held and View.Ember or View.Bone
			for _, f in corners do
				f.BackgroundColor3 = color
			end
			word.Text, word.TextColor3 = held and "LOCKED ON" or "CHAIN", color
		end
	else
		tight = 0
	end
end

return Chain
