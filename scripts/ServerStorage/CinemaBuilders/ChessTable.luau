--!nocheck
--[[ The chess table in the hall (Brady, 27 Dec 2026: "Add a chess table to somewehre in the lobby"). Runs only while editing, once:
       require(ServerStorage.CinemaBuilders.ChessTable:Clone())()              into workspace.Lobby, in the hearth's corner
       require(ServerStorage.CinemaBuilders.ChessTable:Clone())(cf, lobby)     somewhere else: cf = the foot of the table, white sits on its -Z side
       require(ServerStorage.CinemaBuilders.ChessTable:Clone())(cf, lobby, name)   one more, under a name of its own ("ChessTable2")
     All the hall's game tables at once: CinemaBuilders/HallGames.
     It builds nothing of the hall again: only the model of that name in the lobby, and takes away the one that stood there before.

     The table and the men: art/source/archive/games.py, kit ForgeKit.ArchiveGames. The two chairs are the hall's own (ForgeKit.Archive).
     What Game/Hall and Client/Hall look for in it (and the model's attribute Play = "Chess"):
       Board         a part nobody sees, lying on the squares: its CFrame is the board's (a1 at +X -Z, white plays towards +Z), attribute Square
       White, Black  the two seats (Seat, nobody is sat down by touching them)
       TakenWhite, TakenBlack   where the men lie that each side has taken
     The men are not in the place: every screen sets them up itself from the kit (Client/Hall), so that a move glides. ]]
local MapKit = require(game:GetService("ServerStorage").CinemaBuilders.MapKit)
local Forge = require(game:GetService("ServerStorage").CinemaBuilders.Forge)
local M, V3, CF = Enum.Material, Vector3.new, CFrame.new
local SQUARE = 0.33 -- art/source/archive/games.py, SQ
local SEAT = 2.3 -- how high a TableChair's seat is (ArchiveThings)

return function(cf, lobby, name)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby, "no lobby to put it in")
	local centre = lobby.WorldPivot.Position
	cf = cf or CF(centre + V3(-45, 0, -11.8)) * CFrame.Angles(0, math.rad(90), 0) -- between the hearth's carpet and the column, clear of both
	local home = lobby:FindFirstChild("Furniture") or lobby
	name = name or "ChessTable"
	local old = home:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("Play", "Chess")
	local b = setmetatable({ centre = centre, rng = Random.new(5), map = lobby, into = model, scenery = model, props = model, missing = {} }, MapKit)
	local f = Forge.on(b, { "ArchiveGames", "Archive" }, { require(game:GetService("ServerStorage").CinemaBuilders.ArchiveGamesNotes), require(game:GetService("ServerStorage").CinemaBuilders.ArchiveThings) })
	local function unseen(name, size, at, class)
		local p = Instance.new(class or "Part")
		p.Name, p.Size, p.CFrame, p.Anchored = name, size, at, true
		p.Transparency, p.CanCollide, p.CanTouch, p.CastShadow, p.Material = 1, false, false, false, M.SmoothPlastic
		p.Parent = model
		return p
	end
	local marks = f:raise("ChessTable", cf)
	for _, m in marks.board or {} do
		local board = unseen("Board", V3(m[2].X, 0.02, m[2].Z), m[1])
		board:SetAttribute("Square", SQUARE)
	end
	for _, m in marks.chair or {} do
		local side = m[3] == "white" and "White" or "Black"
		local chair = m[1] * CFrame.Angles(0, math.pi, 0) * CF(0, 0, 0.3) -- a chair looks along its -Z: turned to the table, and a little back from it
		f:raise("TableChair", chair)
		local seat = unseen(side, V3(1.8, 0.3, 1.8), chair * CF(0, SEAT - 0.15, 0), "Seat") -- whoever sits looks where the seat looks
		seat.CanQuery = false
	end
	for _, m in marks.taken or {} do
		unseen(m[3] == "white" and "TakenWhite" or "TakenBlack", V3(m[2].X, 0.02, m[2].Z), m[1]).CanQuery = false
	end
	-- A little light of its own over the table: away from the hearth the dark men could not be told from the dark squares (seen 28 Dec 2026)
	local glow = unseen("Light", V3(0.2, 0.2, 0.2), cf * CF(0, 6.4, 0))
	glow.CanQuery = false
	local light = Instance.new("PointLight")
	light.Brightness, light.Range, light.Color, light.Shadows = 0.55, 10, Color3.fromRGB(255, 214, 170), false
	light.Parent = glow
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and d.Name == "ChessTable" then
			d.DoubleSided = true -- the rim's upper faces look down in the mesh: from the chair only a thin black frame was left of it (seen 29 Dec 2026)
		end
	end
	model.WorldPivot = cf
	model.Parent = home
	local missing = {}
	for name in f.missing do
		table.insert(missing, name)
	end
	return model, missing
end
