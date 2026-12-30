--[[ Which round is on this screen: the server's, or a hunt of one's own while one waits (Game/Hunt, Game/World, plan/BOT-HUNT.md).
       View.apart    true while in a hunt       Worlds.step(dt)   every frame, before anything that reads the state
     View.State follows the state of that world, so no other module has to know. Bodies carry the attribute World (none = the round's). Those of another world lose their Role on this screen
     only, and with it everything that is drawn, marked, or heard of them. The map of one's own world is called ActiveMap here, the other one OtherMap. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local HuntUi = require(script.Parent.HuntUi)

local Worlds = {}
local mine -- the name of the hunt, or nil
local looked = 0

local function sort()
	for _, m in workspace:GetChildren() do
		if m:IsA("Model") then
			local role, was = m:GetAttribute("Role"), m:GetAttribute("OtherRole")
			local here = m:GetAttribute("World") == mine
			if role and not here then
				m:SetAttribute("OtherRole", role)
				m:SetAttribute("Role", nil)
			elseif was and here then
				m:SetAttribute("Role", was)
				m:SetAttribute("OtherRole", nil)
			elseif was and role == nil and not here and m == View.char() then -- never one's own
				m:SetAttribute("Role", was)
			end
		end
	end
end
workspace.ChildAdded:Connect(function(m)
	if m:IsA("Model") and m:GetAttribute("Role") then
		sort()
	end
end)

local function maps()
	local round = workspace:FindFirstChild("ActiveMap")
	if mine then
		if round and not round:GetAttribute("Hunt") then
			round.Name = "OtherMap"
			round = nil
		end
		if not round then
			local near, far = nil, 400
			for _, m in workspace:GetChildren() do
				if m.Name == "HuntMap" then -- several hunts: the one round one's own body
					local at, body = m:GetAttribute("At"), View.char() and View.char().PrimaryPart
					local d = at and body and (at - body.Position).Magnitude
					if d and d < far then
						near, far = m, d
					end
				end
			end
			if near then
				near:SetAttribute("Hunt", true)
				near.Name = "ActiveMap"
				View.newMap(near)
			end
		end
	else
		if round and round:GetAttribute("Hunt") then
			round.Name = "HuntMap"
			round:SetAttribute("Hunt", nil)
			round = nil
		end
		local other = not round and workspace:FindFirstChild("OtherMap")
		if other then
			other.Name = "ActiveMap"
			View.newMap(other)
		end
	end
end

local function turn()
	local name = View.player:GetAttribute("Hunting")
	local folder = name and ReplicatedStorage:FindFirstChild("Hunts") and ReplicatedStorage.Hunts:FindFirstChild(name)
	if name and not folder then
		return -- a moment later
	end
	if name ~= mine then
		mine = name
		View.apart = name ~= nil
		if not name then
			View.hall = true
		end
		sort()
		maps()
		View.follow(folder or View.Round)
	end
end

function Worlds.step(dt)
	turn()
	if os.clock() - looked > 0.25 then
		looked = os.clock()
		sort()
		maps()
	end
	HuntUi.step(dt)
end

return Worlds
