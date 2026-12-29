--!nocheck
--[[ Did CinemaBuilders/SightBreaks shut anybody in, or out? Walks the map with DevTools/Reach with its pieces and without them, and names only what is new. Only in Edit, in a test copy:
       _G.C = require(game.ServerStorage.DevTools.CoverCheck:Clone())
       task.spawn(_G.C.run, "Bigfoot")     first builds the pieces again, then 1 to 5 minutes. (id, true) leaves them as they are
       return _G.C.out or _G.C.at
     NEW LOST, TRAP or HELD: put the place into NEVER in SightBreaks and run it again. NEW ON: look whether he can follow there; a log on the edge of a ditch is fine.
     Take no pictures and close nothing while it runs: Reach puts the maps away and brings them back. ]]
local ServerStorage = game:GetService("ServerStorage")
local C = { at = "" }

local function read(text)
	local list = {}
	for line in text:gmatch("[^\n]+") do
		local kind, rest = line:match("^%s*(%u+)%s?%d*:%s(.*)")
		if kind and kind ~= "BARRIER" then
			for one in (rest .. ", "):gmatch("(.-%)), ") do
				local x, _, z = one:match("%((%-?%d+), (%-?%d+), (%-?%d+)%)")
				table.insert(list, { kind, one, tonumber(x), tonumber(z) })
			end
		end
	end
	return list
end

function C.run(id, stands)
	C.out = nil
	local text = {}
	local ok, err = xpcall(function()
		if not stands then
			C.at = "building"
			table.insert(text, (require(ServerStorage.CinemaBuilders:Clone().SightBreaks)(workspace.Maps[id])))
		end
		local pieces = workspace.Maps[id].Scenery.SightBreaks
		local home = pieces.Parent
		local Reach = require(ServerStorage.DevTools.Reach:Clone())
		for _, who in { "survivor", "monster" } do
			C.at = who .. ", with them"
			local with = Reach.one(id, "Full", { who = who })
			C.at = who .. ", without them"
			pieces.Parent = ServerStorage
			local fine, without = pcall(Reach.one, id, "Full", { who = who })
			pieces.Parent = home
			assert(fine, without)
			local a, b, new = read(with), read(without), {}
			for _, e in a do
				local known = false
				for _, g in b do
					known = known or g[1] == e[1] and (e[3] == nil or g[3] ~= nil and math.abs(e[3] - g[3]) + math.abs(e[4] - g[4]) < 9)
				end
				if not known then
					table.insert(new, "    NEW " .. e[1] .. " " .. e[2])
				end
			end
			table.insert(text, `{id}, {who}: {with:match("(%d+) square studs")} square studs with them, {without:match("(%d+) square studs")} without, {#new} new\n{table.concat(new, "\n")}`)
		end
	end, debug.traceback)
	C.out = table.concat(text, "\n") .. (ok and "\nDONE" or "\n" .. tostring(err))
	return C.out
end

return C
