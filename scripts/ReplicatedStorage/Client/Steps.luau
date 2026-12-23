-- Footsteps for everyone in the round. The ground under each foot decides the
-- sound, so you can hear someone leave the grass for a wooden floor.
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local M = Enum.Material

local Steps = {}
local Ground = {
	[M.Grass] = "StepGrass", [M.LeafyGrass] = "StepGrass", [M.Fabric] = "StepDirt", [M.Snow] = "StepSnow", [M.Glacier] = "StepSnow", [M.Ice] = "StepSnow",
	[M.Ground] = "StepDirt", [M.Mud] = "StepDirt", [M.Sand] = "StepDirt", [M.Sandstone] = "StepDirt", [M.Wood] = "StepWood", [M.WoodPlanks] = "StepWood",
}
local walkers = {}
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude

local function land(char, root, hum, w, speed, mine, distance)
	down.FilterDescendantsInstances = View.actors()
	local under = workspace:Raycast(root.Position, Vector3.new(0, -(hum.HipHeight + root.Size.Y / 2 + 1.6), 0), down)
	if not under and hum.RigType == Enum.HumanoidRigType.R15 then
		return
	end
	local name = under and Ground[under.Material] or "StepWood"
	-- Stone and metal are the same boots on something harder.
	local pitch = (under and not Ground[under.Material]) and 1.3 or 1
	w.left = not w.left
	pitch *= (w.left and 0.97 or 1.03) * math.random(94, 106) / 100
	if char:GetAttribute("Role") == "Cryptid" then
		local id = char:GetAttribute("CryptidId")
		local big = id == "Bigfoot" or id == "Yeti"
		local loud = mine and 0.2 or 0.75
		if big then
			Sounds.at("StepHeavy", root, loud, 130, (id == "Yeti" and 0.8 or 0.9) * pitch)
			if not mine then
				Eyes.shake = math.max(Eyes.shake, 0.16 * math.clamp(1 - distance / 48, 0, 1))
			end
		elseif id == "Chupacabra" then
			Sounds.at("StepClaw", root, loud * 0.8, 85, 1.15 * pitch)
		end
		Sounds.at(name, root, loud * (big and 0.6 or 0.9), 95, (big and 0.72 or 0.86) * pitch)
	else
		local run = char:GetAttribute("Sprinting")
		if mine then
			Sounds.play(name, run and 0.3 or 0.16, pitch)
		else
			Sounds.at(name, root, run and 0.7 or 0.35, run and 90 or 42, pitch)
		end
		if name == "StepWood" and math.random() < 0.07 then
			Sounds.at("FloorCreak", root, 0.6, 40)
		end
	end
end

function Steps.step(dt)
	if View.phase() == "Cutscene" or View.phase() == "Roll" then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local list = View.actors()
	local me = View.char()
	if me and me.PrimaryPart and not table.find(list, me) then
		table.insert(list, me) -- in the lobby
	end
	local seen = {}
	for _, char in list do
		local root, hum = char.PrimaryPart, char:FindFirstChildOfClass("Humanoid")
		local distance = root and (root.Position - eye).Magnitude or math.huge
		if not (hum and distance < 135) or char:GetAttribute("Alive") == false then
			continue
		end
		local w = walkers[char] or { gone = 0, left = false }
		walkers[char], seen[char] = w, true
		if char:GetAttribute("Gliding") then
			w.flap = (w.flap or 0) - dt
			if w.flap <= 0 then
				w.flap = 0.52
				Sounds.at("Flap", root, 1, 130, math.random(62, 74) / 100)
			end
			continue
		end
		local v = root.AssemblyLinearVelocity
		local speed = Vector3.new(v.X, 0, v.Z).Magnitude
		if speed < 1.5 then
			w.gone = 1.4 -- the first step comes soon after setting off
			continue
		end
		w.gone += speed * dt
		local stride = (2.6 + speed * 0.19) * (char:GetScale() ^ 0.6)
		if w.gone >= stride then
			w.gone = 0
			land(char, root, hum, w, speed, char == me, distance)
		end
	end
	for char in walkers do
		if not seen[char] then
			walkers[char] = nil
		end
	end
end

return Steps
