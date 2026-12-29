--[[ Things in front of whoever sits in an open hiding place: sacks in the cart, a net over the boat, stalks, straw, a door for the fishing hut. Brady, 28 Dec 2026:
     the body is really in there and can be seen, but only by somebody who looks hard. Works on maps that are already built, and can run again:
       require(this:Clone())(workspace.Maps)
     A place = Props.Hide<n>. The pieces lie in it and are called Cover: only to look at, nothing bumps into them and no ray hits them.
     { "Kit/Piece", x, y, z, turn, scale, lean, only }: only = just the parts of it with this name. From the attribute In, -Z is the way out. SWING = a door on a hinge (Client/Hinge opens it) ]]
local SS = game:GetService("ServerStorage")
local V3, CF = Vector3.new, CFrame.new
local rad = math.rad

local COVER = {
	Cart = { { "PuebloGoods/Sacks", 0.1, 0, -1.9, 4, V3(0.86, 0.86, 0.6) }, { "PuebloOutside/Baskets", -1.2, 0, -3, 40, V3(0.6, 0.7, 0.6) } },
	Boat = { { "PuebloGoods/Sacks", -0.2, 0, -2, -6, V3(1, 1.25, 0.6) }, { "PuebloOutside/Net", 0, 0.4, -2.5, 2, V3(0.5, 0.36, 1), 7 } },
	Truck = { { "PuebloGoods/Sacks", 0, 0, -1.9, 3, V3(0.8, 0.85, 0.55) } },
	Maize = { { "PuebloTrees/MaizeRow", 0.4, -0.1, -2.5, 7, V3(0.52, 0.66, 0.5) }, { "PuebloTrees/MaizeRow", -2.6, -0.1, 0.2, 84, V3(0.4, 0.74, 0.4) } },
	Costume = { { "TirolThings/MaskStand", 0, -0.1, -0.4, 0, V3(0.94, 0.94, 0.94), 0, "Thatch" } }, -- a second mantle over its open back (29 Dec 2026)
	Stall = { { "PineGear/Sacks", 0, -0.1, -2.1, 5, V3(1.15, 1.45, 0.6) } }, -- behind the rail of a stable, where somebody sat in plain sight (29 Dec 2026)
	Hay = { { "SidingThings/Straw", 0, -0.1, -1.7, 8, V3(0.66, 1.3, 0.5) } },
}
local WIDE = { Stall = 4 } -- only for places of this kind that are at least so wide: the stalls of a market have a counter
local PEEK = { Stall = 2.1 } -- where their eyes are then (Client/Hides): between the rails, not behind the sacks
local SWING = {
	Hut = { "PineGear/PlankDoor", 1.62, 0, -1.75, V3(0.83, 0.96, 0.8), -104 },
}

return function(root)
	local kit, said = SS:FindFirstChild("ForgeKit"), {}
	local function piece(name)
		local pack, what = name:match("^(%a+)/(.+)$")
		local p = kit and kit:FindFirstChild(pack)
		return p and p:FindFirstChild(what)
	end
	local function lay(part, name, at, s, turn, only)
		local source = piece(name)
		if not source then
			table.insert(said, "MISSING " .. name)
			return
		end
		for _, p in source:GetChildren() do
			if not p:IsA("BasePart") or only and p.Name ~= only then
				continue
			end
			local own = p:GetAttribute("At") or CF()
			local x, y, z = own.XVector, own.YVector, own.ZVector
			local c = p:Clone()
			c:SetAttribute("At", nil)
			c.Size = p.Size * V3(math.abs(x:Dot(s)), math.abs(y:Dot(s)), math.abs(z:Dot(s)))
			own = CF(own.Position * s) * own.Rotation
			c.CFrame = at * own
			c.Name = "Cover"
			c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery = true, false, false, false
			if turn then
				c.Name = "Door"
				c:SetAttribute("Cover", true)
				c:SetAttribute("Shut", at * own)
				c:SetAttribute("Open", at * CFrame.Angles(0, rad(turn), 0) * own)
			end
			c.Parent = part
		end
	end
	for _, part in root:GetDescendants() do
		local kind = part:IsA("BasePart") and part.Name:match("^Hide%d+$") and part:GetAttribute("Kind")
		local inside = kind and part:GetAttribute("In") -- the oldest maps have places without it
		if not inside or not (COVER[kind] or SWING[kind]) or part.Size.X < (WIDE[kind] or 0) then
			continue
		end
		for _, c in part:GetChildren() do
			if c.Name == "Cover" or c:GetAttribute("Cover") then
				c:Destroy()
			end
		end
		if PEEK[kind] then
			part:SetAttribute("Peek", PEEK[kind])
		end
		for _, o in COVER[kind] or {} do
			lay(part, o[1], inside * CF(o[2], o[3], o[4]) * CFrame.Angles(0, rad(o[5]), 0) * CFrame.Angles(rad(o[7] or 0), 0, 0), o[6], nil, o[8])
		end
		local d = SWING[kind]
		if d then
			lay(part, d[1], inside * CF(d[2], d[3], d[4]), d[5], d[6])
		end
		said[kind] = (said[kind] or 0) + 1
	end
	local o = {}
	for k, n in said do
		table.insert(o, type(k) == "string" and k .. " " .. n or n)
	end
	return table.concat(o, "\n")
end
