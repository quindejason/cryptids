--!nocheck
--[[ What moves on a map (method/light-and-life.md, 27 Dec 2026). Runs only while editing, on a map that stands. It builds nothing again and moves
     nothing: it only marks pieces for Client/Sway (tag "Life" and a few attributes), and lets smoke lean with the wind.
         local Life = require(game.ServerStorage.CinemaBuilders:Clone().Life)
         return Life.run("Wendigo")          as often as you like: it takes its own marks away first. Answers with what it marked
         Life.clear(workspace.Maps.Wendigo)  takes them away and nothing else
     Run it again whenever the map was built again, and after everything else that places things there (WendigoLight, SmallMaps).
     A map's recipe is one function below. Its words:
       c.plants(names, o)     each piece stands on its own foot. o.bend = how far it leans at most (radians), o.only = function(part) -> false to leave one out
       c.hang(parts, o)       parts swing as one from o.at (default: the top of their box). o.give, o.len, o.lights = take the lamps in their box along
       c.hangs(name, o)       one c.hang for every prop of that name. o.pick = function(part) -> true for the pieces of it that hang
       c.spans(name, o)       a prop that hangs between two points along its own X: a string of bulbs, a wire. o.give, o.lights, o.also = { names that hang on it }
       c.rags(name, o)        o.knot = where it is tied, o.way = where it points, both in the piece's own space
       c.flags(name, o)       cloth held along one edge: o.pole = that edge's direction in the piece's own space, o.edge = which side of its box it is on
       c.turns(name, o)       o.axle (own space), o.rate, o.windy
       c.smoke(names)         the emitters in pieces of these names lean with the wind
     Pieces of one prop all carry the prop's name and lie loose in a folder (CinemaBuilders/Forge), so a prop is found as pieces that touch. ]]
local CollectionService = game:GetService("CollectionService")
local V3, CF = Vector3.new, CFrame.new
local UP = Vector3.yAxis
local ATTRS = { "Life", "G", "Piv", "Ax", "Len", "Give", "Half", "Bend", "Wide", "Rate", "Windy", "Out" }
local Life = {}

function Life.clear(map)
	local n = 0
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and CollectionService:HasTag(d, "Life") then
			CollectionService:RemoveTag(d, "Life")
			for _, a in ATTRS do
				d:SetAttribute(a, nil)
			end
			n += 1
		elseif d:IsA("ParticleEmitter") and d:GetAttribute("LifeDrag") then
			d.Drag, d.WindAffectsDrag = d:GetAttribute("LifeDrag"), false
			d:SetAttribute("LifeDrag", nil)
		end
	end
	return n
end

-- the box of some pieces, in the world
local function box(parts)
	local lo, hi = V3(1, 1, 1) * 1e9, V3(1, 1, 1) * -1e9
	for _, p in parts do
		local c, s = p.CFrame, p.Size / 2
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				for z = -1, 1, 2 do
					local q = c * V3(s.X * x, s.Y * y, s.Z * z)
					lo, hi = lo:Min(q), hi:Max(q)
				end
			end
		end
	end
	return lo, hi
end
Life.box = box

function Life.on(map)
	local c = { map = map, n = 0, said = {}, byName = {} }
	for _, d in map.Scenery:GetDescendants() do
		if d:IsA("BasePart") then
			c.byName[d.Name] = c.byName[d.Name] or {}
			table.insert(c.byName[d.Name], d)
		end
	end
	local function say(what, n)
		table.insert(c.said, what .. " " .. n)
	end
	local function mark(part, kind, g, at, axis, o)
		CollectionService:AddTag(part, "Life")
		part:SetAttribute("Life", kind)
		part:SetAttribute("G", g)
		part:SetAttribute("Piv", part.CFrame:PointToObjectSpace(at))
		part:SetAttribute("Ax", axis and part.CFrame:VectorToObjectSpace(axis) or nil)
		for k, v in o or {} do
			part:SetAttribute(k, v)
		end
	end
	local function group()
		c.n += 1
		return c.n
	end
	c.mark, c.group = mark, group

	local roofs = RaycastParams.new()
	roofs.FilterType, roofs.RespectCanCollide, roofs.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, { map.Scenery }
	function c.roofed(p) -- is there a roof over it? Then no wind gets there
		return workspace:Raycast(p + V3(0, 0.5, 0), V3(0, 45, 0), roofs) ~= nil
	end

	-- the props of one name: pieces whose boxes touch belong together
	function c.props(name, pad)
		local list, out, done = c.byName[name] or {}, {}, {}
		local boxes = {}
		for i, p in list do
			local lo, hi = box({ p })
			boxes[i] = { lo - V3(1, 1, 1) * (pad or 0.15), hi + V3(1, 1, 1) * (pad or 0.15) }
		end
		for i in list do
			if not done[i] then
				local set, queue = {}, { i }
				done[i] = true
				while #queue > 0 do
					local k = table.remove(queue)
					table.insert(set, list[k])
					for j in list do
						if not done[j] then
							local a, b = boxes[k], boxes[j]
							if a[1].X < b[2].X and b[1].X < a[2].X and a[1].Y < b[2].Y and b[1].Y < a[2].Y and a[1].Z < b[2].Z and b[1].Z < a[2].Z then
								done[j] = true
								table.insert(queue, j)
							end
						end
					end
				end
				table.insert(out, set)
			end
		end
		return out
	end

	local function lamps(lo, hi, pad, names) -- the bulbs and flames in a box
		local out = {}
		for _, name in names or { "Flame", "Bulb" } do
			for _, p in c.byName[name] or {} do
				local q = p.Position
				if not CollectionService:HasTag(p, "Life") and q.X > lo.X - pad and q.X < hi.X + pad and q.Y > lo.Y - pad and q.Y < hi.Y + pad and q.Z > lo.Z - pad and q.Z < hi.Z + pad then
					table.insert(out, p)
				end
			end
		end
		return out
	end
	c.lamps = lamps

	function c.plants(names, o)
		o = o or {}
		local n = 0
		for _, name in names do
			for _, p in c.byName[name] or {} do
				if p.CanCollide or o.only and not o.only(p) then
					continue
				end
				local lo, hi = box({ p })
				local tall, wide = hi.Y - lo.Y, math.max(hi.X - lo.X, hi.Z - lo.Z)
				local foot = V3((lo.X + hi.X) / 2, lo.Y + (o.sunk or 0.15), (lo.Z + hi.Z) / 2)
				mark(p, "Plant", nil, foot, nil, { Len = tall, Wide = wide, Bend = o.bend or math.clamp(0.55 / math.max(tall, wide * 1.5), 0.02, 0.15) })
				n += 1
			end
		end
		say("plants", n)
	end

	function c.hang(parts, o)
		o = o or {}
		local lo, hi = box(parts)
		local at = o.at or V3((lo.X + hi.X) / 2, hi.Y, (lo.Z + hi.Z) / 2)
		local list = table.clone(parts)
		if o.lights ~= false then
			for _, p in lamps(lo, hi, 0.4) do
				table.insert(list, p)
			end
		end
		local give = o.give or 0.12
		if c.roofed(at) then
			give *= 0.12 -- only a draught
		end
		local g = group()
		for _, p in list do
			mark(p, "Hang", g, at, nil, { Len = o.len or math.max(0.4, (hi.Y - lo.Y) * 0.6), Give = give })
		end
		return list
	end
	function c.hangs(name, o)
		o = o or {}
		local n = 0
		for _, set in c.props(name, o.pad) do
			local some = {}
			for _, p in set do
				if not o.pick or o.pick(p, set) then
					table.insert(some, p)
				end
			end
			if #some > 0 then
				c.hang(some, o)
				n += 1
			end
		end
		say(name, n)
	end

	function c.spans(name, o)
		o = o or {}
		local n = 0
		for _, set in c.props(name, o.pad) do
			local long = set[1]
			for _, p in set do
				long = p.Size.X > long.Size.X and p or long
			end
			local cf = long.CFrame
			if math.abs(cf.RightVector.Y) > 0.6 or o.only and not o.only(long) then -- it stands on end: no span
				continue
			end
			local at = cf * V3(0, long.Size.Y / 2 - 0.05, 0) -- its two ends are at the top of its box
			local lo, hi = box(set)
			local list = table.clone(set)
			for _, p in lamps(lo, hi, 0.5, o.also and { "Flame", "Bulb", table.unpack(o.also) } or nil) do
				table.insert(list, p)
			end
			local give = (o.give or 0.2) * (c.roofed(at) and 0.12 or 1)
			local g = group()
			for _, p in list do
				mark(p, "Span", g, at, cf.RightVector, { Len = o.len or math.max(0.5, long.Size.Y * 0.6), Give = give, Half = long.Size.X / 2 })
			end
			n += 1
		end
		say(name, n)
	end

	function c.rags(name, o)
		local n = 0
		for _, p in c.byName[name] or {} do
			if not o.only or o.only(p) then
				local s = p.Size
				local knot = o.knot(s)
				mark(p, "Rag", nil, p.CFrame * knot, p.CFrame:VectorToWorldSpace(o.way(s)).Unit, { Len = s.Magnitude, Give = o.give or 1 })
				n += 1
			end
		end
		say(name, n)
	end

	function c.turns(name, o)
		local n = 0
		for _, set in c.props(name, o.pad) do
			local some = {}
			for _, p in set do
				if not o.pick or o.pick(p, set) then
					table.insert(some, p)
				end
			end
			if #some > 0 then
				local lo, hi = box(some)
				local at = o.at and o.at(some) or (lo + hi) / 2
				local axle = o.axle(some)
				local g = group()
				for _, p in some do
					mark(p, "Turn", g, at, axle, { Rate = o.rate or 0.4, Windy = o.windy })
				end
				n += 1
			end
		end
		say(name, n)
	end

	function c.smoke(names, drag)
		local n = 0
		for _, name in names do
			for _, p in c.byName[name] or {} do
				for _, e in p:GetDescendants() do
					if e:IsA("ParticleEmitter") then
						e:SetAttribute("LifeDrag", e:GetAttribute("LifeDrag") or e.Drag)
						e.Drag, e.WindAffectsDrag = math.max(e.Drag, drag or 0.35), true
						n += 1
					end
				end
			end
		end
		say("smoke", n)
	end
	return c
end

local R = {}
Life.Recipes = R

-- A red rag on a rope (art/source/siding9/things.py, Rag): tied at one end, 0.25 in from the end of its box and 0.25 under its top, and it was
-- built blown out along +X with its end hanging a little
local function rag(c, name)
	c.rags(name, {
		knot = function(s)
			return V3(-s.X / 2 + 0.25, s.Y / 2 - 0.25, 0)
		end,
		way = function()
			return V3(0.96, -0.29, 0)
		end,
	})
end

function R.Wendigo(c)
	c.plants({ "DryStalks", "Reeds" })
	rag(c, "Rag")
	c.smoke({ "Smoke" })
end

function R.Yeti(c)
	c.plants({ "DryStalks" })
	c.spans("FlagSpan", { give = 1 })
	c.smoke({ "Smoke" })
end

function R.ElSilbon(c)
	c.plants({ "GrassDry", "GrassLow", "Reeds", "ReedsLow", "MaizeRow" })
	c.spans("Garland", { give = 0.22 })
	c.spans("Wire", { give = 0.05, lights = false })
	c.smoke({ "Smoke" })
end

function R.Double(c)
	c.plants({ "DryGrass", "CornRow" })
	c.smoke({ "Smoke" })
end

function R.Krampus(c)
	c.plants({ "DryStalks" })
	c.spans("Garland", { give = 0.22, also = { "BigStar" } })
	c.smoke({ "Smoke" })
end

function R.Bigfoot(c)
	c.plants({ "Fern1", "Fern2", "FernBank", "Sorrel", "GrassTuft", "Sapling", "Brush1", "Brush2" })
	c.smoke({ "Smoke" })
end

function Life.run(id, recipe)
	local map = workspace.Maps[id]
	local was = Life.clear(map)
	local c = Life.on(map)
	;(recipe or R[id])(c)
	return id .. ": took " .. was .. " old marks away. " .. table.concat(c.said, ", ") .. ". Things that move as one: " .. c.n
end

return Life
