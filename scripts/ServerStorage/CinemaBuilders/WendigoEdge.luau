--!nocheck
--[[ The Wendigo's map: the wood outside the wall.
     require(this)(map) builds Scenery.FarWood again on a map that stands. The map's own builder calls .grow, so a whole new build gives the same wood.
     Why (28 Dec 2026): the flat far trees stood 16 studs behind the wall, and from where a player can stand they were the cheapest thing on the map.
     Now a loose double row of real spruces stands right behind the wall, and the flat ones start 34 studs out, up on the rise, where they are a dark wall and no more.
     Nobody gets out there: nothing here stops anybody, and nothing casts a shadow. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local Edge = {}

local REAL = { "Black1", "Black2", "Black3", "Black1", "BlackYoung" }

function Edge.grow(b, f, breathe)
	local own = Random.new(19130266) -- its own numbers: whatever the map builds after this keeps its draws
	local function ring(a, k)
		k /= math.max(math.abs(math.cos(a)), math.abs(math.sin(a)))
		return math.clamp(math.cos(a) * k, -306, 306), math.clamp(math.sin(a) * k, -306, 306)
	end
	for i = 1, 150 do
		local a = (i + own:NextNumber(-0.3, 0.3)) / 150 * math.pi * 2
		local x, z = ring(a, 257.5 + i % 2 * 8 + own:NextNumber(0, 6))
		breathe()
		f:lay(REAL[i % 5 + 1], b:at(x, z, own:NextNumber(0, 360), -0.6), own:NextNumber(0.95, 1.3), { soft = true, shadow = false })
	end
	for i = 1, 170 do
		local a = i / 170 * math.pi * 2
		local x, z = ring(a, 284 + i % 3 * 7 + own:NextNumber(0, 8))
		breathe()
		f:lay(i % 3 == 1 and "FarBlack2" or "FarBlack1", b:at(x, z, own:NextNumber(0, 360), -2), own:NextNumber(0.85, 1.2), { soft = true, shadow = false })
	end
end

return setmetatable(Edge, {
	__call = function(_, map)
		map = map or workspace.Maps.Wendigo
		local b = K.on(map, 266)
		local f = Forge.on(b, { "SidingTrees" }, { require(script.Parent.SidingTrees) })
		local old = b.scenery:FindFirstChild("FarWood")
		if old then
			old:Destroy()
		end
		local n = 0
		local wood = b:group("FarWood", function()
			Edge.grow(b, f, function()
				n += 1
				if n % 40 == 0 then
					task.wait()
				end
			end)
		end)
		return ("FarWood: %d parts"):format(#wood:GetChildren())
	end,
})
