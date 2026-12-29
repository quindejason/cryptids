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
local MapKit = require(game:GetService("ServerStorage").CinemaBuilders.MapKit)
local Forge = require(game:GetService("ServerStorage").CinemaBuilders.Forge)
local Files = require(game:GetService("ReplicatedStorage").Shared.Files)
local M, V3, CF = Enum.Material, Vector3.new, CFrame.new
local INK, RED = Color3.fromRGB(38, 32, 28), Color3.fromRGB(150, 34, 28)
local COIN = "rbxassetid://70835317746690" -- the Evidence scrap (art/ui/evidence.png, Shared/Art)
local PAPER = "rbxassetid://71541428546734" -- the case files' paper (Shared/Art)
local PER = 200 -- pixels a stud
-- Where each stands, from the middle of the hall, and the point it is turned to. People come in at x -9 to 9, z 22 to 28, looking at
-- the cases (-Z): the notices stand ahead of them to both sides, clear of the wet footprints down the middle, and face them.
local SPOTS = {
	Group = { V3(-12.5, 0, 15), V3(-2, 0, 26) },
	Like = { V3(12.5, 0, 15), V3(2, 0, 26) },
	Plus = { V3(18.5, 0, 19.5), V3(4, 0, 27) },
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
	local f = Forge.on(b, { "ArchiveGames" }, { require(game:GetService("ServerStorage").CinemaBuilders.ArchiveGamesNotes) })
	for kind, sign in Files.Signs do
		local spot = SPOTS[kind]
		local cf = where and where[kind] or spot and CFrame.lookAt(centre + spot[1], centre + spot[2]) -- a card is read from its -Z side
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
				local wide, high = m[2].X * PER, m[2].Y * PER -- 460 x 320
				make("ImageLabel", { -- the game's own paper under the writing (the long sheet, its middle)
					BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = PAPER, ImageRectOffset = Vector2.new(0, 245), ImageRectSize = Vector2.new(768, 534),
					ScaleType = Enum.ScaleType.Stretch, ZIndex = 0,
				}, gui)
				local function words(text, size, y, tall, color)
					return make("TextLabel", {
						BackgroundTransparency = 1, Position = UDim2.fromOffset(26, y), Size = UDim2.fromOffset(wide - 52, tall), Font = Enum.Font.SpecialElite,
						Text = text, TextSize = size, TextColor3 = color, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
					}, gui)
				end
				local title = words(sign.Title, sign.Live and 38 or 30, 30, 40, INK)
				make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(wide / 2, 80), Size = UDim2.fromOffset(wide - 120, 3), BackgroundColor3 = INK, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, gui)
				if sign.Live then -- written anew by every reader's own screen (Client/Hall finds these by name)
					title.Name = "Title"
					words("+" .. Files.GroupGift .. " EVIDENCE", 40, 92, 48, RED).Name = "Gift"
					words("YOUR MONSTER ODDS", 21, 146, 26, INK).Name = "What"
					words("", 46, 172, 54, RED).Name = "Odds"
					words("", 19, 238, 44, INK).Name = "Small"
					continue
				end
				words(sign.Line, 25, 98, 110, INK)
				local red = words(sign.Red, 23, high - 84, 40, RED)
				if sign.Coin then -- the slip of Evidence before the sum
					local long = math.ceil(#sign.Red * 23 * 0.62) -- the typewriter's letters are all one width
					local from = (wide - long - 46) / 2
					red.TextXAlignment = Enum.TextXAlignment.Left
					red.Position, red.Size = UDim2.fromOffset(from + 46, high - 84), UDim2.fromOffset(long + 20, 40)
					make("ImageLabel", { BackgroundTransparency = 1, Image = COIN, Position = UDim2.fromOffset(from, high - 84), Size = UDim2.fromOffset(38, 38) }, gui)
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
