-- strip.luau : the test floor for walking. Not part of the game: run it with execute_luau in the CLIENT of your own play session.
-- Before it, on the server: Game attribute TestHold = true, and copies of Client, Shared and Cinema in ReplicatedStorage.Lab.
-- shared.edit(module, {{old, new}, ...}) changes a script of the copy, shared.probe(lab, id, speed) measures how smoothly the knees, hips and hands turn ("jerk"),
-- shared.strip / rows show one step as a row of figures, shared.stops shows a stop, shared.stopTrace lists it frame by frame. The rows run from right to left.

---------- edit
local lab = game.ReplicatedStorage.Lab
shared.edit = function(m, list)
	local src = m.Source
	for i, e in list do
		local a, b = src:find(e[1], 1, true)
		assert(a, "not found " .. i)
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	local c = Instance.new("ModuleScript") c.Name = m.Name c.Source = src
	local p = m.Parent m:Destroy() c.Parent = p
end
shared.edit(lab.Client.Motion, {
	{ "(self.leg * 0.97) ^ 2 - far * far)), 0, 0.2 * self.hip)", "(self.leg * 0.94) ^ 2 - far * far)), 0, 0.2 * self.hip)" },
	{ [=[		local r1, r2, shin = self:solve(f, goal, pole)
]=], [=[		if spec.pace then -- a leg never locks quite straight: that is where knees snap
			local h = self.D.LowerTorso * self.pivot[f[1]]
			local d, soft, most = (goal - h).Magnitude, self.leg * 0.95, self.leg * 0.99
			if d > soft then
				goal = h + (goal - h).Unit * (soft + (most - soft) * (1 - exp((soft - d) / (most - soft))))
			end
		end
		local r1, r2, shin = self:solve(f, goal, pole)
]=] },
	{ [=[smooth(0, 0.34, t) * (1 - smooth(0.6, 1, t) ^ 1.3), wade)
		end]=], [=[smooth(0, 0.34, t) * (1 - smooth(0.6, 1, t) ^ 1.3), wade)
		end
		if spec.pace then
			k = mix(t, t * t * (3 - 2 * t), 0.9)
		end]=] },
})
local S = require(lab.Shared.Moves).ElSilbon
S.stance, S.runs = 0.38, { 0.7, 1.6 }
return shared.probe(lab, "ElSilbon", 16.5) .. "\n" .. shared.probe(lab, "ElSilbon", 8)

---------- probe
local RS = game.ReplicatedStorage
local lab = RS:WaitForChild("Lab", 20)
shared.probe = function(where, id, top)
	local Motion = require(where.Client.Motion)
	local c = RS.Cryptids[id]:Clone()
	c.HumanoidRootPart.Anchored = true
	c.Parent = workspace
	local slab = workspace:FindFirstChild("LabSlab") or Instance.new("Part") slab.Name = "LabSlab" slab.Size = Vector3.new(400, 2, 400) slab.Anchored = true slab.Position = Vector3.new(0, 899, 0) slab.Parent = workspace
	local tall = c:GetAttribute("Tall") or 5
	local root = c.HumanoidRootPart
	local z, v, dt = 150, 0, 1 / 60
	root.CFrame = CFrame.new(0, 900 + tall, z)
	local m = Motion.new(c, id)
	local log = {}
	local n = 0
	for i = 1, 420 do
		local t = i * dt
		local want = t > 0.5 and t < 5.5 and top or 0
		v = want > v and math.min(want, v + 90 * dt) or math.max(want, v - 120 * dt)
		z -= v * dt
		root.CFrame = CFrame.new(0, 900 + tall, z)
		m:update(dt)
		local D, p = m.D, m.pivot
		local function ang(a, b) return math.deg(math.acos(math.clamp(a.Unit:Dot(b.Unit), -1, 1))) end
		local row = { t = t }
		for _, s in { "Left", "Right" } do
			local h, k, a = D.LowerTorso * p[s .. "Hip"], D[s .. "UpperLeg"] * p[s .. "Knee"], D[s .. "LowerLeg"] * p[s .. "Ankle"]
			row[s .. "knee"] = ang(k - h, a - k)
			local th = k - h row[s .. "hip"] = math.deg(math.atan2(-th.Z, -th.Y))
			local sh, el, wr = D.UpperTorso * p[s .. "Shoulder"], D[s .. "UpperArm"] * p[s .. "Elbow"], D[s .. "LowerArm"] * p[s .. "Wrist"]
			local u = el - sh row[s .. "arm"] = math.deg(math.atan2(-u.Z, -u.Y))
			row[s .. "elbow"] = ang(el - sh, wr - el)
			local f = m.feet[s == "Left" and 1 or 2] row[s .. "pitch"] = f.pitch
			row[s .. "ankleUp"] = a.Y + tall
		end
		row.hipY = (D.LowerTorso * p.LeftHip).Y + tall
		local lx = D.UpperTorso.LookVector row.trunk = math.deg(math.asin(math.clamp(-lx.Y, -1, 1)))
		local hd = D.Head.LookVector row.headYaw = math.deg(math.atan2(-hd.X, -hd.Z)) row.headPitch = math.deg(math.asin(hd.Y))
		row.phase = m.phase
		log[i] = row
	end
	c:Destroy()
	local out = { id .. " at " .. top }
	for _, k in { "Leftknee", "Rightknee", "Lefthip", "Leftarm", "Rightarm", "Leftelbow", "Leftpitch", "LeftankleUp", "hipY", "trunk", "headYaw", "headPitch" } do
		local lo, hi, vmax, amax, at = 1e9, -1e9, 0, 0, 0
		for i = 150, 330 do local x = log[i][k] lo, hi = math.min(lo, x), math.max(hi, x) end
		for i = 150, 330 do
			local a, b, d = log[i - 1][k], log[i][k], log[i + 1][k]
			vmax = math.max(vmax, math.abs(d - b) * 60)
			local acc = math.abs(d - 2 * b + a)
			if acc > amax then amax, at = acc, log[i].phase end
		end
		local s0 = 0 local s0t = 0
		for i = 25, 90 do local a, b, d = log[i - 1][k], log[i][k], log[i + 1][k] local acc = math.abs(d - 2 * b + a) if acc > s0 then s0, s0t = acc, log[i].t end end
		table.insert(out, string.format("%-12s %7.2f..%7.2f  fastest %6.0f/s  jerk %5.2f at ph %.2f | start jerk %5.2f at %.2fs", k, lo, hi, vmax, amax, at, s0, s0t))
	end
	return table.concat(out, "\n")
end
return shared.probe(RS, "ElSilbon", 16.5) .. "\n\nNEW " .. shared.probe(lab, "ElSilbon", 16.5)

---------- trace
local lab = game.ReplicatedStorage.Lab
shared.trace = function(id, top, from, to, cols)
	local RS = game.ReplicatedStorage
	local Motion = require(lab.Client.Motion)
	local c = RS.Cryptids[id]:Clone() c.HumanoidRootPart.Anchored = true c.Parent = workspace
	local tall, root = c:GetAttribute("Tall") or 5, c.HumanoidRootPart
	local z, v, dt = 150, 0, 1 / 60
	root.CFrame = CFrame.new(0, 900 + tall, z)
	local m = Motion.new(c, id)
	local out = {}
	for i = 1, to do
		local want = i > 30 and top or 0
		v = math.min(want, v + 90 * dt)
		z -= v * dt
		root.CFrame = CFrame.new(0, 900 + tall, z)
		m:update(dt)
		if i >= from then
			local D, p = m.D, m.pivot
			local h, k, a = D.LowerTorso * p.LeftHip, D.LeftUpperLeg * p.LeftKnee, D.LeftLowerLeg * p.LeftAnkle
			local knee = math.deg(math.acos(math.clamp((k - h).Unit:Dot((a - k).Unit), -1, 1)))
			local f = m.feet[1]
			table.insert(out, string.format("%d ph%.2f %s knee %5.1f reach %.2f az %5.2f ay %4.2f pitch %4.0f hip %.2f", i, m.phase, f.swing and "sw" or "st", knee, (f.goal - h).Magnitude / m.leg, a.Z, a.Y + tall, f.pitch, h.Y + tall))
		end
	end
	c:Destroy()
	return "leg " .. m.leg .. " hip " .. m.hip .. "\n" .. table.concat(out, "\n")
end
return shared.trace("ElSilbon", 16.5, 28, 100)

---------- strip
local RS, Lighting, Run = game.ReplicatedStorage, game.Lighting, game:GetService("RunService")
local lab = RS.Lab
shared.strip = function(id, top, count, opts)
	opts = opts or {}
	local Motion = require(lab.Client.Motion)
	local folder = workspace:FindFirstChild("LabStrip") if folder then folder:Destroy() end
	folder = Instance.new("Folder") folder.Name = "LabStrip" folder.Parent = workspace
	local gap = opts.gap or 11
	for n = 1, count do
		local c = RS.Cryptids[id]:Clone()
		for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true p.CanCollide = false end end
		local tall, root = c:GetAttribute("Tall") or 5, c.HumanoidRootPart
		c.Parent = folder
		local z, v, dt = 150, 0, 1 / 60
		root.CFrame = CFrame.new(0, 900 + tall, z)
		local m = Motion.new(c, id) m.preview = true
		local target = (n - 1) / count
		if opts.act then
			for i = 1, 40 do m:update(dt) end
			m:play(opts.act)
			for i = 1, math.floor(opts.times[n] * 60) do m:update(dt) end
		else
			for i = 1, 600 do
				v = math.min(top, v + 90 * dt) z -= v * dt
				root.CFrame = CFrame.new(0, 900 + tall, z)
				m:update(dt)
				if i > 240 and math.abs((m.phase - target + 0.5) % 1 - 0.5) < 0.02 then break end
			end
		end
		local x = opts.front and (n - 1) * gap or 0
		local move = opts.front and CFrame.new((n - (count + 1) / 2) * gap, 0, -z) or CFrame.new(0, 0, (n - (count + 1) / 2) * gap - z)
		for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = move * p.CFrame end end
	end
end
if shared.labLight then shared.labLight:Disconnect() end
pcall(function() Run:UnbindFromRenderStep("scout") end)
for _, g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
shared.cam = { CFrame.lookAt(Vector3.new(70, 906, 0), Vector3.new(0, 904.8, 0)), 34 }
Run:BindToRenderStep("scout", 3010, function()
	local cam = workspace.CurrentCamera cam.CameraType = Enum.CameraType.Scriptable cam.CFrame, cam.FieldOfView = shared.cam[1], shared.cam[2]
	Lighting.Brightness = 3 Lighting.ClockTime = 13 Lighting.Ambient = Color3.fromRGB(140, 140, 140) Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150) Lighting.FogEnd = 1e5 Lighting.ExposureCompensation = 0.3
	for _, e in Lighting:GetChildren() do if e:IsA("PostEffect") then e.Enabled = false elseif e:IsA("Atmosphere") then e.Density = 0 end end
end)
shared.strip("ElSilbon", 16.5, 8)
task.wait(1)
return "ok"

---------- rows
local M = require(game.ReplicatedStorage.Lab.Shared.Moves)
M.Wendigo.arms.pump, M.Wendigo.arms.run, M.Wendigo.arms.shoulder = -4, 19, { -2, 0, 3 }
M.Krampus.arms.pump, M.Krampus.arms.run = 4, 15
-- two rows: running in front, walking behind
shared.rows = function(id, a, b, gap)
	shared.strip(id, a, 7, { gap = gap }) local f = workspace.LabStrip f.Name = "Row1"
	shared.strip(id, b, 7, { gap = gap }) local g = workspace.LabStrip
	for _, c in f:GetChildren() do for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CFrame.new(0, -13, 0) * p.CFrame end end end
	f.Parent = g workspace.LabSlab.Transparency = 0.6
end
shared.cam = { CFrame.lookAt(Vector3.new(80, 899, 0), Vector3.new(0, 899, 0)), 30 }
shared.rows("Wendigo", 17, 8, 11.5) task.wait(0.6) return "ok"

---------- stops
shared.live:Disconnect() workspace.Live:Destroy()
local lab = game.ReplicatedStorage.Lab
shared.edit(lab.Client.Motion, {
	{ [=[			f.swing.t += dt / (wide and 0.17 or 0.3)
			f.land = spec.wade and f.land and f.land:Lerp(home, 1 - exp(-12 * dt)) or home
]=], [=[			f.swing.t += dt / (wide and 0.17 or spec.pace and 0.24 or 0.3)
			f.land = spec.wade and f.land and f.land:Lerp(home, 1 - exp(-12 * dt)) or home
			if spec.pace and not wide and f.swing.first then -- it stopped in the middle of a step: the foot goes down close to where it is
				local off = (f.pos - home) * V3(1, 0, 1)
				f.swing.off = f.swing.off or off.Unit * min(off.Magnitude, self.leg * 0.19)
				f.land = home + f.swing.off
			end
]=] },
})
shared.stops = function(id, top, run, every, count)
	local Motion = require(lab.Client.Motion)
	local folder = workspace:FindFirstChild("LabStrip") if folder then folder:Destroy() end
	folder = Instance.new("Folder") folder.Name = "LabStrip" folder.Parent = workspace
	for n = 1, count do
		local c = game.ReplicatedStorage.Cryptids[id]:Clone()
		for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true p.CanCollide = false end end
		local tall, root = c:GetAttribute("Tall"), c.HumanoidRootPart c.Parent = folder
		local z, v, dt = 100, 0, 1 / 60 root.CFrame = CFrame.new(0, 900 + tall, z)
		local m = Motion.new(c, id) m.preview = true
		for i = 1, run + (n - 1) * every do
			v = i > run and math.max(0, v - 100 * dt) or math.min(top, v + 90 * dt) z -= v * dt
			root.CFrame = CFrame.new(0, 900 + tall, z) m:update(dt)
		end
		for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CFrame.new(0, 0, (n - (count + 1) / 2) * 9 - z) * p.CFrame end end
	end
end
shared.cam = { CFrame.lookAt(Vector3.new(70, 906, 0), Vector3.new(0, 905, 0)), 27 }
shared.stops("ElSilbon", 16.5, 200, 5, 8) task.wait(0.4) return "ok"

---------- stopTrace
if shared.live then shared.live:Disconnect() end
local f = workspace:FindFirstChild("Live") if f then f:Destroy() end
local lab = game.ReplicatedStorage.Lab
shared.stopTrace = function(id, top, run, print_)
	local Motion = require(lab.Client.Motion)
	local c = game.ReplicatedStorage.Cryptids[id]:Clone() c.HumanoidRootPart.Anchored = true c.Parent = workspace
	local tall, root = c:GetAttribute("Tall"), c.HumanoidRootPart
	local z, v, dt = 150, 0, 1 / 60 root.CFrame = CFrame.new(0, 900 + tall, z)
	local m = Motion.new(c, id)
	local worst, high, out = 0, 0, {}
	for i = 1, run + 45 do
		v = i > run and math.max(0, v - 100 * dt) or math.min(top, v + 90 * dt) z -= v * dt
		root.CFrame = CFrame.new(0, 900 + tall, z) m:update(dt)
		if i > run - 2 then
			for k = 1, 2 do local ft = m.feet[k] local g = ft.pos - root.Position
				if -g.Z > worst then worst = -g.Z end high = math.max(high, ft.up or 0)
				if print_ and k == print_ then table.insert(out, string.format("%d v%.1f %s t%.2f ahead %.2f up %.2f pitch %.0f land %.2f moving %s", i - run, v, ft.swing and "sw" or "st", ft.swing and ft.swing.t or 0, -g.Z, ft.up or 0, ft.pitch, ft.land and -(ft.land - root.Position).Z or 0, tostring(m.moving))) end
			end
		end
	end
	c:Destroy()
	return string.format("%s run %d: furthest ahead %.2f, highest %.2f", id, run, worst, high) .. "\n" .. table.concat(out, "\n")
end
local r = {}
for run = 200, 240, 5 do table.insert(r, (shared.stopTrace("ElSilbon", 16.5, run))) end
return table.concat(r, "")
