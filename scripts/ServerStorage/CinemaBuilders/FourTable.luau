--!nocheck
--[[ A table with four in a row in the hall (Brady, 28 Dec 2026: "connect 4 that ppl can actually play with their friends").
     Runs only while editing, once:
       require(ServerStorage.CinemaBuilders.FourTable:Clone())(cf, lobby, name)   cf = the foot of the table, white (the pale discs) sits
                                                                                  on its -Z side; name: "FourTable" unless given
     All the hall's game tables at once: CinemaBuilders/HallGames.
     It builds nothing of the hall again: only the model of that name in the lobby, and takes away the one that stood there before.

     The table, the rack and the discs: art/source/archive/four.py, kit ForgeKit.ArchiveFour. The two chairs are the hall's own
     (ForgeKit.Archive). What Game/Hall and Client/Hall look for in it (and the model's attribute Play = "Four"):
       Board         a part nobody sees under the lowest row, in the middle of the rack: its X runs along the columns (column 1 at +X),
                     its Y up the rows, its Z from one chair to the other. Attributes: Cell (one window with its wood), Foot (how far
                     above the part the lowest row begins), Disc (how wide a disc is), Thick (how thick)
       White, Black  the two seats (Seat, nobody is sat down by touching them)
     The discs are not in the place: every screen sets them up itself from the kit (Client/Hall), so that one falls. ]]
local MapKit = require(game:GetService("ServerStorage").CinemaBuilders.MapKit)
local Forge = require(game:GetService("ServerStorage").CinemaBuilders.Forge)
local M, V3, CF = Enum.Material, Vector3.new, CFrame.new
local CELL, DISC, THICK = 0.28, 0.24, 0.08 -- art/source/archive/four.py: CELL, DISC * 2, THICK
local SEAT = 2.3 -- how high a TableChair's seat is (ArchiveThings)

return function(cf, lobby, name)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby and cf, "a lobby and a place to stand, please")
	local centre = lobby.WorldPivot.Position
	local home = lobby:FindFirstChild("Furniture") or lobby
	name = name or "FourTable"
	local old = home:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("Play", "Four")
	local b = setmetatable({ centre = centre, rng = Random.new(6), map = lobby, into = model, scenery = model, props = model, missing = {} }, MapKit)
	local f = Forge.on(b, { "ArchiveFour", "Archive" }, { require(game:GetService("ServerStorage").CinemaBuilders.ArchiveFourNotes), require(game:GetService("ServerStorage").CinemaBuilders.ArchiveThings) })
	local function unseen(part, size, at, class)
		local p = Instance.new(class or "Part")
		p.Name, p.Size, p.CFrame, p.Anchored = part, size, at, true
		p.Transparency, p.CanCollide, p.CanTouch, p.CastShadow, p.Material = 1, false, false, false, M.SmoothPlastic
		p.Parent = model
		return p
	end
	local marks = f:raise("FourTable", cf)
	for _, m in marks.board or {} do
		local board = unseen("Board", V3(CELL * 7, 0.02, 0.02), m[1])
		board.CanQuery = false
		board:SetAttribute("Cell", CELL)
		board:SetAttribute("Foot", 0)
		board:SetAttribute("Disc", DISC)
		board:SetAttribute("Thick", THICK)
	end
	for _, m in marks.chair or {} do
		local side = m[3] == "white" and "White" or "Black"
		local chair = m[1] * CFrame.Angles(0, math.pi, 0) * CF(0, 0, 0.3) -- a chair looks along its -Z: turned to the table, and a little back from it
		f:raise("TableChair", chair)
		local seat = unseen(side, V3(1.8, 0.3, 1.8), chair * CF(0, SEAT - 0.15, 0), "Seat") -- whoever sits looks where the seat looks
		seat.CanQuery = false
	end
	-- A little light of its own over the table: away from the hearth the dark men could not be told from the dark squares (seen 28 Dec 2026)
	local glow = unseen("Light", V3(0.2, 0.2, 0.2), cf * CF(0, 7.2, 0))
	glow.CanQuery = false
	local light = Instance.new("PointLight")
	light.Brightness, light.Range, light.Color, light.Shadows = 0.55, 10, Color3.fromRGB(255, 214, 170), false
	light.Parent = glow
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and d.Name == "FourTable" then
			d.DoubleSided = true -- the rim's upper faces look down in the mesh: from the chair only a thin black frame was left of it (seen 29 Dec 2026)
		end
	end
	model.WorldPivot = cf
	model.Parent = home
	local missing = {}
	for piece in f.missing do
		table.insert(missing, piece)
	end
	return model, missing
end
