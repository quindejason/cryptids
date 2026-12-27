--!nocheck
--[[ Dry ways through the water, for monsters, who don't go into it (Game/Shore). Changes the ground of a map that stands already: it only ever goes up, keeps its
     material, and can be run again at any time.   require(CinemaBuilders:Clone().Dry)("Bigfoot")   After a map was built again this has to run again.
     ServerStorage.DevTools.ShoreCheck tells which places a monster can't reach. ]]
local K = require(script.Parent.MapKit)
local Terrain = workspace.Terrain
local V3 = Vector3.new
local BOTTOM, ROWS = -16, 7 -- layers of 4 studs, up to 12

-- lines through the water: { points (x, z from the middle of the map), half the width on top, height of the top }
local LINES = {
	Double = { { { { -222, -113 }, { -250, -116 }, { -284, -116 } }, 5, -0.7 } }, -- the ford on the road to the west gate: now gravel that just stands out of the creek
}

local function raise(centre, points, half, top)
	local reach = half + 8
	local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
	for _, p in points do
		x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
	end
	x0, z0 = math.floor((x0 - reach) / 4) * 4, math.floor((z0 - reach) / 4) * 4
	local wide, deep = math.ceil((x1 + reach - x0) / 4), math.ceil((z1 + reach - z0) / 4)
	local from = centre + V3(x0, BOTTOM, z0)
	local region = Region3.new(from, from + V3(wide * 4, ROWS * 4, deep * 4))
	local was = Terrain:ReadVoxelChannels(region, 4, { "SolidOccupancy", "SolidMaterialIndex", "LiquidOccupancy" })
	local solid, index, liquid = was.SolidOccupancy, was.SolidMaterialIndex, was.LiquidOccupancy
	local changed = 0
	for i = 1, wide do
		for k = 1, deep do
			local x, z = x0 + (i - 0.5) * 4, z0 + (k - 0.5) * 4
			local far = 1e9
			for n = 1, #points - 1 do
				far = math.min(far, (K.toLine(x, z, points[n][1], points[n][2], points[n + 1][1], points[n + 1][2])))
			end
			if far < reach then
				local h = top - 2 - math.max(0, far - half) * 0.7 -- the engine draws the ground two studs above what is written (MapKit)
				local kind = 0
				for j = 1, ROWS do
					kind = solid[i][j][k] > 0 and index[i][j][k] or kind
				end
				for j = 1, ROWS do
					local fill = math.clamp((h - BOTTOM - (j - 1) * 4) / 4, 0, 1)
					if fill > solid[i][j][k] then
						solid[i][j][k], index[i][j][k] = fill, kind
						liquid[i][j][k] = fill < 1 and liquid[i][j][k] or 0
						changed += 1
					end
				end
			end
		end
	end
	Terrain:WriteVoxelChannels(region, 4, { SolidOccupancy = solid, SolidMaterialIndex = index, LiquidOccupancy = liquid })
	return changed
end

return function(id, lines)
	local map = workspace.Maps[id]
	local centre, n = map:GetAttribute("Centre") or map.WorldPivot.Position, 0
	for _, l in lines or LINES[id] or {} do
		n += raise(centre, l[1], l[2], l[3])
	end
	return ("Dry: %d pieces of ground raised on %s"):format(n, id)
end
