-- Run in Studio (editing, not playing). Returns piece number PIECE of all our scripts as JSON,
-- each piece under 88,000 characters because the Studio tools cut longer results off.
-- The last line of the result says how many pieces there are.
local PIECE = 1

local Http = game:GetService("HttpService")
local pieces, current, size = {}, {}, 0
for _, root in { game.ServerScriptService, game.ReplicatedStorage, game.ServerStorage.MapBuilders, game.ServerStorage.CreatureBuilders, game.StarterPlayer } do
	for _, s in root:GetDescendants() do
		if s:IsA("LuaSourceContainer") then
			local item = { path = s:GetFullName(), class = s.ClassName, source = s.Source }
			local n = #Http:JSONEncode(item)
			if size + n > 88000 and #current > 0 then
				table.insert(pieces, current)
				current, size = {}, 0
			end
			table.insert(current, item)
			size += n
		end
	end
end
table.insert(pieces, current)
return Http:JSONEncode(pieces[PIECE]) .. "\n" .. #pieces .. " pieces"
