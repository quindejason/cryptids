--!nocheck
--[[ Every table with a game on it in the hall (Brady, 28 Dec 2026: "Add chess boards in the lobby and connect 4 that ppl can actually
     play with their friends"). Runs only while editing, once:
       require(ServerStorage.CinemaBuilders.HallGames:Clone())()          every table of SPOTS, into workspace.Lobby
       require(ServerStorage.CinemaBuilders.HallGames:Clone())("Chess")   only the chess tables (they need the kit ArchiveGames)
       require(ServerStorage.CinemaBuilders.HallGames:Clone())("Four")    only four in a row (needs the kit ArchiveFour)
     It builds nothing of the hall again: only the models named in SPOTS, each by its own builder (ChessTable, FourTable), and takes
     away the one of that name that stood there before. Game/Hall finds every one of them when the server starts: nothing else to set.

     Where they stand (from the middle of the hall; x is west to east, people come in at z 22 to 28 and look along -Z at the cases):
     the two chess tables against the side walls, in the hearth's corner and across from it by the desk; the two racks on the open
     floor between the outer cases and the foot of each spiral stair, turned so that whoever comes in sees a rack's face.
     White sits on the wall's side at every table. ]]
local Builders = game:GetService("ServerStorage").CinemaBuilders
local V3, CF = Vector3.new, CFrame.new
local SPOTS = { -- game, the model's name, where its foot is, how it is turned (degrees: at 90 white sits on its -X side)
	{ "Chess", "ChessTable", V3(-45, 0, -11.8), 90 },
	{ "Chess", "ChessTable2", V3(45, 0, -11.8), -90 },
	{ "Four", "FourTable", V3(-37, 0, 15), 90 },
	{ "Four", "FourTable2", V3(37, 0, 15), -90 },
}

return function(only, lobby)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby, "no lobby to put them in")
	local centre = lobby.WorldPivot.Position
	local said = {}
	for _, spot in SPOTS do
		if not only or only == spot[1] then
			local build = require(Builders[spot[1] == "Chess" and "ChessTable" or "FourTable"]:Clone())
			local _, missing = build(CF(centre + spot[3]) * CFrame.Angles(0, math.rad(spot[4]), 0), lobby, spot[2])
			table.insert(said, spot[2] .. (#missing > 0 and " (missing: " .. table.concat(missing, ", ") .. ")" or ""))
		end
	end
	return table.concat(said, ", ")
end
