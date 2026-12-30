--[[ Shows what counts as large on a map (Shared/Large), and tries it.
     In Edit or on the server:  local L = require(game.ServerStorage.DevTools.LargeCheck:Clone())
       L.show("Bigfoot")    on workspace.Maps' copy, or on the map of the round: a see-through block for each box, red = a room, blue = solid, and how many of each line of the list
                            there are. A line with 0 fits nothing on the map: wrong name
       L.hide()
       L.noise(at, studs)   only in a round: how many of 72 places in a ring around a spot at that distance have 0, 1 and 2 large things in between, and what one look costs ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local copy = ReplicatedStorage.Shared.Large:Clone() -- the list as it stands now, also after a change in Edit
copy.Name, copy.Parent = "LargeCopy", ReplicatedStorage.Shared
local Large = require(copy)
copy:Destroy()
local L = {}

local function shell()
	local f = workspace:FindFirstChild("LargeShown") or Instance.new("Folder")
	f.Name, f.Parent = "LargeShown", workspace
	return f
end

function L.hide()
	shell():Destroy()
end

function L.show(id)
	L.hide()
	local active = workspace:FindFirstChild("ActiveMap")
	local own = not active
	if own then -- in Edit: a copy for the count, away again at once
		active = (game.ServerStorage:FindFirstChild("Maps") and game.ServerStorage.Maps:FindFirstChild(id) or workspace.Maps[id]):Clone()
		active.Name, active.Parent = "ActiveMap", workspace
		Large.mark(active, id)
	end
	local many, into = {}, shell()
	for _, b in Large.boxes() do
		many[b.line] = (many[b.line] or 0) + 1
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Material = true, false, false, false, 0.5, Enum.Material.Neon
		p.Color = b.room and Color3.fromRGB(230, 70, 50) or Color3.fromRGB(60, 120, 230)
		p.CFrame, p.Size, p.Parent = b.cf, b.half * 2, into
	end
	local out = {}
	for i, line in ipairs(Large.List[id]) do
		table.insert(out, line[1] .. " " .. (many[i] or 0))
	end
	local text = #active:GetAttribute("Large")
	if own then
		active:Destroy()
	end
	return id .. ": " .. table.concat(out, ", ") .. ", hills " .. tostring(Large.List[id].Hills)
		.. ", the text is " .. text .. " letters"
end

function L.noise(at, studs)
	local n, from = { [0] = 0, 0, 0 }, os.clock()
	for i = 1, 72 do
		local a = i * math.pi / 36
		n[math.min(2, Large.between(at, at + Vector3.new(math.cos(a), 0, math.sin(a)) * studs))] += 1
	end
	return string.format("none %d, one %d, two or more %d | %.3f ms each", n[0], n[1], n[2], (os.clock() - from) / 72 * 1000)
end

return L
