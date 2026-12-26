--[[ El Silbón's rule, for the ears: a loud whistle means he is far away, a faint one means he is right behind you. How loud it is
     lies, but the direction is always true (Brady, 26 Dec 2026): it comes from where he really is, and turns with your head.
       d = studs between him and whoever listens. from = his body, a part (nil in a film: it has no direction there) ]]
local RunService = game:GetService("RunService")
local CLOSE = 14 -- it always sounds from this far away, so that only this file says how loud it is

return function(Sounds, d, from)
	local far = math.clamp((d - 30) / 130, 0, 1)
	local name, volume = far < 0.35 and "SilbonSoft" or "SilbonLoud", far < 0.35 and 0.1 + 0.45 * far or 0.2 + 0.7 * far
	if not from then
		return Sounds.play(name, volume)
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
	local p = Sounds.at(name, spot, volume, 400) -- 400: at 14 studs nothing of it is lost yet
	local moving = RunService.PreRender:Connect(follow)
	task.delay(6, function()
		moving:Disconnect()
		spot:Destroy()
	end)
	return p
end
