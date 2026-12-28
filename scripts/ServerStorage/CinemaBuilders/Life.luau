--!nocheck
--[[ What moves on a map (method/light-and-life.md, 27 Dec 2026). Runs only while editing, on a map that stands. It builds nothing again and moves
     nothing: it only marks pieces for Client/Sway (tag "Life" and a few attributes), and lets smoke lean with the wind.
         local Life = require(game.ServerStorage.CinemaBuilders:Clone().Life)
         return Life.run("Wendigo")          as often as you like: it takes its own marks away first. Answers with what it marked
         Life.clear(workspace.Maps.Wendigo)  takes them away and nothing else
         Life.check(workspace.Maps.Wendigo)  what swings about the wrong line, and which string ends in the air
     Run it again whenever the map was built again, and after everything else that places things there (WendigoLight, SmallMaps).
     A map's recipe is one function below. Its words:
       c.plants(names, o)     each piece stands on its own foot. o.bend = how far it leans at most (radians), o.only = function(part) -> false to leave one out.
                              Ground cover (much wider than high) is left still; a row only leans across
       c.hang(parts, o)       parts swing as one from o.at (default: the top of their box). o.give, o.len, o.lights = take the lamps in their box along
       c.hangs(name, o)       one c.hang for every prop of that name. o.pick = function(part) -> true for the pieces of it that hang.
                              One that stands on something is left alone (a lantern on a table), unless o.stands
       c.signs(name, o)       a board under an iron arm: the arm (its biggest piece) stays, the board swings about the arm's line
       c.spans(name, o)       a prop that hangs between two points along its own X: a string of bulbs, a wire. o.give, o.lights, o.also = { names that hang on it }
       c.rags(name, o)        o.knot = where it is tied, o.way = where it points, both in the piece's own space
       c.flags(name, o)       cloth held along one edge: o.pole = that edge's direction in the piece's own space, o.edge = which side of its box it is on
       c.turns(name, o)       o.axle (own space), o.rate, o.windy
       c.cloth(name, o)       the cloth of that prop gets bones: the piece from ServerStorage.LifeKit[o.kit] (art/source/life/cloth.py, the same mesh with a
                              skeleton) takes the place of the still one, which goes to ServerStorage.LifeOld. o.axis = the line it is held along, in its
                              own space (none: tied at one point), o.sheet = its chains lie side by side, o.give. Answers how many now have bones
       c.smoke(names)         the emitters in pieces of these names lean with the wind
       c.birds(name, o)       every piece of that name is a bird that flies off when somebody runs past (Game/Roosts, Client/Alive): it becomes
                              Props.Roost<n> with o.kit, o.near, o.call, and the still one goes to ServerStorage.LifeOld. Needs ReplicatedStorage[o.kit],
                              and the map's scenario has to call require(Game.Roosts)(kit)
     Life.kit(name, model, bones)   once per place and cloth: puts the mesh with bones of art/source/life/cloth.py into ServerStorage.LifeKit under
                              that name ("Rag", "FlagSpan", ...). bones = what <Object>Bones.luau returns: if the upload brought no Bone objects,
                              they are made from it, with the same names and places
     Life.egretKit(model)     once per place: makes ReplicatedStorage.Egrets from the model of art/source/life/egret.py and one Heron of El Silbon's map
     Pieces of one prop all carry the prop's name and lie loose in a folder (CinemaBuilders/Forge), so a prop is found as pieces that touch. ]]
local CollectionService = game:GetService("CollectionService")
local V3, CF = Vector3.new, CFrame.new
local UP = Vector3.yAxis
local ATTRS = { "Along", "Life", "G", "Piv", "Ax", "Len", "Give", "Half", "Bend", "Wide", "Rate", "Windy", "Sheet" }
local Life = {}

function Life.clear(map)
	local n = 0
	for _, r in map:FindFirstChild("Props") and map.Props:GetChildren() or {} do
		if r:GetAttribute("LifeMade") then
			r:Destroy()
		end
	end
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
		local n, flat = 0, 0
		for _, name in names do
			for _, p in c.byName[name] or {} do
				if p.CanCollide or o.only and not o.only(p) then
					continue
				end
				local lo, hi = box({ p })
				local tall, wide = hi.Y - lo.Y, math.max(hi.X - lo.X, hi.Z - lo.Z)
				if wide > 2.5 * tall then
					flat += 1 -- ground cover: as one stiff piece it would rock like a board
					continue
				end
				-- Long one way: along that way it leans less, or its ends would lift out of the ground. A clump half as long again as wide still leans
				-- nearly freely, a row of maize only across
				local long, short, row, along = wide, wide, nil, nil
				local up = math.abs(p.CFrame.UpVector.Y) > 0.9 and "Y" or math.abs(p.CFrame.RightVector.Y) > 0.9 and "X" or math.abs(p.CFrame.LookVector.Y) > 0.9 and "Z" or nil
				if up then
					local a, b = up == "X" and "Y" or "X", up == "Z" and "Y" or "Z"
					long, short = math.max(p.Size[a], p.Size[b]), math.min(p.Size[a], p.Size[b])
					if long > 1.4 * short then
						row = p.CFrame:VectorToWorldSpace(Vector3.FromAxis(Enum.Axis[p.Size[a] > p.Size[b] and a or b]))
						along = (1.4 * short / long) ^ 2
						along = along > 0.06 and along or nil
					end
				end
				local foot = V3((lo.X + hi.X) / 2, lo.Y + (o.sunk or 0.15), (lo.Z + hi.Z) / 2)
				mark(p, "Plant", nil, foot, row, { Along = along, Len = tall, Wide = long, Bend = o.bend or math.clamp(0.55 / math.max(tall, short * 1.5), 0.02, 0.15) })
				n += 1
			end
		end
		say("plants", n)
		if flat > 0 then
			say("ground cover left still", flat)
		end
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
	function c.stands(parts) -- is there something right under it?
		local lo, hi = box(parts)
		local under = RaycastParams.new()
		under.FilterType, under.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, parts
		local hit = workspace:Raycast(V3((lo.X + hi.X) / 2, lo.Y + 0.1, (lo.Z + hi.Z) / 2), V3(0, -0.5, 0), under)
		return hit ~= nil and hit.Instance.Name ~= "Flame" and hit.Instance.Name ~= "Bulb"
	end
	function c.hangs(name, o)
		o = o or {}
		local n, stood = 0, 0
		for _, set in c.props(name, o.pad) do
			local some = {}
			for _, p in set do
				if not o.pick or o.pick(p, set) then
					table.insert(some, p)
				end
			end
			if #some > 0 and not o.stands and c.stands(some) then
				stood += 1
			elseif #some > 0 then
				c.hang(some, o)
				n += 1
			end
		end
		say(name, n)
		if stood > 0 then
			say(name .. " that stand on something, left", stood)
		end
	end

	function c.signs(name, o)
		o = o or {}
		local n = 0
		for _, set in c.props(name, o.pad) do
			local arm, most = nil, 0
			for _, p in set do
				local lo, hi = box({ p })
				local v = (hi.X - lo.X) * (hi.Y - lo.Y) * (hi.Z - lo.Z)
				arm, most = v > most and p or arm, math.max(v, most)
			end
			local board, flat = {}, nil
			for _, p in set do
				if p ~= arm then
					table.insert(board, p)
					flat = (not flat or p.Size.X * p.Size.Y * p.Size.Z > flat.Size.X * flat.Size.Y * flat.Size.Z) and p or flat
				end
			end
			if not flat then
				continue
			end
			-- the board's face looks along its thinnest side; the line it swings about lies level, across that
			local sz, cf = flat.Size, flat.CFrame
			local face = sz.X < sz.Y and sz.X < sz.Z and cf.RightVector or sz.Y < sz.Z and cf.UpVector or cf.LookVector
			local line = UP:Cross(face)
			if line.Magnitude < 0.5 then
				continue -- it lies flat: no sign
			end
			line = line.Unit
			local lo, hi = box(board)
			local at = V3((lo.X + hi.X) / 2, hi.Y, (lo.Z + hi.Z) / 2)
			local g = group()
			for _, p in board do
				mark(p, "Span", g, at, line, { Len = math.max(0.5, (hi.Y - lo.Y) * 0.67), Give = o.give or 0.3, Half = 0 })
			end
			n += 1
		end
		say(name, n)
	end

	-- Strings that meet at one pole touch each other, but each swings about its own line. So what belongs together here is what lies along the same
	-- line, not what touches (27 Dec 2026: the whole net over El Silbon's square tipped as one piece, its ends in the air, method/light-and-life.md)
	function c.lines(name)
		local out = {}
		for _, p in c.byName[name] or {} do
			local mine
			for _, set in out do
				local q = set[1]
				local off, ax = p.Position - q.Position, q.CFrame.RightVector
				if math.abs(p.CFrame.RightVector:Dot(ax)) > 0.999 and math.abs(off:Dot(ax)) < 0.25 * q.Size.X and (off - ax * off:Dot(ax)).Magnitude < math.max(0.5, q.Size.Y / 2) then
					mine = set
					break
				end
			end
			if mine then
				table.insert(mine, p)
			else
				table.insert(out, { p })
			end
		end
		return out
	end

	function c.spans(name, o)
		o = o or {}
		local all = {}
		for _, set in c.lines(name) do
			local long = set[1]
			for _, p in set do
				long = p.Size.X > long.Size.X and p or long
			end
			local cf = long.CFrame
			if math.abs(cf.RightVector.Y) > 0.6 or o.only and not o.only(long) then -- it stands on end: no span
				continue
			end
			local at = cf * V3(0, long.Size.Y / 2 - 0.05, 0) -- its two ends are at the top of its box
			table.insert(all, { set = set, long = long, at = at, ax = cf.RightVector, half = long.Size.X / 2 })
		end
		if o.lights ~= false then -- every lamp goes to the string it hangs on: the nearest one, not every one whose box it is in
			for _, what in o.also and { "Flame", "Bulb", table.unpack(o.also) } or { "Flame", "Bulb" } do
				for _, p in c.byName[what] or {} do
					local best, near = nil, 0.9
					for _, e in all do
						local off = p.Position - e.at
						local along = off:Dot(e.ax)
						local down = off - e.ax * along
						local far = (down * V3(1, 0, 1)).Magnitude
						if math.abs(along) < e.half + 0.4 and down.Y < 0.4 and down.Y > -e.long.Size.Y - 1 and far < near then
							best, near = e, far
						end
					end
					if best and not CollectionService:HasTag(p, "Life") then
						table.insert(best.set, p)
					end
				end
			end
		end
		for _, e in all do
			local give = (o.give or 0.2) * (c.roofed(e.at) and 0.12 or 1)
			local g = group()
			for _, p in e.set do
				mark(p, "Span", g, e.at, e.ax, { Len = o.len or math.max(0.5, e.long.Size.Y * 0.6), Give = give, Half = e.half })
			end
		end
		say(name, #all)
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

	function c.cloth(name, o)
		local kit = game.ServerStorage:FindFirstChild("LifeKit")
		local from = kit and kit:FindFirstChild(o.kit)
		local n, odd = 0, 0
		for _, p in c.byName[name] or {} do
			if p.Material ~= Enum.Material.Fabric or o.only and not o.only(p) then
				continue
			end
			local part = p
			if not p:GetAttribute("Skinned") then
				if not from then
					continue
				end
				local k = p.Size / from.Size -- a prop may have been stretched along one side (a string of flags between two masts)
				if math.max(k.X, k.Y, k.Z) > 1.6 * math.min(k.X, k.Y, k.Z) then
					odd += 1 -- not this mesh
					continue
				end
				part = from:Clone()
				local rest = {}
				for _, b in part:GetDescendants() do
					if b:IsA("Bone") then
						rest[b] = part.CFrame:PointToObjectSpace(b.WorldPosition)
					end
				end
				part.Size, part.CFrame = p.Size, p.CFrame
				local function settle(under) -- from the root outwards: a bone carries the ones below it
					for _, b in under:GetChildren() do
						if rest[b] then
							b.WorldPosition = part.CFrame:PointToWorldSpace(rest[b] * k)
							settle(b)
						end
					end
				end
				settle(part)
				for _, key in { "Name", "Color", "Material", "MaterialVariant", "Transparency", "Reflectance", "CastShadow", "Anchored", "CanCollide", "CanQuery", "CanTouch", "CollisionGroup" } do
					part[key] = p[key]
				end
				for key, v in p:GetAttributes() do
					part:SetAttribute(key, v)
				end
				for _, tag in p:GetTags() do
					part:AddTag(tag)
				end
				part:SetAttribute("Skinned", true)
				part.Parent = p.Parent
				local old = game.ServerStorage:FindFirstChild("LifeOld") or Instance.new("Folder")
				old.Name, old.Parent = "LifeOld", game.ServerStorage
				local mine = old:FindFirstChild(map.Name) or Instance.new("Folder")
				mine.Name, mine.Parent = map.Name, old
				p.Parent = mine
			end
			mark(part, "Cloth", nil, part.Position, o.axis and part.CFrame:VectorToWorldSpace(o.axis), { Give = o.give or 1, Sheet = o.sheet })
			n += 1
		end
		say(name .. " with bones", n)
		if odd > 0 then
			say(name .. " of another shape, left as they are", odd)
		end
		return n
	end

	function c.birds(name, o)
		local kit = game.ReplicatedStorage:FindFirstChild(o.kit)
		if not kit then
			say(name .. " left asleep: no ReplicatedStorage." .. o.kit, #(c.byName[name] or {}))
			return
		end
		local last = 0
		while map.Props:FindFirstChild("Roost" .. last + 1) do
			last += 1
		end
		local old = game.ServerStorage:FindFirstChild("LifeOld") or Instance.new("Folder")
		old.Name, old.Parent = "LifeOld", game.ServerStorage
		local mine = old:FindFirstChild(map.Name) or Instance.new("Folder")
		mine.Name, mine.Parent = map.Name, old
		local birds = table.clone(c.byName[name] or {})
		for _, p in mine:GetChildren() do -- the ones an earlier run put away: they still say where a bird stands
			if p.Name == name and p:GetAttribute("WasBird") then
				table.insert(birds, p)
			end
		end
		for _, p in birds do
			last += 1
			local r = Instance.new("Part")
			r.Name, r.Anchored, r.CanCollide, r.CanQuery, r.CanTouch, r.Transparency, r.Size = "Roost" .. last, true, false, false, false, 1, V3(1, 1, 1)
			r.CFrame = CF(p.Position)
			r:SetAttribute("LifeMade", true)
			r:SetAttribute("Kit", o.kit)
			r:SetAttribute("Call", o.call or "")
			r:SetAttribute("Near", o.near)
			local a = Instance.new("Attachment")
			a.Name, a.Parent = "Bird", r
			a.WorldCFrame = p.CFrame
			a:SetAttribute("Scale", p.Size.Y / kit.Perch.Size.Y)
			r.Parent = map.Props
			p:SetAttribute("WasBird", true)
			p.Parent = mine
		end
		say(name .. " that fly off", #birds)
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
	c.hangs("Lantern", { give = 0.25 }) -- on the arms of the poles along the ropes
	if c.cloth("Rag", { kit = "Rag" }) == 0 then
		rag(c, "Rag") -- without its bones it still swings as one piece
	end
	c.smoke({ "Smoke" })
end

function R.Yeti(c)
	c.plants({ "DryStalks" })
	if c.cloth("FlagSpan", { kit = "FlagSpan", axis = Vector3.xAxis }) == 0 then
		c.spans("FlagSpan", { give = 1 })
	end
	c.cloth("TrailWand", { kit = "TrailWand", axis = Vector3.yAxis, sheet = true })
	c.cloth("FlagMast", { kit = "FlagMast", axis = Vector3.yAxis, sheet = true })
	c.hangs("Lantern", { give = 0.2 })
	c.smoke({ "Smoke" })
end

function R.ElSilbon(c)
	c.plants({ "GrassDry", "GrassLow", "Reeds", "ReedsLow", "MaizeRow" })
	c.cloth("Laundry", { kit = "Laundry", axis = Vector3.xAxis, sheet = true })
	c.cloth("LaundryB", { kit = "LaundryB", axis = Vector3.xAxis, sheet = true })
	c.spans("Garland", { give = 0.22 })
	c.spans("Wire", { give = 0.05, lights = false })
	c.hangs("Lantern", { give = 0.15 })
	c.birds("Heron", { kit = "Egrets", near = 16 })
	c.hangs("Swing", { give = 0.07, lights = false, stands = true }) -- two ropes of twelve studs and a board: it takes nearly four seconds there and back
	c.smoke({ "Smoke" })
end

function R.Double(c)
	c.plants({ "DryGrass", "CornRow" })
	c.hangs("HangLamp", { give = 0.14 }) -- an enamel shade on a cord
	c.smoke({ "Smoke" })
end

function R.Krampus(c)
	c.plants({ "DryStalks" })
	c.spans("Garland", { give = 0.22, also = { "BigStar" } })
	for _, name in { "SignStar", "SignMoon", "SignHeart", "SignFish", "SignKey", "SignBell", "SignBoot", "SignTree" } do
		c.signs(name, { give = 0.3 })
	end
	-- the mill wheel is frozen fast (art/source/alm/props.py): it stays still
	c.smoke({ "Smoke" })
end

function R.Bigfoot(c)
	c.plants({ "Fern1", "Fern2", "FernBank", "Sorrel", "GrassTuft", "Sapling", "Brush1", "Brush2" })
	c.hangs("HangLamp", { give = 0.14 })
	c.smoke({ "Smoke" })
end

-- What is wrong with the strings, wires and lamps of a map? Nothing to answer is good. Two questions: does each group move about its own line or point,
-- and do both ends of every string hang on something? Run it after every Life.run, and after things were moved.
function Life.check(map)
	local out, sets, solid = {}, {}, {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.9 then
			if CollectionService:HasTag(p, "Life") then
				local kind = p:GetAttribute("Life")
				if kind == "Span" or kind == "Hang" then
					local k = kind .. tostring(p:GetAttribute("G"))
					sets[k] = sets[k] or {}
					table.insert(sets[k], p)
				end
			end
			if p:GetAttribute("Life") ~= "Span" and p.Name ~= "Bulb" and p.Name ~= "Flame" then
				table.insert(solid, p)
			end
		end
	end
	for k, set in sets do
		local p = set[1]
		local at, ax = p.CFrame:PointToWorldSpace(p:GetAttribute("Piv")), p:GetAttribute("Ax") and p.CFrame:VectorToWorldSpace(p:GetAttribute("Ax"))
		local span, half = string.sub(k, 1, 4) == "Span", p:GetAttribute("Half") or 0
		for _, q in set do
			local off = q.Position - at
			local far = span and (off - ax * off:Dot(ax)).Magnitude or (off * V3(1, 0, 1)).Magnitude
			if far > math.max(2.5, 2.5 * (p:GetAttribute("Len") or 1)) then
				table.insert(out, ("%s: %s is %.1f studs from what it swings about"):format(k, q.Name, far))
				break
			end
		end
		if span and half > 1 then
			for side = -1, 1, 2 do
				local tip, held, near = at + ax * half * side, false, 1e9
				for _, q in solid do
					local l, s = q.CFrame:PointToObjectSpace(tip), q.Size / 2
					local gap = V3(math.max(0, math.abs(l.X) - s.X), math.max(0, math.abs(l.Y) - s.Y), math.max(0, math.abs(l.Z) - s.Z)).Magnitude
					near = math.min(near, gap)
					if gap < 0.9 then
						held = true
						break
					end
				end
				if not held then
					table.insert(out, ("%s: an end of %s at %.0f, %.1f, %.0f hangs in the air, the nearest thing is %.1f studs away"):format(k, p.Name, tip.X, tip.Y, tip.Z, near))
				end
			end
		end
	end
	return #out == 0 and "strings, wires and lamps: nothing wrong" or table.concat(out, "\n")
end

function Life.kit(name, model, bones)
	local part = model:IsA("MeshPart") and model or model:FindFirstChildWhichIsA("MeshPart", true)
	part = part:Clone()
	local have = 0
	for _, b in part:GetDescendants() do
		have += b:IsA("Bone") and 1 or 0
	end
	local made = 0
	if have == 0 and bones then
		part.CFrame = CFrame.identity
		local k, by = part.Size / bones.size, {}
		for _, row in ipairs(bones) do -- a bone comes after the one it hangs on
			local b = Instance.new("Bone")
			b.Name, b.Parent = row[1], by[row[2]] or part
			b.WorldPosition = row[3] * k
			by[row[1]], made = b, made + 1
		end
	end
	part.Name, part.Anchored = name, true
	local kit = game.ServerStorage:FindFirstChild("LifeKit") or Instance.new("Folder")
	kit.Name, kit.Parent = "LifeKit", game.ServerStorage
	local was = kit:FindFirstChild(name)
	if was then
		was:Destroy()
	end
	part.Parent = kit
	return string.format("%s: %d bones came with it, %d made, size %s", name, have, made, tostring(part.Size))
end

-- art/source/life/egret.py wrote these (EgretNotes.luau): the middle of each piece seen from its joint, and the joints
local EGRET = {
	ArmL = V3(0.508, 0.016, 0.381), ArmR = V3(-0.508, 0.016, 0.381), Body = V3(0, 0.010, -0.440),
	HandL = V3(0.685, -0.013, 0.478), HandR = V3(-0.685, -0.013, 0.478), Legs = V3(0, -0.021, 1.588),
	Shoulder = V3(-0.300, 0.260, -0.380), Wrist = V3(-0.950, 0.040, -0.130), Hip = V3(0, -0.200, 0.420),
	tall = 5.84, chest = 0.98, -- the Heron of art/source/llanos/props.py: how high it is, and how far its chest is above its middle
}
function Life.egretKit(model, heron)
	heron = heron or workspace.Maps.ElSilbon.Scenery:FindFirstChild("Heron", true)
	local kit = Instance.new("Folder")
	kit.Name = "Egrets"
	for _, name in { "Body", "ArmL", "ArmR", "HandL", "HandR", "Legs" } do
		local p = model:FindFirstChild(name, true):Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Color, p.Material = heron.Color, heron.Material
		p:SetAttribute("Mid", EGRET[name])
		p.Parent = kit
	end
	for _, name in { "Shoulder", "Wrist", "Hip" } do
		kit:SetAttribute(name, EGRET[name])
	end
	local perch = heron:Clone()
	perch.Name = "Perch"
	perch.Size *= EGRET.tall / heron.Size.Y -- at the size the flying one was made for; a bird's own size is the Scale of its place
	for _, tag in perch:GetTags() do
		perch:RemoveTag(tag)
	end
	perch.Parent = kit
	kit:SetAttribute("Chest", EGRET.chest)
	kit:SetAttribute("Still", true) -- it sleeps: no turning of the head
	local was = game.ReplicatedStorage:FindFirstChild("Egrets")
	if was then
		was:Destroy()
	end
	kit.Parent = game.ReplicatedStorage
	return kit
end

function Life.run(id, recipe)
	local map = workspace.Maps[id]
	local was = Life.clear(map)
	local c = Life.on(map)
	;(recipe or R[id])(c)
	return id .. ": took " .. was .. " old marks away. " .. table.concat(c.said, ", ") .. ". Things that move as one: " .. c.n
end

return Life
