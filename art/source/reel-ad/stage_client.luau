-- Filming in a playtest, client side: _G.A. A.cam(CFrame or function(seconds)) is where the picture is taken from, upright.
local Rep, Run, L, lp, V = game.ReplicatedStorage, game:GetService("RunService"), game.Lighting, game.Players.LocalPlayer, Vector3.new
_G.R = require(Rep:WaitForChild("RoundBench")) _G.H = _G.R.H _G.V = require(Rep:WaitForChild("Reel")) _G.M = require(Rep:WaitForChild("Handheld"))
local A = { fov = 62, shake = 1, line = {} } _G.A = A
A.View = require(Rep.Client.View)
local Ask = Rep:WaitForChild("AdAsk") function A.ask(...) return Ask:InvokeServer(...) end
function A.me() return lp.Character end
local torch = Instance.new("Part") torch.Anchored, torch.CanCollide, torch.CanQuery, torch.CanTouch, torch.Transparency, torch.Size, torch.Parent = true, false, false, false, 1, V(.1, .1, .1), workspace
local spot = Instance.new("SpotLight") spot.Angle, spot.Range, spot.Shadows, spot.Enabled, spot.Face, spot.Parent = 58, 60, true, false, Enum.NormalId.Front, torch A.spot = spot
local cc = Instance.new("ColorCorrectionEffect") cc.Enabled = false cc.Parent = L
function A.look(e, con, sat, tint) A.exp = e cc.Enabled = e ~= nil cc.Contrast, cc.Saturation, cc.TintColor = con or .1, sat or -.1, tint or Color3.new(1, 1, 1) end
function A.lamp(b, angle, colour) spot.Enabled = b ~= nil and b ~= false if b then spot.Brightness, spot.Angle, spot.Color = b, angle or 58, colour or Color3.fromRGB(255, 240, 215) end end
function A.cam(c) A.c, A.t = c, os.clock() end
function A.bare() for _, g in lp.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false if not g:GetAttribute("AdOff") then g:SetAttribute("AdOff", true) g:GetPropertyChangedSignal("Enabled"):Connect(function() if g.Enabled and A.c then g.Enabled = false end end) end end end game.UserInputService.MouseIconEnabled = false end
Run:BindToRenderStep("AdCam", Enum.RenderPriority.Last.Value + 50, function()
	if A.exp then L.ExposureCompensation = A.exp end
	if not A.c then return end
	local c, t, s = workspace.CurrentCamera, os.clock(), A.shake
	local cf = type(A.c) == "function" and A.c(t - A.t) or A.c
	if s > 0 then cf = cf * CFrame.Angles(math.rad((math.noise(t * .9, 1) + .4 * math.noise(t * 2.7, 2)) * 1.5 * s), math.rad((math.noise(t * .8, 5) + .4 * math.noise(t * 2.3, 6)) * 1.7 * s), math.rad(math.noise(t * .6, 9) * 1.2 * s)) end
	torch.CFrame = cf * CFrame.new(.6, -.7, 0)
	local v = c.ViewportSize
	c.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(A.fov / 2)) * v.Y / v.X))
	c.CFrame = cf * CFrame.Angles(0, 0, -math.pi / 2)
	local h = c:FindFirstChild("MonsterHands") if h then for _, p in h:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end end
	local me = lp.Character if me and me:GetAttribute("Role") == "Cryptid" then
		local m = me:GetAttribute("Masked") and me:FindFirstChild("Mask") or not me:GetAttribute("Masked") and me
		if m then for _, p in m:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = 0 end end end
	end
end)
Run.Stepped:Connect(function() local me = lp.Character if A.face and me and me.PrimaryPart then local p = me.PrimaryPart.Position if A.pin then p = V(A.pin.X, p.Y, A.pin.Z) end me.Humanoid.AutoRotate = false me.PrimaryPart.CFrame = CFrame.lookAt(p, V(A.face.X, p.Y, A.face.Z)) end end)
function A.off() A.c, A.face, A.pin = nil, nil, nil A.look(nil) A.lamp(nil) A.View.away = nil A.fov, A.shake = 62, 1 local me = lp.Character if me and me:FindFirstChildOfClass("Humanoid") then me.Humanoid.AutoRotate = true end end
function A.round(id, role, bots, peace) A.off() local s = tostring(_G.H.round(id, role, bots or 5, peace ~= false)) return s end
function A.town() local t = {} for _, m in workspace:GetChildren() do if m:GetAttribute("Role") == "Town" and m.PrimaryPart then t[#t + 1] = m.Name end end table.sort(t) return t end
function A.peace(on) _G.R.dev:FireServer("Set", "TestPeace", on) end
-- the Skinwalker learns somebody who stands at "at" + 9 d and folds. keep = names that are not taken
function A.become(at, d, keep, want)
	local me = lp.Character A.off() A.peace(false)
	local cool = (me:GetAttribute("AbilityReadyAt") or 0) - workspace:GetServerTimeNow() if cool > 0 then task.wait(math.min(cool + .2, 45)) end
	local who = want and workspace:FindFirstChild(want) if not who then for _, n in A.town() do if not table.find(keep or {}, n) then who = workspace[n] end end end
	_G.H.go(at, at + d * 10) task.wait(.4) A.ask("bot", who.Name, at + d * 9, -d, true)
	_G.V.eye(true) _G.V.quick = 12 _G.V.look(who.PrimaryPart.Position + V(0, 1.2, 0)) local id = who:GetAttribute("FaceId") local n = 0
	while (me:GetAttribute("Face" .. id) or 0) < 1 and n < 8 do task.wait(.2) n += .2 end
	local w = 0 while not me:GetAttribute("Masked") and w < 20 do Rep.Remotes.Action:FireServer("Ability", { face = id }) for _ = 1, 10 do task.wait(.25) w += .25 if me:GetAttribute("Masked") then break end end end
	_G.V.eye(false) A.peace(true) A.View.away = 1 return who.Name .. " " .. tostring(me:GetAttribute("Masked"))
end
-- level ground with "free" studs ahead and "wide" to both sides. score(eye, d, ray) says how good it is
function A.find(x0, z0, r, free, wide, score, seed, tries)
	local rp, ex = RaycastParams.new(), {} for _, x in workspace:GetChildren() do if x:FindFirstChildOfClass("Humanoid") then ex[#ex + 1] = x end end rp.FilterDescendantsInstances = ex
	local rng, best, sc = Random.new(seed or 1), nil, -1e9 local function ray(a, b) return workspace:Raycast(a, b, rp) end
	for i = 1, tries or 2500 do
		local x, z = x0 + rng:NextNumber(-r, r), z0 + rng:NextNumber(-r, r) local g = ray(V(x, 90, z), V(0, -130, 0))
		if g and g.Material ~= Enum.Material.Water and g.Normal.Y > .97 then
			local a = rng:NextNumber(0, 6.283) local d = V(math.cos(a), 0, math.sin(a)) local s, eye, ok = V(-d.Z, 0, d.X), g.Position + V(0, 5, 0), true
			for o = -wide, wide, math.max(wide / 3, 1) do for _, h in { -4, -1.5, 2 } do if ok and ray(eye + s * o + V(0, h, 0), d * free) then ok = false end end end
			for q = 5, free, 5 do if ok then local w = ray(eye + d * q + V(0, 3, 0), V(0, -14, 0)) if not w or math.abs(w.Position.Y - g.Position.Y) > .9 or w.Material == Enum.Material.Water then ok = false end end end
			if ok then local n = score(eye, d, ray) if n > sc then best, sc = { eye = eye, d = d, s = s }, n end end
		end
		if i % 200 == 0 then task.wait() end
	end
	return best, sc
end
return "ok"
