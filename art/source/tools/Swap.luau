--[[ Puts better versions of single models into a map that is already standing. Names, places, attributes and everything else in the map stay.
     local swap = require(this)
     swap({ 129472784200697 }, "PineGear", { workspace.Maps.Bigfoot })      ids of uploaded models, the pack of ServerStorage.ForgeKit they belong to, where to look
     Works by the mesh: every part that shows an old mesh of that prop gets the new one, turned and scaled as the old one was. Works in Edit, also during a playtest. ]]
local SS = game:GetService("ServerStorage")
local V3, CF = Vector3.new, CFrame.new
local function scaled(at, v) -- an At of the kit under a scale in the model's own axes
	return CF(at.Position * v) * at.Rotation
end
local function through(at, v) -- the same scale, seen from the mesh's axes
	return V3(math.abs(at.XVector:Dot(v)), math.abs(at.YVector:Dot(v)), math.abs(at.ZVector:Dot(v)))
end
local function axis(at)
	return math.abs(at.XVector.X) > 0.9 and "0" or math.abs(at.XVector.Y) > 0.9 and "2" or "1"
end
return function(ids, pack, roots)
	local shelf = SS.ForgeKit[pack]
	local rows, said = {}, {}
	for _, id in ids do
		local model = game:GetObjects("rbxassetid://" .. id)[1]
		local names, old = {}, {}
		for _, q in model:GetDescendants() do
			local prop = q:IsA("MeshPart") and q.Name:match("^(.-)_%a+%d?%a?$")
			if prop then
				names[prop] = true
			end
		end
		for name in names do
			old[name] = shelf:FindFirstChild(name) and shelf[name]:Clone()
		end
		local run = SS.CinemaBuilders:Clone()
		run.Name, run.Parent = "Run", SS
		require(run.Forge).sort(model, pack)
		run:Destroy()
		for name, was in old do
			for _, p in was:GetChildren() do
				local best
				for _, n in shelf[name]:GetChildren() do
					if n.Name == p.Name and axis(n:GetAttribute("At")) == axis(p:GetAttribute("At")) and n.CanCollide == p.CanCollide then
						best = best and (best.Size - p.Size).Magnitude < (n.Size - p.Size).Magnitude and best or n
					end
				end
				if best then
					rows[p.MeshId] = { name = name, old = p, new = best }
				else
					table.insert(said, name .. "." .. p.Name .. " has no new version")
				end
			end
			if #was:GetChildren() ~= #shelf[name]:GetChildren() then
				table.insert(said, ("%s had %d parts and now has %d"):format(name, #was:GetChildren(), #shelf[name]:GetChildren()))
			end
		end
	end
	local count = {}
	for _, root in roots do
		for i, c in root:GetDescendants() do
			local r = c:IsA("MeshPart") and rows[c.MeshId]
			if r and r.old.MeshId ~= r.new.MeshId then
				local a, b = r.old:GetAttribute("At"), r.new:GetAttribute("At")
				local ratio = c.Size / r.old.Size
				local v = a:VectorToWorldSpace(ratio) -- back into the model's axes
				v = V3(math.abs(v.X), math.abs(v.Y), math.abs(v.Z))
				local cf = c.CFrame * scaled(a, v):Inverse()
				c:ApplyMesh(r.new)
				c.Size, c.CFrame = r.new.Size * through(b, v), cf * scaled(b, v)
				for _, key in { "Shut", "Open" } do -- a door moves between these two: the new mesh has another middle, so they move with it (28 Dec 2026: without this it came apart)
					local pose = c:GetAttribute(key)
					if pose then
						c:SetAttribute(key, pose * scaled(a, v):Inverse() * scaled(b, v))
					end
				end
				count[r.name] = (count[r.name] or 0) + 1
			end
			if i % 1500 == 0 then
				task.wait()
			end
		end
	end
	for name, n in count do
		table.insert(said, name .. " " .. n .. " parts")
	end
	return table.concat(said, "\n")
end
