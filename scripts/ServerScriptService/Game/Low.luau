--[[ What is low never stops anybody (Brady, 29 Dec 2026: "try to remove any super low props like edges of stairs that monsters cant walk over or players, like any prop that
     might block movement but isnt needed for vaulting and isnt of a vaulting height"). Three kinds of things, and nothing between them. The number is Config.Hop.Step:
       lower       everybody walks over it. Small things and roots stay as they look, but nobody bumps into them. Broad ones, a floor or a step, get a slope along each edge
       from there  to climb over: survivors climb (Shared/Climb), monsters go round. What is so near the line that a monster would still step over it gets a hand more on top,
                   that only bodies feel (group Crag)
       higher      a wall
     Low.sort(map, dry)  once, when the map stands, after Crags.raise (Round). Returns what it did, { off = {}, slopes = {}, raised = {} }, each "name x, y, z". dry: only the list
     A chair, a shelf or a window counts as a whole: its low parts stay solid. DevTools/Walker finds what still catches somebody. ]]
local PhysicsService = game:GetService("PhysicsService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Crags = require(script.Parent.Crags)
local V3, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
local LINE = Config.Hop.Step
local NEAR = 0.35 -- so far above the line a roller still slips over
local FLUSH, STEEP = 0.3, 2.2 -- lower nobody feels; a slope is so many times longer than high
local SMALL = 2.6 -- narrower than this is nothing one stands on
local STEP = 4 -- unless it is this long: a tread of some stairs, a kerb. That keeps its body and gets slopes
local LOG = 5 -- a round thing this long: nobody walks through it up to the shins. It gets a flat hump instead of its own body
local KEEP = { Ward = true, Crag = true, Shore = true, Rail = true, Coupling = true, Roof = true, Window = true, WinchLever = true }

local Low = {}

local function half(cf, size)
	local r, u, l, h = cf.RightVector, cf.UpVector, cf.LookVector, size / 2
	return V3(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
end

local function unseen(p, folder)
	p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = true, 1, false, false
	p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0, 1, 1)
	p.Parent = folder
end

function Low.sort(map, dry)
	local did = { off = {}, slopes = {}, raised = {} }
	local folder = Instance.new("Folder")
	folder.Name = "Low"
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local function note(list, d)
		local p = d.Position - centre
		table.insert(list, string.format("%s/%s %.0f, %.0f, %.0f", d.Parent.Name, d.Name, p.X, p.Y, p.Z))
	end
	-- everything solid, and how high each thing reaches as a whole
	local list, tops = {}, {}
	for _, name in { "Scenery", "Props" } do
		local place = map:FindFirstChild(name)
		for _, d in place and place:GetDescendants() or {} do
			if d:IsA("BasePart") and d.CanCollide and d.Anchored and not d:IsA("Terrain") and not KEEP[d.Name] and not string.find(d.Name, "Door") then
				local h = half(d.CFrame, d.Size)
				local unit = d:GetAttribute("Unit")
				local e = { d = d, h = h, top = d.Position.Y + h.Y }
				table.insert(list, e)
				if unit then -- the numbers count anew in every folder
					tops[d.Parent] = tops[d.Parent] or {}
					e.whole = tops[d.Parent][unit] or {}
					tops[d.Parent][unit] = e.whole
					table.insert(e.whole, e)
				end
			end
		end
	end
	local all = RaycastParams.new()
	all.FilterType, all.RespectCanCollide, all.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true
	local clock = os.clock()
	local work = {}
	for _, e in list do
		if os.clock() - clock > 0.03 then
			task.wait()
			clock = os.clock()
		end
		local d, h, p = e.d, e.h, e.d.Position
		all.FilterDescendantsInstances = { d, folder }
		-- beside it, on eight sides: how much lower is the ground
		local downs = {}
		for i = 0, 7 do
			local way = CFrame.Angles(0, i * math.pi / 4, 0).LookVector
			local k = math.min(h.X / math.max(math.abs(way.X), 0.01), h.Z / math.max(math.abs(way.Z), 0.01)) + 0.5
			local at = V3(p.X, e.top + 0.3, p.Z) + way * k
			local g = workspace:Raycast(at, -UP * (LINE + 2.5), all)
			if g then
				table.insert(downs, e.top - g.Position.Y)
			end
		end
		if #downs < 4 then
			continue
		end
		table.sort(downs)
		local high = downs[math.ceil(#downs * 0.6)]
		if high < FLUSH or high >= LINE + NEAR then
			continue
		end
		-- part of something taller: a chair, a counter, the wall under a window
		local part = false
		for _, o in e.whole or {} do
			if o ~= e and o.top > e.top + 0.4 then
				local off = o.d.Position - p
				if math.abs(off.X) < o.h.X + h.X + 0.4 and math.abs(off.Z) < o.h.Z + h.Z + 0.4 and o.d.Position.Y - o.h.Y < e.top + 3 then
					part = true
					break
				end
			end
		end
		local above = workspace:Raycast(V3(p.X, e.top + 0.05, p.Z), UP * 9, all)
		local small = math.min(h.X, h.Z) * 2 < SMALL
		if part or small and above and high > 0.7 then -- above a small thing: the sill of a window. A doorsill is low
			continue
		end
		local under = workspace:Raycast(V3(p.X, e.top - 0.02, p.Z), -UP * (LINE + 1.5), all)
		if high >= LINE then
			table.insert(work, { "raised", e })
			continue
		end
		local long = math.max(h.X, h.Z) * 2
		local flat = math.abs(d.CFrame.UpVector.Y) > 0.97 and d:IsA("Part") and d.Shape == Enum.PartType.Block
		if flat and (not small or long >= STEP) then
			table.insert(work, { "slopes", e, d.CFrame, d.Size.X, d.Size.Z })
		elseif (small or long < 14) and under and e.top - under.Position.Y < LINE + 0.6 then
			table.insert(work, { "off", e })
			if long >= LOG and high > 0.8 then
				-- its longest side that lies level
				local cf, s, best, way = d.CFrame, d.Size, 0, nil
				for _, a in { { cf.RightVector, s.X }, { cf.UpVector, s.Y }, { cf.LookVector, s.Z } } do
					local level = (a[1] * FLAT).Magnitude * a[2]
					if level > best then
						best, way = level, (a[1] * FLAT).Unit
					end
				end
				local across = way:Cross(UP)
				local wide = math.max(0.4, (h.X * math.abs(across.X) + h.Z * math.abs(across.Z)) * 0.6)
				table.insert(work, { "slopes", e, CFrame.lookAlong(p, way), wide, best * 0.8, true })
			end
		end
	end
	for _, w in work do
		local what, e = w[1], w[2]
		local d = e.d
		local new = {} -- goes when d goes
		if what ~= "slopes" then
			note(did[what], d)
		end
		if what == "off" and not dry then
			d.CanCollide = false
		elseif what == "raised" and not dry then
			local p = Instance.new("Part")
			p.Name, p.CollisionGroup = "Crag", "Crag"
			p.Size = V3(math.max(e.h.X * 1.8, 0.4), 1.4, math.max(e.h.Z * 1.8, 0.4))
			local look = d.CFrame.LookVector * FLAT
			if math.abs(d.CFrame.UpVector.Y) > 0.9 and look.Magnitude > 0.1 then
				p.Size = V3(d.Size.X * 0.94, 1.4, d.Size.Z * 0.94)
				p.CFrame = CFrame.lookAlong(V3(d.Position.X, e.top, d.Position.Z), look)
			else
				p.CFrame = CFrame.new(d.Position.X, e.top, d.Position.Z)
			end
			unseen(p, folder)
			table.insert(new, p)
		elseif what == "slopes" then
			local cf, sx, sz = w[3], w[4], w[5]
			local y = e.top
			if w[6] then
				y -= 0.15
				if not dry then
					local p = Instance.new("Part")
					p.Name, p.Size, p.CFrame = "Slope", V3(sx, 0.4, sz), cf.Rotation + V3(cf.X, y - 0.2, cf.Z)
					unseen(p, folder)
					table.insert(new, p)
				end
			end
			local made = false
			all.FilterDescendantsInstances = { d, folder }
			for _, side in { { cf.RightVector, sx, sz }, { -cf.RightVector, sx, sz }, { cf.LookVector, sz, sx }, { -cf.LookVector, sz, sx } } do
				local way = (side[1] * FLAT).Unit
				local edge = V3(cf.X, y, cf.Z) + way * side[2] / 2
				-- in pieces: beside a house one part of the edge is a wall, the next is a doorstep
				local pieces = math.max(1, math.floor(side[3] / 4 + 0.5))
				local wide = side[3] / pieces
				local along = way:Cross(UP)
				for i = 1, pieces do
					local at = edge + along * ((i - 0.5) * wide - side[3] / 2)
					local g = workspace:Raycast(at + way * 0.5 + UP * 0.4, -UP * (LINE + 1.5), all)
					local fall = g and y - g.Position.Y
					if fall and fall > FLUSH and fall < LINE + NEAR and not workspace:Raycast(at - way * 0.4 + UP * 1.6, way * 3, all) then
						local long = fall * STEEP
						local foot = workspace:Raycast(at + way * long + UP * 0.4, -UP * (LINE + 3), all) -- the ground goes on falling or rising
						fall = foot and math.clamp(y - foot.Position.Y, fall * 0.5, fall * 1.6) or fall
						made = true
						if not dry then
							local p = Instance.new("WedgePart")
							p.Name, p.Size = "Slope", V3(wide, fall, long)
							p.CFrame = CFrame.lookAlong(at + way * long / 2 - UP * fall / 2, way) -- a wedge is high at its back
							unseen(p, folder)
							table.insert(new, p)
							if g.Instance ~= workspace.Terrain then
								Crags.tie(g.Instance, { p }) -- and with what it leads down to: the rocks over the road are cleared, and slopes hung before the trucks' noses, where one cranks
							end
						end
					end
				end
			end
			if made then
				note(did.slopes, d)
			end
		end
		if #new > 0 then
			Crags.tie(d, new)
		end
	end
	if not dry then
		if not PhysicsService:IsCollisionGroupRegistered("Crag") then
			PhysicsService:RegisterCollisionGroup("Crag")
		end
		folder.Parent = map
	end
	return did
end

return Low
