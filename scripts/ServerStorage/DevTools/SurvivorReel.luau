--!nocheck
--[[ A bot shows every way a survivor moves, filmed from the side, always the same: to hold old moves against new ones. In a round, monster on "peace".
       Server:  _G.V = require(game.ServerStorage.DevTools.SurvivorReel:Clone())   V.ready()   then   V.drive("Walter", place)
       Client:  local V = require(game.ReplicatedStorage.SurvivorReel)   V.track("Walter", Vector3.new(1.5, 0.8, 11), 42)   V.track() ends it
     place = level ground with room along X (DevTools/Hand: H.open()). Works only in a copy made with art/source/tools/stage_copy.sh, the bot has to hold still.
     Your own body from outside: the lamp of your own eyes hangs in the air, that is the picture's fault and not the game's. ]]
local Run = game:GetService("RunService")
local V = {}
local X = Vector3.xAxis

function V.ready()
	local c = script:Clone()
	c.Name, c.Parent = "SurvivorReel", game.ReplicatedStorage
	return "ready"
end

function V.drive(name, at)
	local m = workspace[name]
	m:SetAttribute("Staged", true)
	local hum, root = m.Humanoid, m.PrimaryPart
	root.Anchored = false
	local said, t0 = {}, os.clock()
	local function part(n)
		table.insert(said, string.format("%.1f %s", os.clock() - t0, n))
	end
	local function go(p, speed, seconds)
		hum.WalkSpeed = speed
		local till = os.clock() + seconds
		while os.clock() < till do
			hum:MoveTo(p)
			task.wait(0.05)
		end
	end
	local function stop(seconds)
		hum:MoveTo(root.Position)
		task.wait(seconds)
	end
	local rp = RaycastParams.new()
	rp.FilterDescendantsInstances = { m }
	local g = workspace:Raycast(at - X * 16 + Vector3.new(0, 8, 0), Vector3.new(0, -60, 0), rp)
	local p = g.Position + Vector3.new(0, hum.HipHeight + root.Size.Y / 2 + 0.1, 0)
	hum:MoveTo(p)
	root.AssemblyLinearVelocity = Vector3.zero
	m:PivotTo(CFrame.lookAlong(p, X))
	local right, left = at + X * 80, at - X * 80
	part("stand") task.wait(1)
	part("walk") go(right, 10.5, 1.8)
	part("sprint") go(right, 17, 1.6)
	part("hard stop") stop(1)
	part("turn") go(left, 10.5, 1.6)
	m:SetAttribute("Crouch", true)
	part("creep") go(left, 6, 1.6) stop(0.8)
	m:SetAttribute("Crouch", nil)
	part("get up") task.wait(0.6)
	m:SetAttribute("Hurt", true)
	part("hurt") go(right, 8.5, 2) stop(1)
	m:SetAttribute("Hurt", nil)
	part("jump") hum.Jump = true task.wait(1)
	return table.concat(said, "  ")
end

function V.track(name, off, view)
	pcall(Run.UnbindFromRenderStep, Run, "Track")
	local lp = game:GetService("Players").LocalPlayer
	local old = workspace:FindFirstChild("TrackLamp")
	if old then
		old:Destroy()
	end
	for _, g in lp.PlayerGui:GetChildren() do -- only what was hidden here comes back
		if g:IsA("ScreenGui") and g:GetAttribute("Tracked") then
			g:SetAttribute("Tracked", nil)
			g.Enabled = true
		end
	end
	if not name then
		return
	end
	local m, y = workspace[name], nil
	local lamp = Instance.new("Part")
	lamp.Name, lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.Transparency, lamp.Size = "TrackLamp", true, false, false, 1, Vector3.one
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows, light.Parent = 40, 0.8, false, lamp
	lamp.Parent = workspace
	Run:BindToRenderStep("Track", 3000, function(dt)
		local c, p = workspace.CurrentCamera, m.PrimaryPart.Position
		y = y and y + (p.Y - y) * math.min(1, dt * 4) or p.Y -- smooth, or a jump can't be seen
		p = Vector3.new(p.X, y, p.Z)
		c.CFrame, c.FieldOfView = CFrame.lookAt(p + off, p + Vector3.new(0, -0.4, 0)), view or 45
		lamp.CFrame = CFrame.new(p + off * 0.6 + Vector3.new(0, 4, 0))
		for _, g in lp.PlayerGui:GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then
				g:SetAttribute("Tracked", true)
				g.Enabled = false
			end
		end
		for _, x in c:GetDescendants() do
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = 1
			end
		end
	end)
end
return V
