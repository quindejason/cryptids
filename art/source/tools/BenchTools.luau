
local L = game.Lighting
local rgb = Color3.fromRGB
local SS = game:GetService("ServerStorage")
local B = {}
function B.wear(look)
	local air = L:FindFirstChildOfClass("Atmosphere")
	local grade = L:FindFirstChild("Grade") or Instance.new("ColorCorrectionEffect") grade.Name = "Grade" grade.Parent = L
	local bloom = L:FindFirstChildOfClass("BloomEffect") bloom.Intensity, bloom.Size, bloom.Threshold = 0.5, 24, 1.6
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds", workspace.Terrain)
	L.EnvironmentDiffuseScale, L.EnvironmentSpecularScale = look.diffuse or 0.8, look.specular or 0.4
	L.Ambient, L.OutdoorAmbient, L.GeographicLatitude = look.ambient, look.outdoor, look.lat or 0
	L.ClockTime, L.Brightness, L.ExposureCompensation = look.clock, look.moon, look.exposure
	air.Offset, air.Glare = 0, 0
	air.Color, air.Decay, air.Haze, air.Density = look.fog, look.decay or look.fog:Lerp(rgb(0, 0, 0), 0.6), look.haze, look.density
	clouds.Enabled, clouds.Cover, clouds.Color, clouds.Density = look.cover > 0, look.cover, look.cloud, 0.35
	grade.Saturation, grade.TintColor, grade.Contrast = look.saturation, look.tint, look.contrast
	B.now = look
end
function B.day()
	B.torch(false)
	B.wear({ clock = 11, moon = 2.4, ambient = rgb(90, 90, 96), outdoor = rgb(140, 140, 146), density = 0.2, haze = 0.5, fog = rgb(190, 200, 210), cover = 0.4, cloud = rgb(255, 255, 255), saturation = 0, tint = rgb(255, 255, 255), contrast = 0, exposure = 0, diffuse = 0.6, specular = 0.5 })
end
function B.night(id)
	local body = game.ReplicatedStorage.Client.Night.Source:match("local Looks = (%b{})")
	local m = Instance.new("ModuleScript") m.Source = "local rgb = Color3.fromRGB return " .. body
	B.wear(require(m)[id])
end
function B.torch(on)
	local p = workspace:FindFirstChild("BenchTorch") or Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size, p.CastShadow = "BenchTorch", true, false, false, 1, Vector3.one * 0.1, false
	p:ClearAllChildren()
	local k = (B.now and B.now.torch or 1)
	for _, d in { { 46, 60, 5, rgb(255, 236, 204), true }, { 96, 24, 0.8, rgb(255, 232, 200), false } } do
		local s = Instance.new("SpotLight") s.Face, s.Angle, s.Range, s.Brightness, s.Color, s.Shadows, s.Enabled = Enum.NormalId.Front, d[1], d[2], d[3] * k, d[4], d[5], on == true s.Parent = p
	end
	p.Parent = workspace
	return p
end
local pr = RaycastParams.new() pr.FilterDescendantsInstances = { workspace.Terrain } pr.FilterType = Enum.RaycastFilterType.Include pr.IgnoreWater = true
B.z = 3000
function B.g(x, z) local h = workspace:Raycast(Vector3.new(x, 100, B.z + z), Vector3.new(0, -160, 0), pr) return h and h.Position.Y or 0 end
-- o: eye, ty (heights in the world), torch = false, fov, wait
function B.see(x, z, tx, tz, o)
	o = o or {}
	local a, b = Vector3.new(x, o.eye or B.g(x, z) + 5.2, B.z + z), Vector3.new(tx, o.ty or B.g(tx, tz) + 5, B.z + tz)
	local c = workspace.CurrentCamera
	c.FieldOfView = o.fov or 72
	c.CameraType = Enum.CameraType.Scriptable
	c.CFrame, c.Focus = CFrame.lookAt(a, b), CFrame.new(b)
	B.torch(o.torch ~= false).CFrame = CFrame.lookAt(a, b) * CFrame.new(0.5, -0.5, -0.4)
	task.wait(o.wait or 2.2)
	return "ok"
end
-- a house from inside, in the plan's own numbers: x, y, height over its ground
function B.at(house, x, y, h, tx, ty, th, o)
	o = o or {}
	local cf = workspace.Maps[B.map or "BigfootNew"].Scenery[house]:GetAttribute("At")
	local a, b = cf * Vector3.new(-x, h, y), cf * Vector3.new(-tx, th, ty)
	return B.see(a.X, a.Z - B.z, b.X, b.Z - B.z, { eye = a.Y, ty = b.Y, torch = o.torch, fov = o.fov or 78, wait = o.wait or 1.2 })
end
function B.load(id)
	local pack = game:GetObjects("rbxassetid://" .. id)[1]
	for _, s in pack:GetDescendants() do if s:IsA("ModuleScript") and s.Name ~= "BenchTools" then local o = SS.CinemaBuilders:FindFirstChild(s.Name) if o then o:Destroy() end s:Clone().Parent = SS.CinemaBuilders end end
end
local function run(fn)
	local c = SS.CinemaBuilders:Clone() c.Name = "Run" c.Parent = SS
	local ok, r = xpcall(function() return fn(c) end, function(e) return e .. "\n" .. debug.traceback() end)
	c:Destroy()
	return tostring(ok) .. " " .. tostring(r)
end
function B.sort(id, name, kit)
	local m = game:GetObjects("rbxassetid://" .. id)[1] m.Name = name
	if SS.ForgeRaw:FindFirstChild(name) then SS.ForgeRaw[name]:Destroy() end m.Parent = SS.ForgeRaw
	return run(function(c) return require(c.Forge).sort(m, kit) end)
end
function B.build(map, id, track)
	SS.ForgeKit:SetAttribute("Track", track and true or nil)
	local t = os.clock()
	return run(function(c) return require(c[map])(Vector3.new(0, 0, B.z), id) end) .. (" in %.0f s"):format(os.clock() - t)
end
return B
