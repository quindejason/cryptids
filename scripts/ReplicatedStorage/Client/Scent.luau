--[[ Bigfoot tracks people, on the screens (Game/Scent decides who left what, and what he may see).
     For everybody near him: he sniffs, deep and through the nose, and his body does it (the move Sniff, if he has one).
     For him alone (Brady, 29 Dec 2026):
       - prints, always: two together here and there, never two pairs within sight of each other (Config, Gap), a boot each (art/source/bigfoot/bootprint.py), turned the way they went and lying on whatever was walked on. Without a colour, the older the fainter.
         Those of the person whose print he looks at take that person's colour, which stays theirs for the whole round
       - a way, for some seconds after a sniff: a string of lights in that colour, running from the print he looked at to where they are now, along the way they really went. They shine
         through trees and houses (one Highlight), small beside him and larger the further away they are. The one at the end is the largest
     No part is made while he hunts: they wait in two pools. A phone has the same, with fewer prints.
     Others read: View.print = the print he looks at { color, id }, or nil (Client/Controls sends it with the key, Client/Hud and Client/Cues show it). View.trail = until when he sees a way. ]]
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Sounds = require(script.Parent.Sounds)
local Moves = require(ReplicatedStorage.Shared.Moves)
local S = View.Config.Cryptids.Bigfoot.Second

local PRINTS = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and 44 or 80 -- at once
local LIGHTS = 120
local SIZE = 20 -- bytes of each (Game/Scent.pack)
local RUNS, RISE, GOES = 1.1, 0.3, 1.4 -- seconds: the way runs from the print to the person, one light comes up, all are gone at the end
local BOOT, LONG = "rbxassetid://90358946278959", Vector3.new(0.72, 0.04, 2) -- a print with its tread, toes to -Z
local AWAY = Vector3.new(0, -300, 0) -- where the lights wait: a Highlight also draws what can't be seen
local CLEAR, FAINT, OWN = 0.2, 0.8, 0.12 -- how much one lets through: the freshest, the oldest, and those of whoever he looks for
local COLD = Color3.fromRGB(92, 102, 116) -- nobody's colour. Dark, or the glow of the material turns a print into a lamp (seen 29 Dec 2026)
local DIM = 0.5 -- the same for somebody's colour on the ground

local steps = {} -- prints he knows of: { at, flat (CFrame), born, color, id, print = one of prints }
local prints = {} -- { part, of = the step it shows }
local way = {} -- the lights of the way: { at, id, shows, light = one of lights }, from the print he looked at on
local lights = {} -- { part, of, wide }
local glow, model
local ends, lit, turn, looks = 0, nil, 0, 0
local folder
local wall = RaycastParams.new()
wall.FilterType, wall.RespectCanCollide, wall.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true

local function by(list) -- as in Game/Scent
	return type(list) == "table" and list[math.clamp(View.State:GetAttribute("Survivors") or #list, 1, #list)] or list
end
local LOOK = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Transparency = 1 }
local function piece(name, size, parent)
	local p = View.make("Part", LOOK, parent)
	p.Name, p.Size = name, size
	View.make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
	return p
end
local boot -- one print, the others are copies of it
task.spawn(function()
	local ok, part = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromUri(BOOT), { CollisionFidelity = Enum.CollisionFidelity.Box })
	end)
	if ok and part then
		for k, v in LOOK do
			part[k] = v
		end
		part.Name, part.Size = "Print", LONG
		boot = part
	end
end)
local function ready()
	if folder then
		return
	end
	folder = View.make("Folder", { Name = "Scent" }, workspace)
	for i = 1, PRINTS do
		local part = boot and boot:Clone() or piece("Print", LONG, folder) -- a plain oval, if the boot never arrived
		part.Parent = folder
		prints[i] = { part = part }
	end
	model = View.make("Model", { Name = "Trail" }, folder)
	for i = 1, LIGHTS do
		local part = piece("Light", Vector3.one * 0.3, model)
		part.Position = AWAY
		lights[i] = { part = part, wide = 0.3 }
	end
	glow = View.make("Highlight", { FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = model }, model)
end

local function put(step) -- its print goes back
	local p = step.print
	if p then
		step.print, p.of = nil, nil
		p.part.Transparency = 1
	end
end
local function out(one)
	local l = one.light
	if l then
		one.light, l.of = nil, nil
		l.part.Transparency, l.part.Position = 1, AWAY
	end
end
local function free(pool, step) -- one that isn't used, or the one of the oldest step, if that is older than this one
	local worst
	for _, one in pool do
		if not one.of then
			worst = one
			break
		elseif not worst or one.of.id < worst.of.id then
			worst = one
		end
	end
	if worst.of then
		if pool == lights then
			out(worst.of)
		elseif worst.of.born > step.born then
			return nil
		else
			put(worst.of)
		end
	end
	worst.of = step
	return worst
end

local function read(b, fn)
	for i = 0, buffer.len(b) // SIZE - 1 do
		local o = i * SIZE
		fn(Vector3.new(buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8)), buffer.readu8(b, o + 15) / 2, buffer.readu8(b, o + 17), buffer.readu16(b, o + 18), o)
	end
end
local function come(b) -- more prints around him
	if typeof(b) ~= "buffer" or View.role() ~= "Cryptid" then
		return
	end
	ready()
	local now = os.clock()
	read(b, function(at, age, color, id, o)
		local x, z = buffer.readi8(b, o + 12) / 127, buffer.readi8(b, o + 13) / 127
		local up = Vector3.new(x, math.sqrt(math.max(0.05, 1 - x * x - z * z)), z).Unit
		local a = buffer.readu8(b, o + 14) / 256 * 2 * math.pi
		local right = Vector3.new(math.sin(a), 0, math.cos(a)):Cross(up).Unit -- along the slope, not into it
		table.insert(steps, { at = at, born = now - age, color = color, id = id, since = now,
			flat = CFrame.fromMatrix(at + up * 0.03, right, up) * CFrame.Angles(0, buffer.readu8(b, o + 16) == 1 and -0.12 or 0.12, 0) }) -- toes out
	end)
end
local function goes(b, left, color) -- the way of the one he smells, and later what comes to it
	if typeof(b) ~= "buffer" or View.role() ~= "Cryptid" or not S.Colors[color] then
		return
	end
	ready()
	local now = os.clock()
	local first = now > ends or lit ~= color
	if first then
		for _, one in way do
			out(one)
		end
		table.clear(way)
		lit, glow.FillColor = color, S.Colors[color]
		for _, l in lights do
			l.part.Color = S.Colors[color]
		end
	end
	ends = now + left
	View.trail = ends
	local list = {}
	read(b, function(at, _, _, id)
		table.insert(list, { at = at, id = id })
	end)
	table.sort(list, function(p, q)
		return p.id < q.id
	end)
	for i, one in list do
		one.shows = now + (first and RUNS * i / #list or 0)
		one.light = free(lights, one)
		table.insert(way, one)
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

ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Effect").OnClientEvent:Connect(function(name, a, b, c)
	if name == "Prints" then
		come(a)
	elseif name == "Trail" then
		goes(a, b, c)
	elseif name == "PrintsGone" then -- they went into hiding: the last steps to it, from number b on
		local now = os.clock()
		for _, step in steps do
			if step.color == a and step.id >= b then
				step.gone = step.gone or now
			end
		end
		if lit == a then
			for _, one in way do
				if one.id >= b then
					one.gone = one.gone or now
				end
			end
		end
	elseif name == "Sniff" then
		sniffs(a)
	elseif name == "Cancel" and sniff and sniff[1] == a then
		Sounds.fade(sniff[2], 0.12)
		sniff = nil
	end
end)

-- the print in the middle of his view: the closest to it, within a few degrees or two and a half studs, and nothing solid before it
local function look(camera)
	local eye, ahead = camera.CFrame.Position, camera.CFrame.LookVector
	local best = {}
	for _, step in steps do
		if step.print and not step.gone then
			local to = step.at - eye
			local far = to.Magnitude
			local angle = math.acos(math.clamp(ahead:Dot(to / far), -1, 1))
			if angle < math.max(0.1, math.atan(2.5 / far)) then
				table.insert(best, { step, angle * (1 + far / 100), to })
			end
		end
	end
	table.sort(best, function(a, b)
		return a[2] < b[2]
	end)
	wall.FilterDescendantsInstances = { View.char(), folder }
	for i = 1, math.min(3, #best) do
		if not workspace:Raycast(eye, best[i][3] * 0.96, wall) then
			return best[i][1]
		end
	end
	return nil
end

RunService.RenderStepped:Connect(function()
	local mine = View.phase() == "Hunt" and View.role() == "Cryptid" and View.State:GetAttribute("Cryptid") == "Bigfoot"
	if not folder then
		if mine and View.hunting() then
			ready() -- before he needs them
		end
		return
	end
	local now = os.clock()
	mine = mine and View.alive()
	if not mine then
		if #steps > 0 or #way > 0 or View.print then
			for _, step in steps do
				put(step)
			end
			for _, one in way do
				out(one)
			end
			table.clear(steps)
			table.clear(way)
			ends, lit, View.print, View.trail = 0, nil, nil, nil
			glow.FillTransparency = 1
		end
		return
	end
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position
	if now > looks then
		looks = now + 0.1
		View.print = look(camera)
	end
	---------------- the prints
	turn = (turn + 1) % 3 -- a third of them in each frame
	local near, trail = by(S.Near), by(S.Trail)
	local smells = now < ends and lit or nil
	for i = #steps, 1, -1 do
		if i % 3 ~= turn then
			continue
		end
		local step = steps[i]
		local old = (now - step.born) / trail
		if old >= 1 or step.gone and now - step.gone > 0.4 then
			put(step)
			steps[i] = steps[#steps]
			steps[#steps] = nil
			continue
		end
		local far = (step.at - eye).Magnitude
		if far < near and not step.print then
			local p = free(prints, step)
			if p then
				step.print, step.since = p, now
				p.part.CFrame = step.flat
			end
		elseif step.print and far > near + 5 then
			put(step)
		end
		local p = step.print
		if p then
			local own = step.color == smells or View.print ~= nil and View.print.color == step.color
			local seen = math.clamp((now - step.since) / RISE, 0, 1) * math.clamp((1 - old) * 6, 0, 1) * (step.gone and 1 - math.clamp((now - step.gone) / 0.4, 0, 1) or 1)
				* math.clamp((near - far) / 8, 0.15, 1)
			local t = 1 - (1 - (own and OWN or CLEAR + (FAINT - CLEAR) * old ^ 0.8)) * seen
			local color = own and S.Colors[step.color]:Lerp(Color3.new(), DIM) or COLD
			if p.color ~= color then
				p.color, p.part.Color = color, color
			end
			p.part.Transparency = t
		end
	end
	---------------- the way
	if #way == 0 then
		return
	end
	local shine = math.clamp((ends + GOES - 0.3 - now) / 0.8, 0, 1) -- how strong the lights are behind things
	glow.FillTransparency = 1 - 0.62 * shine
	if now > ends + GOES then
		for _, one in way do
			out(one)
		end
		table.clear(way)
		lit, View.trail, glow.FillTransparency = nil, nil, 1
		return
	end
	for i, one in way do
		local l = one.light
		if not l then
			continue
		end
		local gone = math.clamp((now - ends - (GOES - 0.6) * i / #way) / 0.6, 0, 1) -- they go in the same direction
		if one.gone then
			gone = math.max(gone, math.clamp((now - one.gone) / 0.4, 0, 1))
		end
		local seen = math.clamp((now - one.shows) / RISE, 0, 1) * (1 - gone)
		-- nearly as large on the screen far away as near. It comes and goes by its size, never by its transparency: from 0.05 on the engine draws no Highlight on a part, and the trail
		-- was gone behind every tree (seen 29 Dec 2026)
		local far = (one.at - eye).Magnitude
		local wide = math.clamp(0.1 + far * 0.012, 0.26, 4.5) * (i == #way and 1.5 or 0.8) * math.max(seen, 0.02)
		if math.abs(wide - l.wide) > 0.08 * l.wide then
			l.wide = wide
			l.part.Size = Vector3.one * wide
		end
		l.part.Position = seen > 0.04 and one.at + Vector3.new(0, 0.7 + wide * 0.8, 0) or AWAY
		l.part.Transparency = seen > 0.04 and 0 or 1
	end
end)

return {}
