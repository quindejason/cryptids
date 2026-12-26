-- Eyes that throw light back, like a cat's in the headlights. The light returns to whoever
-- holds the lamp, so in the game you only see it in your own beam. A film makes eyes shine as
-- it likes. The eyes are attachments called LeftEye and RightEye, somewhere in the head.
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)

local Glint = {}
local V3, rgb, clamp = Vector3.new, Color3.fromRGB, math.clamp
local known = {}

-- colour, size in studs, and which way the right eye looks
local Kinds = {
	Goat = { rgb(214, 255, 168), 0.42, V3(0.72, 0.1, -0.68) },
	Chupacabra = { rgb(255, 62, 24), 0.34, V3(0.42, 0.05, -0.9) },
	Mothman = { rgb(255, 40, 22), 0.8, V3(0.45, 0.05, -0.88) },
	Bigfoot = { rgb(255, 176, 96), 0.18, V3(0.2, 0, -0.98) }, -- small, and deep under his brow
	Yeti = { rgb(255, 142, 74), 0.2, V3(0.2, 0, -0.98) }, -- as on the sheet: small and dark orange, under a brow full of ice
	Wendigo = { rgb(226, 236, 255), 0.17, V3(0.55, 0.05, -0.83) }, -- one tiny white point in each black hole
	Krampus = { rgb(255, 84, 34), 0.2, V3(0.42, 0, -0.9) },
	LochNess = { rgb(190, 232, 176), 0.26, V3(0.78, 0.16, -0.6) },
}

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function meet(model)
	local kind = Kinds[model:GetAttribute("CryptidId") or "Goat"]
	local g = { kind = kind, eyes = {} }
	for name, side in { LeftEye = -1, RightEye = 1 } do
		local at = model:FindFirstChild(name, true)
		if at then
			local picture = View.make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = View.Art.Glint })
			local gui = View.make("BillboardGui", { Name = "Glint", LightInfluence = 0, Brightness = 2, Enabled = false, Adornee = model.PrimaryPart })
			picture.Parent, gui.Parent = gui, model
			table.insert(g.eyes, { gui = gui, picture = picture, at = at, out = (kind[3] * V3(side, 1, 1)).Unit })
		end
	end
	known[model] = g
	return g
end

-- strength 0-1. Eyes seen from the side stay dark.
function Glint.set(model, strength, color)
	local g = known[model]
	if strength <= 0 and not (g and g.on) then
		return
	end
	g = g or meet(model)
	g.on = strength > 0
	local camera = workspace.CurrentCamera.CFrame.Position
	local root = model.PrimaryPart
	for _, e in g.eyes do
		local head = e.at.Parent
		head = head:IsA("Bone") and head.TransformedWorldCFrame or head.CFrame
		local p = head * e.at.Position
		local to = camera - p
		local facing = clamp(to.Unit:Dot(head:VectorToWorldSpace(e.out)) * 2.2 - 0.35, 0, 1)
		e.gui.Enabled = strength * facing > 0.02
		if e.gui.Enabled then
			local size = math.max(g.kind[2], to.Magnitude * 0.017) -- never smaller than a point far away
			e.gui.Size = UDim2.fromScale(size, size)
			e.gui.StudsOffsetWorldSpace = root.CFrame:PointToObjectSpace(p + to.Unit * 0.14) -- seen from the root, in spite of its name
			e.picture.ImageTransparency = 1 - strength * facing
			e.picture.ImageColor3 = color or g.kind[1]
		end
	end
end

-- How much of my own light falls on a place.
local function beam(p)
	local camera = workspace.CurrentCamera.CFrame
	local to = p - camera.Position
	return smooth(0.9, 0.955, to.Unit:Dot(camera.LookVector)) * (1 - smooth(52, 84, to.Magnitude))
end

-- Mothman's eyes are dark until a light falls on them, as the first witnesses told it. Then they burn for a moment longer than the light does.
local ember, emberOf = 0, nil
local function embers(beast, light)
	local eyes = beast:FindFirstChild("Eyes")
	local skin = eyes and eyes:FindFirstChildOfClass("SurfaceAppearance")
	if not skin then
		return
	end
	if emberOf ~= beast then
		emberOf, ember = beast, 0
	end
	ember = View.ease(ember, light, light > ember and 14 or 1.6, 1 / 60)
	local want = 0.12 + 3.2 * ember
	if math.abs(skin.EmissiveStrength - want) > 0.03 then
		skin.EmissiveStrength = want
	end
end

function Glint.step()
	local phase = View.phase()
	if phase == "HeadStart" or phase == "Hunt" then
		local me = View.char()
		local lit = me and me:GetAttribute("Role") == "Survivor" and me:GetAttribute("Alive") and me:GetAttribute("LightOn")
		local beast = View.cryptid()
		if beast and beast.PrimaryPart and not beast:GetAttribute("Masked") then
			local light = lit and beam(beast.PrimaryPart.Position + V3(0, 2, 0)) or 0
			Glint.set(beast, light)
			if beast:GetAttribute("CryptidId") == "Mothman" then
				embers(beast, light)
			end
		end
		for _, goat in CollectionService:GetTagged("Goat") do
			if goat.PrimaryPart and goat:IsDescendantOf(workspace) then
				Glint.set(goat, lit and not goat:GetAttribute("Dead") and 0.8 * beam(goat.PrimaryPart.Position) or 0)
			end
		end
	end
	for model in known do
		if not model:IsDescendantOf(workspace) then
			known[model] = nil
		end
	end
end

return Glint
