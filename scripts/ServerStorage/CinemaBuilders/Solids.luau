--!nocheck
--[[ Nothing that looks solid may be walked through (Brady, 26 Dec: "make sure the collison boxes of everything fully match their model").
     Our Blender pieces arrive without a collision shape: the builder puts simple boxes where people bump into them, and it is easy
     to forget one. This looks at every piece the way a player does: it shoots rays at it at the height of a person's shins, hips,
     chest and head, and asks at each point it hits whether anything solid is there. Where it isn't, the piece gets a shape of its own
     that follows the model, hollows and all.
     Runs only while editing; MapKit's finish() calls it, and it can be run alone on a finished map:
         require(ServerStorage.CinemaBuilders.Solids:Clone())(workspace.Maps.Bigfoot [, true = only look])  -> what it found, as text ]]
local V3 = Vector3.new

-- Things a hand pushes aside or a foot walks over, and things that a script moves, hides or lifts. By name, piece or model.
local SOFT = {
	"Fern", "Grass", "Tuft", "Reed", "Maize", "Plantain", "Heather", "Bracken", "Tussock", "Needle", "Print", "Drift", "Snow", "Icicle", "Frost", "Burn$",
	"Straw", "Litter", "Rope", "Flag", "Fringe", "Curtain", "Rag", "Water", "Smoke", "Flame", "Ember", "Cable", "Glow", "Lens", "Bulb", "MineRail", "Wing", "Window",
	"Thicket", "Zinc", "Thatch", "Lantern", "Mitten", "Scarf", "Boots", "Heron", "Sweets", "Garland", "Cuatro", "Costume", "Deck",
	"Hide", "Door", "Lid", "Plates", "Suitcase", "Plunger", "Handle", "Hood", "Steamer", "Launch", "GangPlank", "Slide", "Rockfall", "DrillHole", "Parcel",
	"OilCan", "CapstanBars", "Saw$", "Tunnel%d", "Spilled", "Lost", "Doorstep", "Grave$", "body", "Stalk",
	"Sorrel", "Brush", "Sapling", "Bough", "Sticks", "Stones$", "Peg", "Candle", "Coat", "HangLamp", "Lamp$", "Triangle", "SnowShoes", "NetRack", "Chart", "Cast$", "Sacks",
	"Banana", "Bora", "Scrub", "Laundry", "Stake$", "Wire$", "Net$", "Chime$", "Puddle", "Swing$", "HatPegs", "FishLine", "Hammock", "WindWheel", "StepStone", "Maracas", "Bone", "Alder", "Tins", "Dug", "Mound", "BirchLog", "^Birch%d", "BirchYoung", "BirchClaw", "^Black", "^Jack", "^Snag", -- the trunks of the Wendigo's wood have boxes of their own
}
local HEIGHTS = { 1.3, 2.3, 3.4, 4.6 } -- studs above the floor
local SHELL = 12 -- wider than this both ways, or named in the attribute Model of its group: a house or a hall. Its walls and doorways are built from parts, and one shape for all of it would close the doors
local OPEN = { "Rock", "Serac", "Tent", "Stump", "Chorten", "Slash", "RootDisc", "Fallen", "Hay" } -- big, but not a house

local function named(list, p)
	for _, s in list do
		if p.Name:find(s) or p.Parent.Name:find(s) then
			return true
		end
	end
	return false
end

return function(map, look)
	local solid = OverlapParams.new()
	solid.RespectCanCollide, solid.MaxParts, solid.FilterType, solid.FilterDescendantsInstances = true, 1, Enum.RaycastFilterType.Include, { map }
	local ground = RaycastParams.new()
	ground.FilterType, ground.FilterDescendantsInstances, ground.RespectCanCollide, ground.IgnoreWater = Enum.RaycastFilterType.Include, { workspace.Terrain, map }, true, true
	local one = RaycastParams.new()
	one.FilterType = Enum.RaycastFilterType.Include

	local list, before = {}, {}
	for _, p in map:GetDescendants() do
		if p:IsA("BasePart") and not p.CanCollide and p.Transparency < 0.9 and p.Material ~= Enum.Material.Neon and not named(SOFT, p) then
			local s = p.Size
			local wide, high = math.max(s.X, s.Z), math.max(s.X, s.Y, s.Z)
			local leaves = p:IsA("MeshPart") and p:FindFirstChildOfClass("SurfaceAppearance") and p:FindFirstChildOfClass("SurfaceAppearance").AlphaMode == Enum.AlphaMode.Transparency
			local shell = math.min(s.X, s.Z) > SHELL and (p.Name:find("Barn") or not named(OPEN, p)) or p.Parent:GetAttribute("Model") == p.Name
			if high > 1.2 and wide > 0.4 and not leaves and not shell then
				table.insert(list, p)
			end
		end
	end
	for i, p in list do
		local mesh = p:IsA("MeshPart")
		before[p] = { mesh and p.CollisionFidelity, p.CanQuery }
		if mesh then
			p.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
		end
		p.CanQuery = true
		if i % 60 == 0 then
			task.wait()
		end
	end
	task.wait(0.5)

	local through, kinds = {}, {}
	for i, p in list do
		local cf, s = p.CFrame, p.Size / 2
		local x, y, z = cf.XVector, cf.YVector, cf.ZVector
		local h = V3(math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z, math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z, math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z)
		local low, top = cf.Y - h.Y, cf.Y + h.Y
		local under = workspace:Raycast(V3(cf.X, low + math.min(1.2, h.Y), cf.Z), V3(0, -8, 0), ground)
		local floor = under and under.Position.Y
		if floor and top - floor > 1.1 and low - floor < 4.8 and math.max(h.X, h.Z) > 0.22 then
			one.FilterDescendantsInstances = { p }
			local hits, free = 0, 0
			for _, up in HEIGHTS do
				if floor + up < top then
					for _, d in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
						local side = V3(d.Z, 0, d.X)
						local wide, deep = math.abs(side:Dot(h)), math.abs(d:Dot(h)) + 1
						for k = -2, 2 do
							local hit = workspace:Raycast(V3(cf.X, floor + up, cf.Z) - d * deep + side * (wide * k * 0.42), d * deep * 2, one)
							if hit then
								hits += 1
								if #workspace:GetPartBoundsInRadius(hit.Position + d * 0.3, 0.5, solid) == 0 then
									free += 1
								end
							end
						end
					end
				end
			end
			if hits >= 3 and free / hits > 0.35 then
				through[p] = true
				local k = p.Parent.Name .. "/" .. p.Name
				kinds[k] = (kinds[k] or 0) + 1
			end
		end
		if i % 200 == 0 then
			task.wait()
		end
	end
	local count = 0
	for p, was in before do
		if through[p] and not look then
			p.CanCollide = true
			count += 1
		else
			if was[1] then
				p.CollisionFidelity = was[1]
			end
			p.CanQuery = was[2]
		end
	end
	local out = {}
	for k, n in kinds do
		table.insert(out, k .. " x" .. n)
	end
	table.sort(out)
	return ("%s: %d pieces looked at, %d made solid. %s"):format(map.Name, #list, count, table.concat(out, ", "))
end
