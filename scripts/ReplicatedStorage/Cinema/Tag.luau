-- The card on a gift that says which door it belongs to: require(Cinema.Tag)("Bell") gives a part, 0.95 wide, with the
-- picture on both sides. The same seven pictures are carved into the signs over the doors.
local Art = require(game:GetService("ReplicatedStorage").Shared.Art)
return function(sign)
	local card = Instance.new("Part")
	card.Name, card.Size, card.Color, card.Material = "Tag", Vector3.new(0.95, 1.05, 0.05), Color3.fromRGB(196, 182, 150), Enum.Material.Cardboard
	card.Anchored, card.CanCollide, card.CanQuery, card.CanTouch, card.CastShadow = true, false, false, false, false
	card:SetAttribute("Sign", sign)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence, gui.MaxDistance = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 100, 1, 90
		local picture = Instance.new("ImageLabel")
		picture.BackgroundTransparency, picture.AnchorPoint, picture.Position, picture.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.53), UDim2.fromOffset(80, 80)
		picture.ImageColor3 = Color3.fromRGB(96, 24, 18)
		picture.Image, picture.ImageRectSize, picture.ImageRectOffset = Art.Signs, Art.SignSize, Art.sign(sign)
		picture.Parent, gui.Parent = gui, card
	end
	return card
end
