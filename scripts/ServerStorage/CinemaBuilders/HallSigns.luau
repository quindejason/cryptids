--!nocheck
--[[ The notices in the hall (Brady, 28 Dec 2026: small physical signs, not UI: join the group, like the game, Roblox Plus).
     Runs only while editing, once:
       require(ServerStorage.CinemaBuilders.HallSigns:Clone())()                       into workspace.Lobby, where SPOTS says
       require(ServerStorage.CinemaBuilders.HallSigns:Clone())({ Group = cf, ... })    somewhere else: cf = the foot, the card is read from its -Z side
     It builds nothing of the hall again: only the model "Notices" in the lobby, and takes away the one that stood there before.

     The stand: art/source/archive/games.py, prop Placard of the kit ForgeKit.ArchiveGames. What stands on the card: Shared/Files.Signs.
     Each card is a part nobody sees with the writing on it. A card that asks for something carries the tag HallSign and the attribute Ask
     ("Group" or "Plus"): Client/Hall offers it to whoever stands close, Game/Hall checks what comes of it. ]]
local CollectionService = game:GetService("CollectionService")
local MapKit = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)
local Files = require(game:GetService("ReplicatedStorage").Shared.Files)
local M, V3, CF = Enum.Material, Vector3.new, CFrame.new
local INK, RED = Color3.fromRGB(38, 32, 28), Color3.fromRGB(150, 34, 28)
local COIN = "rbxassetid://70835317746690" -- the Evidence scrap (art/ui/evidence.png, Shared/Art)
local PER = 100 -- pixels a stud
-- From the middle of the hall, and which way the reader stands (degrees, 0: the card is read from -Z)
local SPOTS = {
	Group = { V3(-8, 0, 30), 180 },
	Like = { V3(8, 0, 30), 180 },
	Plus = { V3(22, 0, 30), 180 },
}

local function make(class, props, parent)
	local x = Instance.new(class)
	for k, v in props do
		x[k] = v
	end
	x.Parent = parent
	return x
end

return function(where, lobby)
	lobby = lobby or workspace:FindFirstChild("Lobby")
	assert(lobby, "no lobby to put it in")
	local centre = lobby.WorldPivot.Position
	local home = lobby:FindFirstChild("Furniture") or lobby
	local old = home:FindFirstChild("Notices")
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "Notices"
	local b = setmetatable({ centre = centre, rng = Random.new(9), map = lobby, into = model, scenery = model, props = model, missing = {} }, MapKit)
	local f = Forge.on(b, { "ArchiveGames" }, { require(script.Parent.ArchiveGamesNotes) })
	for kind, sign in Files.Signs do
		local spot = SPOTS[kind]
		local cf = where and where[kind] or spot and CF(centre + spot[1]) * CFrame.Angles(0, math.rad(spot[2]), 0)
		if cf then
			local marks = f:raise("Placard", cf)
			for _, m in marks.card or {} do
				local card = make("Part", {
					Name = kind, Size = V3(m[2].X, m[2].Y, 0.02), CFrame = m[1], Anchored = true, Transparency = 1, CanCollide = false, CanTouch = false,
					CanQuery = false, CastShadow = false, Material = M.SmoothPlastic,
				}, model)
				if sign.Ask then
					card:SetAttribute("Ask", kind)
					CollectionService:AddTag(card, "HallSign")
				end
				local gui = make("SurfaceGui", { Name = "Writing", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PER, LightInfluence = 1, Brightness = 1 }, card)
				local wide, high = m[2].X * PER, m[2].Y * PER
				local function words(text, size, y, tall, color, font)
					return make("TextLabel", {
						BackgroundTransparency = 1, Position = UDim2.fromOffset(14, y), Size = UDim2.fromOffset(wide - 28, tall), Font = font or Enum.Font.SpecialElite,
						Text = text, TextSize = size, TextColor3 = color, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
					}, gui)
				end
				words(sign.Title, 24, 14, 34, INK)
				make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(wide / 2, 52), Size = UDim2.fromOffset(wide - 70, 2), BackgroundColor3 = INK, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, gui)
				words(sign.Line, 19, 60, 52, INK)
				local red = words(sign.Red, 17, high - 44, 28, RED)
				if sign.Coin then -- the slip of Evidence before the sum
					red.TextXAlignment = Enum.TextXAlignment.Left
					red.Position, red.Size = UDim2.fromOffset(wide / 2 - 62, high - 44), UDim2.fromOffset(wide / 2 + 48, 28)
					make("ImageLabel", { BackgroundTransparency = 1, Image = COIN, Position = UDim2.fromOffset(wide / 2 - 96, high - 46), Size = UDim2.fromOffset(30, 30) }, gui)
				end
			end
		end
	end
	model.WorldPivot = CF(centre)
	model.Parent = home
	local missing = {}
	for name in f.missing do
		table.insert(missing, name)
	end
	return model, missing
end
