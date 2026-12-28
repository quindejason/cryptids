--!nocheck
--[[ What the Wendigo's new mission needs on his map (26 Dec 2026, plan/TASKS-ANYWHERE.md; why it stands where it stands: method/map-strategy-check.md).
     CinemaBuilders/Wendigo calls it at its end. On the map that stands already: require(this:Clone())(workspace.Maps.Wendigo). It can run as often as you like.
       Props.Signal1..7          a pile of split logs, ready to be lit, beside each rope. The part sits in the gap where the kindling goes, it looks at whoever kneels
                                 there (-Z). Attribute Rope = the rope that leads past it. In it: Pile (the model) and Fire (its flames, switched off)
                                 They stand in a ring, 130 to 200 studs from one to the next, so there is always more to do nearby and he can't watch two at once
       Points.Shelters.<House>   where somebody who was dug out waits for the end: In1.. inside, Door = where they walk to when no path leads inside
       Props.CoalPlace, CartPlace, ExitTrain, ExitCart, Cart     the two ways out, 296 studs apart: the engine at one end of the line, the handcar at the other
     The four iron baskets with fire are gone: the signals took their place. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local UNSEEN = { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local ROOM = 6.4 -- nothing grows that near

local SIGNALS = { -- ten studs and more from every piece of the rope: it hung in front of the wood
	{ "Cabin", -162, -82 }, { "Camp", -9, -156 }, { "Cars", 139, -107 }, { "Station", 175, 30 }, { "Tunnel", 139, 160 }, { "Landing", 8, 161 }, { "Pond", -113, 116 },
}
local SHELTERS = { -- places in the houses he can't get into: x, height, z
	Station = { { 197.2, 2.6, 27 }, { 199.4, 2.6, 22.6 }, { 199.4, 2.6, 31.4 }, { 203.8, 2.6, 24.8 } },
	SectionHouse = { { 121.4, 2.4, 47.6 }, { 123.6, 2.4, 52 }, { 119.2, 2.4, 54.2 }, { 128, 2.4, 45.4 } },
	Cookery = { { 29, 2.4, -218.6 }, { 29, 2.4, -225.2 }, { 26.8, 2.4, -229.6 }, { 22.4, 2.4, -220.8 } },
	BunkA = { { -73, 1.8, 60.2 }, { -68.6, 1.8, 58 }, { -81.8, 1.8, 62.4 }, { -84, 1.8, 58 } },
	BunkB = { { -88.4, 1.8, 104.2 }, { -92.8, 1.8, 97.6 }, { -86.2, 1.8, 95.4 }, { -86.2, 1.8, 108.6 } },
	TankHouse = { { -73.6, 1.8, -23.2 }, { -69.2, 1.8, -18.8 }, { -69.2, 1.8, -25.4 }, { -58.2, 1.8, -23.2 } },
	TrapCabin = { door = { -208, 1.3, -143 }, { -212, 2.4, -150 }, { -203, 2.4, -152 }, { -209, 2.4, -152 } },
}
local CART = 232

return function(map)
	local b = K.on(map, 1914)
	local f = Forge.on(b, { "SidingSignal", "SidingTrain" }, { require(script.Parent.SidingSignal), require(script.Parent.SidingTrain) })
	f.units = nil
	local props, scenery, points = b.props, b.scenery, b.points
	local terrain = RaycastParams.new()
	terrain.FilterType, terrain.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local function ground(x, z)
		return workspace:Raycast(b.centre + V3(x, 80, z), V3(0, -160, 0), terrain).Position
	end
	for _, d in props:GetChildren() do
		if d.Name:match("^Signal%d") or d.Name:match("^Fire%d") or table.find({ "CoalPlace", "StepLamp", "CartPlace", "ExitTrain", "ExitCart", "Cart" }, d.Name) then
			d:Destroy()
		end
	end
	for _, d in scenery:GetChildren() do -- the baskets, and the one solid block that belongs to each
		if d.Name == "Brazier" or d.Name == "Solid" then
			d:Destroy()
		end
	end
	if points:FindFirstChild("Shelters") then
		points.Shelters:Destroy()
	end

	local gone = 0
	for i, s in SIGNALS do
		local at = ground(s[2], s[3])
		local near, best
		for _, post in points.Ropes[s[1]]:GetChildren() do
			local d = ((post.Position - at) * V3(1, 0, 1)).Magnitude
			if not best or d < best then
				near, best = post.Position, d
			end
		end
		local cf = CFrame.lookAt(at, V3(near.X, at.Y, near.Z)) - V3(0, 0.15, 0) -- the gap for the kindling looks at the path
		local area = OverlapParams.new()
		area.FilterType, area.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { scenery.Trees, scenery.Ground }
		for _, p in workspace:GetPartBoundsInBox(cf * CF(0, 6, 0), V3(2 * ROOM, 9, 2 * ROOM), area) do
			local top = p
			while top.Parent ~= scenery.Trees and top.Parent ~= scenery.Ground do
				top = top.Parent
			end
			if ((p.Position - at) * V3(1, 0, 1)).Magnitude < ROOM + 2 or top.Parent == scenery.Ground then
				top:Destroy()
				gone += 1
			end
		end
		local p = b:prop("Signal" .. i, V3(1.6, 1.4, 1), cf * CF(0, 1.75, -1.9), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN)
		p:SetAttribute("Rope", s[1])
		p:SetAttribute("Loop", "FireLoop")
		p:SetAttribute("Volume", 0) -- the round turns it up
		p:SetAttribute("Range", 80)
		local before = b.into
		b.into = p
		b:group("Pile", function()
			f:raise("SignalFire", cf)
		end)
		b:group("Fire", function()
			for _, e in { { 0, 1.6, 0, 3.6, 60, 2.6 }, { 0.3, 4.4, 0.2, 2.6 } } do
				local fire = f:fire(cf * CF(e[1], e[2], e[3]), e[4], e[5] or 1, e[6] or 0)
				if not e[5] then
					fire:FindFirstChildOfClass("PointLight"):Destroy()
				end
			end
		end)
		b.into = before
		for _, d in p.Fire:GetDescendants() do
			if d:IsA("ParticleEmitter") then -- a camp fire looks pale through the storm. This one has to be seen from far away
				local k = d.Size.Keypoints
				d.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 170, 84)), ColorSequenceKeypoint.new(0.35, rgb(255, 112, 34)), ColorSequenceKeypoint.new(1, rgb(150, 36, 12)) })
				d.LightEmission, d.Brightness, d.Rate = 0.35, 1.1, d.Rate * 1.9 -- 0.5 and 2 burned to flat yellow up close, and were no easier to see at 40 studs
				d.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, k[1].Value * 0.75), NumberSequenceKeypoint.new(0.3, k[2].Value * 0.75), NumberSequenceKeypoint.new(1, k[#k].Value * 0.6) })
				d.Lifetime, d.Speed, d.Enabled = NumberRange.new(0.7, 1.3), NumberRange.new(d.Speed.Min * 2.6, d.Speed.Max * 2.6), false
			elseif d:IsA("Light") then
				d.Color, d.Enabled = rgb(255, 132, 58), false
			end
		end
	end

	local shelters = K.put("Folder", { Name = "Shelters" }, points)
	local function spot(name, v, into)
		K.put("Part", { Name = name, Size = Vector3.one, CFrame = CF(b.centre + V3(v[1], v[2], v[3])), Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, into)
	end
	for name, list in SHELTERS do
		local folder = K.put("Folder", { Name = name }, shelters)
		for i, v in list do
			if i ~= "door" then
				spot("In" .. i, v, folder)
			end
		end
		if list.door then
			spot("Door", list.door, folder)
		end
	end

	-- the handcar goes to the other end of the line, with a model of its own so that it can drive away
	for _, p in scenery.Line:GetChildren() do
		local q = p:IsA("BasePart") and p.Position - b.centre
		if q and (p.Name == "HandCar" or p.Name == "Solid" and (q - V3(163, 3.7, 0)).Magnitude < 1) then
			p:Destroy()
		end
	end
	local before = b.into
	b.into = props
	b:group("Cart", function()
		f:raise("HandCar", b:cf(CART, 2.05, 0))
	end)
	b.into = before
	local lit = b:prop("StepLamp", V3(0.3, 0.3, 0.3), b:cf(-63.6, 10.6, 5.6), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN) -- the glow of the firebox on the coal
	K.put("PointLight", { Color = rgb(255, 160, 84), Brightness = 1.6, Range = 15, Shadows = false }, lit)
	b:prop("CartPlace", V3(1, 1, 1), b:cf(CART, 4.6, 0), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN)
	b:prop("ExitCart", V3(26, 11, 22), b:cf(CART, 6, 0), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN)
	b:prop("CoalPlace", V3(1, 1, 1), b:cf(-63.6, 5.2, 4.6), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN)
	require(script.Parent.CoalHeap)(props.Parent)
	b:prop("ExitTrain", V3(24, 14, 28), b:cf(-66, 7.5, 0), rgb(255, 172, 84), Enum.Material.SmoothPlastic, UNSEEN)
	-- the line goes on through a cutting in the hill, or it would end in the snow twenty studs behind the handcar (its closing film looks that way)
	-- (only with the voxel channels: FillBlock and WriteVoxels turn the ground of our own slots into plain grass for studs around)
	local region = Region3.new(b.centre + V3(240, -12, -24), b.centre + V3(300, 48, 24))
	local ground = workspace.Terrain:ReadVoxelChannels(region, 4, { "SolidOccupancy", "SolidMaterialIndex", "LiquidOccupancy" })
	local solid, kind = ground.SolidOccupancy, ground.SolidMaterialIndex
	local function high(ix, iz)
		local sum = 0
		for iy = 1, #solid[ix] do
			sum += solid[ix][iy][iz]
		end
		return sum
	end
	for iz = 1, #solid[1][1] do
		local k = math.clamp((math.abs(-26 + iz * 4) - 7) / 9, 0, 1)
		k = k * k * (3 - 2 * k) -- 0 on the line, 1 where the hill is as it was
		local flat = high(1, iz)
		for ix = 2, #solid do
			local now = high(ix, iz)
			local left, top = math.min(now, flat + (now - flat) * k), nil
			for iy = #solid[ix], 1, -1 do
				if solid[ix][iy][iz] > 0 then
					top = kind[ix][iy][iz]
					break
				end
			end
			for iy = 1, #solid[ix] do
				local fill = math.clamp(left, 0, 1)
				left -= fill
				if solid[ix][iy][iz] ~= fill then
					solid[ix][iy][iz], kind[ix][iy][iz] = fill, fill > 0 and top or 0
				end
			end
		end
	end
	workspace.Terrain:WriteVoxelChannels(region, 4, { SolidOccupancy = solid, SolidMaterialIndex = kind, LiquidOccupancy = ground.LiquidOccupancy })
	before, b.into = b.into, scenery.Line
	for _, p in scenery.Line:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Track" and p.Position.X - b.centre.X > 275 then
			p:Destroy()
		end
	end
	f:lay("Track", b:cf(283, 2.05, 0), 1, { shadow = false })
	b.into = before
	local lost = {}
	for name in f.missing do
		table.insert(lost, name)
	end
	return ("%d signals, %d plants made room, missing: %s"):format(#SIGNALS, gone, table.concat(lost, ", "))
end
