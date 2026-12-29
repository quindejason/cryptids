--[[ The monster doesn't see somebody in a hiding place until it knows of them (Brady, 29 Dec 2026: "hiding spots should not show the players avatar until their breathing
     gives them off or they stay in there for too long"). When it knows is decided by the server (Game/Hides, attribute Shown on the body). Here, on the screen of whoever
     plays the monster or watches through it, the body is simply not drawn until then, and fades in when it is time. Everybody else sees the hider as before.
       Unseen.monster()   do I look with the monster's eyes?        Unseen.holds(char)   is this body not drawn right now? ]]
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Gait = require(script.Parent.Gait)

local Unseen = {}
local COMES, GOES = 4.5, 9 -- how quickly the body appears once it knows, and is gone again when it has lost them
local bodies = {} -- char -> { k, list, at }

function Unseen.monster()
	local who = Eyes.watching or View.char()
	return who ~= nil and who:GetAttribute("Role") == "Cryptid"
end
function Unseen.holds(char)
	return bodies[char] ~= nil
end
Gait.unseen = Unseen.holds -- it hides the limbs of somebody in a chest the same way: only one of the two at a time

local function drawn(char) -- all that can be seen of somebody: { thing, what it was }
	local list = {}
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
			table.insert(list, d)
		end
	end
	return list
end

function Unseen.step(dt)
	local monster = Unseen.monster() and View.hunting()
	for _, char in monster and View.actors("Survivor") or {} do
		if not bodies[char] and char:GetAttribute("Hiding") and not char:GetAttribute("Shown") then
			bodies[char] = { k = 1, at = 0 } -- it didn't see them go in, so nothing has to fade
		end
	end
	for char, b in bodies do
		local on = monster and char.Parent ~= nil and char:GetAttribute("Hiding") ~= nil and not char:GetAttribute("Shown") and not char:GetAttribute("BeingKilled")
		b.k = on and math.min(1, b.k + dt * GOES) or math.max(0, b.k - dt * (char:GetAttribute("Hiding") and COMES or 30))
		if not b.list or os.clock() > b.at then -- hats and tools come later
			b.list, b.at = drawn(char), os.clock() + 0.4
		end
		for _, d in b.list do
			d.LocalTransparencyModifier = b.k
		end
		if b.k == 0 then
			bodies[char] = nil
		end
	end
end

return Unseen
