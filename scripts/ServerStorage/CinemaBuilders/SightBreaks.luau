--!nocheck
--[[ Large things that block the view, and rows to climb over, on a map that stands (Brady, 29 Dec 2026, 15:19 ET: "its very hard to get out of a monsters sight and hide cuz the maps
     r very open. Maybe not more buildings but more vision blocking obstacles that are large enough u cant vault it, as well as more vaultable obstacles that force the monster to go
     around"). While editing, one map at a time, after everything else on that map:
       _G.S = {} task.spawn(function() _G.S.out = require(game.ServerStorage.CinemaBuilders.SightBreaks:Clone())(workspace.Maps.Yeti) end)     30 to 90 seconds
       A map in CinemaBuilders/SightList gets exactly its list, in the water too. { search = true, list = true } searches as for the others and gives the list
       (map, { measure = true })   changes nothing, only says how open it is.   { tall = 18, low = 16 } = at most so many.   { remove = true } takes them away
     THE NUMBER: somebody was hit and runs. From every 12 studs of open ground, with the monster on each of eight sides: how long until something hides them, if they run for the
     nearest cover ahead (45 degrees either way), at a sprint without the burst after a hit, with a sixth more for the way round it. "in time" = GOAL seconds or less.
     Hidden = five lines from its eyes to them are all cut, also 1.6 to either side of them and from 5 to either side of it: a thin trunk is no cover.
     WHERE: always where the most of those runs find nothing. Then a row to climb over in front of it, so that somebody goes over and behind it while the monster goes round.
     RULES: work, exits, starts, hiding places, chests, item places, roads, film places and the banks of the small maps stay free (KEEP and BANKS). ROOM on every side of each piece,
     nothing touches anything: nobody is held in a corner. A row is at most 26 long: from its end he reaches both sides, so nobody can stay there and hop over it for ever.
     Everything is from kits the maps already have. It lies in Scenery.SightBreaks; running it again takes that away first. How it was built and tried: method/builds/sight-breaks.md ]]
local V3, CF = Vector3.new, CFrame.new
local FLAT, UP = V3(1, 0, 1), Vector3.yAxis
local GOAL, SPRINT, ROUND = 3, 19.5, 1.17
local GRID, FAR = 12, 100
local HEAD, CHEST = 5, 3
local EYES = { ElSilbon = 9.8, Wendigo = 9.8, Krampus = 9.3, Yeti = 9.1, Bigfoot = 8.9, Double = 7.6 } -- how high each one's camera floats (legs + 1.5 + Config's Camera.Up), not its eyes: what that looks over hides nobody (30 Dec 2026)
local NEAR = GOAL * SPRINT / ROUND -- so far away in a straight line
local SIDE = 5 -- so many of the places 22 to 52 studs that way are open ground (about 8 can be)
local AIM = 2 * SPRINT / ROUND -- the places it builds for: where the next cover is further than this. Nearer than the measure asks, because people don't run straight for it
local ROOM = 5.4 -- free beside every piece: he is up to 5 wide
local APART, ROWS = { ElSilbon = 29, Double = 29, Wendigo = 26, Bigfoot = 30, Krampus = 31, Yeti = 31 }, 30 -- from one large thing to the next at least; from one row to the next
local MOST = { Double = { 62, 30 }, Bigfoot = { 58, 28 }, Krampus = { 50, 26 }, Yeti = { 50, 26 }, Wendigo = { 50, 26 } } -- so many large things and rows at most, where 34 and 24 are too few

local PACKS = {
	Bigfoot = { "PineWood", "PineGear" }, ElSilbon = { "PuebloTrees", "PuebloOutside", "PineWood" }, Krampus = { "TirolTrees", "TirolThings" },
	Yeti = { "KhangriThings", "TirolTrees" }, Double = { "HollowThings", "PineWood", "PineGear" }, Wendigo = { "SidingTrees", "SidingThings", "TirolTrees", "TirolThings" },
}
-- name, long and deep (what it fills), pieces: { piece, x, z, turned, size, how deep in the ground }. soft = one walks through it, but nobody sees through it
local function rocks(name, sink, tall) -- tall: so much taller than wide, for boulders the monster's camera looks over
	local function s(k)
		return V3(k, k * (tall or 1), k)
	end
	return { "rocks", 27, 15, { { name, -6.6, 0.6, 20, s(1.22), sink }, { name, 7, -0.8, 135, s(1.08), sink } } }, { "rocks", 30, 17, { { name, -8, -1, 100, s(1.1), sink }, { name, 6, 1, 250, s(1.35), sink } } }
end
local pineA, pineB = rocks("Boulder3", 0.8, 1.25)
local snowA, snowB = rocks("RockSnow3", 0.8, 1.06)
local function field(piece, size, cols, rows, dx, dz)
	local list = {}
	for r = 1, rows do
		for c = 1, cols do
			table.insert(list, { piece, (c - (cols + 1) / 2) * dx, (r - (rows + 1) / 2) * dz, r % 2 * 180 + (c * 7 + r * 13) % 9 - 4, size, 0.15 })
		end
	end
	return list
end
local young = { "young spruces", 18, 11, { { "BlackYoung", -6.4, -1.4, 10, 1.3, 0.3 }, { "BlackYoung", -2.6, 2.6, 80, 1.15, 0.3 }, { "BlackYoung", 1.4, -2.2, 200, 1.35, 0.3 }, { "BlackYoung", 5, 2.2, 140, 1.2, 0.3 }, { "BlackYoung", 8, -2, 290, 1.1, 0.3 } } } -- close together, their snow down to the ground
local twoyoung = { "two young spruces", 12, 8, { { "BlackYoung", -2.6, -0.6, 10, 1.4, 0.3 }, { "BlackYoung", 2.4, 0.7, 200, 1.3, 0.3 } } }
local firs = { "snowy firs", 20, 11, { { "SpruceYoung", -5.6, -0.8, 20, 1, 0.4 }, { "SpruceYoung", -0.2, 1.2, 130, 0.92, 0.4 }, { "SpruceYoung", 5.4, -1, 250, 1.06, 0.4 } }, max = 7 }
local twofirs = { "two snowy firs", 14, 10, { { "SpruceYoung", -2.4, -0.5, 60, 1, 0.4 }, { "SpruceYoung", 2.6, 0.7, 200, 0.9, 0.4 } }, max = 11 }
local thicket = { "undergrowth", 30, 12, { { "Thicket", -7, 0, 0, V3(1.12, 1.35, 1.12), 0.3 }, { "Thicket", 7, 0.6, 180, V3(1.18, 1.4, 1.18), 0.3 }, { "Sapling", 0, -1, 40, 0.9, 0.3 } }, soft = true }
local bushes = { "undergrowth", 18, 12, { { "Thicket", 0, 0, 0, V3(1.15, 1.4, 1.15), 0.3 }, { "Sapling", 4, 1, 70, 0.8, 0.3 } }, soft = true }
local TALL = {
	Bigfoot = { pineA, thicket, { "roots of a giant", 19, 33, { { "RootWall", 0, -10, 0, 1, 0.7 } } }, bushes, pineB, { "a log deck", 30, 15, { { "LogDeck", 0, 0, 0, 0.8, 0.2 } } }, { "boards", 35, 6, { { "LumberHigh", -8.7, 0, 0, 1, 0.1 }, { "LumberHigh", 8.7, 0.4, 2, 1, 0.1 } }, max = 4 } },
	ElSilbon = { { "maize", 30, 17, field("MaizeRow", V3(0.86, 1, 0.86), 3, 3, 10, 5.4), soft = true }, { "roots of a fallen tree", 17, 30, { { "RootWall", 0, -9, 0, 0.9, 0.7 } } }, { "maize", 20, 23, field("MaizeRow", V3(0.86, 1.06, 0.86), 2, 4, 10, 5.4), soft = true }, { "a log deck", 27, 14, { { "LogDeck", 0, 0, 0, 0.72, 0.2 } } } }, -- its scrub and reeds are too thin, one looks right through
	Krampus = { firs, snowA, { "an uprooted spruce", 18, 41, { { "Uprooted", 0, -16, 0, 1, 0.2 } } }, firs, snowB, { "a cliff's foot", 27, 14, { { "CliffSnow", 0, 0, 0, V3(0.66, 0.72, 0.68), 0.4 } } } },
	Yeti = { snowA, { "ice", 28, 11, { { "SeracC", -5, 0, 8, 1, 0.4 }, { "SeracB", 8.6, 0.6, 40, 0.8, 0.4 } } }, { "a cliff's foot", 27, 14, { { "CliffSnow", 0, 0, 0, V3(0.66, 0.72, 0.68), 0.4 } } }, snowB },
	Double = { { "corn", 27, 21, field("CornRow", V3(1.08, 1.3, 1.08), 3, 5, 8.6, 4), soft = true }, pineA, { "logs", 30, 19, { { "LogDeck", 0, 0, 0, V3(0.8, 1.15, 1.04), 0.2 } } }, { "corn", 36, 13, field("CornRow", V3(1.08, 1.3, 1.08), 4, 3, 8.6, 4), soft = true }, pineB, { "boards", 35, 6, { { "LumberHigh", -8.7, 0, 0, 1, 0.1 }, { "LumberHigh", 8.7, 0.4, 2, 1, 0.1 } }, max = 12 } },
	Wendigo = { snowA, young, { "a log heap", 27, 15, { { "LogHeap", 0, 0, 0, V3(1, 1.3, 1), 0.1 } } }, snowB, { "an uprooted spruce", 18, 41, { { "Uprooted", 0, -16, 0, 1, 0.2 } } } },
}
local SMALL = { -- where no wide one finds room: one piece that still hides a whole person and more
	Bigfoot = { bushes, { "a rock", 18, 15, { { "Boulder3", 0, 0, 30, V3(1.32, 1.6, 1.32), 0.9 } } }, { "boards", 17, 6, { { "LumberHigh", 0, 0, 0, 1, 0.1 } }, max = 6 } },
	ElSilbon = { { "maize", 20, 12, field("MaizeRow", V3(0.86, 1, 0.86), 2, 2, 10, 5.4), soft = true } },
	Krampus = { { "a rock", 18, 15, { { "RockSnow3", 0, 0, 30, V3(1.3, 1.36, 1.3), 1 } } }, twofirs, { "a bee house", 16, 10, { { "BeeHouse", 0, 0, 0, 1, 0.1 } }, max = 0 }, { "a small rock", 14, 12, { { "RockSnow3", 0, 0, 30, V3(1.12, 1.3, 1.12), 0.8 } } } },
	Yeti = { { "a rock", 18, 15, { { "RockSnow3", 0, 0, 30, V3(1.3, 1.36, 1.3), 1 } } }, { "ice", 18, 9, { { "SeracC", 0, 0, 0, 1, 0.4 } } }, { "a chorten", 14, 14, { { "Chorten", 0, 0, 0, 1, 0.1 } }, max = 3 }, { "a small rock", 14, 12, { { "RockSnow3", 0, 0, 30, V3(1.12, 1.3, 1.12), 0.8 } } } },
	Double = { { "a rock", 18, 15, { { "Boulder3", 0, 0, 30, V3(1.32, 1.6, 1.32), 0.9 } } }, { "corn", 18, 12, field("CornRow", V3(1.08, 1.3, 1.08), 2, 3, 8.6, 4), soft = true }, { "boards", 17, 6, { { "LumberHigh", 0, 0, 0, 1, 0.1 } }, max = 8 } },
	Wendigo = { young, { "a rock", 18, 15, { { "RockSnow3", 0, 0, 30, V3(1.3, 1.36, 1.3), 1 } } }, { "a log heap", 23, 13, { { "LogHeap", 0, 0, 0, V3(0.84, 1.3, 0.84), 0.1 } } }, { "a small rock", 14, 12, { { "RockSnow3", 0, 0, 30, V3(1.12, 1.3, 1.12), 0.8 } } }, twoyoung },
}
local function row(piece, long, count, size, sink, deep) -- each piece lies on its own ground
	return { piece, long * count, deep or 2, piece = piece, long = long, count = count, size = size or 1, sink = sink or 0 }
end
local LOW = {
	Bigfoot = { row("Fence", 12.2, 2), row("SawLog", 26, 1, 0.76, 0.15, 4), row("LumberLow", 16.6, 1, 1, 0.05, 2.5) },
	ElSilbon = { row("Rails", 8, 3, V3(1, 0.88, 1), 0.1), row("LogStack", 9, 2, 1, 0.1, 2.6), row("WireFence", 8, 3) },
	Krampus = { row("Fence", 8, 3), row("StoneWall", 8, 3, 1, -0.1) },
	Yeti = { row("FieldWall", 12, 2), row("IceLow", 10.2, 2, 1, 0.1, 3.2), row("Mani", 11.8, 2, V3(1, 1, 0.8), 0.1, 3.4) },
	Double = { row("Fence", 12.2, 2), row("SawLog", 26, 1, 0.76, 0.15, 4), row("WoodPile", 9.8, 2, 1, 0, 2.7) },
	Wendigo = { row("SnowFence", 12.2, 2), row("SplitPile", 9.8, 2, V3(1, 0.95, 1), 0.2, 3) },
}
local KEEP = {} -- where the films and closings happen: x, z, x, z from the middle of the map (written by tools/film_spots.py)
local ok, spots_ = pcall(function()
	return require(game:GetService("ServerStorage").CinemaBuilders.FilmSpots:Clone())
end)
if ok then
	KEEP = spots_
end
local LISTS = {} -- maps whose cover was worked out piece by piece (CinemaBuilders/SightList)
local listed, list_ = pcall(function()
	return require(game:GetService("ServerStorage").CinemaBuilders.SightList:Clone())
end)
if listed then
	LISTS = list_
end
-- How tall: a monster is seen from behind and above (Client/Eyes: 15 studs back, for El Silbon 9.8 studs over the ground, 12 when he looks down a little). Over anything under
-- 8 studs he goes on seeing whoever ran behind it, so everything here reaches 9 to 10 (30 Dec 2026, tools/chase: at 6 studs it helped nobody, at 9 one way in two loses him)
local function walled(size, cols, rows, dx, dz, up) -- reeds, and a second lot among their tops: closed to the height of the first ones' leaves plus up, without giant blades
	local list = field("Reeds", size, cols, rows, dx, dz)
	for c = 1, cols do
		table.insert(list, { "Reeds", (c - (cols + 1) / 2) * dx + 0.7, c % 2 * 1.6 - 0.8, c * 80 + 25, size, -up })
	end
	return list
end
local NAMED = { -- what a list may ask for. ReedWall: reeds so close together that nobody sees through; on the flooded land, one wades through them
	ElSilbon = {
		logs = { "a log jam", 27, 18, { { "LogDeck", 0, 0, 0, V3(0.76, 1.18, 1.02), 0.3 } } },
		fewlogs = { "logs", 19, 15, { { "LogDeck", 0, 0, 0, V3(0.52, 1.14, 0.86), 0.2 } } },
		reeds = { "a wall of reeds", 26, 14, walled(V3(1.12, 1.2, 1.12), 4, 2, 6.2, 5.6, 3.8), soft = true, name = "ReedWall" },
		maize = { "maize", 20, 12, field("MaizeRow", V3(0.86, 1.25, 0.86), 2, 2, 10, 5.4), soft = true },
		cloth = { "washing on a line", 17, 2, { { "Laundry", 0, 0, 0, 1, 0.1 } } },
	},
}
local BANKS = { -- the edges of the small maps (CinemaBuilders/SmallMaps): a bank comes to lie there, and somebody has to get along it
	Wendigo = { { { -262, 44 }, { -190, 36 }, { -118, 34 }, { -62, 44 }, { 0, 60 }, { 60, 76 }, { 110, 92 }, { 170, 94 }, { 262, 82 } }, { { -262, -44 }, { -180, -40 }, { -110, -58 }, { -50, -62 }, { 20, -48 }, { 110, -44 }, { 190, -50 }, { 262, -44 } } },
	Bigfoot = { { { -354, 56 }, { -255, 48 }, { -212, -30 }, { -165, -70 }, { -160, -215 }, { -105, -252 }, { 20, -254 }, { 52, -205 }, { 56, -95 }, { 130, -62 }, { 236, -54 }, { 262, 40 }, { 272, 196 }, { 272, 250 }, { 236, 354 } } },
}
-- how far from a thing to use to the edge of a large piece, of a row
local FREE = {
	Exit = { 28, 22 }, Work = { 10, 8 }, Hide = { 8, 6 }, Box = { 8, 6 }, Start = { 11, 8 }, Item = { 2.5, 2 }, Mouth = { 10, 6 }, Film = { 6, 4 }, Bank = { 28, 18 }, Track = { 18, 11 }, Rope = { 12, 6 }, Other = { 7, 5 },
}
local NEAR_ = { Exit = { 20, 16 }, Work = { 8, 7 }, Hide = { 6.5, 5 }, Box = { 6.5, 5 }, Other = { 5, 4 } } -- Brady, 30 Dec 2026: more to hide behind, near the last tasks too. ROOM stays everywhere
local CLOSER = { Krampus = NEAR_, Yeti = NEAR_, Double = NEAR_, Wendigo = table.clone(NEAR_), Bigfoot = table.clone(NEAR_) }
CLOSER.Wendigo.Work, CLOSER.Wendigo.Item, CLOSER.Wendigo.Film = { 6.5, 6 }, { 1.6, 1.6 }, { 5, 4 } -- coal, logs and work lie everywhere there
CLOSER.Wendigo.Bank, CLOSER.Bigfoot.Bank = { 19, 15 }, { 21, 15 }
local NEVER = { Bigfoot = { { -309, 76 } }, Yeti = { { -104, -180 }, { -80, -180 } } } -- x, z. Pockets DevTools/Reach found (HELD) with something of ours before them; the roof of his cave
local EXITS = { Exit = true, ExitTruck = true, TruckExit = true, ExitTrain = true, ExitCart = true, Gate = true, GateAt = true, RoadEnd = true, Truck = true, Tunnel = true, WayOut = true, BellSpot = true, Tune = true, Bar = true }
local WORK = {
	Jam = true, Winch = true, Pump = true, BridgeWinch = true, TruckCrank = true, GraveAt = true, Door = true, Doorstep = true, Chime = true, Grave = true, Boots = true, Shrine = true, BellRope = true,
	Lost = true, Signal = true, CoalPlace = true, CartPlace = true, Slide = true, Pole = true, Plunger = true,
}
local ROADS = { [Enum.Material.Pavement] = true, [Enum.Material.Cobblestone] = true, [Enum.Material.Concrete] = true, [Enum.Material.Asphalt] = true, [Enum.Material.Brick] = true, [Enum.Material.WoodPlanks] = true }
local PATH = { Yeti = { Ground = true }, Krampus = { Ground = true } } -- what the paths are made of there
local LEAFY = { "Fern", "Grass", "Bush", "Leaf", "Leaves", "Moss", "Weed", "Flower", "Twig", "Tuft", "Stalk", "Stick", "Stones", "Drift", "Reeds", "Brush", "Slash", "Sorrel", "Laurel", "Alder", "Undergrowth", "Sapling", "Young", "Child", "Prints", "Bough", "Scrub", "Bora" }

local function leafy(name)
	for _, w in LEAFY do
		if name:find(w) then
			return true
		end
	end
	return false
end
local function dense(name) -- leaves nobody looks through. Reeds, scrub, alder, laurel and brush are thin
	for _, w in { "^MaizeRow", "^CornRow", "^Thicket", "^Spruce", "^Black[%dY]", "^FarBlack", "^Jack", "^Sapling", "^SnowBank", "^ReedWall" } do
		if name:find(w) then
			return true
		end
	end
	return false
end
local function flat(a, b)
	return ((a - b) * FLAT).Magnitude
end
local function half(cf, size)
	local r, u, l, h = cf.RightVector, cf.UpVector, cf.LookVector, size / 2
	return V3(math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z, math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z, math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z)
end

return function(map, o)
	o = o or {}
	local id = map.Name
	local clock = os.clock()
	local function rest()
		if os.clock() - clock > 0.25 then
			task.wait()
			clock = os.clock()
		end
	end
	local Terrain = workspace.Terrain
	local centre = map:GetAttribute("Centre") or map.WorldPivot.Position
	local old = map.Scenery:FindFirstChild("SightBreaks")
	if old and not o.measure then
		old:Destroy()
	end
	if o.remove then
		return id .. ": taken away"
	end

	local land = RaycastParams.new()
	land.FilterType, land.FilterDescendantsInstances, land.IgnoreWater = Enum.RaycastFilterType.Include, { Terrain }, false
	local solid = OverlapParams.new()
	solid.FilterType, solid.FilterDescendantsInstances, solid.RespectCanCollide, solid.MaxParts = Enum.RaycastFilterType.Include, { map.Scenery, map.Props }, true, 1
	local high = OverlapParams.new()
	high.FilterType, high.FilterDescendantsInstances, high.RespectCanCollide = Enum.RaycastFilterType.Include, { map.Scenery, map.Props }, true
	local hard = RaycastParams.new()
	hard.FilterType, hard.FilterDescendantsInstances, hard.RespectCanCollide, hard.IgnoreWater = Enum.RaycastFilterType.Include, { map.Scenery, map.Props, Terrain }, true, false

	-- what has to stay free
	local keep, eyes = {}, {}
	local function hold(at, kind, to)
		table.insert(keep, { at, CLOSER[id] and CLOSER[id][kind] or FREE[kind], to, kind })
	end
	for _, d in map.Props:GetDescendants() do
		local name = d.Name:match("^(%a+)%d*$")
		if not (d:IsA("BasePart") or d:IsA("Model")) or not name or name == "Topple" then
			continue
		end
		local top = d.Parent == map.Props
		if not top and not EXITS[name] and not WORK[name] then
			continue
		end
		local at = d:GetPivot().Position
		if d:IsA("BasePart") then
			at = d.Position
		end
		local kind = EXITS[name] and "Exit" or WORK[name] and "Work" or name == "Hide" and "Hide" or name == "Box" and "Box" or "Other"
		hold(at, kind)
		if top and (kind ~= "Other") then
			table.insert(eyes, { at = at, work = kind == "Work" or kind == "Exit" })
		end
		for _, a in { "Out", "In" } do
			local q = d:GetAttribute(a)
			if q then
				hold(typeof(q) == "CFrame" and q.Position or q, kind)
			end
		end
	end
	for _, d in map.Points:GetDescendants() do
		if d:IsA("BasePart") then
			local way = d.Parent.Name .. d.Name
			hold(d.Position, (way:find("Spawn") and "Start") or (way:find("Mouth") and "Mouth") or "Item")
		end
	end
	for _, d in map:FindFirstChild("Cutscene") and map.Cutscene:GetDescendants() or {} do
		if d:IsA("BasePart") then
			hold(d.Position, "Film", d.Position + d.CFrame.LookVector * 30)
		end
	end
	for _, k in KEEP[id] or {} do
		hold(centre + V3(k[1], 0, k[2]), "Film", k[3] and centre + V3(k[3], 0, k[4]))
	end
	for _, p in NEVER[id] or {} do
		hold(centre + V3(p[1], 0, p[2]), "Bank")
	end
	for _, line in BANKS[id] or {} do
		for i = 2, #line do
			hold(centre + V3(line[i - 1][1], 0, line[i - 1][2]), "Bank", centre + V3(line[i][1], 0, line[i][2]))
		end
	end
	for _, d in map.Scenery:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Track" or d.Name == "RopeSpan" or d.Name == "Trestle") then
			local a = d.CFrame
			local s = d.Size
			local axis = s.X > s.Z and a.RightVector * s.X / 2 or a.LookVector * s.Z / 2
			hold(d.Position - axis, d.Name == "RopeSpan" and "Rope" or "Track", d.Position + axis)
		end
	end
	local function blockedBy(cf, long, deep, which) -- is the box of a piece too near to something to use?
		for _, k in keep do
			local a = cf:PointToObjectSpace(k[1])
			local b = k[3] and cf:PointToObjectSpace(k[3])
			local need = k[2][which]
			for i = 0, b and 4 or 0 do
				local p = b and a:Lerp(b, i / 4) or a
				local x, z = math.max(math.abs(p.X) - long / 2, 0), math.max(math.abs(p.Z) - deep / 2, 0)
				if x * x + z * z < need ^ 2 then
					return k[4]
				end
			end
			if b and (a - b).Magnitude > 24 then -- long lines: exactly
				local d = (b - a) * FLAT
				local t = math.clamp(-(a * FLAT):Dot(d) / math.max(d:Dot(d), 0.01), 0, 1)
				if ((a + (b - a) * t) * FLAT).Magnitude < need + math.min(long, deep) / 2 then
					return k[4]
				end
			end
		end
		return nil
	end

	-- the open ground: every GRID studs, as far as the work and the hiding places reach
	local from, to = V3(1e6, 1e6, 1e6), V3(-1e6, -1e6, -1e6)
	for _, e in eyes do
		from, to = from:Min(e.at), to:Max(e.at)
	end
	local spots, at_, field_ = {}, {}, {}
	for x = from.X - 30, to.X + 30, GRID do
		for z = from.Z - 30, to.Z + 30, GRID do
			rest()
			local g = workspace:Raycast(V3(x, to.Y + 70, z), V3(0, -320, 0), land)
			if not g or g.Material == Enum.Material.Water or g.Normal.Y < 0.76 then
				continue
			end
			local at, near, work = g.Position, math.huge, false
			for _, e in eyes do
				local d = flat(e.at, at)
				near = math.min(near, d)
				work = work or e.work and d < 60
			end
			if near > 90 or workspace:Raycast(at + UP, UP * 9, hard) or #workspace:GetPartBoundsInBox(CF(at + V3(0, 3.6, 0)), V3(3, 4, 3), solid) > 0 then
				continue
			end
			local s = { at = at, much = (work and 1.5 or 1) * (ROADS[g.Material] and 1.2 or 1), i = #spots + 1 }
			s.x, s.z = math.round((x - from.X) / GRID), math.round((z - from.Z) / GRID)
			field_[s.x .. "," .. s.z] = s
			table.insert(spots, s)
		end
	end
	-- only where one gets to on foot from the start: not the rock around the map
	local edge = RaycastParams.new()
	edge.FilterType, edge.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { map:FindFirstChild("Border") }
	local seen, queue = {}, {}
	for _, d in map.Points:GetDescendants() do
		if d:IsA("BasePart") and d.Parent.Name:find("SurvivorSpawns") then
			for _, s in spots do
				if not seen[s] and (s.at - d.Position).Magnitude < 17 then
					seen[s] = true
					table.insert(queue, s)
				end
			end
		end
	end
	while #queue > 0 do
		local s = table.remove(queue)
		for i = -2, 2 do
			for j = -2, 2 do
				local n = field_[s.x + i .. "," .. s.z + j]
				if n and not seen[n] then
					local v = n.at - s.at
					local wall = map:FindFirstChild("Border") and workspace:Raycast(s.at + UP * 3, v, edge)
					if math.abs(v.Y) < 0.75 * (v * FLAT).Magnitude and not wall then
						local mid = workspace:Raycast(s.at + v / 2 + UP * 30, UP * -60, land)
						if mid and math.abs(mid.Position.Y - s.at.Y - v.Y / 2) < 5 and (math.max(math.abs(i), math.abs(j)) < 2 or mid.Material ~= Enum.Material.Water) then
							seen[n] = true
							table.insert(queue, n)
						end
					end
				end
			end
		end
	end
	local reached = {}
	for _, s in spots do
		if seen[s] then
			table.insert(reached, s)
			s.i = #reached
			local k = s.at.X // 48 .. "," .. s.at.Z // 48
			at_[k] = at_[k] or {}
			table.insert(at_[k], s)
		end
	end
	local outside = #spots - #reached
	spots = reached
	local function around(at, far)
		local out = {}
		for i = (at.X - far) // 48, (at.X + far) // 48 do
			for j = (at.Z - far) // 48, (at.Z + far) // 48 do
				for _, s in at_[i .. "," .. j] or {} do
					local d = flat(s.at, at)
					if d <= far then
						table.insert(out, { s, d })
					end
				end
			end
		end
		return out
	end

	-- nobody runs off the map or into the river: only sides with ground to run on count
	for _, s in spots do
		s.side = table.create(8, 0)
		for _, n in around(s.at, 52) do
			if n[2] > 22 then
				local v = n[1].at - s.at
				local turn = math.deg(math.atan2(v.Z, v.X))
				for k = 1, 8 do
					if math.abs((turn - (k - 1) * 45 + 180) % 360 - 180) <= 32 then
						s.side[k] += 1
					end
				end
			end
		end
		rest()
	end

	-- leaves stop no ray, but nobody looks through a thicket: boxes stand in for them while we measure
	local function measure()
		local stand = Instance.new("Folder")
		stand.Name = "SightBreaksLeaves"
		for _, d in map.Scenery:GetDescendants() do
			if d:IsA("MeshPart") and not d.CanQuery and d.Transparency < 0.5 and dense(d.Name) then
				local h = half(d.CFrame, d.Size)
				if h.Y > 2.4 and math.min(h.X, h.Z) > 1.4 then
					local g = workspace:Raycast(d.Position + V3(0, 4, 0), V3(0, -h.Y - 12, 0), land)
					local low = g and d.Position.Y - h.Y - g.Position.Y
					if low and low < 2 and d.Position.Y + h.Y - g.Position.Y > 5.4 then
						local p = Instance.new("Part")
						local slim = h.Y > 9 and 0.5 or 0.74 -- a spruce is a cone, a field is full
						p.Size = d.Size * V3(slim, 1, slim)
						if math.abs(d.CFrame.UpVector.Y) < 0.7 then -- the mesh lies on another axis
							p.Size = V3(h.X * 2 * slim, h.Y * 2, h.Z * 2 * slim)
							p.CFrame = CF(d.Position)
						else
							p.CFrame = d.CFrame
						end
						p.Size -= V3(0, math.min(p.Size.Y * 0.1, 1), 0)
						p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Transparency = true, false, false, true, 1
						p.Parent = stand
					end
				end
			end
			rest()
		end
		stand.Parent = workspace
		local sight = RaycastParams.new()
		sight.FilterType, sight.FilterDescendantsInstances, sight.IgnoreWater = Enum.RaycastFilterType.Include, { map.Scenery, map.Props, stand, Terrain }, true
		local function hidden(p, q) -- p sees nothing of q?
			local way = ((q - p) * FLAT).Unit
			local side = V3(-way.Z, 0, way.X)
			local a, b = p + UP * (EYES[id] or 9), q + UP * HEAD
			for _, r in { { a, b }, { a, b + side * 1.6 }, { a, b - side * 1.6 }, { a + side * 5, b }, { a - side * 5, b }, { a, q + UP * CHEST } } do
				if not workspace:Raycast(r[1], r[2] - r[1], sight) then
					return false
				end
			end
			return true
		end
		local sees, all, inTime, sum, bad = 0, 0, 0, 0, 0
		for _, s in spots do
			rest()
			s.best, s.cover = table.create(8, FAR), {}
			local list = around(s.at, FAR)
			table.sort(list, function(a, b)
				return a[2] < b[2]
			end)
			local open = 8
			for _, n in list do
				local q, d = n[1], n[2]
				if d < 9 then
					continue
				end
				local v = q.at - s.at
				local turn = math.deg(math.atan2(v.Z, v.X))
				local need = false
				for k = 1, 8 do
					local off = math.abs((turn - (k - 1) * 45 + 180) % 360 - 180)
					need = need or off <= 45 and s.best[k] > d
				end
				if (need or d <= NEAR) and hidden(s.at, q.at) then
					if d <= NEAR then
						table.insert(s.cover, { q, turn, d })
					end
					for k = 1, 8 do
						local off = math.abs((turn - (k - 1) * 45 + 180) % 360 - 180)
						if off <= 45 and s.best[k] > d then
							s.best[k] = d
							open -= 1
						end
					end
				end
				if open == 0 and d > NEAR then
					break
				end
			end
			local far = 0
			for k = 0, 15 do
				local h = workspace:Raycast(s.at + UP * 5, V3(math.cos(k * math.pi / 8), 0, math.sin(k * math.pi / 8)) * 130, sight)
				far += h and h.Distance or 130
			end
			sees += far / 16
			for k = 1, 8 do
				if s.side[k] < SIDE then
					continue
				end
				local t = s.best[k] * ROUND / SPRINT
				all += 1
				sum += t
				inTime += t <= GOAL and 1 or 0
				bad += t > 4.5 and 1 or 0
			end
		end
		stand:Destroy()
		-- really away: the first cover in time, and from there the next one in time, before it comes round the corner
		local away = 0
		for _, s in spots do
			for k = 1, 8 do
				if s.side[k] < SIDE then
					continue
				end
				local fine = false
				for _, c in s.cover do
					if math.abs((c[2] - (k - 1) * 45 + 180) % 360 - 180) <= 45 then
						for j = -1, 1 do
							fine = fine or c[1].best[(k - 1 + j) % 8 + 1] <= NEAR
						end
					end
					if fine then
						break
					end
				end
				away += fine and 1 or 0
			end
		end
		return { away = away / all * 100, inTime = inTime / all * 100, mean = sum / all, bad = bad / all * 100, sees = sees / #spots }
	end
	local function say(what, m)
		return ("%s %s: hidden within %.1f s in %.0f of 100 runs, and again behind something else within %.1f s more in %.0f. On average after %.1f s, longer than 4.5 s in %.0f of 100. One sees %.0f studs on average"):format(id, what, GOAL, m.inTime, GOAL, m.away, m.mean, m.bad, m.sees)
	end
	local lines = {}
	local before = measure()
	table.insert(lines, say("before", before) .. (", %d places (%d more nobody gets to)"):format(#spots, outside))
	if o.measure then
		return lines[1]
	end

	-- the kits, without the hiding places some pieces bring along
	local kits = game:GetService("ServerStorage").CinemaBuilders
	local MapKit, Forge = require(kits.MapKit), require(kits.Forge)
	local notes = {}
	for _, pack in PACKS[id] do
		local clean = {}
		for name, rows in require(kits[pack]) do
			clean[name] = {}
			for _, n in rows do
				if n[1] == "solid" or n[1] == "core" then
					table.insert(clean[name], n)
				end
			end
		end
		table.insert(notes, clean)
	end
	local b = MapKit.on(map, o.seed or 17)
	local f = Forge.on(b, PACKS[id], notes)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "SightBreaks", map.Scenery
	b.into = folder

	-- small things that can't be bumped into: by their boxes, on a grid
	local grid = {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 and not d.CanCollide and not leafy(d.Name) and d.Size.Magnitude > 1.2 then
			local h = half(d.CFrame, d.Size)
			local g = h.X < 14 and h.Z < 14 and workspace:Raycast(d.Position + V3(0, 3, 0), V3(0, -h.Y - 8, 0), land)
			if g and d.Position.Y - h.Y < g.Position.Y + 5 and d.Position.Y + h.Y > g.Position.Y + 0.4 then
				local k = d.Position.X // 16 .. "," .. d.Position.Z // 16
				grid[k] = grid[k] or {}
				table.insert(grid[k], { d.Position, h, d.Name })
			end
		end
		rest()
	end
	local function lies(cf, long, deep)
		for i = -2, 2 do
			for j = -2, 2 do
				for _, t in grid[cf.X // 16 + i .. "," .. cf.Z // 16 + j] or {} do
					local q = cf:PointToObjectSpace(t[1])
					local r = math.min(t[2].X, t[2].Z)
					if math.abs(q.X) < long / 2 + r and math.abs(q.Z) < deep / 2 + r then
						return t[3]
					end
				end
			end
		end
		return nil
	end

	local why = {}
	local function no(reason)
		why[reason] = (why[reason] or 0) + 1
		return nil
	end
	local function level(cf, long, deep, most) -- the ground under it: lowest, highest
		local lo, hi, onRoad = math.huge, -math.huge, 0
		for _, x in { -0.5, -0.25, 0, 0.25, 0.5 } do
			for _, z in { -0.5, 0, 0.5 } do
				local p = cf * V3(x * long, 0, z * deep)
				local g = workspace:Raycast(p + V3(0, 30, 0), V3(0, -70, 0), land)
				if not g or g.Material == Enum.Material.Water then
					return no("water")
				end
				if g.Material == Enum.Material.Ice then
					return no("on the ice")
				end
				if ROADS[g.Material] or PATH[id] and PATH[id][g.Material.Name] then
					onRoad += 1
					if onRoad > 1 then
						return no("road")
					end
				end
				lo, hi = math.min(lo, g.Position.Y), math.max(hi, g.Position.Y)
			end
		end
		if hi - lo > most then
			return no("steep")
		end
		return lo, hi
	end
	local function fits(at, yaw, long, deep, which, most)
		local cf = CF(at) * CFrame.Angles(0, yaw, 0)
		local kind = blockedBy(cf, long, deep, which)
		if kind then
			return no("keeps free: " .. kind)
		end
		local lo, hi = level(cf, long, deep, most)
		if not lo then
			return nil
		end
		cf = CF(at.X, lo, at.Z) * CFrame.Angles(0, yaw, 0)
		local up = hi - lo
		local side = which == 1 and ROOM or 4.6
		if #workspace:GetPartBoundsInBox(cf * CF(0, 4.6 + up / 2, 0), V3(long + ROOM * 2, 5.6 + up, deep + side * 2), solid) > 0 then
			return no("no room")
		end
		if which == 2 then -- a row is a step: nobody may get from it onto a crag, a roof or a wreck, where he can't follow
			for _, d in workspace:GetPartBoundsInBox(cf * CF(0, up + 8, 0), V3(long + 18, 5, deep + 18), high) do
				local h = half(d.CFrame, d.Size)
				if math.min(h.X, h.Z) > 2.2 and not d:IsDescendantOf(folder) then
					return no("a height beside it")
				end
			end
		end
		for i = -1, which == 2 and 1 or -2 do -- on a slope one side of a row is too high and the other nearly level with the ground
			local a = workspace:Raycast(cf * V3(i * long * 0.4, 30, 4), V3(0, -70, 0), land)
			local c = workspace:Raycast(cf * V3(i * long * 0.4, 30, -4), V3(0, -70, 0), land)
			if not a or not c or math.abs(a.Position.Y - c.Position.Y) > 1.7 then
				return no("a slope")
			end
		end
		if lies(cf, long, deep) then
			return no("something lies there")
		end
		return cf, up
	end

	local placed, tall, low = {}, {}, {}
	local function apart(list, at, far)
		for _, q in list do
			if flat(q, at) < far then
				return false
			end
		end
		return true
	end
	local goal = AIM
	local function gain(at) -- how much running this would help, and which way they come
		local much, c, s = 0, 0, 0
		for _, n in around(at, goal - 4) do
			local p, d = n[1], n[2]
			if d < 12 then
				continue
			end
			local v = at - p.at
			local turn = math.atan2(v.Z, v.X)
			for k = 1, 8 do
				if p.side[k] >= SIDE and p.best[k] > goal and math.abs((math.deg(turn) - (k - 1) * 45 + 180) % 360 - 180) <= 42 then
					much += p.much
					c += math.cos(2 * turn) * p.much
					s += math.sin(2 * turn) * p.much
				end
			end
		end
		return much, math.atan2(s, c) / 2
	end
	local function helps(at)
		for _, n in around(at, goal - 4) do
			local p, d = n[1], n[2]
			local v = at - p.at
			local turn = math.deg(math.atan2(v.Z, v.X))
			for k = 1, 8 do
				if d >= 13 and math.abs((turn - (k - 1) * 45 + 180) % 360 - 180) <= 42 then
					p.best[k] = math.min(p.best[k], d + 9)
				end
			end
		end
	end
	local made = {} -- what stands, as lines for CinemaBuilders/SightList
	local function say2(kind, cf)
		local p = cf.Position - centre
		local key = "?"
		for letter, kinds in { T = TALL[id], S = SMALL[id], R = LOW[id] } do
			for i, k in kinds do
				if k == kind then
					key = letter .. i
				end
			end
		end
		local _, turned = cf:ToEulerAnglesYXZ()
		table.insert(made, ('{ "%s", %.0f, %.0f, %.0f }'):format(key, p.X, p.Z, math.deg(turned) % 360))
		local low_ = key:sub(1, 1) == "R"
		for _, d in folder:GetDescendants() do -- which piece it is, and whether one is meant to climb it (DevTools/CoverVault asks)
			if d:IsA("BasePart") and not d:GetAttribute("Piece") then
				local z = d.Size
				if not low_ and d.CanCollide and z.X < 9 and z.X > 3 and z.Y < 1.6 and z.Z < 1.6 and math.abs(d.CFrame.RightVector.Y) > 0.9 then
					d.CFrame += UP * (11 - z.X) / 2 -- a young tree's trunk lies along X and ends at the hip: nobody climbs through a tree
					d.Size = V3(11, z.Y, z.Z)
				end
				d:SetAttribute("Piece", #made)
				d:SetAttribute("Over", low_)
				d:SetAttribute("Line", cf)
				d:SetAttribute("Long", kind[2])
			end
		end
		table.insert(placed, ("%s %.0f %.0f"):format(kind[1], p.X, p.Z))
	end
	local paint = {} -- the colour the maps gave each piece in the end: a new one looks like the ones that stand there
	for _, d in map.Scenery:GetDescendants() do
		if d:IsA("MeshPart") and not d:IsDescendantOf(folder) then
			paint[d.Name .. d.MaterialVariant] = paint[d.Name .. d.MaterialVariant] or d.Color
			if d.Name == "Reeds" then
				paint["ReedWall" .. d.MaterialVariant] = d.Color
			end
		end
	end
	local function lay(kind, cf)
		for _, p in kind[4] do
			local spot = cf * CF(p[2], 0, p[3])
			local g = workspace:Raycast(spot.Position + V3(0, 20, 0), V3(0, -40, 0), land)
			local y = math.min(g and g.Position.Y or cf.Y, cf.Y + 1.6)
			local at = CF(spot.X, y - p[6], spot.Z) * cf.Rotation * CFrame.Angles(0, math.rad(p[4]), 0)
			if kind.soft then
				f:lay(p[1], at, p[5], { soft = true, name = kind.name, shadow = kind.name == nil })
			else
				f:raise(p[1], at, { s = p[5] })
			end
		end
	end
	local function layRow(kind, cf)
		for i = 1, kind.count do
			local x = (i - (kind.count + 1) / 2) * kind.long
			local function g(k)
				local p = cf * V3(x + k, 0, 0)
				local h = workspace:Raycast(p + V3(0, 20, 0), V3(0, -40, 0), land)
				return h and h.Position or V3(p.X, cf.Y, p.Z)
			end
			local a, c = g(-kind.long * 0.45), g(kind.long * 0.45)
			local right = (c - a).Unit
			local back = right:Cross(UP).Unit
			f:raise(kind.piece, CFrame.fromMatrix((a + c) / 2 - UP * kind.sink, right, back:Cross(right).Unit, back), { s = kind.size })
		end
	end
	local rowTurn = b.rng:NextInteger(0, 2)
	local function tryRow(at, yaw)
		for n = 1, #LOW[id] do
			local kind = LOW[id][(rowTurn + n) % #LOW[id] + 1]
			for _, turn in { 0, 0.35, -0.35 } do
				local cf = fits(at, yaw + turn, kind[2], kind[3], 2, 3.4)
				if cf then
					rowTurn += n
					layRow(kind, cf)
					table.insert(low, at)
					say2(kind, cf)
					return true
				end
			end
		end
		return false
	end

	-- a list: exactly these. What has no room (somebody built there since) moves a little or stays out, and the answer says so
	local out_ = {}
	if LISTS[id] and not o.search then
		land.IgnoreWater = true -- it may stand in the flood
		local function room(cf, long, deep, which)
			local kind = blockedBy(cf, long, deep, which)
			if kind and kind ~= "Exit" then
				return "keeps free: " .. kind
			end
			for _, k in keep do -- the last tasks want cover near them, but not on them
				if k[4] == "Exit" then
					local p = cf:PointToObjectSpace(k[1])
					if math.max(math.abs(p.X) - long / 2, 0) ^ 2 + math.max(math.abs(p.Z) - deep / 2, 0) ^ 2 < 144 then
						return "keeps free: Exit"
					end
				end
			end
			local touching = workspace:GetPartBoundsInBox(cf * CF(0, 4.8, 0), V3(long + 8.4, 5.6, deep + 8.4), high)
			for _, d in touching do
				if d.Name ~= "Limb" then
					return "no room: " .. d.Parent.Name .. "/" .. d.Name
				end
			end
			return lies(cf, long, deep)
		end
		for i, e in LISTS[id] do
			rest()
			local letter, number = e[1]:match("^([TSR])(%d+)$") -- T2 = the second in TALL and so on
			local kind = letter and ({ T = TALL, S = SMALL, R = LOW })[letter][id][tonumber(number)] or e[1] == "row" and LOW[id][i % #LOW[id] + 1] or NAMED[id][e[1]]
			local low_ = letter == "R" or e[1] == "row"
			local why_, done
			for _, off in { V3(), V3(3, 0, 0), V3(-3, 0, 0), V3(0, 0, 3), V3(0, 0, -3), V3(5, 0, 5), V3(-5, 0, 5), V3(5, 0, -5), V3(-5, 0, -5), V3(8, 0, 0), V3(-8, 0, 0), V3(0, 0, 8), V3(0, 0, -8) } do
				local at = centre + V3(e[2], 0, e[3]) + off
				local g = workspace:Raycast(V3(at.X, 60, at.Z), V3(0, -120, 0), land)
				local cf = CF(at.X, g and g.Position.Y or 0, at.Z) * CFrame.Angles(0, math.rad(e[4]), 0)
				local bad = room(cf, kind[2], kind[3], low_ and 2 or 1)
				if not bad then
					if low_ then
						layRow(kind, cf)
						table.insert(low, cf.Position)
					else
						lay(kind, cf)
						table.insert(tall, cf.Position)
					end
					say2(kind, cf)
					done = true
					break
				end
				why_ = why_ or bad
			end
			if not done then
				table.insert(out_, ("%d %s %d %d (%s)"):format(i, e[1], e[2], e[3], why_))
			end
		end
		table.insert(lines, #out_ .. " of the list had no room: " .. table.concat(out_, "; "))
	end
	local searching = LISTS[id] == nil or o.search
	-- the large things, the barest place first
	local most, rows = o.tall or MOST[id] and MOST[id][1] or 34, o.low or MOST[id] and MOST[id][2] or 24
	local tried, turn_, last, used = {}, 1, 0, {}
	for _ = 1, 900 do
		if #tall >= most or not searching then
			break
		end
		rest()
		local best, much, axis = nil, 0, 0
		for _, s in spots do
			if not tried[s.i] and apart(tall, s.at, APART[id] or 38) then
				if not s.gain or s.old then
					s.gain, s.axis = gain(s.at)
					s.old = false
				end
				if s.gain > much then
					best, much, axis = s, s.gain, s.axis
				end
			end
		end
		if not best or much < (o.least or 5) then
			if turn_ == 3 then
				break
			end
			turn_ += 1 -- what we counted on and what is really hidden now are two things: look again, twice
			local n = #tall
			measure()
			for _, s in spots do
				s.old = true
			end
			table.clear(tried)
			if o.why and n ~= last then
				table.clear(o.why)
			end
			if n == last then
				break
			end
			last = n
			continue
		end
		tried[best.i] = true
		local done, was = false, table.clone(why)
		for n = 1, #TALL[id] + #SMALL[id] do
			local kind = n <= #TALL[id] and TALL[id][(#tall + n - 1) % #TALL[id] + 1] or SMALL[id][(#tall + n) % #SMALL[id] + 1]
			if kind.max and (used[kind[1]] or 0) >= kind.max then
				continue
			end
			for _, turn in { 0, 25, -25, 50, -50, 90 } do
				local wide = kind[2] >= kind[3]
				-- they run along axis (x to z): the long side lies across it
				local yaw = -axis + math.pi / 2 + math.rad(turn) + (wide and 0 or math.pi / 2)
				for _, off in { V3(), V3(5, 0, 0), V3(-5, 0, 0), V3(0, 0, 5), V3(0, 0, -5), V3(6, 0, 6), V3(-6, 0, 6), V3(6, 0, -6), V3(-6, 0, -6) } do
					local cf = fits(best.at + off, yaw, kind[2], kind[3], 1, kind.soft and 4 or 3)
					if cf then
						lay(kind, cf)
						used[kind[1]] = (used[kind[1]] or 0) + 1
						local at = cf.Position
						table.insert(tall, at)
						say2(kind, cf)
						helps(at)
						for _, n2 in around(at, goal * 2) do
							n2[1].old = true
						end
						-- a row in front of it: over it, and behind the large thing
						if #low < rows then
							local reach = kind[3] / 2 + 13
							for _, w in { { axis, reach }, { axis + math.pi, reach }, { axis + 0.7, reach + 6 }, { axis - 0.7, reach + 6 }, { axis + math.pi + 0.7, reach + 6 }, { axis + math.pi - 0.7, reach + 6 } } do
								local q = at + V3(math.cos(w[1]), 0, math.sin(w[1])) * w[2]
								if apart(low, q, ROWS) and tryRow(q, -w[1] + math.pi / 2) then
									break
								end
							end
						end
						done = true
						break
					end
				end
				if done then
					break
				end
			end
			if done then
				break
			end
		end
		if not done and o.why then -- why nothing came to stand there
			local p, list = best.at - centre, {}
			for r, n in why do
				if n > (was[r] or 0) then
					table.insert(list, r .. " " .. n - (was[r] or 0))
				end
			end
			table.insert(o.why, ("%.0f %.0f (%.0f): %s"):format(p.X, p.Z, much, table.concat(list, ", ")))
		end
	end
	-- rows of their own, where the next large thing is far away and nothing to climb is near
	local order = table.clone(spots)
	for i = #order, 2, -1 do
		local j = b.rng:NextInteger(1, i)
		order[i], order[j] = order[j], order[i]
	end
	local climb = {} -- what one can climb already
	for _, d in map.Scenery:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d.Parent ~= folder then
			local h = half(d.CFrame, d.Size)
			if math.max(h.X, h.Z) > 3 and h.Y > 0.7 and h.Y < 3.2 then
				local g = workspace:Raycast(d.Position + V3(0, 2, 0), V3(0, -12, 0), land)
				local top = g and d.Position.Y + h.Y - g.Position.Y
				if top and top > 1.8 and top < 5.7 then
					table.insert(climb, d.Position)
				end
			end
		end
	end
	local had = #climb
	for _, s in order do
		if #low >= rows or not searching then
			break
		end
		rest()
		if apart(low, s.at, 52) and apart(climb, s.at, 34) and apart(tall, s.at, 22) then
			tryRow(s.at, b.rng:NextNumber() * math.pi)
		end
	end

	for _, d in folder:GetDescendants() do
		if d:IsA("MeshPart") then
			d.Color = paint[d.Name .. d.MaterialVariant] or d.Color
		end
	end
	local after = measure()
	table.insert(lines, say("after", after))
	local parts = 0
	for _, d in folder:GetDescendants() do
		parts += d:IsA("BasePart") and 1 or 0
	end
	local reasons = {}
	for r, n in why do
		table.insert(reasons, r .. " " .. n)
	end
	local gone = {}
	for name in f.missing do
		table.insert(gone, name)
	end
	table.insert(lines, ("%d large things, %d rows (%d things to climb stood there before), %d parts. Missing models: %s"):format(#tall, #low, had, parts, #gone > 0 and table.concat(gone, ", ") or "none"))
	table.insert(lines, "Not used: " .. table.concat(reasons, ", "))
	table.insert(lines, table.concat(placed, "; "))
	if o.list then
		table.insert(lines, table.concat(made, ", "))
	end
	return table.concat(lines, "\n")
end
