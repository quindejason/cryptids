--[[ Where the closing films are shot (Client/Closings), so that the world is there when they begin. The bodies of a map are always loaded, its ground is not:
     it comes in around each player, and whoever died at the other end of the map saw the film's place without any ground.
       Stages.near(id, how)    brings in the ground there, as soon as that ending is possible (Game/Last: only one is left)
       Stages.go(id, how)      from now on the world is loaded around it. Round gives it back when the lobby comes
     A place is a point in map coordinates or the names of props, the first that is there. ]]
local Players = game:GetService("Players")
local V3 = Vector3.new
local PLACES = {
	Wendigo = { Train = V3(-90, 8, 6), Cart = V3(234, 5, 3), Lost = V3(40, 8, 12) },
	Yeti = { East = { "Tunnel1" }, West = { "Tunnel2" }, Lost = { "Tunnel1" } },
	ElSilbon = { Out = V3(14, 3, -136), Lost = { "Doorstep4" } },
	Double = { Road1 = { "Gate1" }, Road2 = { "Gate2" }, Road3 = { "Gate3" }, Out = { "Truck1", "Truck2", "Truck3" }, Lost = { "Truck1", "Truck2", "Truck3" } },
	Krampus = { Church = V3(-24, 15, -57), Mine = V3(-24, 15, -57), Out = V3(-24, 15, -57), Lost = { "Boots2" } },
	Bigfoot = { Truck = { "CrewTruck" }, Bridge = V3(-326, 11, 258), Lost = { "CrewTruck" } },
}

local Stages = {}

function Stages.place(id, how)
	local map, list = workspace:FindFirstChild("ActiveMap"), PLACES[id]
	local at = list and (list[how] or list.Out or list.Train or list.East or list.Truck)
	if not map or not at then
		return nil
	elseif typeof(at) == "Vector3" then
		return map:GetPivot().Position + at
	end
	for _, name in at do
		local p = map:FindFirstChild("Props") and map.Props:FindFirstChild(name)
		if p then
			return p:GetPivot().Position
		end
	end
	return nil
end

function Stages.near(id, how)
	local at = Stages.place(id, how)
	for _, p in at and Players:GetPlayers() or {} do
		task.spawn(pcall, p.RequestStreamAroundAsync, p, at, 8)
	end
end

function Stages.go(id, how)
	local at = Stages.place(id, how)
	if not at then
		return
	end
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency, part.Size, part.Position = "ClosingPlace", true, false, false, false, 1, Vector3.one, at
	part.Parent = workspace.ActiveMap -- it goes with the map
	for _, p in Players:GetPlayers() do
		if p.Character and p.Character:GetAttribute("Role") then -- whoever walks about in the hall stays there
			p.ReplicationFocus = part
		end
	end
	Stages.near(id, how)
end

return Stages
