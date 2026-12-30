-- How often the bots of a hunt push against something and get nowhere (Game/Minds). In a test copy, never in the shared place:
--   Edit: Game attributes TestHold = true, HuntPack = 9. Play, then on the CLIENT:  Remotes.Hunt:FireServer("Begin", "Cryptid", "ElSilbon", false)  (leave the first hunt before)
--   then in the SERVER (execute_luau, timeout 200):  return require(game.ServerStorage.DevTools.WallBench)(100)  It puts the monster behind one bot after the other, so that all of them run.
-- pushing = wants to walk, and gets less than 0.35 of that way ahead for longer than 0.25 s. Climbing and standing still don't count.
return function(SECONDS)
	local FLAT = Vector3.new(1, 0, 1)
	local player = game.Players:GetPlayers()[1]
	local bots, t0, nextPut, turn = {}, os.clock(), 0, 0
	local events, kinds, moods = {}, {}, {}
	local walked, wanted, pushed, count, long = 0, 0, 0, 0, 0
	local function list()
		local out = {}
		for _, c in workspace:GetChildren() do
			if c:IsA("Model") and c:GetAttribute("Role") == "Survivor" and c ~= player.Character and c.PrimaryPart and c:FindFirstChildOfClass("Humanoid") then
				table.insert(out, c)
			end
		end
		return out
	end
	local function close(b)
		if b.t and b.t > 0.25 then
			count += 1
			pushed += b.t
			long += b.t > 1 and 1 or 0
			kinds[b.what] = (kinds[b.what] or 0) + b.t
			moods[b.mood] = (moods[b.mood] or 0) + b.t
			table.insert(events, { b.t, string.format("%.1fs %s %s at %d,%d | %s", b.t, b.mood, b.what, b.at.X, b.at.Z, b.dbg) })
		end
		b.t = nil
	end
	while os.clock() - t0 < SECONDS do
		local dt = game:GetService("RunService").Heartbeat:Wait()
		local all, me = list(), player.Character and player.Character.PrimaryPart
		if me and #all > 0 and os.clock() > nextPut then -- behind the next one, so that it runs on
			nextPut, turn = os.clock() + 1.6, turn % #all + 1
			local r = all[turn].PrimaryPart
			local v = r.AssemblyLinearVelocity * FLAT
			local at = r.Position - (v.Magnitude > 1 and v.Unit or r.CFrame.LookVector) * 15
			me.CFrame = CFrame.lookAt(Vector3.new(at.X, r.Position.Y + 2.5, at.Z), r.Position + Vector3.new(0, 2.5, 0))
		end
		for _, c in all do
			local b = bots[c] or {}
			bots[c] = b
			local hum, r = c:FindFirstChildOfClass("Humanoid"), c.PrimaryPart
			local want = hum.MoveDirection * FLAT
			if r.Anchored or want.Magnitude < 0.2 or hum.WalkSpeed < 3 or hum.FloorMaterial == Enum.Material.Air then
				close(b)
				continue
			end
			local v = r.AssemblyLinearVelocity * FLAT
			wanted += dt
			walked += v.Magnitude * dt
			if v:Dot(want.Unit) < 0.35 * hum.WalkSpeed * want.Magnitude then
				if not b.t then
					local p = RaycastParams.new()
					p.FilterDescendantsInstances = { c, player.Character }
					local hit
					for _, y in { -2, -1, 0, 1 } do
						hit = hit or workspace:Spherecast(r.Position + Vector3.new(0, y, 0) - want.Unit, 0.8, want.Unit * 4, p)
					end
					b.t, b.at, b.mood = 0, r.Position, c:GetAttribute("Mood") or "?"
					b.what = hit and hit.Instance.Name .. "/" .. hit.Instance.Parent.Name or "nothing"
					b.dbg = (c:GetAttribute("Dbg") or ""):sub(1, 60)
				end
				b.t += dt
			else
				close(b)
			end
		end
	end
	for _, b in bots do
		close(b)
	end
	table.sort(events, function(x, y)
		return x[1] > y[1]
	end)
	local function sorted(t)
		local l = {}
		for k, v in t do
			table.insert(l, { v, k })
		end
		table.sort(l, function(x, y)
			return x[1] > y[1]
		end)
		local out = {}
		for i = 1, math.min(12, #l) do
			out[i] = string.format("%s %.1fs", l[i][2], l[i][1])
		end
		return table.concat(out, ", ")
	end
	local out = { string.format("%d bots, %.0f s on the move, %.0f studs. PUSHING: %d times, %.1f s = %.2f %% of it, %.2f times a minute each, %d longer than 1 s", #list(), wanted, walked, count, pushed, pushed / wanted * 100, count / wanted * 60, long),
		"against: " .. sorted(kinds), "moods: " .. sorted(moods) }
	for i = 1, math.min(14, #events) do
		table.insert(out, events[i][2])
	end
	return table.concat(out, "\n")
end
