--!nocheck
--[[ Does anybody in an opening film walk through something? Brady, 29 Dec 2026: "walks thru a stone in the yeti cutscene". In Edit, no playtest needed:
       require(game.ServerStorage.DevTools.Preview:Clone())()          once, for _G.kit
       return require(game.ServerStorage.DevTools.FilmWalk:Clone())("Yeti")
     o.every = seconds between two looks (0.1), o.shot = only this one, o.all = also what the camera doesn't see
     It plays the film and compares every limb of everybody in it with the map, as it is at that second (what the film has made invisible doesn't count). Each limb counts with the
     middle 60 % of its box, so that a hand on a wall or a coat against a rock is fine. It says: shot, from when to when, who, how deep, what, its size, its place on the map.
       in         a limb is inside something of the map
       ground     a body is inside the ground (more than a shin), or a foot hangs in the air (more than 0.7) though nobody lifts it
       camera     the camera itself is inside something
       each other two people are inside each other
     Meshes whose collision is a box or a hull are larger than they look: the line says so ("box", "hull"). Look at those before you move anything: _G.film(id, shot, second). ]]
local V3 = Vector3.new
local LIMBS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand" }
local ARMS = { LeftLowerArm = true, RightLowerArm = true, LeftHand = true, RightHand = true } -- hands do touch things: only counted if they are far inside

return function(id, o)
	o = o or {}
	local every = o.every or 0.1
	local map = workspace.Maps[id]
	local c = map:GetPivot().Position
	local kit = _G.kit()
	local View = require(kit.View)
	local never = { Connect = function() end }
	View.player = { CharacterAdded = never, CharacterRemoving = never, GetAttribute = function() end }
	View.phase, View.map, View.left = function() return "Cutscene" end, function() return map end, function() return 0 end
	View.info = function() return View.Config.Cryptids[id] end
	View.State = { GetAttribute = function(_, k) return ({ Phase = "Cutscene", Cryptid = id, WhiteoutUntil = 0, Stage = 0 })[k] end }
	local Bodies, Herd, Film = require(kit.Bodies), require(kit.Herd), require(kit.Film)
	Bodies.preview, Film.mute, Film.at = true, true, 0
	local camera = workspace.CurrentCamera
	local was = { camera.CameraType, camera.CFrame, camera.FieldOfView }
	camera.CameraType = Enum.CameraType.Scriptable

	-- a question about a place finds only what may be found: for the time of the check everything on the map that can be seen
	local query = {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery and d.Transparency < 0.9 then
			query[d] = true
			d.CanQuery = true
		end
	end
	local include = OverlapParams.new()
	include.FilterType, include.FilterDescendantsInstances, include.MaxParts = Enum.RaycastFilterType.Include, { map }, 40
	local floor = RaycastParams.new()
	floor.FilterType, floor.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local probe = Instance.new("Part")
	probe.Name, probe.Anchored, probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.Transparency = "FilmWalkProbe", true, false, false, false, 1
	probe.Parent = workspace

	local found, order = {}, {}
	local function note(shot, t, kind, who, what, extra)
		local key = shot .. kind .. who .. what
		local f = found[key]
		if not f or t - f.to > every * 3.5 then
			f = { shot = shot, from = t, to = t, kind = kind, who = who, what = what, limbs = {}, n = 0, extra = extra }
			found[key] = f
			table.insert(order, f)
		end
		f.to, f.n = t, f.n + 1
		return f
	end
	local function seen(p)
		local v, on = camera:WorldToViewportPoint(p)
		return on and v.Z > 0
	end
	local function name(d) -- the way down from the map to it
		local s, at = d.Name, d.Parent
		while at and at ~= map do
			s, at = at.Name .. "/" .. s, at.Parent
		end
		return s
	end
	local function describe(d)
		local p = d.Position - c
		local shape = d:IsA("MeshPart") and ({ Box = "box", Hull = "hull" })[d.CollisionFidelity.Name] or ""
		return ("%.1f x %.1f x %.1f at %.1f %.1f %.1f %s"):format(d.Size.X, d.Size.Y, d.Size.Z, p.X, p.Y, p.Z, shape)
	end

	local ok, err = pcall(function()
		local set = Film.ready(id, map)
		for _, d in workspace.Film:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			end
		end
		local start = 0
		for i, shot in set.shots do
			if not o.shot or o.shot == i then
				Film.at = 1e6
				Film.move()
				for n = 0, math.floor(shot.long / every) do
					local t = n * every
					if t < shot.long then
						for _ = 1, 3 do -- the bodies are worked out in small steps, as on a screen
							Film.at = start + math.max(0.0001, t - every + every * _ / 3)
							Film.move()
							Bodies.step(every / 3)
							Herd.step(every / 3)
							Film.camera(every / 3)
						end
						local dark = Film.black or 0
						local people = {}
						for who, a in set.cast do
							if a.used == set.frame and not a.prop and not a.goat then
								table.insert(people, { who, a })
							end
						end
						if dark < 0.97 or o.all then
							for _, p in people do
								local who, m = p[1], p[2].model
								local spots = {}
								for _, limb in LIMBS do
									local d = m:FindFirstChild(limb)
									if d and d:IsA("BasePart") then
										table.insert(spots, { limb, d.CFrame, d.Size * (ARMS[limb] and 0.4 or 0.6) })
									end
								end
								if #spots == 0 then -- a cryptid: one skin on bones
									for _, b in m:GetDescendants() do
										if b:IsA("Bone") then
											table.insert(spots, { b.Name, b.TransformedWorldCFrame, V3(0.6, 0.6, 0.6) })
										end
									end
								end
								for _, s in spots do
									if o.all or seen(s[2].Position) then
										probe.Size, probe.CFrame = s[3]:Max(V3(0.05, 0.05, 0.05)), s[2]
										for _, d in workspace:GetPartsInPart(probe, include) do
											if d.Transparency < 0.9 then
												local f = note(i, t, "in", who, name(d), describe(d))
												f.limbs[s[1]] = true
											end
										end
										local up = workspace:Raycast(s[2].Position + V3(0, 7, 0), V3(0, -7, 0), floor)
										if up and up.Distance > 0.05 and up.Position.Y - s[2].Position.Y > (string.find(s[1], "Foot") and 0.9 or 0.5) then
											local f = note(i, t, "ground", who, "the ground is over it")
											f.limbs[s[1]] = true
											f.extra = ("%.1f deep at %.1f %.1f"):format(up.Position.Y - s[2].Position.Y, s[2].X - c.X, s[2].Z - c.Z)
										end
									end
								end
								for _, q in people do
									if q[1] > who then
										local gap = (q[2].root.Position - p[2].root.Position) * V3(1, 0, 1)
										if gap.Magnitude < 1.1 and math.abs(q[2].root.Position.Y - p[2].root.Position.Y) < 4 then
											note(i, t, "each other", who, q[1], ("%.1f apart"):format(gap.Magnitude))
										end
									end
								end
							end
							probe.Size, probe.CFrame = V3(0.5, 0.5, 0.5), camera.CFrame
							for _, d in workspace:GetPartsInPart(probe, include) do
								if d.Transparency < 0.9 then
									note(i, t, "camera", "camera", name(d), describe(d))
								end
							end
						end
					end
				end
			end
			start += shot.long
			task.wait()
		end
	end)
	pcall(Film.finish)
	Film.at = nil
	probe:Destroy()
	for d in query do
		d.CanQuery = false
	end
	kit.Parent:Destroy()
	camera.CameraType, camera.CFrame, camera.FieldOfView = table.unpack(was)
	local out = { ok and #order .. " things in the film of " .. id or "STOPPED: " .. tostring(err) }
	for _, f in order do
		local limbs = {}
		for l in f.limbs do
			table.insert(limbs, l)
		end
		table.insert(out, ("shot %d  %.1f to %.1f s  %s  %s: %s  (%s)  %s"):format(f.shot, f.from, f.to, f.kind, f.who, f.what, f.extra or "", table.concat(limbs, " ", 1, math.min(#limbs, 6))))
	end
	return table.concat(out, "\n")
end
