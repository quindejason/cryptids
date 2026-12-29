-- Speed test: one reading of the running client. Paste into execute_luau on the Client of a test copy in Play (never the shared place).
-- It waits SECONDS, then returns one text: frame times, what the engine says about itself, triangles and draw calls of the view, sound and
-- script memory, and the modules that take the most time per frame (only in a copy made with tools/speed/bench_patch.py).
-- Studio is not a phone: frame times here compare one setting with another on the same PC, nothing more. See method/speed.md.
local SECONDS = 6
local RunService, Stats, Http = game:GetService("RunService"), game:GetService("Stats"), game:GetService("HttpService")
local Start = game:GetService("ReplicatedStorage").Client:FindFirstChild("Start")
if Start then
	Start:SetAttribute("BenchReset", os.clock())
end
local frames, steps = {}, 0
local a = RunService.PreRender:Connect(function(dt)
	table.insert(frames, dt * 1000)
end)
local b = RunService.PreSimulation:Connect(function()
	steps += 1
end)
local cpu, gpu, n = 0, 0, 0
local t0 = os.clock()
while os.clock() - t0 < SECONDS do
	task.wait(0.25)
	cpu += Stats.RenderCPUFrameTime
	gpu += Stats.RenderGPUFrameTime
	n += 1
end
a:Disconnect()
b:Disconnect()
table.sort(frames)
local function at(p)
	return frames[math.max(1, math.ceil(#frames * p))] or 0
end
local out = {}
local function say(...)
	table.insert(out, string.format(...))
end
local State = game:GetService("ReplicatedStorage"):FindFirstChild("State")
say("%s %s  quality %s", tostring(State and State:GetAttribute("Cryptid")), tostring(State and State:GetAttribute("Phase")), tostring(settings().Rendering.QualityLevel))
-- Studio draws an unfocused window slowly: about 4 steps a frame instead of 1 means these frame times are worth nothing
say("frames %d  p50 %.1f  p90 %.1f  p99 %.1f  worst %.1f ms  (steps per frame %.1f)", #frames, at(0.5), at(0.9), at(0.99), at(1), steps / math.max(1, #frames))
say("render cpu %.1f ms  gpu %.1f ms  physics %.1f ms  in %.0f kbps  out %.0f kbps", cpu / n * 1000, gpu / n * 1000, Stats.PhysicsStepTimeMs, Stats.DataReceiveKbps, Stats.DataSendKbps)
say("instances %d  workspace %d  lua %.0f MB  total %.0f MB (with Studio itself)", Stats.InstanceCount, #workspace:GetDescendants(), gcinfo() / 1024, Stats:GetTotalMemoryUsageMb())
local tags = {}
for _, tag in Enum.DeveloperMemoryTag:GetEnumItems() do
	local mb = Stats:GetMemoryUsageMbForTag(tag)
	if mb > 20 then
		table.insert(tags, { tag.Name, mb })
	end
end
table.sort(tags, function(x, y)
	return x[2] > y[2]
end)
local line = {}
for _, t in tags do
	table.insert(line, string.format("%s %.0f", t[1], t[2]))
end
say("memory tags over 20 MB: %s", table.concat(line, ", "))
local Scene = game:GetService("SceneAnalysisService")
pcall(function()
	local r = Scene:GetTriangleCompositionAsync()
	local s = r.Sizes
	local passes = {}
	for _, c in r.Children or {} do
		if c.Sizes and (c.Sizes.Triangles or 0) > 0 then
			table.insert(passes, string.format("%s %d/%d", c.Name, c.Sizes.Triangles, c.Sizes.Drawcalls or 0))
		end
	end
	say("view: %d triangles, %d draw calls  (%s)", s.Triangles or 0, s.Drawcalls or 0, table.concat(passes, ", "))
end)
local function sizes(r) -- the numbers of one answer, whatever they are called
	local parts = {}
	for k, v in r.Sizes or {} do
		table.insert(parts, k .. " " .. (v > 100000 and string.format("%.1f MB", v / 1048576) or tostring(v)))
	end
	return table.concat(parts, ", ")
end
pcall(function()
	local r = Scene:GetAudioMemoryAsync()
	say("sound memory: %s, in %d parts", sizes(r), #(r.Children or {}))
end)
pcall(function()
	say("script memory: %s", sizes(Scene:GetScriptMemoryAsync()))
end)
local rack = game:GetService("SoundService"):FindFirstChild("SoundRack")
if rack then
	say("parked recordings %d", #rack:GetChildren())
end
local bench = Start and Start:GetAttribute("Bench")
if bench then
	local t = Http:JSONDecode(bench)
	local list, sum = {}, 0
	for name, v in t do
		if type(v) == "table" then
			table.insert(list, { name, v[1], v[2] })
			sum += v[1]
		end
	end
	table.sort(list, function(x, y)
		return x[2] > y[2]
	end)
	say("modules: %.2f ms a frame in all, over %d frames", sum, t.frames)
	for i = 1, math.min(14, #list) do
		say("  %-16s %.3f ms  worst %.1f", list[i][1], list[i][2], list[i][3])
	end
end
return table.concat(out, "\n")
