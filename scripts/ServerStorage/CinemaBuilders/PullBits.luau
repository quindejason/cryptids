--[[ The broken pieces of everything that can be pulled down, from ServerStorage.ForgeKit.PullKit2 (art/source/helpers/pullbits.py, asset 123329354221030) to where every
     player's computer finds them: ReplicatedStorage.PullBits.<Kind>.<n>, for Client/Topples. In Edit, after Forge.sort(model, "PullKit2"):   return require(this:Clone())()
     In the kit a piece is measured from the hinge of the whole (its lower front edge), here from its lower middle, because the client has only the middle of what lies there. ]]
local V3 = Vector3.new
local WHOLE = { -- wide, high, deep in Blender
	Shelf = V3(2.717, 8.3, 2.2), Cart = V3(2.717, 8.4, 2.1), Boards = V3(2.717, 8.6, 2.05), Crates = V3(2.717, 8.2, 2.3), Sledge = V3(2.717, 8.4, 2.2),
	Logs = V3(2.717, 8.6, 2.5), Hay = V3(2.717, 8.6, 2.4), Tree = V3(2.6, 16.6, 2.4),
}

return function()
	local kit = game:GetService("ServerStorage").ForgeKit.PullKit2
	local home = game:GetService("ReplicatedStorage")
	local old = home:FindFirstChild("PullBits")
	if old then
		old:Destroy()
	end
	local all = Instance.new("Folder")
	all.Name = "PullBits"
	local said = {}
	for kind, size in WHOLE do
		local shelf = Instance.new("Folder")
		shelf.Name = kind
		shelf:SetAttribute("Size", size)
		local n = 0
		while kit:FindFirstChild(kind .. "Bit" .. n + 1) do
			n += 1
			local bit = Instance.new("Folder")
			bit.Name = tostring(n)
			for _, p in kit[kind .. "Bit" .. n]:GetChildren() do
				local c = p:Clone()
				c:SetAttribute("At", CFrame.new(0, 0, -size.Z / 2) * p:GetAttribute("At"))
				if kind == "Tree" and p.Name:find("Bark") then
					c:SetAttribute("Bark", true)
				end
				c.Parent = bit
			end
			bit.Parent = shelf
		end
		shelf.Parent = all
		table.insert(said, kind .. " " .. n)
	end
	all.Parent = home
	return "Pieces: " .. table.concat(said, ", ")
end
