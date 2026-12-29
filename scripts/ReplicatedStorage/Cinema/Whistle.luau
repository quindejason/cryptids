--[[ El Silbón's whistle. Every player hears their own (Brady, 28 Dec 2026, 21:16 ET: "For players they should each individually hear their own loudness and
     direction based on where he is, while el silbon should js hear the same whistle every time he whistles").
       a survivor      the legend's rule: loud means he is far away, faint means he is right behind you. How loud it is lies, the direction never does:
                       it comes from where he really is, and turns with your head
       El Silbón       always just as loud, from nowhere. It may never tell him how close somebody is
     For half a day it was the same for everybody. That was a misreading of his note: don't go back to it.
     One recording for everybody and every distance, always at the same pitch, and the loudness glides with the distance, also while it sounds
     (Brady, 29 Dec 2026, 00:09 ET: "can you make the fainteness scale too like fluidly depending on distance?"). Until then a second, breathy recording
     took over within 75 studs: "kinda weird and airy as if they are on a bad mic". Don't bring it back.
       from = his body, a part, and ear = the body of whoever listens. Both nil for El Silbón himself ]]
local RunService = game:GetService("RunService")
local CLOSE = 14 -- it always sounds from this far away, so that only this file says how loud it is
local OWN = 0.3
local NEAR, FAR = 5, 180 -- studs: faintest at the first, loudest from the second on
local FAINT, LOUD = 0.16, 0.9 -- close by, wind and rain step back while he whistles (sung, in Client/Score)
local LASTS = 7.5 -- seconds, with the echo. The next one comes after eight

-- Equal steps for the ear: every stud changes it by the same part of a decibel (15 of them in all)
local function level(d)
	return LOUD * (FAINT / LOUD) ^ (1 - math.clamp((d - NEAR) / (FAR - NEAR), 0, 1))
end

local function whistle(Sounds, from, ear)
	if not (from and ear) then
		return Sounds.play("SilbonLoud", OWN, 1) -- 1: without a speed every play has a slightly different pitch
	end
	local spot = Instance.new("Part")
	spot.Name, spot.Anchored, spot.Transparency, spot.Size, spot.CastShadow = "Whistle", true, 1, Vector3.one, false
	spot.CanCollide, spot.CanQuery, spot.CanTouch = false, false, false
	local p, set
	local function follow()
		local eye = workspace.CurrentCamera.CFrame.Position
		local way = from.Position - eye
		spot.Position = eye + (way.Magnitude > 1 and way.Unit or Vector3.zAxis) * math.min(CLOSE, math.max(way.Magnitude, 1))
		if p and math.abs(p.Volume - set) < 0.002 then -- somebody else has touched it: a scare cuts every sound (Sounds.cut), and then it stays cut
			set = level((from.Position - ear.Position).Magnitude)
			p.Volume = set
		end
	end
	follow()
	spot.Parent = workspace
	set = level((from.Position - ear.Position).Magnitude)
	p = Sounds.at("SilbonLoud", spot, set, 400, 1) -- 400: at 14 studs nothing of it is lost yet
	local moving = RunService.PreRender:Connect(follow)
	task.delay(LASTS, function()
		moving:Disconnect()
		spot:Destroy()
	end)
	return p
end

return whistle
