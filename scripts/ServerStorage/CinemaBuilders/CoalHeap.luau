--[[ The coal for the engine on the Wendigo's map: it lies beside the cab, and whoever gets steam up throws it in from there.
       require(ServerStorage.CinemaBuilders.CoalHeap:Clone())(map)     again and again if you like, the old heap goes first. In Edit (WendigoTasks calls it as well)
     Where it lies: PLACE from Props.CoalPlace, the same as `pile` in Shared/Jobs.Coal. The ground there is 3.9 under CoalPlace (measured in a playtest: in Edit
     this map has no terrain). Nothing of it is in anybody's way. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local V3, CF = Vector3.new, CFrame.new
local PLACE = V3(-4.2, -3.9, 2.6)

return function(map)
	local scenery, on = map.Scenery, map.Props.CoalPlace
	local old = scenery:FindFirstChild("CoalHeap")
	if old then
		old:Destroy()
	end
	local heap = Instance.new("Model")
	heap.Name = "CoalHeap"
	local from = ReplicatedStorage.WorkKit.HandHeap.Solid
	local rng = Random.new(41)
	local function lump(at, size, turn)
		local p = from:Clone()
		p:ClearAllChildren()
		p.Name, p.Size, p.Material = "Coal", size, Enum.Material.Slate
		p.Color = Color3.fromRGB(26, 25, 27):Lerp(Color3.fromRGB(52, 52, 58), rng:NextNumber(0, 0.6))
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CFrame = on.CFrame * CF(PLACE + at) * turn
		p.Parent = heap
	end
	lump(V3(0, 0.2, 0), V3(4.4, 1.5, 3.4), CFrame.Angles(0, 0.6, 0))
	for i = 1, 16 do
		local a, far = i * 2.4, math.sqrt(i / 16)
		local wide = rng:NextNumber(0.75, 1.35)
		lump(
			V3(2.3 * far * math.cos(a), 1.05 - 0.95 * far * far, 1.8 * far * math.sin(a)),
			V3(wide, wide * 0.7, wide * 0.85),
			CFrame.Angles(rng:NextNumber(-0.7, 0.7), a, rng:NextNumber(-0.7, 0.7))
		)
	end
	heap.Parent = scenery
	return #heap:GetChildren() .. " lumps of coal"
end
