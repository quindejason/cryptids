--[[ No prompt through a wall or a shut door (Brady, 29 Dec 2026). Roblox' own switch for it (RequiresLineOfSight) asks from the camera and takes the solid box of a chest
     for a wall in front of the chest. So this asks Shared/Sight, a few times a second, for whatever is near. What is out of sight has no reach on this screen: then it
     doesn't stand in the way of another prompt either. The server asks the same question again when it is pressed (Game/Kit). ]]
local View = require(script.Parent.View)
local Sight = require(game:GetService("ReplicatedStorage").Shared.Sight)

local Prompts = {}
local all = {} -- prompt -> how far it reaches
Prompts.all = all
Prompts.only = nil -- for a moment nothing but this one reaches anywhere: a finger lies on it (Client/Taps)
local EVERY, AHEAD = 0.1, 6 -- AHEAD: studs before it could show, so that it never flashes up first
local askAt = 0

local function add(d)
	if d:IsA("ProximityPrompt") and d:GetAttribute("ForRole") ~= "Cryptid" then -- the monster's: Game/Hides decides
		all[d] = d.MaxActivationDistance
		d:GetPropertyChangedSignal("MaxActivationDistance"):Connect(function()
			if d.MaxActivationDistance > 0 then
				all[d] = d.MaxActivationDistance
			end
		end)
	end
end
workspace.DescendantAdded:Connect(add)
workspace.DescendantRemoving:Connect(function(d)
	all[d] = nil
end)
for _, d in workspace:GetDescendants() do
	add(d)
end

function Prompts.alone(prompt)
	Prompts.only = prompt
	askAt = 0
end

function Prompts.step()
	if os.clock() < askAt then
		return
	end
	askAt = os.clock() + EVERY
	local char = View.char()
	local root = char and char.PrimaryPart
	if not root or not View.round() then -- in the hall as it was
		return
	end
	for d, far in all do
		local at = d.Parent
		local spot = at and (at:IsA("Attachment") and at.WorldPosition or at:IsA("BasePart") and at.Position)
		if spot and d.Enabled and (spot - root.Position).Magnitude < far + AHEAD then
			local reach = (not Prompts.only or Prompts.only == d) and Sight.clear(root, d) and far or 0
			if d.MaxActivationDistance ~= reach then
				d.MaxActivationDistance = reach
			end
		end
	end
end

return Prompts
