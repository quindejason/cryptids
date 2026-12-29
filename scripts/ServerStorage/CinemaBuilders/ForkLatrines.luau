--[[ The two outhouses of Widow Fork and the three on the Skinwalker's map had no door: whoever hid in there sat in plain view (seen in the game on 28 Dec 2026). They get the door
     of a closet on the same map, a little wider. While editing, on both maps as they stand, AFTER the new closet door (art/source/tools/Swap.luau, PineGear 98769976914619):

         require(ServerStorage.CinemaBuilders.ForkLatrines:Clone())()      -- a second time it does nothing and says so ]]
local V3, CF = Vector3.new, CFrame.new
-- seen from the middle of the hiding place, which looks along -z. The hole in the wall is 4.4 wide, 7.5 high and 0.7 deep, its middle 0.55 up and 2.4 ahead
local HINGE = V3(2.16, 0, -2.4)
local MIDDLE = V3(0, 0.55, -2.4)
local WIDE, HIGH = 4.32, 7.44
local TURN = CFrame.Angles(0, math.rad(-106), 0)

local function doors(place)
	local list = {}
	for _, d in place:GetChildren() do
		if d:IsA("BasePart") and d:GetAttribute("Shut") and d:GetAttribute("Open") then
			table.insert(list, d)
		end
	end
	return list
end

local function mend(map)
	local places, from = {}, nil
	for _, p in map.Props:GetChildren() do
		if p:GetAttribute("Kind") == "Latrine" and #doors(p) == 0 then
			table.insert(places, p)
		elseif not from and p:GetAttribute("Kind") == "Closet" and #doors(p) > 0 then
			from = p
		end
	end
	assert(from or #places == 0, "no closet with a door to copy")
	if #places == 0 then
		return 0
	end
	-- how big the closet's door is, and where its middle lies
	local low, high = V3(1, 1, 1) * math.huge, -V3(1, 1, 1) * math.huge
	for _, d in doors(from) do
		local at = from.CFrame:ToObjectSpace(d:GetAttribute("Shut"))
		local half = d.Size / 2
		local r = V3(
			math.abs(at.XVector.X) * half.X + math.abs(at.YVector.X) * half.Y + math.abs(at.ZVector.X) * half.Z,
			math.abs(at.XVector.Y) * half.X + math.abs(at.YVector.Y) * half.Y + math.abs(at.ZVector.Y) * half.Z,
			math.abs(at.XVector.Z) * half.X + math.abs(at.YVector.Z) * half.Y + math.abs(at.ZVector.Z) * half.Z
		)
		low, high = low:Min(at.Position - r), high:Max(at.Position + r)
	end
	local grow = V3(WIDE / (high.X - low.X), HIGH / (high.Y - low.Y), 1)
	local mid = (low + high) / 2
	for _, p in places do
		for _, d in doors(from) do
			local at = from.CFrame:ToObjectSpace(d:GetAttribute("Shut"))
			local new = CF((at.Position - mid) * grow + MIDDLE) * at.Rotation
			local c = d:Clone()
			c.Size = d.Size * V3(math.abs(at.XVector:Dot(grow)), math.abs(at.YVector:Dot(grow)), math.abs(at.ZVector:Dot(grow)))
			local shut = p.CFrame * new
			c:SetAttribute("Shut", shut)
			c:SetAttribute("Open", p.CFrame * CF(HINGE) * TURN * CF(-HINGE) * new)
			c.CFrame = shut
			c.Parent = p
		end
	end
	return #places
end

return function()
	local active, maps = workspace:FindFirstChild("ActiveMap"), workspace:FindFirstChild("Maps")
	local said = {}
	for _, map in active and { active } or { maps.Bigfoot, maps.Double } do
		table.insert(said, `{map.Name} {mend(map)}`)
	end
	return `ForkLatrines: outhouses with a new door: {table.concat(said, ", ")}`
end
