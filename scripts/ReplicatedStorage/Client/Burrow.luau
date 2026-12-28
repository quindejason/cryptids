--[[ The Yeti under the snow, on every screen (Game/Burrow decides, Client/Motion moves his body, Cinema/Moves/Yeti has the dive and the burst).
     Everything here is drawn from two attributes of his body, so somebody who joins late sees the same:
       Burrow = "Down"    he dives. Snow flies when his paws go in, HIT seconds after BurrowAt
                "Under"   the ridge: a head of broken crust where he is, and behind it a row of pieces that heave up one after the other,
                          lie there for a while and sink back. It is the only warning, so it is big, it moves the ground and it can be heard
                "Up"      a crater, plates and lumps of snow that fly and fall, a cloud, a roar
     The pieces are ReplicatedStorage.YetiBurrow (art/source/yeti/burrow.py), the ridge and the crater reach 0.6 studs into the ground (UP_OF), the front is -Z.
     Everything is taken from a pool: a ridge of 110 studs must not make 45 parts in five seconds on a phone. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local V3, CF, UP, FLAT = Vector3.new, CFrame.new, Vector3.yAxis, Vector3.new(1, 0, 1)

local HIT = 0.56 -- the paws go into the snow: hit of the move Burrow
local STEP = 3.1 -- studs from one piece of the ridge to the next
local RISE, LIES, SINK = 0.2, 6, 2.2 -- seconds a piece comes up, lies there, and goes down again
local UP_OF = { RidgeA = 0.45, RidgeB = 0.45, RidgeC = 0.45, RidgeHead = 0.85, Crater = 0.4 } -- the middle of the piece over the ground
local DEEP = 2.4 -- so far below the snow a piece waits
local BIG = 1.6 -- for everybody else the ridge is this much bigger: from 40 studs it was hardly to be seen (28 Dec 2026)
local GRAVITY = 70

local Burrow = {}
local state, since, body = nil, 0, nil
local splashed = false
local pool, trail, flying, last = {}, {}, {}, nil
local head, headAt, clodAt, scrapeAt = nil, 0, 0, 0
local spray
local rng = Random.new()

local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local function ground(at)
	ray.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(at + UP * 2, UP * -16, ray)
	return hit and hit.Position or at - UP * 4.5, hit and hit.Normal or UP
end
-- A thing that lies on the ground there and looks along `way`
local function lies(at, normal, way)
	local right = way:Cross(normal)
	right = right.Magnitude > 0.05 and right.Unit or Vector3.xAxis
	return CFrame.fromMatrix(at, right, normal, right:Cross(normal))
end

local function take(name)
	local list = pool[name]
	if not list then
		list = {}
		pool[name] = list
	end
	local p = table.remove(list)
	if not p then
		local kit = ReplicatedStorage:FindFirstChild("YetiBurrow")
		local source = kit and kit:FindFirstChild(name)
		if not source then
			return nil
		end
		p = source:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p:SetAttribute("Whole", p.Size)
	end
	p.Size = p:GetAttribute("Whole")
	p.Parent = workspace
	return p
end
local function give(p)
	p.Parent = nil
	table.insert(pool[p.Name], p)
end

local function puff(at, big, normal)
	local where = View.make("Part", { Name = "Puff", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(4, 0.4, 4) * big, CFrame = lies(at, normal or UP, Vector3.zAxis) }, workspace)
	local mist = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(190, 202, 220)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.8, 1.9), Drag = 3.5,
		Speed = NumberRange.new(7, 20), SpreadAngle = Vector2.new(70, 70), Acceleration = V3(0, -7, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Top,
		Size = NumberSequence.new(1.8 * big, 6 * big), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.65), NumberSequenceKeypoint.new(1, 1) }),
	}, where)
	mist:Emit(math.round(16 * big))
	task.delay(2, where.Destroy, where)
end

-- A lump of snow in the air: it falls, stays where it lands and sinks into the snow
local function throw(name, at, v, s)
	local p = take(name)
	if p then
		p.Size *= s
		table.insert(flying, { p = p, at = at, v = v, turn = CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0), spin = V3(rng:NextNumber(-7, 7), rng:NextNumber(-3, 3), rng:NextNumber(-7, 7)), t = 0 })
	end
end
local function shower(at, many, out, high, s)
	for i = 1, many do
		local a = (i + rng:NextNumber(-0.3, 0.3)) / many * 2 * math.pi
		local way = V3(math.cos(a), 0, math.sin(a))
		throw(i % 4 == 0 and (i % 8 == 0 and "PlateB" or "PlateA") or ({ "ClodA", "ClodB", "ClodC" })[i % 3 + 1], at + way * rng:NextNumber(0.6, 2.2) + UP * 0.4,
			way * rng:NextNumber(0.5, 1) * out + UP * rng:NextNumber(0.55, 1) * high, s * rng:NextNumber(0.7, 1.15))
	end
end

local function shakes(at, reach, amount)
	local d = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
	Eyes.shake = math.max(Eyes.shake, amount * math.clamp(1 - d / reach, 0, 1))
end

local function rides(char, dt, now) -- the head of the ridge, and the pieces behind it
	local root = char.PrimaryPart
	local mine = char == View.char() and View.playing()
	local v = root.AssemblyLinearVelocity * FLAT
	local way = v.Magnitude > 3 and v.Unit or (root.CFrame.LookVector * FLAT).Unit
	local at, normal = ground(root.Position)
	local s = mine and 1 or BIG
	if not head then
		head = take("RidgeHead")
		if head then
			head.Size = head:GetAttribute("Whole") * s
		end
	end
	headAt = math.min(headAt + dt / 0.22, 1)
	if head then
		Burrow.way = (Burrow.way or way):Lerp(way, 1 - math.exp(-10 * dt))
		Burrow.way = Burrow.way.Magnitude > 0.05 and Burrow.way.Unit or way
		Burrow.up = (Burrow.up or normal):Lerp(normal, 1 - math.exp(-9 * dt)).Unit
		local t = now * 9
		local heave = 0.16 * math.sin(t) * math.min(v.Magnitude / 12, 1)
		-- From his own eyes it would fill the picture: there it is lower and mostly behind him
		local low = DEEP * s * (1 - headAt) ^ 2 + (mine and 1.3 or 0)
		head.CFrame = lies(at + Burrow.way * (mine and -2.4 or 0.8), Burrow.up, Burrow.way) * CF(0, UP_OF.RidgeHead * s + heave - low, 0) * CFrame.Angles(0.05 * math.sin(t * 0.7), 0.06 * math.sin(t * 0.5), 0.07 * math.cos(t * 0.8))
	end
	if not last or (at - last).Magnitude > STEP then
		local p = take(({ "RidgeA", "RidgeB", "RidgeC" })[#trail % 3 + 1])
		if p then
			local along = last and (at - last) * FLAT or way
			along = along.Magnitude > 0.5 and along.Unit or way
			local back = at - along * 1.4
			local on, n = ground(back + UP * 3)
			table.insert(trail, { p = p, cf = lies(on, n, along) * CFrame.Angles(0, rng:NextNumber(-0.1, 0.1) + (rng:NextInteger(0, 1) * math.pi), 0), s = rng:NextNumber(0.88, 1.12) * s, t = 0 })
		end
		last = at
	end
	if now > clodAt and v.Magnitude > 6 then
		clodAt = now + 0.11
		local side = way:Cross(UP) * (rng:NextInteger(0, 1) * 2 - 1)
		throw(({ "ClodA", "ClodB", "ClodC" })[rng:NextInteger(1, 3)], at + way * 1.8 + side * 1.6 + UP * 0.8, side * rng:NextNumber(4, 9) + way * v.Magnitude * 0.5 + UP * rng:NextNumber(9, 15) * (mine and 1 or 1.5), rng:NextNumber(0.35, 0.6) * s)
	end
	if not spray or spray.Parent == nil then
		spray = View.make("Part", { Name = "BurrowSpray", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V3(4.5, 0.4, 3) }, workspace)
		View.make("ParticleEmitter", {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(190, 202, 220)), LightInfluence = 1, Rate = mine and 34 or 70, Lifetime = NumberRange.new(0.5, mine and 1.1 or 1.7), Drag = 3,
			Speed = NumberRange.new(4, mine and 10 or 22), SpreadAngle = Vector2.new(50, 50), Acceleration = V3(0, -9, 0), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Top,
			Size = NumberSequence.new(mine and 0.9 or 1.6, mine and 3.2 or 5.5), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, mine and 0.45 or 0.3), NumberSequenceKeypoint.new(1, 1) }),
		}, spray)
	end
	spray.CFrame = lies(at + UP * 0.4 - way * (mine and 2.5 or 0), normal, way)
	spray:FindFirstChildOfClass("ParticleEmitter").Enabled = v.Magnitude > 5
	-- it is heard before it is there: the ground hums, and he digs
	Sounds.loop("YetiBurrow", mine and 0.35 or 1, { name = "Rumble", at = root, range = 95, rate = 7, speed = 1.35 })
	if now > scrapeAt then
		scrapeAt = now + 0.34
		Sounds.at("Dig", root, mine and 0.35 or 0.9, 80, rng:NextNumber(0.7, 0.85))
	end
	if not mine then
		shakes(at, 34, 0.22)
	end
end

local function ends()
	if head then
		give(head)
		head = nil
	end
	headAt, last, Burrow.way, Burrow.up = 0, nil, nil, nil
	if spray then
		spray:FindFirstChildOfClass("ParticleEmitter").Enabled = false
		task.delay(2, spray.Destroy, spray) -- the next one may be seen from another side
		spray = nil
	end
end

local crater
local function bursts(char)
	local at, normal = ground(char.PrimaryPart.Position)
	local p = take("Crater")
	if p then
		if crater then
			give(crater.p)
		end
		crater = { p = p, cf = lies(at, normal, char.PrimaryPart.CFrame.LookVector) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), t = 0 }
	end
	shower(at, 18, 17, 36, 1)
	puff(at, 1.5, normal)
	Sounds.at("GroundSlam", at, 0.6, 190, 1.2)
	Sounds.at("Dig", at, 1.2, 130, 0.6)
	Sounds.at("YetiAttack", char.PrimaryPart, 1, 200)
	shakes(at, 60, 1)
end

local function settle(dt) -- everything that is on its way up, down, or through the air
	for i = #trail, 1, -1 do
		local e = trail[i]
		e.t += dt
		local rise, sink = math.clamp(e.t / RISE, 0, 1), math.clamp((e.t - LIES) / SINK, 0, 1)
		local over = 1 + 0.16 * math.sin(rise * math.pi) -- a little higher than it stays: the snow is thrown up and falls together
		e.p.CFrame = e.cf * CF(0, (UP_OF[e.p.Name] - DEEP * ((1 - rise) ^ 2 + sink * sink)) * e.s + (over - 1) * 1.5, 0)
		if e.t < RISE + dt * 1.5 then
			e.p.Size = e.p:GetAttribute("Whole") * e.s
		end
		if sink >= 1 then
			give(e.p)
			table.remove(trail, i)
		end
	end
	if crater then
		crater.t += dt
		local rise, sink = math.clamp(crater.t / 0.12, 0, 1), math.clamp((crater.t - 9) / 3, 0, 1)
		crater.p.CFrame = crater.cf * CF(0, UP_OF.Crater - DEEP * ((1 - rise) ^ 2 + sink * sink), 0)
		if sink >= 1 then
			give(crater.p)
			crater = nil
		end
	end
	for i = #flying, 1, -1 do
		local f = flying[i]
		f.t += dt
		if not f.down then
			f.v -= UP * GRAVITY * dt
			f.at += f.v * dt
			f.turn = CFrame.Angles(f.spin.X * dt, f.spin.Y * dt, f.spin.Z * dt) * f.turn
			if f.v.Y < 0 then
				f.floor = f.floor or ground(f.at + UP * 3).Y
				if f.at.Y < f.floor + 0.1 then
					f.floor = ground(f.at + UP * 3).Y -- where it really came down
					f.at = V3(f.at.X, f.floor + 0.05, f.at.Z)
					f.down = f.t
				end
			end
		end
		local gone = f.down and math.clamp((f.t - f.down - 2.5) / 1.5, 0, 1) or f.t > 6 and 1 or 0
		f.p.CFrame = CF(f.at - UP * gone * 1.6) * f.turn
		if gone >= 1 then
			give(f.p)
			table.remove(flying, i)
		end
	end
end

function Burrow.step(dt)
	dt = math.min(dt, 0.1)
	local char = View.cryptid()
	if char and not (char.PrimaryPart and char:GetAttribute("CryptidId") == "Yeti") then
		char = nil
	end
	local want = char and char:GetAttribute("Burrow") or nil
	if want ~= state or char ~= body then
		if state == "Under" then
			ends()
		end
		if want == "Down" then
			splashed = false
			Bodies.play(char, "Burrow")
			Sounds.at("YetiIdle", char.PrimaryPart, 1, 110, 1.1)
		elseif want == "Under" then
			Bodies.play(char, "Tunnel") -- only his own view has that one
		elseif want == "Up" and state == "Under" then
			Bodies.play(char, "Burst")
			bursts(char)
		elseif not want and state == "Down" then
			Bodies.stop(char or body)
		end
		state, body, since = want, char, os.clock()
	end
	if state == "Down" and not splashed and os.clock() - since >= HIT then
		splashed = true
		local cf = char.PrimaryPart.CFrame
		local at, normal = ground(cf.Position + (cf.LookVector * FLAT).Unit * 6)
		shower(at, 9, 11, 22, 0.75)
		puff(at, 1.1, normal)
		Sounds.at("GroundSlam", at, 0.45, 130, 1.35)
		Sounds.at("Dig", at, 1.1, 110, 0.65)
		shakes(at, 45, 0.6)
	elseif state == "Under" then
		rides(char, dt, os.clock())
	end
	if #trail > 0 or #flying > 0 or crater then
		settle(dt)
	end
end

-- For DevTools: is anything of it still to be seen?
function Burrow.count()
	return #trail, #flying
end

return Burrow
