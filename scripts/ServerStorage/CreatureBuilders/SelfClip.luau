--!native
--!optimize 2
--[[ Finds body parts that pass through each other. Plays every pose, step, move and kill a
     cryptid has and measures how deep one part sinks into another one it is not joined to
     (hands in the chest, a foot through the other leg). Only runs while editing:

         local SelfClip = require(ServerStorage.CreatureBuilders.SelfClip:Clone())
         print(SelfClip.run("Bigfoot"))                          -- everything, about a minute
         print(SelfClip.run("Bigfoot", { Kill = true, Run = true })) -- only these

     The map builders have the same kind of check for walls and props: MapBuilders.Clipping. ]]
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local V3 = Vector3.new

local SelfClip = {}
SelfClip.Least = 0.12 -- studs: anything less is skin brushing skin, and nobody sees it

local Parts = { "UpperTorso", "LowerTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local Pairs = {} -- which part to look for in which other one
for _, s in { { "Left", "Right" }, { "Right", "Left" } } do
	local mine, other = s[1], s[2]
	for _, limb in { "Hand", "LowerArm" } do
		for _, into in { "UpperTorso", "LowerTorso", "Head", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" } do
			table.insert(Pairs, { mine .. limb, into })
		end
		for _, into in { "Hand", "LowerArm", "UpperArm" } do
			table.insert(Pairs, { mine .. limb, other .. into })
		end
	end
	for _, limb in { "LowerLeg", "Foot" } do
		for _, into in { "UpperLeg", "LowerLeg", "Foot" } do
			table.insert(Pairs, { mine .. limb, other .. into })
		end
	end
end
-- a point is inside a body when a line from it leaves the skin from within, whichever way it goes
local Ways = { V3(0.36, 0.8, 0.48), V3(-0.8, 0.36, -0.48), V3(0.48, -0.36, -0.8) }

function SelfClip.run(id, only)
	local kit = Instance.new("Folder") -- fresh copies, because Studio remembers what it has loaded
	ReplicatedStorage.Shared:Clone().Parent = kit
	ReplicatedStorage.Client:Clone().Parent = kit
	local Motion, Moves = require(kit.Client.Motion), require(kit.Shared.Moves)
	local sources = ServerStorage:FindFirstChild("CreatureSources")
	local rig = (sources and sources:FindFirstChild(id) or workspace:FindFirstChild(id)):Clone()
	rig.Name = "SelfClipRig"
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery = true, false, false
		end
	end
	rig.Parent = workspace

	local mesh, scale, points, half = {}, {}, {}, {}
	for _, name in Parts do
		local part = rig[name]
		local copy = AssetService:CreateEditableMeshAsync(part.MeshContent)
		mesh[name], scale[name], half[name] = copy, part.Size / part.MeshSize, part.Size / 2
		local all, list = copy:GetVertices(), {}
		for i = 1, #all, math.max(1, #all // 70) do
			table.insert(list, copy:GetPosition(all[i]) * scale[name])
		end
		points[name] = list
		task.wait()
	end

	-- how deep the points of one part sit inside another
	local function depth(a, b, cfA, cfB)
		local rel, copy, size, box, worst = cfB:Inverse() * cfA, mesh[b], scale[b], half[b], 0
		for _, point in points[a] do
			local q = rel * point
			if math.abs(q.X) > box.X or math.abs(q.Y) > box.Y or math.abs(q.Z) > box.Z then
				continue
			end
			local from = q / size
			local _, near = copy:FindClosestPointOnSurface(from)
			local deep = near and ((near - from) * size).Magnitude or 0
			if deep <= worst then
				continue
			end
			local within = 0
			for _, way in Ways do
				local face = copy:RaycastLocal(from, way * 20)
				if face then
					local v = copy:GetFaceVertices(face)
					local p1, p2, p3 = copy:GetPosition(v[1]), copy:GetPosition(v[2]), copy:GetPosition(v[3])
					if (p2 - p1):Cross(p3 - p1):Dot(way) > 0 then
						within += 1
					end
				end
			end
			if within == #Ways then
				worst = deep
			end
		end
		return worst
	end

	local out, total = {}, 0
	local root = rig.HumanoidRootPart
	local start = CFrame.new(0, 900 + rig.Humanoid.HipHeight + root.Size.Y / 2, 0)
	local function play(label, p)
		for _, name in { "Killing", "Stunned", "Gliding", "Pose" } do
			rig:SetAttribute(name, p.attrs and p.attrs[name])
		end
		root.CFrame = start
		local m = Motion.new(rig, id)
		m.time, m.preview = 3, true
		m.params.FilterDescendantsInstances = { rig }
		m.apply = function() end -- only the numbers are needed
		if p.play then
			m:play(p.play)
		end
		local dt, moved, worst = 1 / 60, 0, {}
		for i = 1, p.long // dt do
			local t = i * dt
			local speed = math.min(1, t / 0.4) * (p.speed or 0)
			moved = (moved + speed * dt) % 8.9
			root.CFrame = start * CFrame.new(0, 0, -moved)
			if p.speed then
				root.AssemblyLinearVelocity = Vector3.zero
				m.lastCF = root.CFrame * CFrame.new(0, 0, speed * dt)
			end
			if p.kill then
				local near = CFrame.new(0, 0, -Moves[id].Victim.near * m.size) * CFrame.Angles(0, math.pi, 0)
				local at, left, right = Moves.hold(id, t, m.size, near)
				local cf = root.CFrame * at
				m.hold.Left, m.hold.Right = left and cf * left, right and cf * right
				m.target = cf * V3(0, 1.6, 0)
			end
			m:update(dt)
			if i % 4 == 0 and t > (p.from or 0) then
				local at = {}
				for _, name in Parts do
					at[name] = m.D[name] * m.rest[name]
				end
				for _, pair in Pairs do
					local deep, key = depth(pair[1], pair[2], at[pair[1]], at[pair[2]]), pair[1] .. " in " .. pair[2]
					if deep > (worst[key] and worst[key][1] or SelfClip.Least) then
						worst[key] = { deep, t }
					end
				end
				if i % 12 == 0 then
					task.wait()
				end
			end
		end
		local list = {}
		for key, w in worst do
			table.insert(list, { key, w[1], w[2] })
		end
		table.sort(list, function(a, b)
			return a[2] > b[2]
		end)
		total += #list
		for i, l in list do
			list[i] = string.format("%s %.2f studs at %.2f s", l[1], l[2], l[3])
		end
		table.insert(out, string.format("%-10s %-10s %s", id, label, #list > 0 and table.concat(list, "; ") or "clean"))
	end

	local M = Moves[id]
	local function wanted(name)
		return not only or only[name]
	end
	if wanted("Idle") then
		play("Idle", { long = 1.2 })
	end
	if wanted("Walk") then
		play("Walk", { long = 2.6, speed = 6, from = 0.6 })
	end
	if wanted("Run") then
		play("Run", { long = 2.2, speed = 17.3, from = 0.6 })
	end
	for name in M.Poses do
		if wanted(name) then
			play(name, { long = 1, attrs = { Pose = name }, from = 0.6 })
		end
	end
	for name, act in M.Acts do
		if wanted(name) then
			play(name, { long = act.long, play = name })
		end
	end
	if wanted("Stunned") then
		play("Stunned", { long = 1, attrs = { Stunned = true }, from = 0.3 })
	end
	if M.wings and wanted("Gliding") then
		play("Gliding", { long = 1.4, speed = 20, attrs = { Gliding = true }, from = 0.4 })
	end
	if wanted("Kill") then
		play("Kill", { long = 2.05, kill = true, attrs = { Killing = true } })
	end
	for _, copy in mesh do
		copy:Destroy()
	end
	rig:Destroy()
	kit:Destroy()
	return table.concat(out, "\n"), total
end

return SelfClip
