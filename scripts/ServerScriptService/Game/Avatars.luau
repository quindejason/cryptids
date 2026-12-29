--[[ Every survivor is the same size for the game, whatever their avatar looks like (Brady, 26 Dec 2026: "same hitbox"): one invisible
     box for walls, steps and doorways, one height for the eyes and for the monster's arm. Tiny, huge and bulky avatars, and old
     six-part ones, all become a fifteen-part body of the same height; faces, clothes and hair stay their own. Roblox does the work:
     https://create.roblox.com/docs/reference/engine/classes/AvatarRules
       Avatars.load(player)   instead of player:LoadCharacterAsync()
       Avatars.fit(char)      for a bot, once it is in the workspace
       Avatars.low(char, on)  down on their knees the box is lower too (Actors.crouch)
       Avatars.night(char)    bright clothes and pale skin get as dark as the world around them. load() does it by itself; the round does it again for bots and what came late ]]
local Avatars = {}
Avatars.Tall = 5.4 -- studs, of the body
local BOX = Vector3.new(2, 3, 1.4) -- it hangs above the ground, so that steps don't stop it
local LESS = 0.44 -- so much of it is gone when they crouch: then it fits under 4 studs

local Rules = {
	AvatarRules = {
		AvatarBodyRules = {
			AvatarType = Enum.GameAvatarType.R15,
			ScaleMode = Enum.AvatarSettingsScaleMode.CustomScale,
			CustomWorldHeight = NumberRange.new(Avatars.Tall, Avatars.Tall),
			BuildMode = Enum.AvatarSettingsBuildMode.CustomBuild,
			CustomBuildHeight = NumberRange.new(1, 1),
			CustomBuildWidth = NumberRange.new(1, 1),
			CustomBuildHead = NumberRange.new(1, 1),
			CustomBuildBodyType = NumberRange.new(0, 0),
			CustomBuildProportions = NumberRange.new(0, 0),
			-- 0 = Roblox's plain body. Whoever wears a body with parts missing gets them back. The head stays theirs, it has their face
			TorsoOverride = 0,
			LeftArmOverride = 0,
			RightArmOverride = 0,
			LeftLegOverride = 0,
			RightLegOverride = 0,
		},
		AvatarCollisionRules = {
			CollisionMode = Enum.AvatarSettingsCollisionMode.SingleCollider,
			SingleColliderSize = BOX,
		},
		AvatarAccessoryRules = { -- wings that glow and sing would give them away in the dark
			AccessoryMode = Enum.AvatarSettingsAccessoryMode.CustomLimit, -- wings and the like shrink until they fit
			LimitMethod = Enum.AvatarSettingsAccessoryLimitMethod.Scale,
			LimitBounds = Vector3.new(15, 25, 110), -- percent of the body, on every side
			EnableVFX = false,
			EnableSound = false,
			EnableSpawnEffects = false,
			EnableEmissives = false,
		},
	},
}

-- The same pale cloth band round everybody's arms and legs. Somebody all in black, or with see-through clothes, is still seen in a
-- flashlight, and everybody else looks no different to the monster than before.
local function bands(char)
	for _, name in { "LeftUpperArm", "RightUpperArm", "LeftLowerLeg", "RightLowerLeg" } do
		local limb = char:FindFirstChild(name)
		if limb and not limb:FindFirstChild("Band") then
			local band = Instance.new("Part")
			band.Name, band.Size, band.Color, band.Material = "Band", Vector3.new(limb.Size.X * 1.07, 0.2, limb.Size.Z * 1.07), Color3.fromRGB(158, 152, 135), Enum.Material.Fabric
			band.CanCollide, band.CanQuery, band.CanTouch, band.Massless, band.CastShadow = false, false, false, true, false
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.C0, weld.Parent = limb, band, CFrame.new(0, string.find(name, "Arm") and -limb.Size.Y * 0.1 or limb.Size.Y * 0.12, 0), band
			band.Parent = limb
		end
	end
end

function Avatars.load(player)
	local ok, err = pcall(player.LoadCharacterWithAvatarRulesAsync, player, Rules)
	if not ok and player.Parent then
		warn("Avatars: " .. tostring(err))
		player:LoadCharacterAsync()
	end
	if player.Character then
		bands(player.Character)
		Avatars.night(player.Character)
	end
end

function Avatars.fit(char)
	local ok, err = pcall(function()
		char:FindFirstChildOfClass("Humanoid"):ApplyAvatarRulesAsync(Rules)
	end)
	if not ok then
		warn("Avatars: " .. tostring(err))
	end
	bands(char)
end

-- What is built for these nights is dark: a white wall there is a dirty grey. Clothes in full white are four times as light, so under any street
-- lamp somebody in white was one glowing blob without a shape (Brady's recording of 28 Dec 2026), and next to a candle so was a pale face. For a
-- round the light half of the colours is pressed together. What is dark stays as it is. In the lobby too since 28 Dec 2026, where the same faces were
-- full white under the lamps that dark wood needs (Brady: "some things r js too bright, including my skin"). Can run again: what came late is done then.
local function calm(c)
	local h, s, v = c:ToHSV()
	return v > 0.5 and Color3.fromHSV(h, s, 0.5 + (v - 0.5) * 0.25) or c -- 0.44 until 28 Dec 2026
end
local LIMBS = { "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" }
function Avatars.night(char)
	for _, d in char:GetDescendants() do
		if d:GetAttribute("Calm") then
			continue
		elseif d:IsA("BodyColors") then
			for _, key in LIMBS do
				d[key] = calm(d[key])
			end
		elseif d:IsA("Clothing") or d:IsA("ShirtGraphic") then
			d.Color3 = calm(d.Color3)
		elseif d:IsA("SurfaceAppearance") then
			d.Color = calm(d.Color)
		elseif d:IsA("SpecialMesh") then -- old hats and hair
			local v = d.VertexColor
			local c = calm(Color3.new(math.min(v.X, 1), math.min(v.Y, 1), math.min(v.Z, 1)))
			d.VertexColor = Vector3.new(c.R, c.G, c.B)
		elseif d:IsA("BasePart") and d.Parent:IsA("Accessory") then -- the limbs follow BodyColors
			d.Color = calm(d.Color)
		else
			continue
		end
		d:SetAttribute("Calm", true)
	end
end

function Avatars.low(char, on)
	local box, root = char:FindFirstChild("CollisionPart"), char:FindFirstChild("HumanoidRootPart")
	if not (box and root) then
		return
	end
	local weld
	for _, d in box:GetJoints() do
		weld = weld or (d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Motor6D")) and d
	end
	local top = box:GetAttribute("Top")
	if not top then
		top = root.CFrame:PointToObjectSpace(box.Position).Y + box.Size.Y / 2
		box:SetAttribute("Top", top)
	end
	local tall = BOX.Y - (on and LESS or 0)
	box.Size = Vector3.new(box.Size.X, tall, box.Size.Z)
	local at = CFrame.new(0, top - (on and LESS or 0) - tall / 2, 0)
	if weld and weld:IsA("WeldConstraint") then
		box.CFrame = root.CFrame * at
	elseif weld then
		weld.C0, weld.C1 = weld.Part0 == root and at or CFrame.identity, weld.Part0 == root and CFrame.identity or at
	end
end

return Avatars
