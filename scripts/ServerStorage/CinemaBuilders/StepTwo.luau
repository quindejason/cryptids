--!nocheck
--[[ The map steps of 29 Dec 2026 in their order, for the shared place and for every test copy alike. While editing, after the scripts are in:

         _G.S = {} task.spawn(function() require(game.ServerStorage.CinemaBuilders.StepTwo:Clone())(_G.S) end)
         return table.concat(_G.S, "\n")        -- again and again, until the last line is ALL DONE

     First BurrowKit, the Yeti's snow. Then for each of the six maps that is there: PropMends (once only), Limbs, TrainGaps (Wendigo), MoreHides. At the end Cover over all of them.
     All but PropMends take their own work away first, so it may run again. A step that fails is named and the others go on.
     The Skinwalker's body is not in here: method/builds/step-two.md. ]]
local ServerStorage = game:GetService("ServerStorage")
local MAPS = { "Bigfoot", "ElSilbon", "Krampus", "Yeti", "Double", "Wendigo" }

return function(said, only)
	said = said or {}
	local builders, maps = ServerStorage.CinemaBuilders, workspace.Maps
	local function step(name, what, ...)
		local began = os.clock()
		local ok, answer = pcall(require(builders[name]:Clone()), ...)
		table.insert(said, string.format("%s %s%s (%.1f s): %s", what, name, ok and "" or " FAILED", os.clock() - began, string.sub(tostring(answer), 1, 700)))
		task.wait()
	end
	step("BurrowKit", "Yeti")
	for _, id in MAPS do
		local map = maps:FindFirstChild(id)
		if map and (not only or only[id]) then
			step("PropMends", id, map)
			step("Limbs", id, map)
			if id == "Wendigo" then
				step("TrainGaps", id, map)
			end
			step("MoreHides", id, id)
		end
	end
	step("Cover", "All", maps)
	table.insert(said, "ALL DONE")
	return table.concat(said, "\n")
end
