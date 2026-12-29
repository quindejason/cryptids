-- Venezuela, 1974. He killed his father, and for that he carries bones for ever: his father's, and those of everybody he has taken. The sack never gets empty.
-- Only his father's bones keep him cursed, and those are the ones he leaves on doorsteps.
-- Two kinds of work all over the village, in any order (Game/Anywhere, plan/TASKS-ANYWHERE.md): bring one of those bones to the closest of six graves, or ring a
-- chime and give him back a note of his whistle. Then one of them plays his whole tune, in the chapel or behind the school. He has to stop and count, his father is
-- missing, the sack bursts and he is dust: Client/Closings/ElSilbon. All who are still alive have won.
-- Brady, 26 Dec 2026: his sack stays full whatever they bury ("or it doesn't make sense how he has a full sack and does his ability").
-- The design: plan/our-four/2-el-silbon.md
local Game = script.Parent.Parent
local Actors = require(Game.Actors)
local Anywhere = require(Game.Anywhere)
local Roosts = require(Game.Roosts)
local ReplicatedStorage, ServerStorage = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local State = ReplicatedStorage.State

local DROPPED_SECONDS = 25 -- then a dropped bone goes back to its doorstep
local GRAVE = { 40, 145 } -- from a doorstep to its closest grave
local Notes = { 1, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888 } -- do re mi

local HEAPS = { 0, 1.9, -1.9 } -- where in a grave the earth lies over the first, second and third bone

-- Earth over a bone, low in the grave: it shows that one lies there, and the next one still fits in
local function cover(grave)
	local n = (grave:GetAttribute("Bones") or 0) + 1
	grave:SetAttribute("Bones", n)
	local heap = ReplicatedStorage.WorkKit:FindFirstChild("HandHeap")
	local solid = heap and heap:FindFirstChild("Solid")
	if not (solid and HEAPS[n]) then
		return
	end
	local only = RaycastParams.new()
	only.FilterType, only.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local at = (grave.CFrame * CFrame.new(0, 0, HEAPS[n])).Position
	local ground = workspace:Raycast(at + Vector3.new(0, 3, 0), Vector3.new(0, -9, 0), only)
	if not ground then
		return
	end
	local p = solid:Clone()
	p:ClearAllChildren()
	p.Name, p.Size, p.Material, p.Color = "BoneEarth", Vector3.new(2.9, 1.3, 2.6), Enum.Material.Mud, Color3.fromRGB(94, 60, 40)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = CFrame.new(ground.Position + Vector3.new(0, 0.25, 0)) * grave.CFrame.Rotation * CFrame.Angles(0, n * 2.1, 0)
	p.Parent = grave.Parent
end

local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

return function(kit)
	local props = kit.props
	local function all(name)
		local list = {}
		while props:FindFirstChild(name .. #list + 1) do
			table.insert(list, props[name .. #list + 1])
		end
		return list
	end
	local graves, tunes = all("Grave"), all("Tune")
	-- 4 and 4 for 2 survivors, 5 and 5, 7 and 7, 8 and 8, 9 and 8, 10 and 8 for 7 (Brady, 28 Dec 2026: more tasks, not only longer ones). The map has 13 doorsteps to use, 9 chimes
	local jobs = Anywhere.new(kit, "Bury his father's bones. Ring the chimes", { { icon = "Bone" }, { icon = "Chime", most = 8 } }) -- 14 doorsteps, 9 chimes. The chimes are quicker: nothing to carry
	kit:shelf("Bone") -- the closing film breaks his sack open
	local shelf = ReplicatedStorage.ItemShelf
	if not shelf:FindFirstChild("CountBones") then -- what he takes out of it when he counts (Client/Motion, Cinema/Hands)
		local bones = Instance.new("Folder")
		for _, name in { "BoneThigh", "BoneArm", "BoneRibs", "BoneBack" } do
			local p = ServerStorage.CinemaKit[name].Solid:Clone()
			p.Name = name
			p:FindFirstChildOfClass("SurfaceAppearance").Color = Color3.fromRGB(128, 115, 90) -- dark, or a flashlight burns them white
			p.Parent = bones
		end
		bones.Name, bones.Parent = "CountBones", shelf
	end
	local many = { jobs.kinds[1].need + jobs.spares, jobs.kinds[2].need + jobs.spares } -- bones, chimes

	------------------------------------------------------------ tonight's places
	-- As far apart as tonight's part of the map allows (Brady, 28 Dec 2026). Always the place that is farthest from all the others comes next, or the second or
	-- third best, so that no two nights are the same. Of thirty such nights it is one of the widest.
	local doors, chimes = {}, {}
	do
		local usable = {}
		for _, door in all("Doorstep") do
			local near = math.huge
			for _, g in graves do
				near = math.min(near, flat(g.Position, door.Position))
			end
			if near > GRAVE[1] and near < GRAVE[2] then
				table.insert(usable, door)
			end
		end
		local bells, widest = all("Chime"), -1
		for _ = 1, 30 do
			local left, out, tight = { table.clone(usable), table.clone(bells) }, { {}, {} }, math.huge
			local first = kit.rng:NextInteger(0, 1)
			for k = 1, many[1] + many[2] do
				local kind = (k + first) % 2 + 1
				kind = #out[kind] < many[kind] and kind or 3 - kind
				local from, order = left[kind], {}
				for i, p in from do
					local d = 1e3
					for _, q in out[1] do
						d = math.min(d, flat(p.Position, q.Position))
					end
					for _, q in out[2] do
						d = math.min(d, flat(p.Position, q.Position))
					end
					order[i] = { p, d }
				end
				table.sort(order, function(x, y)
					return x[2] > y[2]
				end)
				local pick = order[math.min(#order, k == 1 and kit.rng:NextInteger(1, math.max(1, #order)) or kit.rng:NextInteger(1, 3))]
				if pick then
					table.remove(from, table.find(from, pick[1]))
					table.insert(out[kind], pick[1])
					tight = math.min(tight, pick[2])
				end
			end
			tight += #out[1] * 1e3 + #out[2] * 1e3 + kit.rng:NextNumber(0, 12)
			if tight > widest then
				widest, doors, chimes = tight, out[1], out[2]
			end
		end
	end

	------------------------------------------------------------ 1. his father's bones, into the closest grave
	local bones = {} -- the ones lying about: { t = its task, door = whose doorstep, backAt = when a dropped one goes home, clear }
	local home = {} -- who carries one: the doorstep it is from
	local open = {} -- places where there is still work
	local function lying(t, door, backAt)
		t.part:SetAttribute("Note", Notes[(table.find(doors, door) or 1) % 7 + 1])
		table.insert(bones, { t = t, door = door, backAt = backAt, at = t.part.Position, clear = kit:marker(t.part, "A bone", "", "Bone", true, { kind = "Task" }) })
	end
	local function lay(door)
		lying(kit:item("Bone", door.CFrame * CFrame.new(0, door.Size.Y / 2, 0)), door)
	end
	local function lift(b) -- it is gone from there
		table.remove(bones, table.find(bones, b))
		b.clear()
		if b.t.active then
			local model = b.t.part.Parent
			b.t.remove()
			model:Destroy()
		end
	end
	for _, door in doors do
		lay(door)
	end
	kit.onDrop = function(name, t)
		if name == "Bone" then
			local best, near = doors[1], math.huge
			for s, door in home do -- whoever has none any more
				if s.carrying ~= "Bone" then
					local d = flat(s.root.Position, t.part.Position)
					if d < near then
						best, near = door, d
					end
				end
			end
			lying(t, best, os.clock() + DROPPED_SECONDS)
		end
	end
	kit:everyTick(function()
		for i = #bones, 1, -1 do
			local b = bones[i]
			if not b.t.active then -- somebody picked it up
				lift(b)
				local best, near
				for _, s in Actors.survivors() do
					local d = s.carrying == "Bone" and flat(s.root.Position, b.at)
					if d and (not near or d < near) then
						best, near = s, d
					end
				end
				if best then
					home[best] = b.door
					kit:hint(best, "Bury it in any open grave")
				end
			elseif b.backAt and os.clock() > b.backAt then
				lift(b)
				lay(b.door)
			end
		end
	end)
	local dug = {}
	for _, grave in graves do
		local clear = kit:marker(grave, "Bury it here", "Bone", "Grave", nil, { kind = "Task" })
		local t = kit:task(grave, { action = "Bury the bone", object = "Open grave", job = "Bone", needs = "Bone", range = 12, why = "Find one of his father's bones first",
			can = function(a)
				return a.carrying == "Bone"
			end,
			done = function(a)
				kit:letGo(a, true)
				home[a] = nil
				cover(grave)
				jobs:did(1, grave.Position)
			end })
		table.insert(dug, function()
			clear()
			t.remove()
		end)
	end
	jobs:places(1, function()
		local list, carried = {}, 0
		for _, b in bones do
			if b.t.active then -- otherwise somebody has just picked it up, and it counts as carried
				table.insert(list, { at = b.at, shut = function()
					lift(b)
				end })
			end
		end
		for _, s in Actors.survivors() do
			carried += s.carrying == "Bone" and 1 or 0
		end
		return list, carried
	end)
	jobs:close(1, function()
		kit:announce("His father's bones are at rest")
		for _, shut in dug do
			shut()
		end
		for _, b in table.clone(bones) do
			lift(b)
		end
		for _, s in Actors.survivors() do
			if s.carrying == "Bone" then
				kit:empty(s)
			end
		end
	end)

	------------------------------------------------------------ 2. a chime for each note of his whistle
	local ringing = {} -- chime -> its task
	for _, chime in chimes do
		kit:noise(chime, false, "Chimes")
		local clear = kit:marker(chime, "Chime", nil, "Chime", true, { kind = "Task" })
		local t
		open[chime] = function()
			open[chime] = nil
			clear()
			t.remove()
			chime:SetAttribute("On", false)
		end
		t = kit:task(chime, { action = "Ring the chime", object = "Bone and cane", job = "Chime", range = 9,
			step = function() -- whichever it is, it gives him his next note
				chime:SetAttribute("On", true)
				kit:sound("Bell", chime, 0.55, 170, 1.3 * Notes[math.min(jobs.kinds[2].got + 1, 7)])
			end,
			done = function()
				open[chime]()
				jobs:did(2, chime.Position)
			end })
		ringing[chime] = t
	end
	jobs:places(2, function()
		local list = {}
		for chime, shut in open do
			table.insert(list, { at = chime.Position, task = ringing[chime], shut = shut })
		end
		return list
	end)
	jobs:close(2, function()
		kit:announce("He has his notes back")
		for _, shut in table.clone(open) do
			shut()
		end
	end)

	Roosts(kit) -- the egrets asleep in the shallows fly off where somebody runs: a sign for both sides
	kit.haunts = function() -- where a bot looks for people
		local out = {}
		for _, b in bones do
			table.insert(out, b.at)
		end
		for chime in open do
			table.insert(out, chime.Position)
		end
		return out
	end
	Anywhere.scent(kit)
	jobs:wait()

	------------------------------------------------------------ his whole tune. One player is enough, and either place will do
	local function note(part)
		return function(n)
			kit:sound("Bell", part, 0.8, 500, 1.3 * Notes[(n - 1) % 7 + 1])
		end
	end
	Anywhere.deed(kit, "Play his tune, at the chapel or the school", {
		{ part = tunes[1], title = "the chapel", label = "Chapel", icon = "Tune", job = "Tune", action = "Play his tune", said = "He hears his own tune", step = note(tunes[1]) },
		{ part = tunes[2], title = "the school", label = "School", icon = "Tune", job = "Tune", action = "Play his tune", said = "He hears his own tune", step = note(tunes[2]) },
	})
	kit:finish("He has to stop and listen", 5)
	for i, n in Notes do -- both of them answer, from the lowest to the highest
		kit:sound("Bell", tunes[i % 2 + 1], 0.8, 700, 1.3 * n)
		task.wait(0.32)
	end
	State:SetAttribute("Objective", "")
end
