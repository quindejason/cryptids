-- The body of living_test.py. It walks the real monsters over made-up ground, 60 pictures a second, with Living off and on, and measures what a player would see.
local Vector3, CFrame = MOCK.Vector3, MOCK.CFrame
local V3 = Vector3.new
local deg, rad, abs, max = math.deg, math.rad, math.abs, math.max
local clock = 100
local workspace = MOCK.make("Folder", "Workspace")
workspace.Raycast = function(_, a, b) return MOCK.raycast(a, b) end
workspace.GetServerTimeNow = function() return clock end
local State = { On = false }
local tags = {}
local services = { CollectionService = { GetTagged = function() return tags end }, ReplicatedStorage = MOCK.make("Folder", "ReplicatedStorage") }
local game = { GetService = function(_, n) return services[n] or {} end }
local RaycastParams = { new = function() return {} end }
local Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function(_, k) return k end }) end })
local loaded = { Config = { Living = State, Kill = { Seconds = 2 } } }
local function path(name)
	return setmetatable({ Name = name }, { __index = function(_, k)
		if k == "Parent" then return path("up") end
		if k == "WaitForChild" then return function(_, n) return path(n) end end
		if k == "GetChildren" then return function() local all = {} for n in SOURCES do if string.sub(n, 1, 6) == "Moves_" then table.insert(all, { Name = string.sub(n, 7), key = n }) end end return all end end
		return path(k)
	end })
end
local function require(m)
	local n = rawget(m, "key") or m.Name
	if loaded[n] == nil then
		if not SOURCES[n] then return {} end
		loaded[n] = SOURCES[n](game, workspace, path("script"), require, MOCK.Instance, Enum, Vector3, CFrame, { fromRGB = function() return {} end, new = function() return {} end }, RaycastParams, { clock = function() return clock end }, warn or print)
	end
	return loaded[n]
end
local Motion, Living, Gaze, Slope = require({ Name = "Motion" }), require({ Name = "Living" }), require({ Name = "Gaze" }), require({ Name = "Slope" })

local passed, failed = 0, 0
local function check(name, ok, got)
	if ok then passed += 1 else failed += 1 end
	print((ok and "ok    " or "FAIL  ") .. name .. (got and "   " .. got or ""))
end

---------------------------------------------------------------- a body like the one Body.luau builds: the same joints, boxes for feet
local FEET = { ElSilbon = 1.3, Bigfoot = 1.75, Yeti = 1.7, Double = 0.9, Mothman = 1, Wendigo = 0.5, Krampus = 0.9 } -- how long a foot is, about
local PARENTS = { LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso", LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg", LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm" }
local JOINTS = { LowerTorso = "Root", UpperTorso = "Waist", Head = "Neck", LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle", LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist" }
local function make(id)
	local S = SPECS[id]
	local g = S.grow or 1
	local char = MOCK.make("Model", id)
	char.Scale = g
	char:SetAttribute("CryptidId", id) char:SetAttribute("Tall", S.tall * g) char:SetAttribute("Role", "Cryptid") char:SetAttribute("Alive", true)
	local hum = MOCK.make("Humanoid", "Humanoid", char, { HipHeight = S.tall * g - 1 })
	local parts, mid = {}, {}
	local function part(name, size, at)
		parts[name] = MOCK.make(name == "HumanoidRootPart" and "Part" or "MeshPart", name, char, { Size = size, CFrame = CFrame.new(at), Anchored = false, AssemblyLinearVelocity = V3() })
		mid[name] = at
		return parts[name]
	end
	part("HumanoidRootPart", V3(2, 2, 1), V3())
	char.PrimaryPart = parts.HumanoidRootPart
	local function both(n, side) return side == "Right" and string.gsub(n, "Left", "Right") or n end
	for _, side in { "Left", "Right" } do
		for _, name in { "LowerTorso", "UpperTorso", "Head", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftUpperArm", "LeftLowerArm", "LeftHand" } do
			local limb = string.sub(name, 1, 4) == "Left"
			if not limb and side == "Right" then continue end
			local n, p = (both(name, side)), (both(PARENTS[name], side))
			local at = S.joints[JOINTS[name]] * g
			if side == "Right" then at = V3(-at.X, at.Y, at.Z) end
			local size, where = V3(1, 1, 1), at
			if name == "LeftFoot" then
				local h = at.Y + S.tall * g
				size = V3(0.7, h, FEET[id] * g)
				where = V3(at.X, at.Y - h / 2, at.Z - FEET[id] * g * 0.28)
			end
			local q = part(n, size, where)
			local a0 = MOCK.make("Attachment", "A0", parts[p], { CFrame = CFrame.new(at - mid[p]) })
			local a1 = MOCK.make("Attachment", "A1", q, { CFrame = CFrame.new(at - where) })
			MOCK.make("AnimationConstraint", (both(JOINTS[name], side)), q, { Attachment0 = a0, Attachment1 = a1, Transform = CFrame.new() })
		end
	end
	return char, parts
end

---------------------------------------------------------------- one walk. ground(x, z) = the height the root part follows
local function boxes(kind)
	table.clear(MOCK.boxes)
	if kind == "flat" then
		MOCK.box(V3(400, 4, 400), V3(0, -2, 0))
		return function() return 0 end
	elseif kind == "up" or kind == "down" or kind == "side" then
		local a = rad(20)
		local turn = kind == "side" and CFrame.Angles(0, 0, a) or CFrame.Angles(kind == "up" and a or -a, 0, 0)
		MOCK.box(V3(600, 4, 600), turn * CFrame.new(0, -2, 0))
		return function(x, z) return kind == "side" and x * math.tan(a) or -z * math.tan(kind == "up" and a or -a) end
	elseif kind == "stairs" then
		MOCK.box(V3(60, 4, 60), V3(0, -2, 26))
		for i = 1, 60 do MOCK.box(V3(60, 1, 1.6), V3(0, 0.7 * i - 0.5, -4 - 1.6 * (i - 0.5))) end
		return function(_, z) return max(0, (-z - 4) / 1.6 * 0.7) end
	end
	return error(kind)
end
local function walk(id, kind, on, speed, seconds, o)
	o = o or {}
	math.randomseed(7)
	clock = 100
	local high = boxes(kind)
	workspace:SetAttribute("Living", nil)
	State.On = on
	local char, parts = make(id)
	local root = parts.HumanoidRootPart
	local tall, g = char:GetAttribute("Tall"), char:GetScale()
	root.CFrame = CFrame.new(0, high(0, 6) + tall, 6)
	local m = Motion.new(char, id)
	local dt, x, z = 1 / 60, 0, 6
	local r = { m = m, crooked = 0, deep = 0, hang = 0, n = 0, slide = 0, snap = 0, bad = 0, over = 0, miss = 0, stands = 0, trace = {}, joints = {}, rays = 0 }
	local rays0, last, was, wasV = MOCK.rays, {}, nil, nil
	for i = 1, seconds * 60 do
		clock += dt
		local v = i / 60 > (o.stop or 1e9) and 0 or i / 60 < 0.5 and 0 or speed
		z -= v * dt
		root.CFrame = CFrame.new(x, high(x, z) + tall, z) * CFrame.Angles(0, o.yaw and o.yaw(i / 60) or 0, 0)
		root.AssemblyLinearVelocity = V3(0, 0, -v)
		if o.each then o.each(m, char, i / 60) end
		m:update(dt)
		local cf = root.CFrame
		for k, f in m.feet do
			if f.hand then continue end
			local name = f.side < 0 and "LeftFoot" or "RightFoot"
			local foot = cf * m.D[name]
			local sole = foot * V3(m.pivot[f[3]].X, -tall, m.pivot[f[3]].Z)
			local function gap(p) local hit = MOCK.raycast(p + V3(0, 3, 0), V3(0, -9, 0)) return hit and p.Y - hit.Position.Y or 0 end
			local far = (m.D.LowerTorso * m.pivot[f[1]] - f.goal).Magnitude / m.leg
			r.over = max(r.over, f.swing and 0 or far)
			if not f.swing then -- the leg is too short: the foot hangs in the air
				r.stands += 1
				r.miss += (foot * m.pivot[f[3]] - cf * f.goal).Magnitude
			end
			if not f.swing and abs(f.tilt) < 2 and i > 40 then -- it stands flat: how do its ends lie on the ground?
				local toe, heel = gap(foot * V3(m.pivot[f[3]].X, -tall, m.pivot[f[3]].Z - f.front * 0.9)), gap(foot * V3(m.pivot[f[3]].X, -tall, m.pivot[f[3]].Z + f.behind * 0.9))
				r.n += 1
				r.crooked += abs(toe - heel)
				r.deep = max(r.deep, -toe, -heel) r.hang = max(r.hang, toe, heel)
				if last[k] and last[k].still then r.slide = max(r.slide, ((sole - last[k].at) * V3(1, 0, 1)).Magnitude) end
				last[k] = { at = sole, still = true }
			else
				last[k] = nil
			end
		end
		local now, nowV = {}, {}
		for n, t in m.R do
			local _, _, _, a, b, c = t:GetComponents()
			if a ~= a or b ~= b or c ~= c then r.bad += 1 end
			now[n] = t
			if was then -- how fast a joint turns, and how suddenly that changes
				local axis, angle = (was[n].Rotation:Inverse() * t.Rotation):ToAxisAngle()
				nowV[n] = axis * deg(angle)
				if wasV and i > 40 then
					local jerk = (nowV[n] - wasV[n]).Magnitude
					if jerk > r.snap then r.snap, r.snapAt = jerk, string.format("%s at %.2f s", n, i / 60) end
				end
			end
		end
		if o.keep then table.insert(r.trace, { t = i / 60, look = m.look, turned = m.turned or 0, D = m.D.Head, waist = m.R.Waist, target = m.target }) end
		if o.all then for n, t in m.R do table.insert(r.joints, { t:GetComponents() }) end end
		was, wasV = now, was and nowV or nil
	end
	r.crooked = r.n > 0 and r.crooked / r.n or 0
	r.miss = r.stands > 0 and r.miss / r.stands or 0
	r.rays = (MOCK.rays - rays0) / (seconds * 60)
	return r
end
local function f2(...) local t = {} for _, v in { ... } do table.insert(t, string.format("%.2f", v)) end return table.concat(t, " / ") end

---------------------------------------------------------------- 1. switched off nothing is different, not in the last digit
print("\n-- switched off, everything is as it was")
for _, id in { "ElSilbon", "Wendigo", "Bigfoot", "Krampus" } do
	local real = Living.on
	local a = walk(id, "up", false, 9, 4, { all = true })
	Living.on = function() return nil end
	local b = walk(id, "up", false, 9, 4, { all = true })
	Living.on = real
	local same = #a.joints == #b.joints and #a.joints > 1000
	for i, x in a.joints do for k = 1, 12 do if x[k] ~= b.joints[i][k] then same = false end end end
	check(id .. ": all joints the same in every picture", same, #a.joints .. " joints")
end

---------------------------------------------------------------- 2. feet
print("\n-- feet: how far toe and heel are from lying equally on the ground (average), deepest in the ground, highest above it, in studs. off, then on")
for _, id in { "ElSilbon", "Bigfoot", "Yeti", "Mothman", "Double" } do
	for _, kind in { "up", "down", "side", "stairs", "flat" } do
		local a, b = walk(id, kind, false, 9, 6, { stop = 4.5 }), walk(id, kind, true, 9, 6, { stop = 4.5 })
		local slope = kind ~= "flat" and kind ~= "stairs"
		local limit = id == "Double" and 0.75 or 0.4
		if slope then
			check(id .. " " .. kind, kind == "side" or b.crooked < a.crooked * limit and b.deep < a.deep * 0.8 + 0.02, string.format("crooked %s, deep %s, high %s", f2(a.crooked, b.crooked), f2(a.deep, b.deep), f2(a.hang, b.hang)))
		else
			check(id .. " " .. kind .. " is no worse", b.crooked <= a.crooked + 0.03 and b.deep <= a.deep + 0.03, string.format("crooked %s, deep %s", f2(a.crooked, b.crooked), f2(a.deep, b.deep)))
		end
		check(id .. " " .. kind .. ": no slide, no new jolt, legs reach", b.slide < a.slide + 0.02 and b.snap < a.snap * 1.15 + 1.5 and b.miss < a.miss + 0.02 and b.bad == 0, string.format("slide %s, jolt %s (%s), short of the ground %s, rays %s", f2(a.slide, b.slide), f2(a.snap, b.snap), b.snapAt or "", f2(a.miss, b.miss), f2(a.rays, b.rays)))
	end
end

---------------------------------------------------------------- 3. head and chest
print("\n-- head: when it starts to turn, when the chest does (seconds after somebody appears 60 degrees to its left)")
local function person(x, y, z)
	local s = MOCK.make("Model", "Survivor")
	s:SetAttribute("Alive", true) s:SetAttribute("Role", "Survivor")
	s.PrimaryPart = MOCK.make("Part", "Root", s, { CFrame = CFrame.new(x, y, z), Size = V3(1, 1, 1) })
	MOCK.make("Part", "Head", s, { CFrame = CFrame.new(x, y + 1.5, z), Size = V3(1, 1, 1) })
	return s
end
for id in Living.Ways do
	if not SPECS[id] then continue end
	local s = person(-26, 4, -9)
	local r = walk(id, "flat", true, 0, 6, { keep = true, each = function(m, _, t)
		if t < 1 then m.target = nil m.sees = nil else m.seesAt = nil m.target = Living.interest(m, { s }) end
	end })
	local base = r.trace[59]
	local head, chest, most
	for _, k in r.trace do
		if k.t >= 1 and not head and abs(k.look.Y - base.look.Y) > 14 and k.look.Y > 18 then head = k.t - 1 end
		if k.t >= 1 and not chest and k.turned > 3 then chest = k.t - 1 end
	end
	local fin = r.trace[#r.trace]
	local way = Living.Ways[id]
	check(id .. ": reacts, head first, chest later", head and chest and head > way.delay * 0.8 and chest > head - 0.02, string.format("head %.2f, chest %.2f, ends at head %.0f chest %.0f degrees", head or -1, chest or -1, fin.look.Y, fin.turned))
	check(id .. ": the head really points there", abs(fin.look.Y - 60) < 14, string.format("%.0f of about 60-70", fin.look.Y))
	check(id .. ": no jolt", r.snap < 60, f2(r.snap) .. " " .. (r.snapAt or ""))
end

print("\n-- whom it looks at")
boxes("flat")
State.On = true
do
	local char = make("ElSilbon")
	char.HumanoidRootPart.CFrame = CFrame.new(0, 6.05, 0)
	local m = Motion.new(char, "ElSilbon")
	local a, b = person(0, 3, -30), person(22, 3, -28)
	local function sees(list) m.seesAt = nil clock += 1 local _, who = Living.interest(m, list) return who end
	check("the nearest one it can see", sees({ a, b }) == a)
	a:SetAttribute("Hiding", "Closet")
	check("nobody who hides", sees({ a, b }) == b and sees({ a }) == nil)
	a:SetAttribute("Hiding", nil)
	local wall = MOCK.box(V3(10, 20, 1), V3(0, 8, -15))
	m.sees = nil
	check("nobody behind a wall", sees({ a }) == nil and sees({ a, b }) == b)
	table.remove(MOCK.boxes, table.find(MOCK.boxes, wall))
	b.Head.CFrame, a.Head.CFrame = CFrame.new(12, 4, -26), CFrame.new(0, 4, -30)
	m.sees = a
	check("it doesn't jump between two that are about as far", sees({ a, b }) == a)
	local bell = MOCK.make("Part", "Bell", workspace, { CFrame = CFrame.new(20, 3, 10) })
	bell:SetAttribute("On", true) table.insert(tags, bell)
	m.sees = nil
	check("a noise, when nobody is in sight", sees({}) == bell)
	clock += 3
	check("and after a while it knows that noise", sees({}) == nil)
	tags = {}
	MOCK.rays = 0
	for i = 1, 600 do clock += 1 / 60 Living.interest(m, { a, b }) end
	check("few rays: at most 5 looks a second", MOCK.rays <= 105, MOCK.rays .. " rays in 10 seconds")
	char:SetAttribute("Actor", true)
	check("not in a film", Living.on(m) == nil)
	char:SetAttribute("Actor", nil) char:SetAttribute("Living", false)
	check("the attribute on the monster wins", Living.on(m) == nil)
end

---------------------------------------------------------------- 4. a move, a stun, a kill: the chest lets go
print("\n-- while it does something else")
do
	local s = person(-26, 4, -9)
	local r = walk("ElSilbon", "flat", true, 0, 5, { keep = true, each = function(m, char, t) m.target = Living.interest(m, { s }) char:SetAttribute("Stunned", t > 3.5 and t < 4.6) end })
	check("the chest is with the target, and lets go in a stun", r.trace[200].turned > 5 and r.trace[260].turned < 0.5, f2(r.trace[200].turned, r.trace[260].turned))
	local on = walk("Wendigo", "flat", true, 12, 4, { each = function(m, char, t) m.target = Living.interest(m, { s }) if t > 2 and not m.did then m.did = true m:play("Swing") end end })
	local off = walk("Wendigo", "flat", false, 12, 4, { each = function(m, char, t) m.target = V3(-26, 5.5, -9) if t > 2 and not m.did then m.did = true m:play("Swing") end end })
	check("a swing in full run: no new jolt", on.snap < off.snap * 1.15 + 1.5 and on.bad == 0, f2(off.snap, on.snap) .. " " .. on.snapAt)
	local sw = walk("ElSilbon", "up", true, 9, 4, { each = function(m, char, t) m.target = Living.interest(m, { s }) char:SetAttribute("Living", math.floor(t) % 2 == 0) end })
	check("switched on and off while it walks", sw.bad == 0 and sw.snap < 45, f2(sw.snap) .. " " .. sw.snapAt)
end

---------------------------------------------------------------- 5. what it costs
do
	local s = person(-26, 4, -9)
	local function time(on) local t = os.clock() walk("ElSilbon", "up", on, 9, 10, { each = function(m) m.target = on and Living.interest(m, { s }) or V3(-26, 5.5, -9) end }) return os.clock() - t end
	local a, b = time(false), time(true)
	print(string.format("\n-- cost: %.0f %% more calculating for one monster (in this pretend Roblox, not on a phone)", (b / a - 1) * 100))
end
print(string.format("\n%d ok, %d failed", passed, failed))
if failed > 0 then error("not all tests passed") end
