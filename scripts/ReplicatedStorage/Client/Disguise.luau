--[[ What everybody sees and hears of the Skinwalker's borrowed face. The copy itself is made by Game/Disguise and stands inside the
     monster's character as "Mask"; View.mask() finds it, and Bodies, Night and Steps treat it as one more person, only mirrored: its
     lamp is in the left hand. Here: its own body goes out of sight, folding and unfolding, and the small signs that give it away.
       breath       it is cold, everybody's breath smokes. Not the copy's
       shed skin    where it became somebody, its own skin lies flat on the ground for a minute, face up
       knuckles     one dry crack every seven to ten seconds, heard from 18 studs
     The signs work for everybody in the round, so nothing on the screen ever says who it is. ]]
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Getaway = require(script.Parent.Getaway)

local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")

local Disguise = {}
local rng = Random.new()
local gone, crackAt = nil, 0

local function fade(char, much)
	for _, d in char:GetChildren() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = much
		end
	end
end

-- Dry skin that comes off in flakes where it changes: it covers the moment one body becomes the other.
local function flakes(char, many)
	local root = char.PrimaryPart
	if not root then
		return
	end
	local at = View.make("Part", { Name = "SkinFall", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(2.2, 4, 2.2), CFrame = root.CFrame * CFrame.new(0, -0.8, 0) }, nil)
	local e = View.make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(74, 66, 60)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.35, 0.8), Drag = 3,
		Speed = NumberRange.new(1, 5), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -9, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60),
		Size = NumberSequence.new(1.5, 0.7), Squash = NumberSequence.new(1.4), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
	}, at)
	at.Parent = workspace
	e:Emit(many)
	Debris:AddItem(at, 1.2)
end

-- What it leaves where it folded, for whoever comes by later: its own skin, empty, on its back. Piece, size, place, turned by
local HEAP, LIES = { { "UpperTorso", 2.9, 2.5, 0.2, 0, 0, 0 }, { "Head", 0.95, 1.5, 0.24, 0.15, 1.75, 0.5 }, { "LowerTorso", 1.4, 1.6, 0.16, 0.05, -1.75, 0.15 }, { "Mane", 2.3, 3, 0.1, 0, 0.3, 0.1 }, { "Scalp", 1.5, 2.4, 0.18, 0.2, 1.7, 0.6 }, { "LeftUpperArm", 0.8, 2.4, 0.13, -1.75, 0.5, -0.7 }, { "RightUpperArm", 0.8, 2.4, 0.13, 1.7, 0.2, 1.1 } }, 60
local ground = RaycastParams.new()
ground.FilterType, ground.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function shed(char)
	local root = char.PrimaryPart
	local others = {}
	for _, role in { "Survivor", "Cryptid", "Town" } do
		for _, c in View.actors(role) do
			table.insert(others, c)
		end
	end
	ground.FilterDescendantsInstances = others
	local floor = root and workspace:Raycast(root.Position, Vector3.new(0, -12, 0), ground)
	if not floor then
		return
	end
	local heap = View.make("Model", { Name = "ShedSkin" }, nil)
	local base = CFrame.new(floor.Position) * CFrame.fromRotationBetweenVectors(Vector3.yAxis, floor.Normal) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	for _, h in HEAP do
		local from = char:FindFirstChild(h[1])
		if from then
			local p = from:Clone()
			for _, d in p:GetChildren() do
				if not d:IsA("SurfaceAppearance") then
					d:Destroy()
				end
			end
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.LocalTransparencyModifier = true, false, false, false, false, 0
			p.Size = Vector3.new(h[2], h[3], h[4])
			p.CFrame = base * CFrame.new(h[5], 0.06 + h[4] / 4, h[6]) * CFrame.Angles(math.pi / 2, 0, h[7] + rng:NextNumber(-0.2, 0.2))
			p.Parent = heap
		end
	end
	heap.Parent = workspace
	Debris:AddItem(heap, LIES)
end

function Disguise.folds(char) -- 1.6 seconds of it, heard from 60 studs
	Bodies.play(char, "Fold")
	if char.PrimaryPart then
		Sounds.at("DoubleFold", char.PrimaryPart, 1, 60)
	end
end

local back -- since when it is on its way back into its own body
function Disguise.unfolds(char, how)
	if how == "burst" then -- Client/Pounce shows it: there is nothing to unfold
		gone, back = nil, nil
		fade(char, 0)
		flakes(char, 60)
		Disguise.burst(char)
		return
	end
	if gone == char then
		back = os.clock() - 0.2 -- its body shows itself (step) when it has been put into the fold: a frame earlier it still stands
	else
		fade(char, 0)
	end
	flakes(char, 34)
	if how ~= "flare" then -- a flare throws it back by itself (Motion, Stunned)
		Bodies.cut(char) -- nobody saw it since it folded: nothing to flow out of, or it would stand there for a moment first
		Bodies.play(char, "Unfold")
	end
	if char.PrimaryPart then
		Sounds.at("DoubleUnfold", char.PrimaryPart, 1, 70)
		task.delay(0.5, Sounds.at, "DoubleRoar", char.PrimaryPart, 1, 230)
		local far = (workspace.CurrentCamera.CFrame.Position - char.PrimaryPart.Position).Magnitude
		Eyes.shake = math.max(Eyes.shake, 0.9 * math.clamp(1 - far / 45, 0, 1))
	end
end

-- Breath in the cold.
local puffs = {}
local function breathe(now)
	local seen = {}
	for _, char in View.people() do
		local head = char:FindFirstChild("Head")
		if not head or char:GetAttribute("Alive") ~= true or char:GetAttribute("Mask") or char == View.char() then
			continue
		end
		seen[char] = true
		local p = puffs[char]
		if not p or p.e.Parent == nil then
			local at = View.make("Attachment", { Name = "Breath", Position = Vector3.new(0, -0.25, -0.62) }, head)
			p = { nextAt = now + rng:NextNumber(0, 2.5), e = View.make("ParticleEmitter", {
				Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(196, 204, 214)), LightInfluence = 1, Rate = 0, Lifetime = NumberRange.new(0.7, 1.2), Drag = 2.5,
				Speed = NumberRange.new(1.6, 2.6), SpreadAngle = Vector2.new(9, 9), EmissionDirection = Enum.NormalId.Front, Acceleration = Vector3.new(0, 0.5, 0), Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(0.18, 0.95), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(0.3, 0.8), NumberSequenceKeypoint.new(1, 1) }),
			}, at) }
			puffs[char] = p
		end
		if now > p.nextAt then
			local fast = char:GetAttribute("Sprinting") == true
			p.nextAt = now + (fast and rng:NextNumber(0.7, 1) or rng:NextNumber(2.2, 3))
			p.e:Emit(fast and 5 or 7)
		end
	end
	for char, p in puffs do
		if not seen[char] then
			if p.e.Parent then
				p.e.Parent:Destroy()
			end
			puffs[char] = nil
		end
	end
end

local unshown
function Disguise.step() -- last of all, so that nobody else shows the body again
	Getaway.step()
	local char, now = View.cryptid(), os.clock()
	if not (char and char:GetAttribute("CryptidId") == "Double") then
		gone = nil
		if next(puffs) then
			breathe(now)
		end
		return
	end
	breathe(now)
	local clawed = char:GetAttribute("Clawing")
	if clawed and char.PrimaryPart then
		Sounds.loop("DoorClaw", 0.9, { at = char.PrimaryPart, range = 200, rate = 6 })
	end
	local mask = View.mask()
	local mine = char == View.char() and View.playing() and not View.away -- it looks out of its own eyes
	local early = not mask and char:FindFirstChild("Mask") -- the copy can be here before Masked: its face filled the whole picture, and beside him a hand of it stuck out
	if mask and unshown == mask and mask ~= View.face() then -- now it counts
		for _, d in mask:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 0
			end
		end
	end
	unshown = early or nil
	if early then
		for _, d in early:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 1
			end
		end
	end
	if mask then
		if gone ~= char then
			gone, back, crackAt = char, nil, now + rng:NextNumber(7, 10)
			Bodies.stop(char)
			flakes(char, 26)
			shed(char)
		end
		fade(char, 1)
		if now > crackAt then
			crackAt = now + rng:NextNumber(7, 10)
			Sounds.at("DoubleTell", mask.PrimaryPart, 1, 18, rng:NextNumber(0.95, 1.05))
		end
		if mask == View.face() then -- through its own eyes it sees none of itself, like everybody
			local hidden = View.State:GetAttribute("Phase") == "Hunt" and (View.away and 1 - View.away or not char:GetAttribute("Killing") and 1) or 0
			for _, d in mask:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					d.LocalTransparencyModifier = hidden
				end
			end
		end
	elseif gone then
		back = back or now -- in case nobody says that it turns back
		local over = now - back > 0.24
		fade(char, over and not mine and 0 or 1)
		if over then
			gone, back = nil, nil
		end
	end
end

return Disguise
