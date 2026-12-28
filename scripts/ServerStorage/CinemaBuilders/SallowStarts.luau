--[[ A chest at each of the three places where the survivors of Sallow Fork begin, so that there is salt close by for whoever looks (Brady, 28 Dec 2026: items in chests,
     one near every start). While editing:

         require(ServerStorage.CinemaBuilders.SallowStarts:Clone())()      -- after CinemaBuilders/Double. May run again: it takes its own away first

     It copies a chest that already stands in the church, with its lids, its solid part and its Box, so it needs no kit and changes nothing else.
     Puts them into Maps.Double: Scenery.StartChests, Props.Box<n> behind the last one (Game/Boxes counts from 1 without a gap). ]]
local CF, V3 = CFrame.new, Vector3.new
local AT = { -- x and z of the map, and where its front looks: towards the people
	{ 13, 208 }, { 227, -40 }, { -217, -52 },
}
local MID = { { 0, 196 }, { 214, -28 }, { -204, -40 } }

return function(map, at)
	map = map or workspace.Maps.Double
	local props, scenery, middle = map.Props, map.Scenery, map.WorldPivot.Position
	local old = scenery:FindFirstChild("StartChests")
	if old then
		old:Destroy()
	end
	for _, p in props:GetChildren() do
		if p:GetAttribute("StartChest") then
			p:Destroy()
		end
	end
	local last = 0
	while props:FindFirstChild("Box" .. last + 1) do
		last += 1
	end
	local box = props.Box1
	assert(box:GetAttribute("Kind") == "Chest", "Box1 is no chest any more")
	local pieces = {}
	for _, p in scenery.Church:GetDescendants() do
		if p:IsA("BasePart") and (p.Name == "Chest" or p.Name == "Solid") and p.Size.Magnitude < 9 and (p.Position - box.Position).Magnitude < 1.6 then
			table.insert(pieces, p)
		end
	end
	assert(#pieces == 5, `the chest in the church has {#pieces} pieces, not 5`)
	local folder = Instance.new("Model")
	folder.Name, folder.Parent = "StartChests", scenery
	local only = RaycastParams.new()
	only.FilterType, only.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local said = {}
	for i, v in at or AT do
		local m = MID[i]
		local flat = V3(m[1] - v[1], 0, m[2] - v[2]).Unit
		-- the ground under its four corners: it leans with a slope and stands 0.1 deep, or a corner hangs in the air
		local from = middle + V3(v[1], 60, v[2])
		local side = flat:Cross(Vector3.yAxis)
		local function ground(a, b)
			local hit = workspace:Raycast(from + side * a + flat * b, V3(0, -120, 0), only)
			return hit and hit.Position
		end
		local l, r, f, b = ground(-2.3, 0), ground(2.3, 0), ground(0, 1.25), ground(0, -1.25)
		assert(l and r and f and b, `no ground at start {i}`)
		local up = (f - b):Cross(r - l).Unit
		up = up.Y < 0 and -up or up
		local foot = CFrame.lookAlong((l + r + f + b) / 4 - up * 0.1, (flat - up * flat:Dot(up)).Unit, up)
		local was = box.CFrame * CF(0, -2.1, 0)
		local new = box:Clone()
		new.Name = "Box" .. last + i
		new.CFrame = foot * CF(0, 2.1, 0)
		new:SetAttribute("StartChest", true)
		new:SetAttribute("Out", foot * was:ToObjectSpace(box:GetAttribute("Out")))
		for _, lid in new:GetDescendants() do
			if lid:IsA("BasePart") then
				lid.CFrame = foot * was:ToObjectSpace(lid.CFrame)
			end
			for name, value in lid:GetAttributes() do
				if typeof(value) == "CFrame" then -- where it is shut and open
					lid:SetAttribute(name, foot * was:ToObjectSpace(value))
				end
			end
		end
		for _, p in pieces do
			local c = p:Clone()
			c.CFrame = foot * was:ToObjectSpace(p.CFrame)
			c.Parent = folder
		end
		new.Parent = props
		table.insert(said, `{new.Name} at {v[1]}, {v[2]}, leaning {math.round(math.deg(math.acos(math.clamp(up.Y, -1, 1))))} degrees`)
	end
	return table.concat(said, "; ")
end
