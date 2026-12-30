-- Footsteps for everyone in the round. The ground under each foot decides the sound, so
-- you can hear someone leave the grass for a wooden floor. Everybody's steps come on the very
-- frame a foot or claw touches down: a cryptid's from Motion, a survivor's from Gait.
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Gait = require(script.Parent.Gait)
local Eyes = require(script.Parent.Eyes)
local Cues = require(script.Parent.Cues)
local Noises = require(script.Parent.Noises)
local Sounds = require(script.Parent.Sounds)
local M = Enum.Material
local Noise = View.Config.Noise

local Steps = {}
local heard = setmetatable({}, { __mode = "k" }) -- when somebody's foot last came down here, walking or running, told or not
-- Every ground has three sounds for people: Step (walking), Run and Creep (crouching). Anything not listed is a floor.
local Ground = {}
for name, list in {
	Mud = { M.Mud }, Grass = { M.Grass, M.LeafyGrass }, Dirt = { M.Ground, M.Sand, M.Sandstone }, Snow = { M.Snow, M.Glacier }, Ice = { M.Ice }, Wood = { M.Wood, M.WoodPlanks }, Water = { M.Water },
	Stone = { M.Slate, M.Rock, M.Basalt, M.Limestone, M.Granite, M.Cobblestone, M.Concrete, M.Brick, M.Pavement, M.Asphalt, M.Salt, M.CrackedLava, M.Pebble },
	Metal = { M.Metal, M.CorrodedMetal, M.DiamondPlate, M.Foil },
} do
	for _, m in list do
		Ground[m] = name
	end
end
-- The weight behind each cryptid's step: which sound, how loud beside you, how far, how loud there (levels as in method/sound-levels.md), how deep, how much it shakes the ground.
-- Goal (Brady, 30 Dec 2026: "monsters like Bigfoot I had a hard time hearing come up on me"): clearly heard 60 studs away, that is 3.5 to 4 seconds before he is there.
-- own: how loud whoever plays it hears its feet. Until then a third of it, under the same ground sound as everybody's ("the footsteps sound like the normal roblox footsteps").
-- with: what else moves now and then: sound, on how many steps, share of the loudness, on which ground (nil = everywhere), mine = only its player hears it.
local Weight = {
	Chupacabra = { "StepClaw", 0.13, 90, 0.022, 1.15, 0, own = 0.05 },
	Mothman = { "StepClaw", 0.1, 75, 0.02, 0.78, 0, own = 0.05 },
	Bigfoot = { "StepBare", 0.2, 125, 0.03, 1, 0.13, own = 0.075, with = { "Twig", 1 / 6, 0.7, { Grass = true, Dirt = true, Mud = true } } }, -- bare feet, sixteen inches long. He doesn't walk around branches
	Yeti = { "StepDeep", 0.2, 125, 0.034, 1, 0.16, own = 0.075 },
	-- quiet, but to be heard when he comes near (Brady, 30 Dec 2026: "Make sure el silbon footsteps makee sum nise, just make them pretty quiet"). From 26 Dec until then 0.5 and 22: next to nothing
	ElSilbon = { "StepSilbon", 0.7, 50, nil, 1, 0, soft = { Grass = "StepSilbonGrass", Wood = "StepSilbonWood" }, own = 0.03, with = { "BonePick", 1 / 5, 0.9, nil, mine = true } }, -- his whistle is what they get (Client/Score). The bones in his sack only he hears
	Wendigo = { "StepSnow", 0.1, 105, 0.02, 0.72, 0, own = 0.05, with = { "BonePick", 1 / 5, 0.6 } }, -- slow, and nothing but bones: it is starving. Its recording is 1.6 times as loud as LEVEL says: 0.105 at 66 studs with 0.15
	Double = { "StepDouble", 0.14, 90, 0.022, 0.9, 0, own = 0.055 }, -- hands and feet, light and quick. As somebody else it has their feet
	LochNess = { "BellySlide", 0.12, 110, 0.02, 1, 0.1, own = 0.05, swim = "Stroke" }, -- wet weight over stones, once with every heave
	Krampus = { "StepHeavy", 0.17, 115, 0.03, 1.05, 0.08, own = 0.06, hoof = "StepHoof", bells = "BellsStep" }, -- clack, thud, clack, thud. His right foot is a hoof
}
local gone = 0
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude

local SOFT = { Snow = 1.6 } -- people on snow: the recordings are a third as loud as grass, and under the wind nobody heard their own feet (measured, 29 Dec 2026)

-- The corridor and the films make their own steps, except for actors marked Heard.
local function quiet(char)
	local phase = View.phase()
	return (phase == "Cutscene" or phase == "Roll") and not (char and char:GetAttribute("Heard"))
end

-- What is under a spot: a name from Ground.
local function under(from, depth)
	down.FilterDescendantsInstances = View.actors()
	local hit = workspace:Raycast(from, Vector3.new(0, -depth, 0), down)
	return hit, hit and Ground[hit.Material] or "Floor"
end

-- Seven people set off together: a survivor hears only the feet of the nearest few, or it adds up to a stampede.
local function crowded(char, at)
	local eye, nearer = workspace.CurrentCamera.CFrame.Position, 0
	local far = (at - eye).Magnitude
	for _, c in View.actors() do
		local r = c.PrimaryPart
		if c ~= char and r and c ~= View.char() and c ~= View.face() and not c:GetAttribute("CryptidId") and (r.Position - eye).Magnitude < far and r.AssemblyLinearVelocity.Magnitude > 3 then
			nearer += 1
		end
	end
	return nearer >= Noise.Feet.Most
end

-- Do they run? Also without any breath left (Survivor.Jog): the monster heard that as walking and got no sign, and that is most of a long run (30 Dec 2026). Second: is it that
local S = View.Config.Survivor
local function runs(char, root)
	if char:GetAttribute("Crouch") then
		return false, false
	elseif char:GetAttribute("Sprinting") then
		return true, false
	end
	local tired = char:GetAttribute("Puffed") and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > (S.Walk + S.Jog) / 2 or false
	return tired, tired
end

local function walked(char, root, hum, at, mine)
	local his = View.role() == "Cryptid"
	local run, tired = runs(char, root)
	local hit, name = under(at or root.Position, at and 1.6 or hum.HipHeight + root.Size.Y / 2 + 1.6)
	if not hit and hum.RigType == Enum.HumanoidRigType.R15 and not (his and run) then -- far from him the ground may not have come yet
		return
	end
	local pitch = math.random(95, 105) / 100
	local how = char:GetAttribute("Crouch") and "Creep" or (char:GetAttribute("Sprinting") or his and run) and "Run" or "Step"
	local own, others, far = table.unpack(Noise.Feet[how])
	if his then -- how he hears them
		others, far = how == "Run" and 0.75 or how == "Step" and 0.6 or 0.35, how == "Run" and Noise.Run[2] * (tired and Noise.Run.Tired or 1) * View.Config.carries(View.State) or how == "Step" and Noise.Walk[2] * View.Config.carries(View.State) or Noise.Creep
	elseif not mine and crowded(char, root.Position) then
		return
	end
	local more = SOFT[name] or 1
	local person = char:GetAttribute("Role") == "Survivor"
	if mine then
		Sounds.play(how .. name, own * more, pitch)
	elseif his and how ~= "Creep" and (person or char:GetAttribute("Role") == "Town") then
		local reach, told = 0, "Near" -- the townspeople sound like survivors he sees, so nothing says who is who
		if person and Cues.listens() then
			heard[char], reach = os.clock(), View.ear(far, root)
			told = Noises.foot(char, how == "Run" and Noise.Run or Noise.Walk, reach)
		end
		if told == "Told" then -- it has a sign: to be heard as far as that is seen
			Sounds.told(how .. name, root, others, reach, pitch)
		elseif told then
			local feet = Noise.Feet[how]
			Sounds.at(how .. name, root, feet[2] * more, feet[3], pitch)
		end
		if told ~= "Near" then
			return
		end
	else
		local reach = View.ear(far, root, how == "Creep")
		Sounds.at(how .. name, root, others * more, reach, pitch)
		if his and how == "Creep" and person and Cues.listens() and not Cues.sees(root.Position) and (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < reach and Cues.due("Feet", char, 0) then
			Cues.foot((hit and hit.Position or root.Position - Vector3.new(0, 2.8, 0)) + Vector3.new(0, 0.12, 0), reach) -- right beside him and not seen: a small faint circle, nothing else
		end
	end
	if name == "Wood" and how ~= "Creep" and math.random() < 0.07 then
		Sounds.at("FloorCreak", root, 0.6, View.ear(40, root))
	end
end

-- A survivor's foot is down. at: where. how: "Step", "Settle" (they only shift their feet: nobody else hears that) or "Land"
function Gait.onFoot(char, _, at, how)
	local root, hum = char.PrimaryPart, char:FindFirstChildOfClass("Humanoid")
	if quiet(char) or not (root and hum) or char:GetAttribute("BeingKilled") or char:GetAttribute("Hiding") then
		return
	end
	local mine = char == View.char() or char == View.face()
	at += Vector3.new(0, 0.8, 0)
	if how == "Step" then
		walked(char, root, hum, at, mine)
	elseif mine then
		local _, name = under(at, 1.6)
		Sounds.play((how == "Land" and "Run" or "Creep") .. name, how == "Land" and 0.6 or 0.07, math.random(92, 104) / 100)
	end
end

function Bodies.onStep(char, foot, position, speed)
	local root, weight = char.PrimaryPart, Weight[char:GetAttribute("CryptidId")]
	local distance = (position - workspace.CurrentCamera.CFrame.Position).Magnitude
	if quiet(char) or not weight or distance > weight[3] or char:GetAttribute("Masked") or char:GetAttribute("Burrow") == "Under" then -- (Client/Burrow makes the sound of that)
		return
	end
	local mine = char == View.char()
	local force = math.clamp(0.3 + speed / 24, 0.3, 1) * (foot.hand and 0.6 or 1)
	local _, name = under(position + Vector3.new(0, 0.8, 0), 2.2)
	local pitch = math.random(94, 106) / 100
	local level, edge = weight[2] * force, weight[4]
	if mine then -- its feet make room for what it listens for
		level = weight.own * force * (Sounds.listening() and 0.5 or 1)
		edge = level / 2
	elseif edge then
		edge *= force
	end
	local with = weight.with
	if with and (mine or not with.mine) and (not with[4] or with[4][name]) and math.random() < with[2] then
		Sounds.tread(with[1], root, level * with[3], edge * with[3], weight[3], pitch)
	end
	if weight.soft then -- one faint step, and nothing under it
		local sound = weight.soft[name] or weight[1]
		if mine then
			Sounds.tread(sound, root, level, edge, weight[3], pitch)
		else
			Sounds.at(sound, root, weight[2], weight[3], pitch)
		end
		return
	end
	Sounds.tread(foot.side == 1 and weight.hoof or weight[1], root, level, edge, weight[3], weight[5] * pitch)
	if weight.bells then -- they swing with every step. When he stands still there is nothing to hear
		Sounds.tread(weight.bells, root, level * 0.7, edge * 0.8, weight[3], math.random(96, 104) / 100)
	end
	local ground = mine and 0.25 or 0.4 -- the ground under it, never as loud as the foot itself
	Sounds.tread("Step" .. name, root, level * ground, edge * ground, weight[3], (weight[6] > 0 and 0.72 or 0.86) * pitch)
	if name == "Wood" and math.random() < 0.2 then
		Sounds.at("FloorCreak", root, 0.8 * force * (mine and 0.3 or 1), 60, 0.8)
	end
	if weight[6] > 0 and not mine then
		Eyes.shake = math.max(Eyes.shake, weight[6] * force * math.clamp(1 - distance / 48, 0, 1))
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

-- Whoever runs is heard as far as Config.Noise says, whatever their legs do on this screen: further away than Gait.near nobody works out single feet, so there was no sound and no sign
local SILENT = 0.45 -- so long without a foot: then one is made here. Near him the feet come more often than that
local made = setmetatable({}, { __mode = "k" })
local function further()
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		local root = s.PrimaryPart
		if root and now - (made[s] or 0) > SILENT and now - (heard[s] or 0) > SILENT and s:GetAttribute("Alive") and not s:GetAttribute("Hiding") and not s:GetAttribute("BeingKilled")
			and not s:GetAttribute("VaultFor") and root.AssemblyLinearVelocity.Magnitude > 6 and runs(s, root) then
			made[s] = now
			local hum = s:FindFirstChildOfClass("Humanoid")
			if hum then
				walked(s, root, hum, nil, false)
			end
		end
	end
end

function Steps.step(dt)
	if quiet() then
		return
	end
	if Cues.listens() then
		further()
	end
	local me = not View.role() and View.char() -- in the lobby they walk like anywhere on Roblox
	local root, hum = me and me.PrimaryPart, me and me:FindFirstChildOfClass("Humanoid")
	if not (hum and root) then
		return
	end
	local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	gone = speed < 1.5 and 1.4 or gone + speed * dt -- the first step comes soon after setting off
	if gone >= 2.6 + speed * 0.19 then
		gone = 0
		walked(me, root, hum, nil, true)
	end
end

return Steps
