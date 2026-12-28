--!nocheck
--[[ The sixth glass case in the hall, empty (Brady, 28 Dec 2026: another one in place of the Chupacabra, then: a missing specimen is fine).
     Runs only while editing, once, on a hall that is already laid, and again after every full rebuild by CinemaBuilders/Archive:
       require(ServerStorage.CinemaBuilders.EmptyCase:Clone())()
     It needs the kit Archive in ServerStorage.ForgeKit (asset 71667971565110, Forge.sort(model, "Archive")) for the glass on the floor.

     What it does to that one case and to nothing else:
       - the body goes, and with it the name on the brass plate: the plate says CASE 6
       - the side pane toward the middle of the hall is smashed: teeth of glass stay in its frame and glass lies INSIDE the case under it. The eighth case was broken from the
         inside and its glass lies in front of it; this one was opened from outside, so the two do not look like copies
       - one of its two bulbs is dead and its light is weak and flickers (tag Flicker, as on the eighth)
       - a slip of the game's paper is stuck to the front pane: SPECIMEN MISSING
     What it takes away is copied first into ServerStorage.Backup_<date>_Case6. Everything it adds is in Lobby.Cases.Case6. ]]
local MapKit = require(game:GetService("ServerStorage").CinemaBuilders.MapKit)
local Forge = require(game:GetService("ServerStorage").CinemaBuilders.Forge)
local M, V3, CF = Enum.Material, Vector3.new, CFrame.new
local INK, RED = Color3.fromRGB(38, 32, 28), Color3.fromRGB(150, 34, 28)
local PAPER = "rbxassetid://71541428546734" -- the case files' paper (Shared/Art)
local PER = 160 -- pixels a stud
local AT, LOOKS = V3(29.4, 0, 4), V3(0, 0, 18) -- as in CinemaBuilders/Archive, `stands`
local SIDE = 1 -- which side pane is gone: its right, that is the one toward the middle of the hall

local function make(class, props, parent)
	local x = Instance.new(class)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end

return function(lobby)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby, "no lobby to work in")
	local cases = lobby:FindFirstChild("Cases") or lobby
	local centre = lobby.WorldPivot.Position
	local cf = CFrame.lookAt(centre + AT, centre + LOOKS)
	local done = {}

	local old = cases:FindFirstChild("Case6")
	if old then
		old:Destroy()
	end
	local backup = Instance.new("Folder")
	backup.Name = "Backup_" .. os.date("%Y-%m-%d") .. "_Case6"
	local function away(x) -- out of the hall, and kept
		x:Clone().Parent = backup
		x:Destroy()
	end
	local function near(part, where, within) -- a part of the case, by where it stands in the case's own space
		return (cf:PointToObjectSpace(part.Position) - where).Magnitude < within
	end

	local body = cases:FindFirstChild("SpecimenChupacabra")
	if body then
		away(body)
		table.insert(done, "body")
	end
	for _, p in lobby:GetDescendants() do
		if p:IsA("BasePart") and (p.Position - cf.Position).Magnitude < 20 then
			if p.Name == "Words" and near(p, V3(0, 1.2, -4.7), 1.2) then -- the brass plate
				local label = p:FindFirstChildWhichIsA("TextLabel", true)
				if label and label.Text ~= "<b>CASE 6</b>" then
					p:Clone().Parent = backup
					label.Text, label.TextYAlignment = "<b>CASE 6</b>", Enum.TextYAlignment.Center
					table.insert(done, "plate")
				end
			elseif p.Name == "Glass" and near(p, V3(SIDE * 4.64, 8.4, 0), 0.6) then
				away(p)
				table.insert(done, "pane")
			elseif p.Name == "Bulb" and near(p, V3(SIDE * 2.2, 14.3, -2.6), 0.8) then -- the bulb on that side: dead
				p.Material, p.Color = M.Glass, Color3.fromRGB(58, 52, 48)
				table.insert(done, "bulb")
			elseif p.Name == "Beam" and near(p, V3(0, 14.2, -3), 0.8) then
				local light = p:FindFirstChildWhichIsA("SpotLight")
				if light then
					light.Brightness = 1.5
					p:AddTag("Flicker")
					table.insert(done, "light")
				end
			end
		end
	end

	local model = Instance.new("Model")
	model.Name = "Case6"
	local b = setmetatable({ centre = centre, rng = Random.new(6), map = lobby, into = model, scenery = model, props = model, missing = {} }, MapKit)
	local f = Forge.on(b, { "Archive" }, { require(game:GetService("ServerStorage").CinemaBuilders.ArchiveThings) })
	-- what is left of the pane in its frame, and glass on the case's own floor, thrown inward from it. Both props are made for the
	-- front pane of the eighth case (9.26 wide, 4.44 in front of the middle); the side pane is 8.2 wide. The glass fans out along its -Z
	local turn = CFrame.Angles(0, SIDE * math.pi / 2, 0)
	local function glass(list, clear)
		for _, p in list do
			p.Material, p.MaterialVariant, p.Transparency, p.Reflectance, p.Color, p.CastShadow = M.SmoothPlastic, "", clear, 0.1, Color3.fromRGB(178, 206, 210), false
			p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		end
	end
	glass(f:lay("CaseTeeth", cf * CF(SIDE * 4.64, 0, 0) * turn * CF(0, 0, 4.44), V3(8.2 / 9.26, 1, 1)), 0.55)
	glass(f:lay("Shards", cf * CF(SIDE * 4.5, 2.22, 0.7) * turn, V3(0.52, 0.5, 0.75)), 0.5)

	-- the slip on the front pane, at the height of the eyes, not quite straight. Read from the case's -Z side
	local slip = make("Part", {
		Name = "Slip", Size = V3(3, 1.875, 0.02), CFrame = cf * CF(-1.4, 6.4, -4.2) * CFrame.Angles(0, 0, math.rad(-3)), Anchored = true, Transparency = 1,
		CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Material = M.SmoothPlastic,
	}, model)
	for _, k in { -1, 1 } do -- two strips of old tape hold it
		make("Part", {
			Name = "Tape", Size = V3(0.62, 0.2, 0.006), CFrame = slip.CFrame * CF(k * 1.36, 0.85, -0.014) * CFrame.Angles(0, 0, math.rad(k * 38)), Anchored = true,
			Color = Color3.fromRGB(206, 190, 138), Transparency = 0.3, Material = M.SmoothPlastic, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
		}, model)
	end
	local gui = make("SurfaceGui", { Name = "Writing", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PER, LightInfluence = 1, Brightness = 1 }, slip)
	local wide, high = 3 * PER, 1.875 * PER -- 480 x 300
	make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = PAPER, ImageRectOffset = Vector2.new(0, 262), ImageRectSize = Vector2.new(768, 480), ScaleType = Enum.ScaleType.Stretch, ZIndex = 0 }, gui)
	make("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 22), Size = UDim2.fromOffset(wide - 60, 30), Font = Enum.Font.SpecialElite, Text = "CASE 6", TextSize = 24,
		TextColor3 = INK, TextTransparency = 0.15, TextXAlignment = Enum.TextXAlignment.Left,
	}, gui)
	local stamp = make("Frame", { -- a rubber stamp, a little askew, its ink not everywhere the same
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(wide / 2, high / 2 + 22), Size = UDim2.fromOffset(wide - 90, 104), BackgroundTransparency = 1, Rotation = -4,
	}, gui)
	make("UIStroke", { Color = RED, Thickness = 5, Transparency = 0.2 }, stamp)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, stamp)
	local word = make("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.SpecialElite, Text = "SPECIMEN MISSING", TextSize = 38, TextColor3 = RED, TextTransparency = 0.1,
	}, stamp)
	make("UIGradient", { Rotation = 20, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.28), NumberSequenceKeypoint.new(0.8, 0.05), NumberSequenceKeypoint.new(1, 0.3) }) }, word)

	model.WorldPivot = cf
	model.Parent = cases
	if #backup:GetChildren() > 0 then
		backup.Parent = game:GetService("ServerStorage")
	end
	local missing = {}
	for name in f.missing do
		table.insert(missing, name)
	end
	return model, done, missing
end
