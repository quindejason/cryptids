-- What lies over the whole picture: dark corners, film grain, frost, and the
-- red that closes in when the cryptid is near.
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Art = View.Art

local Lens = { near = 0 }
local gui = View.screen("Lens", 1, true)
local function corners(color)
	return View.image(gui, Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = color, ImageTransparency = 1 })
end
local dark, frost, red = corners(View.Black), corners(Color3.fromRGB(206, 224, 244)), corners(Color3.fromRGB(120, 8, 4))
local over = View.screen("Grain", 30, true) -- above the story screens too
local grain = View.image(over, Art.Grain, { Size = UDim2.new(1, 256, 1, 256), ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(256, 256), ImageTransparency = 1 })

local now = { dark = 0, frost = 0, red = 0, grain = 0 }
local moveAt = 0
local Grain = { Pick = 0.16, Roll = 0.16, Cutscene = 0.24, Results = 0.16 }

function Lens.step(dt)
	local phase, survivor, alive = View.phase(), View.role() == "Survivor", View.alive()
	local want = { dark = 0.5, frost = 0, red = 0, grain = Grain[phase] or 0.07 }
	Lens.near = 0
	if View.hunting() then
		want.dark = 0.72
		if Eyes.watching then
			want.grain = 0.2
		end
		if survivor and alive then
			local monster, me = View.cryptid(), View.char().PrimaryPart
			if phase == "Hunt" and monster and me then
				Lens.near = math.clamp(1 - ((monster.PrimaryPart.Position - me.Position).Magnitude - 12) / 62, 0, 1)
			end
			want.red = Lens.near * (0.45 + 0.3 * math.abs(math.sin(os.clock() * (2.4 + 2 * Lens.near))))
			if View.char():GetAttribute("BeingKilled") then
				want.red = 1
			end
			local warmth = View.char():GetAttribute("Warmth")
			want.frost = warmth and math.clamp(1 - warmth / 0.45, 0, 1) * 0.6 or 0
		elseif survivor and not Eyes.watching then
			want.red = 1
		end
	elseif phase == "Cutscene" then
		want.dark = 0.85
	end
	for k, v in want do
		now[k] = View.ease(now[k], v, k == "red" and 7 or 3, dt)
	end
	dark.ImageTransparency, frost.ImageTransparency, red.ImageTransparency = 1 - now.dark, 1 - now.frost, 1 - now.red
	grain.ImageTransparency = 1 - now.grain
	if os.clock() > moveAt then
		moveAt = os.clock() + 1 / 18
		grain.Position = UDim2.fromOffset(-math.random(0, 255), -math.random(0, 255))
	end
end

return Lens
