-- Footsteps for everyone in the round. The ground under each foot decides the sound, so
-- you can hear someone leave the grass for a wooden floor. A cryptid's steps come from
-- Motion, on the very frame a foot or claw touches down.
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local M = Enum.Material

local Steps = {}
local Ground = {
	[M.Grass] = "StepGrass", [M.LeafyGrass] = "StepGrass", [M.Fabric] = "StepDirt", [M.Snow] = "StepSnow", [M.Glacier] = "StepSnow", [M.Ice] = "StepSnow",
	[M.Ground] = "StepDirt", [M.Mud] = "StepDirt", [M.Sand] = "StepDirt", [M.Sandstone] = "StepDirt", [M.Wood] = "StepWood", [M.WoodPlanks] = "StepWood",
}
-- The weight behind each cryptid's step: which sound, how loud, how far, how deep, how much it shakes the ground.
local Weight = {
	Chupacabra = { "StepClaw", 0.42, 80, 1.15, 0 },
	Mothman = { "StepClaw", 0.3, 65, 0.78, 0 },
	Bigfoot = { "StepBare", 0.8, 110, 1, 0.13 }, -- bare feet, sixteen inches long
	Yeti = { "StepDeep", 1, 130, 1, 0.16 },
	ElSilbon = { "StepDirt", 0.28, 40, 0.8, 0, silent = true }, -- nobody hears him walk. His whistle is all they get (Client/Score)
	Wendigo = { "StepSnow", 0.5, 60, 0.72, 0 }, -- light for its size, and slow: it is starving
	LochNess = { "BellySlide", 0.6, 110, 1, 0.1, swim = "Stroke" }, -- wet weight over stones, once with every heave
	Krampus = { "StepHeavy", 0.45, 100, 1.05, 0.08, hoof = "StepHoof", bells = "BellsStep" }, -- clack, thud, clack, thud. His right foot is a hoof
}
local walkers = {}
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude

-- The corridor and the films make their own steps, except for actors marked Heard.
local function quiet(char)
	local phase = View.phase()
	return (phase == "Cutscene" or phase == "Roll") and not (char and char:GetAttribute("Heard"))
end

-- What is under a spot, and how it changes the step. Stone and metal are the same feet on something harder.
local function under(from, depth)
	down.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(from, Vector3.new(0, -depth, 0), down)
	local name = hit and Ground[hit.Material]
	return hit, name or "StepWood", hit and not name and 1.3 or 1
end

local function walked(char, root, hum, w, mine)
	local hit, name, pitch = under(root.Position, hum.HipHeight + root.Size.Y / 2 + 1.6)
	if not hit and hum.RigType == Enum.HumanoidRigType.R15 then
		return
	end
	w.left = not w.left
	pitch *= (w.left and 0.97 or 1.03) * math.random(94, 106) / 100
	local run = char:GetAttribute("Sprinting")
	if char:GetAttribute("Crouch") then -- hardly to be heard
		if mine then
			Sounds.play(name, 0.05, pitch)
		else
			Sounds.at(name, root, 0.1, 14, pitch)
		end
		return
	end
	if mine then
		Sounds.play(name, run and 0.3 or 0.16, pitch)
	else
		Sounds.at(name, root, run and 0.7 or 0.35, run and 90 or 42, pitch)
	end
	if name == "StepWood" and math.random() < 0.07 then
		Sounds.at("FloorCreak", root, 0.6, 40)
	end
end

function Bodies.onStep(char, foot, position, speed)
	local root, weight = char.PrimaryPart, Weight[char:GetAttribute("CryptidId")]
	local distance = (position - workspace.CurrentCamera.CFrame.Position).Magnitude
	if quiet(char) or not weight or distance > weight[3] then
		return
	end
	local mine = char == View.char()
	if weight.silent and not mine then
		return
	end
	local force = math.clamp(0.3 + speed / 24, 0.3, 1) * (foot.hand and 0.6 or 1) * (mine and 0.3 or 1)
	local _, name, pitch = under(position + Vector3.new(0, 0.8, 0), 2.2)
	pitch *= math.random(93, 107) / 100
	Sounds.at(foot.side == 1 and weight.hoof or weight[1], root, weight[2] * force, weight[3], weight[4] * pitch)
	if weight.bells then -- they swing with every step. When he stands still there is nothing to hear
		Sounds.at(weight.bells, root, (0.35 + 0.65 * force) * (mine and 0.5 or 1), 110, math.random(96, 104) / 100)
	end
	Sounds.at(name, root, 0.6 * force, 90, (weight[5] > 0 and 0.72 or 0.86) * pitch)
	if name == "StepWood" and math.random() < 0.2 then
		Sounds.at("FloorCreak", root, 0.8 * force, 60, 0.8)
	end
	if weight[5] > 0 and not mine then
		Eyes.shake = math.max(Eyes.shake, weight[5] * force * math.clamp(1 - distance / 48, 0, 1))
	end
end

function Bodies.onFlap(char)
	if not quiet(char) then
		local weight = Weight[char:GetAttribute("CryptidId")]
		if weight and weight.swim then -- it rows. Under water you hear next to nothing
			local under = char:GetAttribute("Pose") == "Under"
			Sounds.at(weight.swim, char.PrimaryPart, (char == View.char() and 0.35 or 0.7) * (under and 0.25 or 1), under and 30 or 70, math.random(92, 108) / 100)
			return
		end
		Sounds.at("Flap", char.PrimaryPart, char == View.char() and 0.5 or 1, 130, math.random(62, 74) / 100)
	end
end

function Steps.step(dt)
	if quiet() then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local list = View.actors("Survivor")
	local me = View.char()
	if me and me.PrimaryPart and not View.role() then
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
		local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		if speed < 1.5 then
			w.gone = 1.4 -- the first step comes soon after setting off
			continue
		end
		w.gone += speed * dt
		if w.gone >= 2.6 + speed * 0.19 then
			w.gone = 0
			walked(char, root, hum, w, char == me)
		end
	end
	for char in walkers do
		if not seen[char] then
			walkers[char] = nil
		end
	end
end

return Steps
