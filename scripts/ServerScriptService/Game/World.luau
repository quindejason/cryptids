--[[ Which round is this? The modules of a round (Actors, Combat, Kit, Hides ..) know exactly one. For a hunt while somebody waits (Game/Hunt, plan/BOT-HUNT.md) there is a second copy of all
     of them, in a folder with the attribute World. Whatever a module says to the screens, or writes down for them, goes through here, and so to the right ones:
       World.State    the round's: ReplicatedStorage.State. A hunt's: a folder of its own in ReplicatedStorage.Hunts, with the same attributes
       World.Effect   like the remote Effect. The round's FireAllClients reaches everybody who isn't in a hunt, a hunt's only its player
       World.heard    a hunt: function(name, ..), told everything that is sent. The ears of its bot (Game/Minds) ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Effect")

local World = { name = script.Parent:GetAttribute("World"), player = nil, heard = nil }
if World.name then
	local all = ReplicatedStorage:FindFirstChild("Hunts") or Instance.new("Folder")
	all.Name, all.Parent = "Hunts", ReplicatedStorage
	local state = Instance.new("Configuration")
	state.Name, state.Parent = World.name, all
	World.State = state
else
	World.State = ReplicatedStorage:WaitForChild("State")
end

World.Effect = {}
function World.Effect.FireClient(_, player, ...)
	if not World.name or player == World.player then
		remote:FireClient(player, ...)
	end
end
function World.Effect.FireAllClients(_, ...)
	if World.name then
		if World.player and World.player.Parent then
			remote:FireClient(World.player, ...)
		end
		if World.heard then
			World.heard(...)
		end
		return
	end
	local apart = false
	for _, p in Players:GetPlayers() do
		apart = apart or p:GetAttribute("Hunting") ~= nil
	end
	if not apart then
		remote:FireAllClients(...)
		return
	end
	for _, p in Players:GetPlayers() do
		if not p:GetAttribute("Hunting") then
			remote:FireClient(p, ...)
		end
	end
end

return World
