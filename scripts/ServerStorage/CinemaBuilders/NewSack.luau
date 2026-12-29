--!nocheck
--[[ Gives El Silbón the one sack that really opens, in place of the four pieces Sack, SackNeck, SackOpen and SackInside that were
     swapped in one frame (Brady, 27 Dec 2026: "it's j teleporting into different positions rather than actually being animated").
     The file is Sack.glb from art/source/el-silbon/sack.py, uploaded as a Model: two pieces, Sack and SackInside, with the bones
     Client/Sack moves. Runs only while editing:
         require(ServerStorage.CinemaBuilders.NewSack:Clone())(70641648399503)      the upload, or the model if it is loaded already
     It changes ReplicatedStorage.Cryptids.ElSilbon and keeps the old body as ServerStorage.Backup_20261227_ElSilbonBody.
     Run it again and nothing changes. The figure in the lobby afterwards: CasePose ("ElSilbon").
     A second argument is another body to change instead, such as a figure of a film, or ReplicatedStorage.LookBodies.Straw with its own
     Sack.glb (its cloth is cut up in the same way, but has other holes). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local INSIDE = Color3.fromRGB(26, 20, 15) -- no picture on it, only this colour
local OLD = { "Sack", "SackNeck", "SackOpen", "SackInside" }

return function(file, body)
	local main = body == nil
	body = body or ReplicatedStorage.Cryptids.ElSilbon
	if body:FindFirstChild("RimA0", true) then
		return body, "it has the new sack already"
	end
	if type(file) == "number" then
		file = game:GetObjects("rbxassetid://" .. file)[1]
	end
	local raw = file:Clone()
	local old, chest = body.Sack, body.UpperTorso
	if main and not ServerStorage:FindFirstChild("Backup_20261227_ElSilbonBody") then
		local keep = body:Clone()
		keep.Name = "Backup_20261227_ElSilbonBody"
		keep.Parent = ServerStorage
	end
	local size = body:GetScale()
	if math.abs(size - 1) > 1e-3 then
		raw:ScaleTo(size)
	end
	-- where the file belongs: its bone Sack3 goes where the old sack has it, and Sack1 has to fit then too
	local shift = body:FindFirstChild("Sack3", true).WorldPosition - raw:FindFirstChild("Sack3", true).WorldPosition
	local off = (body:FindFirstChild("Sack1", true).WorldPosition - raw:FindFirstChild("Sack1", true).WorldPosition - shift).Magnitude
	assert(off < 0.03 * size, ("The file is turned or scaled differently from the body: Sack1 is %.2f studs off"):format(off))
	local skin = old:FindFirstChildOfClass("SurfaceAppearance")
	local made = {}
	for _, name in { "Sack", "SackInside" } do
		local p = raw:FindFirstChild(name, true)
		assert(p and p:IsA("MeshPart"), "The file has no piece called " .. name)
		p.CFrame += shift
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
		p.CollisionGroup = old.CollisionGroup
		p.Transparency = 0
		for _, d in p:GetChildren() do
			if d:IsA("SurfaceAppearance") or d:IsA("JointInstance") or d:IsA("LuaSourceContainer") then
				d:Destroy()
			end
		end
		if name == "Sack" then
			p.DoubleSided, p.CastShadow = true, true -- thin cloth: seen from both sides
			p.Color, p.Material = old.Color, old.Material
			for k, v in old:GetAttributes() do -- how a look for Robux wears it (CinemaBuilders/Body)
				p:SetAttribute(k, v)
			end
			if skin then
				skin:Clone().Parent = p
			end
		else
			p.DoubleSided, p.CastShadow = false, false
			p.Color, p.Material = INSIDE, Enum.Material.Fabric
		end
		made[name] = p
	end
	for _, name in OLD do
		local p = body:FindFirstChild(name)
		if p then
			p:Destroy()
		end
	end
	-- a skin only follows bones in the part it is joined to: the old sack's bones lie in his chest. They go, and the new ones
	-- come in their place, each one by itself (Client/Sack places every bone from the root part, none hangs on another)
	for _, b in chest:GetChildren() do
		if b:IsA("Bone") and (string.sub(b.Name, 1, 4) == "Sack" or b.Name == "Open") then
			b:Destroy()
		end
	end
	local bones = 0
	for _, b in raw:GetDescendants() do
		if b:IsA("Bone") then
			local at = b.WorldCFrame + shift
			b.Parent = chest
			b.CFrame = chest.CFrame:ToObjectSpace(at)
			bones += 1
		end
	end
	assert(bones >= 24, "The file has only " .. bones .. " bones")
	for _, p in made do
		p.Parent = body
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = chest, p, chest.CFrame:ToObjectSpace(p.CFrame)
		weld.Parent = p
	end
	local count = 0
	for _, p in body:GetChildren() do
		if p:IsA("MeshPart") then
			count += 1
		end
	end
	if body:GetAttribute("Pieces") then
		body:SetAttribute("Pieces", count + 2)
	end
	raw:Destroy()
	return body, ("new sack in, %d pieces"):format(count + 2)
end
