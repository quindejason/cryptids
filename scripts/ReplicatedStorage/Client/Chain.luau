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
local Beat = require(script.Parent.Beat)
local Flight = require(ReplicatedStorage.Shared.Chain)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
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
local function glow(at, own) -- own: he sees it from right behind, where a broad streak would be a wall
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.CFrame = "ChainGlow", true, false, false, false, 1, V3(0.4, 0.4, 0.4), CF(at)
	local top, low = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, low.Position, top.Parent, low.Parent = V3(0, own and 0.035 or 0.13, 0), V3(0, own and -0.035 or -0.13, 0), p, p
	local tail = Instance.new("Trail")
	tail.Attachment0, tail.Attachment1, tail.Lifetime, tail.LightEmission, tail.LightInfluence, tail.FaceCamera = top, low, own and 0.16 or 0.32, 0.8, 0, true
	tail.Color = ColorSequence.new(Color3.fromRGB(255, 92, 14), Color3.fromRGB(130, 16, 2))
	tail.Transparency, tail.WidthScale, tail.Parent = NumberSequence.new(0.1, 1), NumberSequence.new(1, 0.25), p
	View.make("PointLight", { Color = Color3.fromRGB(255, 160, 90), Range = 16, Brightness = own and 1.2 or 2.4, Shadows = false }, p)
	p.Parent = workspace
	Debris:AddItem(p, 12)
	return p, tail
end

local function sparks()
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "ChainSparks", true, false, false, false, 1, V3(0.4, 0.4, 0.4)
	View.make("ParticleEmitter", {
		Name = "Sparks", Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0, Lifetime = NumberRange.new(0.15, 0.5), Speed = NumberRange.new(6, 20), SpreadAngle = Vector2.new(70, 70),
		Size = NumberSequence.new(0.13, 0.02), Squash = NumberSequence.new(3), Color = ColorSequence.new(Color3.fromRGB(255, 214, 150), Color3.fromRGB(255, 110, 40)), LightEmission = 1, LightInfluence = 0, Acceleration = V3(0, -50, 0), Orientation = Enum.ParticleOrientation.VelocityParallel,
	}, p)
	p.Parent = workspace
	return p
end

---------------------------------------------------------------- the throw
local flying = {} -- monster -> what is known of its throw

function Chain.whirl(monster, seconds)
	local links, hand, t0 = pool(), handOf(monster), os.clock()
	flying[monster] = nil
	local own = monster == View.char()
	local spark, tail = glow(hand(), own) -- a ring of fire over his head: whoever sees it knows what is coming
	while monster.Parent and monster.PrimaryPart and os.clock() - t0 < seconds and not flying[monster] and not monster:GetAttribute("Stunned") do
		local t = (os.clock() - t0) / seconds
		local a, turn = hand(), 17 * t * (0.6 + 0.6 * t)
		local r = (own and 0.8 or 1.4) + (own and 0.9 or 2.4) * math.min(1, t * 2.4)
		local flat = own and workspace.CurrentCamera.CFrame.Rotation or monster.PrimaryPart.CFrame.Rotation
		flat *= CFrame.Angles(math.rad(own and 12 or 38), 0, 0) -- leaning, so that it is a ring and not a line for whoever stands in front of him
		local points = { a }
		for i = 0, 5 do -- an arc that drags behind the hand
			local w = turn - i * 0.42
			table.insert(points, a + V3(0, (own and 0.7 or 1.6) + 0.12 * i, 0) + flat * V3(math.cos(w) * r * (0.35 + 0.13 * i), 0, math.sin(w) * r * (0.35 + 0.13 * i) - (own and 0.4 * i or 0)))
		end
		lay(links, points)
		done(links)
		spark.CFrame = CF(points[#points]) -- the end of it, that goes the widest way round
		task.wait()
	end
	tail.Enabled = false
	Debris:AddItem(spark, 0.3)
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
	Sounds.at("Swing", monster.PrimaryPart, 1, 110)
	local own = monster == View.char()
	if own then
		at = hand()
	end
	local spark, tail = glow(at, own)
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
	if not (victim and victim.PrimaryPart) then
		Debris:AddItem(spark, 0.5)
	else
		local shine = View.make("PointLight", { Color = Color3.fromRGB(255, 170, 100), Range = 13, Brightness = 1.5, Shadows = false }, View.make("Attachment", {}, spark))
		-- Round them, and tight. It stays until the server says how it ends (Chain.loose).
		Sounds.at("ChainHit", victim.PrimaryPart, 1.3, 150)
		if victim == View.char() then
			Eyes.shake = math.max(Eyes.shake, 1.2)
		elseif own then
			Eyes.shake = math.max(Eyes.shake, 0.4)
		end
		local t1, rattle, creak = os.clock(), nil, 0
		local ray = RaycastParams.new()
		ray.FilterType, ray.FilterDescendantsInstances, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, View.actors(), true
		while not info.loose and flying[monster] == info and victim.PrimaryPart and monster.PrimaryPart and os.clock() - t1 < 60 do
			local now = os.clock()
			local t = now - t1
			local cf = victim.PrimaryPart.CFrame
			local a = hand()
			local knot = cf.Position + (a - cf.Position).Unit * 1.1
			local slack = 0.8 * math.max(0, 1 - t * 9)
			local weak = 1 - (victim:GetAttribute("ChainLeft") or 1)
			local kick = math.max(0, 1 - (now - (info.heaved or 0)) * 4) -- a heave runs along it
			local shiver = 0.03 + 0.10 * weak + 0.3 * kick
			local side = (a - knot):Cross(Vector3.yAxis)
			side = side.Magnitude > 0.01 and side.Unit or Vector3.xAxis
			local points = { a }
			for i = 1, 7 do
				local k = i / 8
				points[i + 1] = a:Lerp(knot, k) + (Vector3.yAxis * math.sin(now * 61 + i * 2.1) + side * math.cos(now * 53 + i * 1.7)) * shiver * math.sin(k * pi) - V3(0, slack * math.sin(k * pi), 0)
			end
			points[9] = knot
			lay(links, points)
			for i = 0, 8 do
				local w = i / 9 * 2 * pi
				put(links, cf * CF(math.cos(w) * 1.35, 0.25 + 0.3 * math.sin(w), math.sin(w) * 0.95) * CFrame.Angles(0, -w, 0))
			end
			done(links)
			if spark.Parent then
				spark.CFrame = CF(knot)
				shine.Parent.WorldPosition = a:Lerp(knot, 0.35) + V3(0, 1.2, 0) -- both ends of it can be seen
			end
			-- where it saws at something, it throws sparks
			local snag = victim:GetAttribute("ChainSnag") and workspace:Raycast(cf.Position, a - cf.Position, ray)
			if snag then
				info.saw = info.saw or sparks()
				info.saw.CFrame = CFrame.lookAlong(snag.Position, snag.Normal)
				info.saw.Sparks:Emit(2)
			end
			if t > 0.45 and now > creak then -- pull after pull
				creak = now + 0.95
				rattle = Sounds.at("ChainHit", monster.PrimaryPart, snag and 0.7 or 0.4, 90, 0.7 + 0.25 * weak)
			end
			if t > 0.45 and Bodies.free(monster) and not monster:GetAttribute("Stunned") then
				Bodies.play(monster, "Reel")
			end
			task.wait()
		end
		if info.saw then
			info.saw:Destroy()
		end
		spark:Destroy()
		Bodies.stop(monster)
		if info.loose == "snap" and victim.PrimaryPart and monster.PrimaryPart then
			local cf = victim.PrimaryPart.CFrame
			at = cf.Position:Lerp(hand(), 0.35)
			Sounds.at("ChainHit", at, 1.4, 170, 1.35)
			Sounds.at("LogDrop", at, 0.8, 90, 1.5)
			local burst = sparks()
			burst.CFrame = CF(at)
			burst.Sparks:Emit(40)
			Debris:AddItem(burst, 1)
			if victim == View.char() or own then
				Eyes.shake = math.max(Eyes.shake, 1)
			end
		elseif victim.PrimaryPart then
			at = victim.PrimaryPart.Position
		end
		victim = nil
		info.at, info.wall = at, nil
	end
	if monster.PrimaryPart and flying[monster] == info then
		-- nobody (any more): it drops, and he pulls it in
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

-- The end of it for whoever was on it: "snap", "let" or "hit".
function Chain.loose(monster, victim, how)
	local info = flying[monster]
	if info then
		info.loose = how
	end
	Chain.result = { true, os.clock() }
end
function Chain.heave(victim, good)
	for _, info in flying do
		if info.victim == victim then
			info.heaved = good and os.clock() or info.heaved
		end
	end
	local root = victim.PrimaryPart
	if root then
		Sounds.at("ChainHit", root, good and 0.9 or 0.3, good and 100 or 45, good and 1.15 or 0.8)
	end
	if good and victim == View.char() then
		Eyes.shake = math.max(Eyes.shake, 0.35)
	end
end

---------------------------------------------------------------- my heaves, when I am the one on it
local pulling = nil
local function heaving()
	local me = View.char()
	local left, friend = me and me:GetAttribute("ChainLeft"), false
	if me and me.PrimaryPart and not left and View.role() == "Survivor" then -- or somebody beside me
		for _, s in View.actors("Survivor") do
			if s:GetAttribute("ChainLeft") and s.PrimaryPart and (s.PrimaryPart.Position - me.PrimaryPart.Position).Magnitude < A.Link.Help then
				left, friend = s:GetAttribute("ChainLeft"), true
			end
		end
	end
	if left and View.playing() and not me:GetAttribute("BeingKilled") then
		if pulling and pulling.friend ~= friend then
			Beat.stop(pulling)
			pulling = nil
		end
		if not pulling then
			pulling = Beat.start({ word = friend and "HELP THEM" or "HEAVE", line = friend and "Pull them off the chain when the mark is in the light" or "Press when the mark is in the light", room = 0.2, once = 0.85, press = function(good)
				Action:FireServer("Heave", good)
			end })
			pulling.friend = friend
		end
		pulling.left = left
	elseif pulling then
		Beat.stop(pulling)
		pulling = nil
	end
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
local word = View.tag(box, 17, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.fromOffset(200, 20), TextWrapped = false })
local tight, held = 0, nil
local gauge, gaugeFill = View.bar(box, UDim2.new(0.5, -60, 1, 28), UDim2.fromOffset(120, 6), View.Ember)
gauge.Visible = false

-- Mothman picks somebody in the air with the same brackets (Client/Dive)
local L = View.Config.Cryptids.Mothman.Ability
local function moth(char)
	return char and char:GetAttribute("CryptidId") == "Mothman"
end
local function wants()
	local char = View.char()
	return View.phase() == "Hunt" and not View.State:GetAttribute("Ending") and View.playing() and View.role() == "Cryptid" and char and (char:GetAttribute("CryptidId") == "Krampus" or moth(char) and char:GetAttribute("Flight")) and not char:GetAttribute("Killing") and char or nil
end

function Chain.value() -- what goes to the server with the throw
	return wants() and { who = Chain.target, look = workspace.CurrentCamera.CFrame.LookVector } or nil
end

function Chain.step(dt)
	heaving()
	Beat.step(dt)
	local char = wants()
	local flies = moth(char)
	local ready = char and (char:GetAttribute("AbilityReadyAt") or 0) <= workspace:GetServerTimeNow() and (not flies or char:GetAttribute("Flight") == "Up")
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
		Chain.target = Flight.pick(eye, camera.CFrame.LookVector, people, flies and L or A, function(p)
			return workspace:Raycast(eye, p[2] - eye, ray) == nil and not (flies and (workspace:Raycast(p[2], V3(0, 45, 0), ray) or p[1]:GetAttribute("Hiding")))
		end, Chain.target)
		held = nil
	elseif char and (Chain.target or held) then -- thrown: the brackets stay on them until it is over
		held = held or { Chain.target, os.clock() }
		Chain.target = nil
		local on = held[1] and held[1].Parent and (held[1]:GetAttribute("ChainLeft") or flies and char:GetAttribute("Flight") == "Dive")
		local over = Chain.result and Chain.result[2] > held[2] and not on
		if not on and os.clock() - held[2] > (over and 0.3 or A.Windup + 0.9) then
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
			local left = who:GetAttribute("ChainLeft")
			local snag = left and who:GetAttribute("ChainSnag")
			word.Text, word.TextColor3 = snag and "SOMETHING IS IN THE WAY" or left and "REELING IN" or held and "LOCKED ON" or flies and "DIVE" or "CHAIN", snag and View.Red or color
			gauge.Visible = left ~= nil
			gaugeFill.Size = UDim2.fromScale(left or 0, 1)
		end
	else
		tight = 0
	end
end

return Chain
