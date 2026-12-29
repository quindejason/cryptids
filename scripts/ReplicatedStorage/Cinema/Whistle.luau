--[[ El Silbón's whistle. Every player hears their own (Brady, 28 Dec 2026, 21:16 ET: "For players they should each individually hear their own loudness and
     direction based on where he is, while el silbon should js hear the same whistle every time he whistles").
       a survivor      the legend's rule: loud means he is far away, faint means he is right behind you. How loud it is lies, the direction never does:
                       it comes from where he really is, and turns with your head
       El Silbón       always the same recording, just as loud, at the same pitch, from nowhere. It may never tell him how close somebody is
     For half a day it was the same for everybody. That was a misreading of his note: don't go back to it.
       from = his body, a part, and d = studs between him and whoever listens. Both nil for El Silbón himself ]]
local RunService = game:GetService("RunService")
local CLOSE = 14 -- it always sounds from this far away, so that only this file says how loud it is
local OWN = 0.3
local NEAR, TURN, FAR = 30, 75, 160 -- studs: faintest up to here, here the breathy recording hands over to the one with the echo, loudest from here on

local function level(d)
	if d < TURN then
		return "SilbonSoft", 0.3 + 0.3 * math.clamp((d - NEAR) / (TURN - NEAR), 0, 1)
	end
	return "SilbonLoud", 0.36 + 0.54 * math.clamp((d - TURN) / (FAR - TURN), 0, 1)
end

return function(Sounds, from, d)
	if not from then
		return Sounds.play("SilbonLoud", OWN, 1) -- 1: without a speed every play has a slightly different pitch
	end
	local spot = Instance.new("Part")
	spot.Name, spot.Anchored, spot.Transparency, spot.Size, spot.CastShadow = "Whistle", true, 1, Vector3.one, false
	spot.CanCollide, spot.CanQuery, spot.CanTouch = false, false, false
	local function follow()
		local eye = workspace.CurrentCamera.CFrame.Position
		local way = from.Position - eye
		spot.Position = eye + (way.Magnitude > 1 and way.Unit or Vector3.zAxis) * math.min(CLOSE, math.max(way.Magnitude, 1))
	end
	follow()
	spot.Parent = workspace
	local name, volume = level(d)
	local p = Sounds.at(name, spot, volume, 400) -- 400: at 14 studs nothing of it is lost yet
	local moving = RunService.PreRender:Connect(follow)
	task.delay(6, function()
		moving:Disconnect()
		spot:Destroy()
	end)
	return p
end
