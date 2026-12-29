-- What lies over the whole picture: dark corners, film grain, frost, and the
-- red that closes in when the cryptid is near.
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Film = require(script.Parent.Film)
local Score = require(script.Parent.Score)
local Moves = require(game:GetService("ReplicatedStorage").Shared.Moves)
local Art = View.Art

local Lens = { near = 0 } -- hitAt: when it struck me (Effects)
local FLASH = 1.1 -- seconds until the red of a hit is down to what stays while hurt
local gui = View.screen("Lens", 1, true)
local function corners(color)
	return View.image(gui, Art.Vignette, { Size = UDim2.fromScale(1, 1), ImageColor3 = color, ImageTransparency = 1 })
end
local dark, frost, red = corners(View.Black), corners(Color3.fromRGB(206, 224, 244)), corners(Color3.fromRGB(120, 8, 4))
-- Frost grows in from the edges: 0 none, 1 around the edge, 2 most of it, 3 all of it. The Wendigo does this to whoever it kills.
local ice = {}
for i, id in Art.Frost do
	ice[i] = View.image(gui, id, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 })
end
local function freeze(v)
	for i, picture in ice do
		picture.ImageTransparency = 1 - math.clamp(v - i + 1, 0, 1) * (i < 2 and 1 - math.clamp(v - i, 0, 1) or 1) -- the second stays under the third: that one took some frames to show, and the picture was clear again just before the black (29 Dec 2026)
	end
end
-- How far a kill has frozen the picture: nothing until the antlers hit the ground, then the edges, for they see it from outside now (Client/KillCam). In the last moment all of it.
local ICES = 0.45
local function frozen(t)
	local over = t - (Moves.seconds("Wendigo") - ICES)
	return math.min(3, t < 0.7 and 0 or math.min(1.08, 9 * (t - 0.7)) + 2 * math.clamp(over / ICES, 0, 1) ^ 1.6)
end
-- The Yeti's hair falls over his eyes when he runs downhill (Config Downhill): two curtains, the near one longer and slower
local hair, fallen, swing = {}, 0, 0
for i, o in { { 1.12, 1.15, Color3.fromRGB(74, 62, 54) }, { 1.35, 1.62, Color3.fromRGB(132, 116, 102) } } do
	hair[i] = View.image(gui, Art.Hair, { Size = UDim2.fromScale(o[1], o[2]), AnchorPoint = Vector2.new(0.5, 0), ImageColor3 = o[3], Visible = false })
end
local function curtain(dt, char)
	local down = char ~= nil and char:GetAttribute("HairDown") == true and View.phase() == "Hunt"
	fallen = View.ease(fallen, down and 1 or 0, down and 6 or 4, dt)
	local v = down and char.PrimaryPart and workspace.CurrentCamera.CFrame:VectorToObjectSpace(char.PrimaryPart.AssemblyLinearVelocity) or Vector3.zero
	swing = View.ease(swing, math.clamp(-v.X / 20, -1, 1), 3, dt)
	local t = os.clock()
	for i, h in hair do
		h.Visible = fallen > 0.01
		h.Position = UDim2.fromScale(0.5 + 0.03 * swing * i + 0.008 * math.sin(t * 5.1 + i), -h.Size.Y.Scale * (1 - fallen) - 0.05 + 0.025 * math.sin(t * (8.6 - i)) * fallen)
		h.Rotation = 2.4 * swing * i + 0.7 * math.sin(t * 4.3 + i * 2)
	end
end
Lens.iced = 0
local caughtAt, freedAt -- every black there is lies over the ice, so it may stay longer: one frame without it before the black showed (29 Dec 2026)
local over = View.screen("Grain", 30, true) -- above the story screens too
local grain = View.image(over, Art.Grain, { Size = UDim2.new(1, 256, 1, 256), ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(256, 256), ImageTransparency = 1 })

local now = { dark = 0, frost = 0, red = 0, grain = 0 }
local moveAt = 0
local Grain = { Pick = 0.16, Roll = 0.16, Cutscene = 0.24, Results = 0.16 }

function Lens.step(dt)
	local phase, survivor, alive = View.phase(), View.role() == "Survivor", View.alive()
	local want = { dark = 0.5, frost = 0, red = 0, grain = Grain[phase] or 0.07 }
	Lens.near = 0
	local closing = View.closing -- the closing film: nobody is hurt, cold or near him any more
	if closing then
		want.dark, want.grain = 0.6, 0.16
	elseif View.hunting() then
		want.dark = survivor and 0.55 or 0.72 -- people see little enough
		if Eyes.watching then
			want.grain = 0.2
		end
		if survivor and alive then
			local monster, me = View.cryptid(), View.char().PrimaryPart
			if phase == "Hunt" and monster and me and not View.State:GetAttribute("Ending") then
				Lens.near = math.clamp(1 - ((monster.PrimaryPart.Position - me.Position).Magnitude - 12) / 62, 0, 1)
				if Score.secret() or monster:GetAttribute("Masked") then
					Lens.near = 0
				end
			end
			-- A warning at the edge, no curtain: it hid the monster it warned of (Brady's picture, 29 Dec 2026; before: 0.2 + 0.16 and 0.34 + 0.12)
			want.red = Lens.near * (0.1 + 0.09 * math.abs(math.sin(os.clock() * (2.4 + 2 * Lens.near))))
			if View.char():GetAttribute("Hurt") then -- the next hit kills
				want.red = math.max(want.red, 0.2 + 0.07 * math.sin(os.clock() * 3.2))
			end
			if (View.char():GetAttribute("ChilledUntil") or 0) > workspace:GetServerTimeNow() then
				want.frost = 0.75
			end
			if View.char():GetAttribute("BeingKilled") then
				want.red = 0.24 -- only the edges, so they still see what it does
			end
		elseif survivor and not Eyes.watching then
			want.red = 1
		elseif View.char() and View.char():GetAttribute("Hunger") == "On" and not Eyes.watching then
			want.dark = 0.8 -- the rest of it: Client/Night
		end
	elseif phase == "Cutscene" then
		want.dark = 0.85
	end
	local me = View.char()
	if survivor and alive and not closing and me:GetAttribute("BeingKilled") and View.State:GetAttribute("Cryptid") == "Wendigo" then
		caughtAt, freedAt = caughtAt or os.clock(), nil
		Lens.iced = frozen(os.clock() - caughtAt)
		want.red = 0
	elseif caughtAt then -- let go, and whether dead or saved shows a moment later: until then the ice stays as it is
		freedAt = freedAt or os.clock()
		local held, dead = os.clock() - freedAt, closing or not alive
		if held < 0.15 or dead and (held < 0.9 or not closing and not Eyes.watching and View.hunting()) then -- it holds, and is gone behind the black
			Lens.iced, want.red = dead and 3 or Lens.iced, 0
		else
			caughtAt = nil
			Lens.iced = dead and 0 or Lens.iced
		end
	elseif closing then
		Lens.iced = 0
	else
		Lens.iced = View.ease(Lens.iced, phase == "Cutscene" and Film.ice or 0, phase == "Cutscene" and 30 or 3, dt)
	end
	freeze(Lens.iced)
	for k, v in want do
		now[k] = View.ease(now[k], v, k == "red" and 7 or 3, dt)
	end
	-- The hit itself (Brady, 26 Dec 2026: "redness on the screen"): red from the edges at once, and it runs off within a second, so
	-- that the way out can be seen. The faint red that stays says "hurt" (above).
	local hit = survivor and alive and not closing and Lens.hitAt and (os.clock() - Lens.hitAt) / FLASH or 1
	local flash = hit < 1 and (1 - hit) ^ 1.6 or 0
	now.red = math.max(now.red, 0.95 * flash)
	local wide = 1.35 - 0.35 * math.clamp((now.red - 0.28) / 0.3, 0, 1) -- the faint one keeps to the very edge, a hit and a kill come in all the way
	red.Size, red.Position = UDim2.fromScale(wide, wide), UDim2.fromScale(0.5 - wide / 2, 0.5 - wide / 2)
	red.ImageColor3 = Color3.fromRGB(120, 8, 4):Lerp(Color3.fromRGB(196, 16, 10), flash)
	dark.ImageTransparency, frost.ImageTransparency, red.ImageTransparency = 1 - now.dark, 1 - now.frost, 1 - now.red
	grain.ImageTransparency = 1 - now.grain
	curtain(dt, not closing and View.role() == "Cryptid" and not Eyes.watching and me or nil)
	if os.clock() > moveAt then
		moveAt = os.clock() + 1 / 18
		grain.Position = UDim2.fromOffset(-math.random(0, 255), -math.random(0, 255))
	end
end

return Lens
