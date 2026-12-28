--[[ Bigfoot's scent, on the screens (Game/Scent decides who left what, and when he may see it).
     For everybody near him: he sniffs, deep and through the nose, and his body does it (the move Sniff, if he has one).
     For him alone: footprints where people walked. A sole and a heel each, left and right, turned the way they went and lying on whatever was walked on.
     Warm and faint, like something that is still a little warmer than the ground: the fresher, the clearer. They come up one after the other in the
     direction of the walk, so the trail runs away from him, and at the end they go the same way. A little steam rises from the freshest ones.
     No part is made while he hunts: they wait in a pool, and the faintest one is used again when it is empty. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local Moves = require(ReplicatedStorage.Shared.Moves)
local S = View.Config.Cryptids.Bigfoot.Second

local ROOM = 160 -- prints at once, two parts each
local SIZE = 18 -- bytes of each (Game/Scent.pack)
local RUNS, RISE, GOES = 0.9, 0.35, 1.4 -- seconds: the trail runs from its oldest to its freshest print, one comes up, all are gone at the end
local WARM, COLD = Color3.fromRGB(196, 122, 58), Color3.fromRGB(104, 74, 54)
local SOLE, HEEL = Vector3.new(0.72, 0.1, 1.3), Vector3.new(0.56, 0.1, 0.64) -- slim, or they read as leaves
local CLEAR, FAINT = 0.42, 0.9 -- how much one lets through: the freshest, and the oldest

local prints = {} -- { sole, heel, at, age, shows (os.clock) } or nothing in it: free
local ends, turn = 0, 0
local folder, steam, puff

local function piece(size)
	local p = View.make("Part", { Name = "Print", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 1, Size = size }, folder)
	View.make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
	return p
end
local function ready()
	if folder then
		return
	end
	folder = View.make("Folder", { Name = "Scent" }, workspace)
	for i = 1, ROOM do
		prints[i] = { sole = piece(SOLE), heel = piece(HEEL) }
	end
	puff = View.make("Attachment", { Name = "ScentSteam" }, workspace.Terrain)
	steam = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(206, 160, 116)), LightInfluence = 0, LightEmission = 0.25, Rate = 0, Lifetime = NumberRange.new(1.1, 1.9),
		Speed = NumberRange.new(0.5, 1.1), SpreadAngle = Vector2.new(16, 16), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25), EmissionDirection = Enum.NormalId.Top, Size = NumberSequence.new(0.5, 1.5),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.8), NumberSequenceKeypoint.new(1, 1) }),
	}, puff)
end

local function drop(p)
	p.shows, p.sole.Transparency, p.heel.Transparency = nil, 1, 1
end

local function take() -- an empty one, or the oldest
	local worst
	for _, p in prints do
		if not p.shows then
			return p
		elseif not worst or p.born < worst.born then
			worst = p
		end
	end
	return worst
end

-- some more of them, and for how many seconds he still sees them
local function come(b, left)
	if typeof(b) ~= "buffer" or View.role() ~= "Cryptid" then
		return
	end
	ready()
	local now = os.clock()
	local first = now > ends
	ends = now + left
	for i = 0, buffer.len(b) // SIZE - 1 do
		local o = i * SIZE
		local at = Vector3.new(buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8))
		local x, z = buffer.readi8(b, o + 12) / 127, buffer.readi8(b, o + 13) / 127
		local up = Vector3.new(x, math.sqrt(math.max(0.05, 1 - x * x - z * z)), z).Unit
		local a = buffer.readu8(b, o + 14) / 256 * 2 * math.pi
		local way = Vector3.new(math.sin(a), 0, math.cos(a))
		local right = way:Cross(up).Unit -- along the slope, not into it
		local age = buffer.readu8(b, o + 15) / 10
		local flat = CFrame.fromMatrix(at + up * 0.03, right, up) * CFrame.Angles(0, buffer.readu8(b, o + 16) == 1 and -0.12 or 0.12, 0) -- toes out
		local p = take()
		p.at, p.born = at, now - age
		p.shows = now + (first and RUNS * math.clamp(1 - age / S.Trail, 0, 1) or 0)
		p.sole.CFrame, p.heel.CFrame = flat * CFrame.new(0, 0, -0.4), flat * CFrame.new(0, 0, 0.62)
		p.sole.Transparency, p.heel.Transparency = 1, 1
	end
end

local sniff = nil
local function sniffs(monster)
	local root = monster and monster.PrimaryPart
	if not root then
		return
	end
	local act = Moves.Bigfoot.Acts.Sniff
	if act then -- his head is highest when the server says so
		Bodies.play(monster, "Sniff", (act.hit or S.Windup) / S.Windup)
	end
	local mine = monster == View.char()
	sniff = { monster, Sounds.at("YetiSniff", root, mine and 0.8 or 1.2, S.Heard, 0.72) }
end

ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Effect").OnClientEvent:Connect(function(name, a, b)
	if name == "Prints" then
		come(a, b)
	elseif name == "Sniff" then
		sniffs(a)
	elseif name == "Cancel" and sniff and sniff[1] == a then
		Sounds.fade(sniff[2], 0.12)
		sniff = nil
	end
end)

local breathed = 0
RunService.RenderStepped:Connect(function()
	if not folder then
		if View.hunting() and View.role() == "Cryptid" and View.State:GetAttribute("Cryptid") == "Bigfoot" then
			ready() -- before he needs them
		end
		return
	end
	local now = os.clock()
	local on = now < ends + GOES and View.phase() == "Hunt" and View.role() == "Cryptid" and View.alive()
	turn = (turn + 1) % 3 -- a third of them in each frame
	local fresh
	for i, p in prints do
		if not p.shows then
			continue
		end
		local age = (now - p.born) / S.Trail
		if not on then
			drop(p)
			continue
		end
		if now > p.shows + RISE and age < 0.6 and now < ends and math.random() < 0.2 and (not fresh or p.born > fresh.born) then
			fresh = p
		end
		if i % 3 == turn then
			local old = math.clamp(age, 0, 1)
			local here = math.clamp((now - p.shows) / RISE, 0, 1)
			local gone = math.clamp((now - ends - (GOES - 0.6) * (1 - old)) / 0.6, 0, 1) -- the oldest go first
			local seen = here * (1 - gone) * math.clamp((1.35 - age) * 3, 0, 1)
			local t = 1 - (1 - (CLEAR + (FAINT - CLEAR) * old ^ 0.8)) * seen
			local color = WARM:Lerp(COLD, old)
			p.sole.Transparency, p.heel.Transparency, p.sole.Color, p.heel.Color = t, t, color, color
			if gone >= 1 or age > 1.35 then
				drop(p)
			end
		end
	end
	if fresh and now - breathed > 0.14 then
		breathed = now
		puff.WorldPosition = fresh.at + Vector3.new(0, 0.15, 0)
		steam:Emit(1)
	end
end)

return {}
