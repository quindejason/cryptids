--[[ Every sign of a noise belongs to a sound that can be heard (Brady, 29 Dec 2026: "it's very important any noise indicator u get is smth u can ACTUALLY hear in game").
     This listens in on a round and says which sign stood there without one. In Play, you are the monster (or a survivor: then only the calls count):
       Server:  require(game.ServerStorage.DevTools.Signs:Clone()).server()
       Client:  local S = require(game.ReplicatedStorage:WaitForChild("Signs")) S.start()   ... play or let the bots play, walk about ...   return S.report()
     For each sign shown it takes every sound that starts within 14 studs of the place in the next 0.9 seconds and measures it at your ear with ears of its own (while
     that lasts you don't hear it yourself). FLOOR: the wind of a normal night. Below that it counts as silent.
     A row: words, how often, silent ones, quietest and usual level, how far away the farthest was and how far the sign reaches. ]]
local FLOOR, NEAR, LONG = 0.035, 14, 0.9
local S = { rows = {}, silent = {} }

function S.server()
	local bench = Instance.new("BindableEvent") -- the game tells us here what it shows (Client/Cues, Client/Calls). A tool has its own copies of the client's modules and can't reach into them
	bench.Name, bench.Parent = "SignBench", game:GetService("ReplicatedStorage")
	script:Clone().Parent = game:GetService("ReplicatedStorage")
	return "ready"
end

local function wire(from, to)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance, w.Parent = from, to, to
end

local n, busy = 0, {}
local function measure(text, at, far, range)
	for place in busy do -- two at the same place would take each other's sounds: the next one there counts again
		if (place - at).Magnitude < 2 * NEAR then
			return
		end
	end
	busy[at] = true
	n += 1
	local group, camera = "Sign" .. n, workspace.CurrentCamera
	local ear, meter = Instance.new("AudioListener"), Instance.new("AudioAnalyzer")
	ear.AudioInteractionGroup, ear.Parent, meter.SpectrumEnabled, meter.Parent = group, camera, false, camera
	wire(ear, meter)
	local mine, since, list = {}, os.clock(), {}
	local last = since
	local function take(e)
		if e:IsA("AudioEmitter") and not mine[e] and (e.AudioInteractionGroup == "" or e.AudioInteractionGroup == nil) then
			local p = e:FindFirstChildOfClass("AudioPlayer")
			if p and p.IsPlaying then
				mine[e] = p.Asset
				e.AudioInteractionGroup = group
			end
		end
	end
	while os.clock() - since < LONG do
		for _, d in workspace:GetChildren() do
			if d.Name == "SoundSpot" and (d.Position - at).Magnitude < NEAR then
				for _, e in d:GetChildren() do
					take(e)
				end
			end
		end
		for _, tag in S.bodies() do
			for _, part in tag:GetChildren() do
				if part:IsA("BasePart") and (part.Position - at).Magnitude < NEAR then
					for _, e in part:GetChildren() do
						take(e)
					end
				end
			end
		end
		local now = os.clock()
		table.insert(list, { now, meter.RmsLevel ^ 2 * (now - last) })
		last = now
		task.wait()
	end
	busy[at] = nil
	local best = 0
	for i = 1, #list, 2 do -- the loudest 0.3 seconds
		local sum = 0
		for k = i, #list do
			if list[k][1] - list[i][1] > 0.3 then
				break
			end
			sum += list[k][2]
		end
		best = math.max(best, math.sqrt(sum / 0.3))
	end
	for e in mine do
		if e.Parent then
			e.AudioInteractionGroup = ""
		end
	end
	ear:Destroy()
	meter:Destroy()
	local row = S.rows[text] or { n = 0, silent = 0, levels = {}, far = 0, range = 0 }
	S.rows[text] = row
	row.n += 1
	row.far, row.range = math.max(row.far, far), math.max(row.range, range)
	table.insert(row.levels, best)
	if best < FLOOR then
		row.silent += 1
		table.insert(S.silent, string.format("%s, %d of %d studs, level %.3f, %d sounds, at %d %d %d", text, far, range, best, S.count(mine), at.X, at.Y, at.Z))
	end
end
function S.count(t)
	local c = 0
	for _ in t do
		c += 1
	end
	return c
end

local Client = game:GetService("ReplicatedStorage"):FindFirstChild("Client")
function S.bodies()
	return require(Client.View).actors()
end

function S.start()
	if S.on then
		return "already"
	end
	S.on = true
	game:GetService("ReplicatedStorage"):WaitForChild("SignBench").Event:Connect(function(text, at, far, range)
		measure(text, at, far, range >= 9e3 and far or range)
	end)
	return "listening"
end

-- How much noise the feet (and breath) of the other survivors make at your ear, for so many seconds: all together, the loudest moment, and how many sounds that were.
function S.feet(seconds)
	local camera, many, sum, frames, top, slots = workspace.CurrentCamera, 0, 0, 0, 0, {}
	local ear, meter = Instance.new("AudioListener"), Instance.new("AudioAnalyzer")
	ear.AudioInteractionGroup, ear.Parent, meter.SpectrumEnabled, meter.Parent = "Feet", camera, false, camera
	wire(ear, meter)
	local seen = workspace.DescendantAdded:Connect(function(e)
		if e:IsA("AudioEmitter") and e.Parent and e.Parent.Name == "HumanoidRootPart" and e.Parent.Parent:GetAttribute("Role") == "Survivor" then
			e.AudioInteractionGroup = "Feet"
			many += 1
		end
	end)
	local since = os.clock()
	while os.clock() - since < seconds do
		local r, slot = meter.RmsLevel, (os.clock() - since) // 2 + 1
		sum, frames, top = sum + r * r, frames + 1, math.max(top, r)
		slots[slot] = math.max(slots[slot] or 0, r)
		task.wait()
	end
	seen:Disconnect()
	ear:Destroy()
	meter:Destroy()
	for i, r in slots do
		slots[i] = string.format("%.3f", r)
	end
	return string.format("rms %.3f, loudest %.3f, %d sounds, loudest per 2 s: %s", math.sqrt(sum / frames), top, many, table.concat(slots, " "))
end

function S.report()
	local out, total, silent = {}, 0, 0
	for text, r in S.rows do
		table.sort(r.levels)
		total += r.n
		silent += r.silent
		table.insert(out, string.format("%-28s x%-3d silent %-2d quietest %.3f usual %.3f, farthest %d of %d", text, r.n, r.silent, r.levels[1], r.levels[math.ceil(#r.levels / 2)], r.far, r.range))
	end
	table.sort(out)
	table.insert(out, 1, total .. " signs, " .. silent .. " without a sound")
	for i = 1, math.min(12, #S.silent) do
		table.insert(out, "  SILENT " .. S.silent[i])
	end
	return table.concat(out, "\n")
end

return S
