--[[ The snow the Yeti throws up from below (Client/Burrow), made by art/source/yeti/burrow.py. While editing, before Client/Burrow goes in:

         return require(game.ServerStorage.CinemaBuilders.BurrowKit:Clone())()

     Takes the uploaded model, dresses it in the map's snow and puts it where the old kit was. May run again. Says what is in it: 13 pieces. ]]
local ASSET = 82715617505649
return function()
	local Forge = require(game.ServerStorage.CinemaBuilders.Forge)
	local from = game:GetObjects("rbxassetid://" .. ASSET)[1]
	local kit = Instance.new("Folder")
	kit.Name = "YetiBurrow"
	local names = {}
	for _, p in from:GetDescendants() do
		if p:IsA("MeshPart") then
			p:ClearAllChildren()
			p.Name = p.Name:gsub("_Snow%d*$", "")
			Forge.wear(p, "Snow")
			p.Color = Color3.fromRGB(228, 233, 245) -- an uploaded piece comes in grey, and grey snow looks like concrete. The snow on the roofs is white, that on the ground a little blue
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CFrame = true, false, false, false, CFrame.identity
			p.Parent = kit
			table.insert(names, p.Name)
		end
	end
	from:Destroy()
	table.sort(names)
	assert(#names == 13, "13 pieces expected, these came: " .. table.concat(names, " "))
	local old = game.ReplicatedStorage:FindFirstChild("YetiBurrow")
	if old then
		old:Destroy()
	end
	kit.Parent = game.ReplicatedStorage
	return #names .. " pieces: " .. table.concat(names, " ")
end
