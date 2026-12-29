--[[ The outhouses of Widow Fork (Bigfoot) and Sallow Fork (the Skinwalker) had no door: whoever hid in there sat in plain view (seen in the game on 28 Dec 2026). They get the
     closet's door with the slats, a little wider. While editing, on the maps as they stand, AFTER the new closet door (art/source/tools/Swap.luau, PineGear 98769976914619):

         require(ServerStorage.CinemaBuilders.ForkLatrines:Clone())()      -- a second time it does nothing and says so ]]
local V3, CF = Vector3.new, CFrame.new
-- seen from the middle of the hiding place, which looks along -z. The hole in the wall is 4.4 wide, 7.5 high and 0.7 deep, its middle 0.55 up and 2.4 ahead
local HINGE = V3(2.16, 0, -2.4)
local MIDDLE = V3(0, 0.55, -2.4)
local WIDE, HIGH = 4.32, 7.44
local SLATS = 7.65 -- a higher closet door is the old one, with slits that are only painted on (Client/Hides)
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

return function()
	local places, from = {}, nil
	for _, name in { "Bigfoot", "Double" } do
		local map = workspace.Maps:FindFirstChild(name)
		for _, p in map and map.Props:GetChildren() or {} do
			local kind, list = p:GetAttribute("Kind"), doors(p)
			if kind == "Latrine" and #list == 0 then
				table.insert(places, p)
			elseif not from and kind == "Closet" and #list > 0 then
				local tall = 0
				for _, d in list do
					tall = math.max(tall, d.Size.X, d.Size.Y, d.Size.Z)
				end
				from = tall < SLATS and p or nil
			end
		end
	end
	assert(from, "no closet with the new door to copy: swap it first")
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
	return `ForkLatrines: {#places} outhouses have a door now`
end
