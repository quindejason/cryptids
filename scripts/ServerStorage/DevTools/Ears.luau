--[[ How loud the game really is, measured in a playtest: nobody here can listen, but an AudioAnalyzer can.
     Client:  local E = require(game.ReplicatedStorage:WaitForChild("Ears"))   (Server: DevTools.Ears:Clone().Parent = ReplicatedStorage)
       E.walk(30)            walks in a wide circle meanwhile (30 = seconds)
       E.listen(30)          the loudness of everything together, its seven loudest moments with what had just started, and what played how often
     rms: weather 0.03 to 0.06, a sting or a warning 0.05 to 0.1, a roar right beside you 0.3 at most (method/sound-levels.md) ]]
local RunService = game:GetService("RunService")
local Ears = {}

local names = {}
for name, takes in require(game.ReplicatedStorage.Shared.Audio) do
	for _, take in takes do
		names[string.format("%d@%.1f", take[1], take[3] or 0)] = name
		names[tostring(take[1])] = names[tostring(take[1])] or name .. "?"
	end
end

local analyzer
local function meter()
	if not analyzer then
		local rack = game:GetService("SoundService"):WaitForChild("SoundRack")
		analyzer = Instance.new("AudioAnalyzer")
		analyzer.SpectrumEnabled = false
		analyzer.Parent = rack
		local w = Instance.new("Wire")
		w.SourceInstance, w.TargetInstance = rack:FindFirstChildWhichIsA("AudioLimiter"), analyzer
		w.Parent = analyzer
	end
	return analyzer
end

function Ears.walk(seconds)
	local hum = game.Players.LocalPlayer.Character.Humanoid
	RunService:BindToRenderStep("EarsWalk", 2000, function()
		local a = os.clock() * 0.35
		hum:Move(Vector3.new(math.cos(a), 0, math.sin(a)))
	end)
	task.delay(seconds, function()
		RunService:UnbindFromRenderStep("EarsWalk")
	end)
end

function Ears.listen(seconds)
	local m = meter()
	local count, moments, begun, all = {}, {}, {}, {}
	local heard = game.DescendantAdded:Connect(function(p)
		if p:IsA("AudioPlayer") then
			task.defer(function()
				local id = p.Asset:match("%d+") or "none"
				local name = names[string.format("%s@%.1f", id, p.TimePosition)] or names[id] or id
				count[name] = (count[name] or 0) + 1
				table.insert(begun, { os.clock(), name, p.Volume })
			end)
		end
	end)
	local from = os.clock()
	while os.clock() - from < seconds do
		local r = m.RmsLevel
		table.insert(all, r)
		table.insert(moments, { r, os.clock() })
		task.wait()
	end
	heard:Disconnect()
	table.sort(all)
	table.sort(moments, function(a, b)
		return a[1] > b[1]
	end)
	local out = { string.format("rms: half the time under %.3f, nine tenths under %.3f, loudest %.3f", all[#all // 2 + 1], all[math.max(1, math.floor(#all * 0.9))], all[#all]) }
	local used = {}
	for _, p in moments do
		local new = true
		for _, u in used do
			new = new and math.abs(u - p[2]) >= 1
		end
		if new then
			table.insert(used, p[2])
			local with = {}
			for _, b in begun do
				if b[1] <= p[2] and b[1] > p[2] - 0.8 then
					table.insert(with, string.format("%s(%.2f)", b[2], b[3]))
				end
			end
			table.insert(out, string.format("%.3f after %.1f s: %s", p[1], p[2] - from, table.concat(with, " ")))
			if #used >= 7 then
				break
			end
		end
	end
	local list = {}
	for name, n in count do
		table.insert(list, name .. " " .. n)
	end
	table.sort(list)
	table.insert(out, table.concat(list, ", "))
	return table.concat(out, "\n")
end
return Ears
