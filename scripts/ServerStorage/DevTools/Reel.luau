--!nocheck
--[[ Plays by itself in front of the camera, so that a round can be filmed from both sides (video_capture, 30 s at a time).
       Client, after RoundBench:  _G.V = require(game.ReplicatedStorage.Reel)
     V.hunt({ seconds = 24, ability = 5 })     as the monster: runs after the nearest survivor, hits, uses the ability after so many seconds
     V.run({ seconds = 20, to = { p1, p2 }, back = 6 })  as a survivor: runs from place to place, looks back after so many seconds, spare = key pressed when he is close
     V.follow(route, { speed })                walks a route, looking where it goes ]]
local V = {}
local Run, Paths = game:GetService("RunService"), game:GetService("PathfindingService")
local lp, Rep = game.Players.LocalPlayer, game.ReplicatedStorage
local FLAT = Vector3.new(1, 0, 1)
local aim -- where the camera looks, softly

function V.eye(on)
	Run:UnbindFromRenderStep("ReelEye")
	if on then
		local look
		Run:BindToRenderStep("ReelEye", Enum.RenderPriority.Camera.Value - 1, function(dt)
			local c = workspace.CurrentCamera
			look = look or c.CFrame.LookVector
			if aim then
				look = look:Lerp((aim - c.CFrame.Position).Unit, 1 - math.exp(-dt * (V.quick or 5))).Unit
			end
			c.CFrame = CFrame.lookAlong(c.CFrame.Position, look)
		end)
	end
end
local function key(context, action)
	local a = Rep.Inputs[context][action]
	a:Fire(true)
	task.delay(0.12, function()
		a:Fire(false)
	end)
end
local function route(from, to, wide)
	local p = Paths:CreatePath({ AgentRadius = wide or 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 6 })
	pcall(p.ComputeAsync, p, from, to)
	return p.Status == Enum.PathStatus.Success and p:GetWaypoints() or nil
end
function V.near(role, whole)
	local me, best, far = lp.Character.PrimaryPart.Position, nil, 1e9
	for _, m in workspace:GetChildren() do
		if m ~= lp.Character and m:GetAttribute("Role") == role and m.PrimaryPart and (m:GetAttribute("Alive") ~= false) and m.Humanoid.Health > 0 and not (whole and m:GetAttribute("Hurt")) then
			local d = (m.PrimaryPart.Position - me).Magnitude
			if d < far then
				best, far = m, d
			end
		end
	end
	return best, far
end
local function walk(way, i, me) -- the next point of a route, and the way there
	while way and way[i] and ((way[i].Position - me) * FLAT).Magnitude < 3.5 do
		i += 1
	end
	return i, way and way[i]
end
function V.hunt(o)
	local c, hum = lp.Character, lp.Character.Humanoid
	local from, way, i, planned, struck, used, log = os.clock(), nil, 2, 0, 0, false, {}
	local reach = o.reach or 9
	V.eye(true)
	local who
	while os.clock() - from < o.seconds do
		local t = os.clock() - from
		local d
		who, d = V.near("Survivor")
		if not who then
			break
		end
		local me, at = c.PrimaryPart.Position, who.PrimaryPart.Position
		if t - planned > 0.7 or not way then
			planned = t
			task.spawn(function()
				local w = route(me, at, 2.6)
				if w then
					way, i = w, 2
				end
			end)
		end
		local dir = (at - me) * FLAT
		if d > 9 then
			local nexti, p = walk(way, i, me)
			i = nexti
			if p then
				dir = (p.Position - me) * FLAT
				if p.Action == Enum.PathWaypointAction.Jump then
					hum.Jump = true
				end
			end
		end
		aim = d < 60 and at + Vector3.new(0, 0.5, 0) or me + dir.Unit * 30 + Vector3.new(0, 3, 0)
		hum:Move(not c:GetAttribute("Killing") and d > 4 and dir.Magnitude > 0.1 and dir.Unit or Vector3.zero, false)
		if o.ability and not used and t > o.ability and d < (o.range or 34) then
			used = true
			key("Cryptid", "Ability")
			table.insert(log, string.format("ability %.1f at %.0f", t, d))
		elseif d < reach and t - struck > 1.7 and not c:GetAttribute("Killing") then
			struck = t
			key("Cryptid", "Attack")
			table.insert(log, string.format("blow %.1f at %.1f %s", t, d, who:GetAttribute("Hurt") and "hurt" or "whole"))
		end
		Run.PreRender:Wait()
	end
	hum:Move(Vector3.zero, false)
	aim = nil
	V.eye(false)
	return table.concat(log, ", ")
end
function V.run(o)
	local c, hum = lp.Character, lp.Character.Humanoid
	local from, n, way, i, last, log = os.clock(), 1, nil, 2, 1e9, {}
	local sprint = Rep.Inputs.Survivor.Sprint
	V.eye(true)
	sprint:Fire(o.sprint ~= false)
	while os.clock() - from < o.seconds do
		local t, me = os.clock() - from, c.PrimaryPart.Position
		local to = o.to[(n - 1) % #o.to + 1]
		if not way then
			way, i = route(me, to) or { { Position = to, Action = Enum.PathWaypointAction.Walk } }, 1
		end
		local nexti, p = walk(way, i, me)
		i = nexti
		if not p then
			n, way = n + 1, nil
			if n > #o.to and o.once then
				break
			end
			continue
		end
		local dir = (p.Position - me) * FLAT
		if p.Action == Enum.PathWaypointAction.Jump then
			hum.Jump = true
		end
		local him, d = V.near("Cryptid")
		if o.back and him and t % o.back > o.back - (o.glance or 1.3) then
			aim = him.PrimaryPart.Position + Vector3.new(0, 2, 0)
		else
			aim = me + dir.Unit * 24 + Vector3.new(0, 1.2, 0)
		end
		if him and o.spare and d < (o.at or 16) and last >= 0 and t > (o.after or 0) then
			aim = him.PrimaryPart.Position
			last = -1
			table.insert(log, string.format("%s %.1f at %.0f", o.spare, t, d))
			task.delay(0.35, key, "Survivor", o.spare)
		end
		hum:Move(dir.Unit, false)
		Run.PreRender:Wait()
	end
	hum:Move(Vector3.zero, false)
	sprint:Fire(false)
	aim = nil
	V.eye(false)
	return table.concat(log, ", ") .. " place " .. n
end
function V.look(at)
	aim = at
	V.eye(at ~= nil)
end
return V
