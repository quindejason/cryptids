--[[ Bigfoot's scent, on the screens (Game/Scent decides who left what, and when he may see it).
     For everybody near him: he sniffs, deep and through the nose, and his body does it (the move Sniff, if he has one).
     For him alone: every footprint of the last 15 seconds, each survivor in a colour of their own that stays theirs for the whole round (Brady, 29 Dec 2026). Two things for it:
       - a print: a sole and a heel, left and right, turned the way they went and lying on whatever was walked on. Up to NEAR studs, further away nobody could make one out
       - a light: over every third step, small beside him and larger the further away it is, so that a trail on the other side of the map is a string of lights. They
         shine through trees and houses (one Highlight for each colour, so seven at the most)
     The fresher, the clearer. They come up one after the other in the direction of the walk, so the trail runs, and at the end they go the same way.
     No part is made while he hunts: they wait in two pools. A phone has the same, with fewer prints. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local Moves = require(ReplicatedStorage.Shared.Moves)
local S = View.Config.Cryptids.Bigfoot.Second

local PRINTS = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and 70 or 150 -- at once, two parts each
local LIGHTS = 36 -- for each colour: 15 seconds at a sprint are 98 steps
local SIZE = 20 -- bytes of each (Game/Scent.pack)
local NEAR = 75
local RUNS, RISE, GOES = 0.9, 0.35, 1.4 -- seconds: the trail runs from its oldest to its freshest print, one comes up, all are gone at the end
local SOLE, HEEL = Vector3.new(0.72, 0.1, 1.3), Vector3.new(0.56, 0.1, 0.64) -- slim, or they read as leaves
local AWAY = Vector3.new(0, -300, 0) -- where the lights wait: a Highlight also draws what can't be seen
local CLEAR, FAINT = 0.12, 0.72 -- how much one lets through: the freshest, and the oldest

local steps = {} -- what he knows of: { at, flat (CFrame), born, shows, color, id, print = one of prints, light = one of lights }
local prints = {} -- { sole, heel, of = the step it shows }
local lights = {} -- colour -> { { part, of, wide } }
local glows = {} -- colour -> Highlight
local ends, turn = 0, 0
local folder

local function piece(name, size, parent)
	local p = View.make("Part", { Name = name, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 1, Size = size }, parent)
	View.make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
	return p
end
local function ready()
	if folder then
		return
	end
	folder = View.make("Folder", { Name = "Scent" }, workspace)
	for i = 1, PRINTS do
		prints[i] = { sole = piece("Print", SOLE, folder), heel = piece("Print", HEEL, folder) }
	end
	for n, color in S.Colors do
		local trail = View.make("Model", { Name = "Trail" }, folder)
		lights[n] = {}
		for i = 1, LIGHTS do
			local part = piece("Light", Vector3.one * 0.3, trail)
			part.Color, part.Position = color, AWAY
			lights[n][i] = { part = part, wide = 0.3 }
		end
		glows[n] = View.make("Highlight", { FillColor = color, FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = trail }, trail)
	end
end

local function put(step) -- its print goes back
	local p = step.print
	if p then
		step.print, p.of = nil, nil
		p.sole.Transparency, p.heel.Transparency = 1, 1
	end
end
local function drop(step)
	put(step)
	local l = step.light
	if l then
		step.light, l.of = nil, nil
		l.part.Transparency = 1
		l.part.Position = AWAY
	end
end
local function free(pool, step)
	local worst
	for _, one in pool do
		if not one.of then
			worst = one
			break
		elseif not worst or one.of.born < worst.of.born then
			worst = one
		end
	end
	if worst.of then
		if pool == prints then
			if worst.of.born > step.born then
				return nil -- all of them are fresher
			end
			put(worst.of)
		else
			drop(worst.of)
		end
	end
	worst.of = step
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
	if first then
		for _, step in steps do
			drop(step)
		end
		table.clear(steps)
	end
	ends = now + left
	for i = 0, buffer.len(b) // SIZE - 1 do
		local o = i * SIZE
		local at = Vector3.new(buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8))
		local x, z = buffer.readi8(b, o + 12) / 127, buffer.readi8(b, o + 13) / 127
		local up = Vector3.new(x, math.sqrt(math.max(0.05, 1 - x * x - z * z)), z).Unit
		local a = buffer.readu8(b, o + 14) / 256 * 2 * math.pi
		local way = Vector3.new(math.sin(a), 0, math.cos(a))
		local right = way:Cross(up).Unit -- along the slope, not into it
		local age, color, id = buffer.readu8(b, o + 15) / 10, buffer.readu8(b, o + 17), buffer.readu16(b, o + 18)
		if not lights[color] then
			continue
		end
		local step = {
			at = at, born = now - age, color = color, id = id,
			flat = CFrame.fromMatrix(at + up * 0.03, right, up) * CFrame.Angles(0, buffer.readu8(b, o + 16) == 1 and -0.12 or 0.12, 0), -- toes out
			shows = now + (first and RUNS * math.clamp(1 - age / S.Trail, 0, 1) or 0),
		}
		table.insert(steps, step)
		if id % 3 == 0 then
			step.light = free(lights[color], step)
		end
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
	elseif name == "PrintsGone" then -- they went into hiding: the last steps to it, from number b on
		local now = os.clock()
		for _, step in steps do
			if step.color == a and step.id >= b then
				step.gone = step.gone or now
			end
		end
	elseif name == "Sniff" then
		sniffs(a)
	elseif name == "Cancel" and sniff and sniff[1] == a then
		Sounds.fade(sniff[2], 0.12)
		sniff = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if not folder then
		if View.hunting() and View.role() == "Cryptid" and View.State:GetAttribute("Cryptid") == "Bigfoot" then
			ready() -- before he needs them
		end
		return
	end
	local now = os.clock()
	local on = now < ends + GOES and View.phase() == "Hunt" and View.role() == "Cryptid" and View.alive()
	if not on and #steps == 0 then
		return
	end
	turn = (turn + 1) % 3 -- a third of them in each frame
	local eye = workspace.CurrentCamera.CFrame.Position
	local shine = 0 -- how strong the lights are behind things
	if on then
		shine = math.clamp((ends + GOES - 0.3 - now) / 0.8, 0, 1)
	end
	for _, glow in glows do
		local t = 1 - 0.62 * shine
		if math.abs(glow.FillTransparency - t) > 0.02 or shine == 0 and glow.FillTransparency < 1 then
			glow.FillTransparency = t
		end
	end
	for i = #steps, 1, -1 do
		local step = steps[i]
		if on and i % 3 ~= turn then
			continue
		end
		local age = (now - step.born) / S.Trail
		local old = math.clamp(age, 0, 1)
		local gone = math.clamp((now - ends - (GOES - 0.6) * (1 - old)) / 0.6, 0, 1) -- the oldest go first
		if step.gone then
			gone = math.max(gone, math.clamp((now - step.gone) / 0.4, 0, 1))
		end
		local seen = math.clamp((now - step.shows) / RISE, 0, 1) * (1 - gone) * math.clamp((1 - age) * S.Trail, 0, 1)
		if not on or gone >= 1 or age >= 1 then
			drop(step)
			steps[i] = steps[#steps]
			steps[#steps] = nil
			continue
		end
		local far = (step.at - eye).Magnitude
		local t = 1 - (1 - (CLEAR + (FAINT - CLEAR) * old ^ 0.8)) * seen
		if far < NEAR and not step.print then
			local p = free(prints, step)
			if p then
				step.print = p
				p.sole.CFrame, p.heel.CFrame = step.flat * CFrame.new(0, 0, -0.4), step.flat * CFrame.new(0, 0, 0.62)
				p.sole.Color, p.heel.Color = S.Colors[step.color], S.Colors[step.color]
			end
		elseif step.print and far > NEAR + 8 then
			put(step)
		end
		if step.print then
			step.print.sole.Transparency, step.print.heel.Transparency = t, t
		end
		local l = step.light
		if l then -- nearly as large on the screen far away as near, and an old one is smaller: a Highlight has only one strength. It comes and goes by its size, never by
			-- its transparency: from 0.05 on the engine draws no Highlight on a part, and the trail was gone behind every tree (seen 29 Dec 2026)
			local wide = math.clamp(0.1 + far * 0.012, 0.26, 4.5) * (1.1 - 0.6 * old) * math.max(seen, 0.02)
			if math.abs(wide - l.wide) > 0.08 * l.wide then
				l.wide = wide
				l.part.Size = Vector3.one * wide
			end
			l.part.Position = step.at + Vector3.new(0, 0.7 + wide * 0.8, 0)
			l.part.Transparency = seen > 0.04 and 0 or 1
		end
	end
end)

return {}
