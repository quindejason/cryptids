--!nocheck
--[[ Watches the rounds of a playtest from the server, for balance. In Play: _G.W = require(game.ServerStorage.DevTools.Watch:Clone())()
       W.hits     one line for each first hit: how long after a slow (slam, whistle), and how it went on: caught after so many seconds, or away
       W.count    per monster and number of survivors: { hits, caught, away }. Away = further than FAR studs from him, or LONG seconds without being caught
       W.alarms   every last job he was told of: place, how far off he was, how near he came, how long it went on
       W.top      his highest WalkSpeed, by monster
     Brady, 29 Dec 2026, 15:20 ET: it is very hard to get away after the first hit. ]]
local CollectionService = game:GetService("CollectionService")
local State = game:GetService("ReplicatedStorage"):WaitForChild("State")
local FAR, LONG = 75, 30

return function()
	local W = { hits = {}, count = {}, alarms = {}, top = {} }
	local people, monster, id = {}, nil, "?"
	local all = 0
	task.spawn(function() -- who is there
		while true do
			local list, found = {}, nil
			for _, h in workspace:GetDescendants() do
				if h:IsA("Humanoid") and h.Parent:IsA("Model") and h.Parent.PrimaryPart then
					local role = h.Parent:GetAttribute("Role")
					if role == "Survivor" then
						table.insert(list, h.Parent)
					elseif role == "Cryptid" then
						found = h.Parent
					end
				end
			end
			people, monster = list, found
			id = State:GetAttribute("Cryptid") or "?"
			all = math.max(#list, State:GetAttribute("Phase") == "Hunt" and all or 0)
			task.wait(1)
		end
	end)
	local seen, alarm = {}, nil
	task.spawn(function()
		while true do
			task.wait(0.1)
			local him = monster and monster.Parent and monster.PrimaryPart
			if not him then
				continue
			end
			local now, clock = os.clock(), workspace:GetServerTimeNow()
			local hum = monster:FindFirstChildOfClass("Humanoid")
			if hum then
				W.top[id] = math.max(W.top[id] or 0, math.round(hum.WalkSpeed * 10) / 10)
			end
			for _, c in people do
				if not (c.Parent and c.PrimaryPart) then
					continue
				end
				local s = seen[c] or {}
				seen[c] = s
				local slowed = c:GetAttribute("SlowedUntil") or 0
				if slowed ~= s.slowed and slowed > clock then
					s.slowed, s.slow = slowed, now
				end
				local out = c:GetAttribute("Alive") == false or c:GetAttribute("BeingKilled") == true
				if c:GetAttribute("Hurt") == true and not s.hurt and not out then
					s.hit = { at = now, slow = s.slow and math.round(now - s.slow) }
				end
				s.hurt = c:GetAttribute("Hurt") == true
				local hit = s.hit
				if hit then
					local d = (c.PrimaryPart.Position - him.Position).Magnitude
					local how = out and "caught" or (d > FAR or now - hit.at > LONG) and "away"
					if how then
						s.hit = nil
						local key = id .. " " .. all
						local n = W.count[key] or { hits = 0, caught = 0, away = 0 }
						W.count[key] = n
						n.hits += 1
						n[how] += 1
						table.insert(W.hits, ("%s: %s %s after %.0f s%s"):format(key, c.Name, how, now - hit.at, hit.slow and hit.slow < 12 and (", hit " .. hit.slow .. " s after a slow") or ""))
					end
				end
			end
			local part = CollectionService:GetTagged("Alarm")[1]
			if part then
				local d = math.round((him.Position - part.Position).Magnitude)
				if not alarm then
					alarm = { id = id, what = part.Name, from = d, near = d, at = now }
					table.insert(W.alarms, alarm)
				end
				alarm.near, alarm.long, alarm.last = math.min(alarm.near, d), math.round(now - alarm.at), now
			elseif alarm and now - alarm.last > 3 then
				alarm = nil
			end
		end
	end)
	return W
end
