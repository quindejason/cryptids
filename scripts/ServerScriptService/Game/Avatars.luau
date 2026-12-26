--[[ Every survivor is the same size for the game, whatever their avatar looks like (Brady, 26 Dec 2026: "same hitbox"): one invisible
     box for walls, steps and doorways, one height for the eyes and for the monster's arm. Tiny, huge and bulky avatars, and old
     six-part ones, all become a fifteen-part body of the same height; faces, clothes and hair stay their own. Roblox does the work:
     https://create.roblox.com/docs/reference/engine/classes/AvatarRules
       Avatars.load(player)   instead of player:LoadCharacterAsync()
       Avatars.fit(char)      for a bot, once it is in the workspace
       Avatars.low(char, on)  down on their knees the box is lower too (Actors.crouch) ]]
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
			band.Name, band.Size, band.Color, band.Material = "Band", Vector3.new(limb.Size.X * 1.07, 0.2, limb.Size.Z * 1.07), Color3.fromRGB(206, 198, 176), Enum.Material.Fabric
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
