--!nocheck
--[[ A core of clay inside every low porch wall of a village map. require(this)(map) on a map that stands; El Silbon's builder calls it at its end.
     Why (28 Dec 2026): where the lime has fallen off such a wall the model has a real opening, and the wall is hollow. At the school of La Creciente that read as a black hole.
     With a block of clay inside, the same opening shows clay. The block is 0.1 smaller than the wall on every side, so it is seen nowhere else. It stops nobody and casts no shadow.
     A porch wall is found by its unseen "Solid": 2.9 high and 0.8 thick, at least 2 long (art/source/pueblo/houses.py, porch). Other walls of nearly that size are thicker or lower: they are left alone. Running it twice changes nothing. ]]
local CLAY = Color3.fromRGB(150, 104, 72)

return function(map)
	local made = 0
	for _, p in map.Scenery:GetDescendants() do
		if p.Name == "Solid" and p:IsA("BasePart") and math.abs(p.Size.Y - 2.9) < 0.02 then
			local thin, long = math.min(p.Size.X, p.Size.Z), math.max(p.Size.X, p.Size.Z)
			if math.abs(thin - 0.8) < 0.02 and long >= 2 and not p:FindFirstChild("Core") then
				local core = Instance.new("Part")
				core.Name = "Core"
				core.Anchored, core.CanCollide, core.CanQuery, core.CanTouch, core.CastShadow = true, false, false, false, false
				core.Size = p.Size - Vector3.new(p.Size.X < p.Size.Z and 0.2 or 0.12, 0.12, p.Size.X < p.Size.Z and 0.12 or 0.2)
				core.CFrame = p.CFrame
				core.Material, core.Color = Enum.Material.Sandstone, CLAY
				core.Parent = p
				made += 1
			end
		end
	end
	return ("PorchCores: %d walls filled"):format(made)
end
