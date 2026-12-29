--!nocheck
--[[ Everything a finished map is scanned for before a version is called ready (method/scan.md). In Edit, only in a test copy, never in the shared place:

       _G.Z = require(game.ServerStorage.DevTools.ZScan:Clone())
       task.spawn(_G.Z.map, workspace.Maps.Krampus)                  one map, 2 to 6 minutes. { only = { enter = true } }: one kind of check
       return _G.Z.out.Krampus or _G.Z.at                            the answer, or how far it is
       task.spawn(_G.Z.lobby)

     It runs DevTools/PlayAudit (loose pieces, air under things, models open from behind, solid against drawn, hiding places, cover, things that do nothing) and
     DevTools/Blocked (furniture before doors, windows, closets). Flicker and things inside each other: MapQA.MapAudit from Brady's vault, as before.
     In a round, on the server:  require(game.ServerStorage.DevTools.ZScan:Clone()).prompts()       what can be used through a wall
                                 ....live()          what the mission itself has put up: loose or in the air
     In a film, on the client:   PlayAudit.film(bodies)                                             feet, and who stands inside what
     A finding that is right as it is gets a line in FINE, with the reason. Not one without a reason. ]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Tools = ServerStorage.DevTools
local V3, UP = Vector3.new, Vector3.yAxis

local Z = { out = {}, raw = {}, at = "" }

-- kind of check = names that are right as they are
local FINE = {
	part = {},
	air = { "Lantern", "Lamp", "Bell", "Chime", "Banner", "Flag", "Sign", "Window", "Shutter", "Roof", "Bridge", "Jetty", "Dock" },
	open = {},
	enter = { "Tent", "Cave", "Hollow", "Gate", "Arch", "Portal", "Porch", "Stall", "Roof", "Jetty", "Bridge", "Truck", "Bus" }, -- one goes in there
	low = {},
	-- a hand pushes these aside, or a script moves them
	through = { "Sapling", "Young", "Brush", "Thicket", "Laurel", "Alder", "^Door", "Lid", "Fern", "Drift", "Reeds", "Scrub", "^Bora", "Maize", "CornRow", "Stalk", "Garland", "Laundry", "Net$", "Curtain", "Swing$", "Heron", "^Far" },
	dead = {},
}
local COVER = { "^Boulder", "^RockSnow", "^SawLog", "^LogSnow", "^BirchLog", "^NurseLog", "^Stump", "^Fence", "^FieldWall", "^StoneWall", "^YardWall", "^WoodPile", "^WoodStack", "^SplitPile", "^LogStack", "^LogHeap", "^Lumber",
	"^Crate", "^Hay$", "^Trough", "^Mani", "^IceLow", "^IceRow", "^IceBlock", "^TieStack", "^BoardHeap", "^Supplies", "^Drum", "^Sledge", "^Grave", "^Headstone", "^Tomb", "^Uprooted", "^SnowFence", "^WireFence", "^PlazaBench", "^LongTable", "^Mound" }
local STAND = { Closet = true, Latrine = true, Jar = true }
local FORTH = { Hay = -0.4, Snow = 0.6, Roots = -0.9, Confessional = -0.6 } -- as in Game/Hides

local function hides(props)
	local out = {}
	for _, d in props and props:GetChildren() or {} do
		local inside = d:IsA("BasePart") and string.find(d.Name, "^Hide%d") and d:GetAttribute("In")
		if typeof(inside) == "CFrame" then
			local kind = d:GetAttribute("Kind") or "Closet"
			local look = (inside.LookVector * V3(1, 0, 1)).Unit
			local at = CFrame.lookAlong(inside.Position + look * (FORTH[kind] or 0), look)
			local body = {}
			if d.Size.Y < 3.4 then -- flat on the ground
				for z = -2.2, 2.2, 1.1 do
					for x = -0.7, 0.7, 0.7 do
						table.insert(body, at * V3(x, 0.8, z))
					end
				end
			else
				for y = 0, 4 do
					for x = -0.7, 0.7, 0.7 do
						table.insert(body, at * V3(x, 0.4 + y * (STAND[kind] and 1.05 or 0.72), 0))
					end
				end
			end
			table.insert(out, { at = d, name = kind, body = body })
		end
	end
	return out
end

local function settings(map, o)
	local scenery, props, points = map:FindFirstChild("Scenery"), map:FindFirstChild("Props"), map:FindFirstChild("Points")
	local used, does = {}, {}
	for _, kit in { ReplicatedStorage:FindFirstChild("WorkKit") or map, ReplicatedStorage:FindFirstChild("Lamps") or map, props or map } do
		for _, d in kit ~= map and kit:GetDescendants() or {} do
			if d:IsA("MeshPart") then
				table.insert(used, d)
			end
		end
	end
	for _, place in { props, points } do
		for _, d in place:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(does, d.Position)
			end
		end
	end
	local climb = o.climb
	local module = ReplicatedStorage.Shared:FindFirstChild("Climb")
	if not climb and module then
		local find = require(ReplicatedStorage.Shared:Clone().Climb).find -- with its neighbours: it asks for Config beside it
		local hum = { HipHeight = 2 }
		climb = function(at, look)
			return find({ Position = at + UP * 3, Size = V3(2, 2, 1), AssemblyLinearVelocity = Vector3.zero }, hum, look, {})
		end
	end
	return {
		roots = { scenery, props },
		unitOf = function(p, root)
			local n = p:GetAttribute("Unit")
			if n then
				local top = p
				while top.Parent ~= root and top.Parent do
					top = top.Parent
				end
				return top.Name .. " " .. n
			end
			local top = p
			while root == props and top.Parent and top.Parent ~= root do -- everything of one task or hiding place is one thing
				top = top.Parent
			end
			return top
		end,
		skip = FINE, cover = COVER, hides = hides(props), shows = 0.2,
		person = { size = V3(1.5, 3.4, 0.2), low = 1.4, group = o.groups and "Person" or nil },
		monster = { size = V3(2.2, 4.6, 0.2), low = 1.8, group = o.groups and "Monster" or nil },
		climb = climb, high = 5.7, deep = 7.5, step = 1.7,
		used = used, does = does, only = o.only,
	}
end

function Z.map(map, o)
	o = o or {}
	local t = os.clock()
	Z.at = map.Name .. ": PlayAudit"
	local crags = ServerScriptService.Game:FindFirstChild("Crags")
	if crags and not o.bare then -- what a round adds: steep sides of rocks, shut closets
		require(crags:Clone()).raise(map)
		o.groups = true
	end
	local ok, text = xpcall(function()
		local P = require(Tools.PlayAudit:Clone())
		local r = P.run(settings(map, o))
		Z.raw[map.Name] = r
		local unread = {}
		for name, n in P.unread do
			table.insert(unread, name .. " " .. n)
		end
		local said = P.summary(r, o.most, map.WorldPivot.Position) .. (#unread > 0 and "\nMeshes it could not read: " .. table.concat(unread, ", ") or "")
		if not o.only then
			Z.at = map.Name .. ": Blocked"
			said ..= "\nBlocked:\n" .. require(Tools.Blocked:Clone())(map)
		end
		return said
	end, debug.traceback)
	local folder = map:FindFirstChild("Crags")
	if folder then
		folder:Destroy()
	end
	Z.out[map.Name] = string.format("%s, %.0f s\n%s", map.Name, os.clock() - t, text)
	Z.at = map.Name .. ": done"
	return ok and text or error(text)
end

function Z.lobby(o)
	o = o or {}
	local lobby = workspace:FindFirstChild("Lobby") or workspace:FindFirstChild("Hall")
	Z.at = "Lobby"
	local P = require(Tools.PlayAudit:Clone())
	local ok, r = xpcall(P.run, debug.traceback, {
		roots = { lobby }, skip = FINE, only = o.only or { part = true, air = true, open = true, enter = true, through = true },
		unitOf = function(p)
			local n = p:GetAttribute("Unit")
			return n and p.Parent:GetFullName() .. n or nil
		end,
		person = { size = V3(1.5, 3.4, 0.2), low = 1.4 },
	})
	Z.raw.Lobby = ok and r or nil
	Z.out.Lobby = ok and P.summary(r, o.most) or r
	Z.at = "Lobby: done"
end

function Z.prompts()
	local P = require(Tools.PlayAudit:Clone())
	local bodies = {}
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") then
			table.insert(bodies, m)
		end
	end
	local sight = ReplicatedStorage.Shared:FindFirstChild("Sight")
	local clear = sight and require(sight:Clone()).clear
	local out = P.prompts(workspace, clear and function(prompt, from) -- the game's own rule, asked as the server asks
		return clear({ Position = from, CFrame = CFrame.lookAt(from, prompt.Parent:IsA("Attachment") and prompt.Parent.WorldPosition or prompt.Parent:GetPivot().Position) }, prompt, true)
	end, bodies)
	return P.summary(out)
end

-- In a round, whatever isn't the map: what a mission or an ending puts up. Two flashlights once hung in the air at the end of the Skinwalker's night
function Z.live()
	local roots = {}
	for _, d in workspace:GetChildren() do
		if (d:IsA("Model") or d:IsA("Folder")) and d.Name ~= "Maps" and d.Name ~= "ActiveMap" and not d:GetAttribute("Role") and not d:FindFirstChildOfClass("Humanoid") then
			table.insert(roots, d)
		end
	end
	local P = require(Tools.PlayAudit:Clone())
	return P.summary(P.run({ roots = roots, skip = FINE, only = { part = true, air = true } }))
end

return Z
