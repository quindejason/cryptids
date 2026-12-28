--[[ El Silbón's whistle, for the ears of the survivors. It sounds just as loud from the other end of the village as from right behind you (Brady, 28 Dec 2026: it must
     not change with the distance, or it gives him away or tricks people). The direction is true: it comes from where he really is, and turns with your head.
       from = his body, a part (nil in a film: it has no direction there) ]]
local RunService = game:GetService("RunService")
local CLOSE = 14 -- it always sounds from this far away, so that only this file says how loud it is
local LOUD = 0.5

return function(Sounds, from)
	if not from then
		return Sounds.play("SilbonLoud", LOUD)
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
	local p = Sounds.at("SilbonLoud", spot, LOUD, 400) -- 400: at 14 studs nothing of it is lost yet
	local moving = RunService.PreRender:Connect(follow)
	task.delay(6, function()
		moving:Disconnect()
		spot:Destroy()
	end)
	return p
end
