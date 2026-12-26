--[[ Flies Mothman the way a person would, to try his dive (Game/Dive, Client/Dive). Only in a playtest in Studio, after RoundBench:
       Server:  game.ServerStorage.DevTools.DiveBench:Clone().Parent = game.ReplicatedStorage
       Client:  return require(game.ReplicatedStorage.DiveBench).go({ seconds = 9 })
     He rises, flies towards the nearest person under the open sky, looks at them and presses the key. It prints what happens.
       after = 2   how long he flies first         off = 22   how far from them he stays in the air
       who = name  this one and nobody else        pick = false   only fly
     The other side, as a survivor against a bot (begin the round with peace = false):
       Client:  return require(game.ReplicatedStorage.DiveBench).under({ aside = "run" })
       aside = "run" or "walk"   out of the circle when it stops      lamp = true   throws what he can't stand as soon as he has picked me
       eye = true   seen from outside                                  far = 36, seconds = 40
     The camera is turned before the game's own camera step. Turned afterwards, the picture is right and everything that reads
     the camera is wrong: his arms hang across the screen and nobody is ever locked on. ]]
local RunService = game:GetService("RunService")
local FLAT = Vector3.new(1, 0, 1)
local lp = game.Players.LocalPlayer
local Inputs = game.ReplicatedStorage:WaitForChild("Inputs")
local dev = game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Dev")

local Bench = {}
Bench.look = nil
RunService:BindToRenderStep("DiveBench", Enum.RenderPriority.Camera.Value - 1, function()
	local v = Bench.look
	if v and v.PrimaryPart then
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, v.PrimaryPart.Position)
	end
end)
local function key()
	local a = Inputs.Cryptid.Ability
	a:Fire(true)
	task.wait(0.08)
	a:Fire(false)
end
Bench.key = key

function Bench.go(o)
	local c = lp.Character
	local root, hum = c.PrimaryPart, c.Humanoid
	local out = {}
	local function open(m)
		local p = RaycastParams.new()
		p.FilterDescendantsInstances, p.RespectCanCollide = { m, c }, true
		return not workspace:Raycast(m.PrimaryPart.Position, Vector3.new(0, 45, 0), p)
	end
	local function flat(m)
		return ((m.PrimaryPart.Position - root.Position) * FLAT).Magnitude
	end
	local v, d
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") == "Survivor" and m:GetAttribute("Alive") and m.PrimaryPart and (o.who == m.Name or not o.who and open(m)) then
			local x = flat(m)
			if not d or x < d then
				v, d = m, x
			end
		end
	end
	if not v then
		return "nobody outside"
	end
	if d > 45 then
		dev:FireServer("Go", v.PrimaryPart.Position + Vector3.new(0, 1, 32))
		task.wait(1)
	end
	key()
	local t, pressed, last, dived = os.clock(), 0, 0, nil
	while os.clock() - t < o.seconds do
		RunService.PreRender:Wait()
		local state, f = c:GetAttribute("Flight"), flat(v)
		Bench.look = state == "Up" and v or nil
		if state == "Up" then
			hum:Move(f > (o.off or 22) and (v.PrimaryPart.Position - root.Position) * FLAT / f or Vector3.zero, false)
			if o.pick ~= false and os.clock() - t > (o.after or 2) and os.clock() - pressed > 0.6 then
				pressed = os.clock()
				task.spawn(key)
				table.insert(out, `press, {f // 1} away, open sky {open(v)}`)
			end
		elseif state == "Dive" then
			dived = os.clock()
		end
		if os.clock() - last > (o.every or 0.2) then
			last = os.clock()
			table.insert(out, string.format("%.2f %s up %.1f away %.1f fast %.0f %s%s", os.clock() - t, tostring(state), root.Position.Y, f, root.AssemblyLinearVelocity.Magnitude, tostring(v:GetAttribute("ChainAs")), v:GetAttribute("Hurt") and " hurt" or ""))
		end
		if dived and os.clock() - dived > 2.6 then
			break
		end
	end
	Bench.look = nil
	return table.concat(out, "\n")
end

function Bench.under(o)
	local me = lp.Character
	local root, hum = me.PrimaryPart, me.Humanoid
	local function monster()
		for _, m in workspace:GetChildren() do
			if m:GetAttribute("Role") == "Cryptid" and m.PrimaryPart then
				return m
			end
		end
	end
	local m = monster()
	if not m then
		return "no monster"
	end
	local out, last, from, thrown, picked = {}, nil, os.clock(), false, nil
	local p = RaycastParams.new()
	p.FilterDescendantsInstances, p.RespectCanCollide = { m, me }, true
	local tries, at = 0, nil
	while tries < 24 and not at do -- somewhere near him under the open sky, on dry ground
		local a = tries * math.pi / 6
		local q = m.PrimaryPart.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * ((o.far or 36) + tries)
		local ground = workspace:Raycast(q + Vector3.new(0, 60, 0), Vector3.new(0, -120, 0), p)
		if ground and ground.Material ~= Enum.Material.Water and math.abs(ground.Position.Y - q.Y) < 9 and not workspace:Raycast(ground.Position + Vector3.new(0, 2, 0), m.PrimaryPart.Position - ground.Position, p) then
			at = ground.Position + Vector3.new(0, 3.4, 0)
		end
		tries += 1
	end
	if not at then
		return "nowhere near him under the open sky"
	end
	if o.lamp then
		dev:FireServer("Charm")
	end
	dev:FireServer("Go", at)
	task.wait(0.6)
	while os.clock() - from < (o.seconds or 40) and m.Parent do
		RunService.PreRender:Wait()
		Bench.look = not o.eye and m or nil
		if o.eye then
			workspace.CurrentCamera:SetAttribute("TestEye", CFrame.lookAt(root.Position + Vector3.new(26, 12, 22), root.Position + Vector3.new(0, 8, 0)))
		end
		local flight, sign = m:GetAttribute("Flight"), me:GetAttribute("ChainAs")
		local s = tostring(flight) .. " " .. tostring(sign) .. (me:GetAttribute("Hurt") and " hurt" or "")
		if s ~= last then
			last = s
			table.insert(out, string.format("%.2f %s, %.0f away, lands %.0f from me", os.clock() - from, s, (m.PrimaryPart.Position - root.Position).Magnitude, m:GetAttribute("DiveAt") and ((m:GetAttribute("DiveAt") - root.Position) * FLAT).Magnitude or -1))
		end
		if flight == "Dive" then
			picked = picked or os.clock()
			if o.lamp and not thrown and os.clock() - picked > 0.15 then
				thrown = true
				Inputs.Survivor.Stun:Fire(true)
				task.delay(0.1, Inputs.Survivor.Stun.Fire, Inputs.Survivor.Stun, false)
			end
		end
		if o.aside and m:GetAttribute("DiveAt") then
			if o.aside == "run" then
				Inputs.Survivor.Sprint:Fire(true)
			end
			if not Bench.since then
				Bench.since, Bench.way = os.clock(), root.CFrame.RightVector
			end
			if os.clock() - Bench.since > 0.28 then -- as quick as a person
				hum:Move(Bench.way, false)
			end
		else
			Bench.since = nil
		end
		if picked and not flight and os.clock() - picked > 2.6 then
			break
		end
	end
	Inputs.Survivor.Sprint:Fire(false)
	Bench.look = nil
	workspace.CurrentCamera:SetAttribute("TestEye", nil)
	return table.concat(out, "\n")
end
return Bench
