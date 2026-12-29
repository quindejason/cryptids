--!nocheck
--[[ The flashlight as a model (art/source/timber/handlamp.py, HandLamp.glb, put in place by CinemaBuilders/HandLamp), for your own hand,
     for the hands of the others and for the shop. It lies in ReplicatedStorage.WorkKit.HandLamp with its glass at 0, 0, 0, looking along -Z.
     Its skin is laid over the colour of each part, so a look (Shared/Looks) is three colours and nothing else:
       HandLamp.make(parent, at)   -> pieces { part, at, as = "body", "dark", "head" or nil }, lens     or nil if the model isn't in this place
       HandLamp.wear(pieces, look) -> gives them the colours of a look
       HandLamp.kit(look, parent)  -> a lamp of several pieces out of ReplicatedStorage.Lamps (a look with `kit`, sorted by CinemaBuilders/Forge:
                                      every piece has the attribute At). One part nobody sees, as large as the whole lamp and look.long tall;
                                      the pieces are welded to it, so moving that one part moves the lamp. nil for a kit of the old kind. ]]
local Swarm = require(script.Parent.Swarm)
local Kept = require(script.Parent.Kept)
local HandLamp = {}
local AS = { Body = "body", Trim = "dark", Head = "head" }
local GLASS = Color3.fromRGB(255, 238, 206)

function HandLamp.kit(look, parent, scale) -- scale: smaller in your own hand (Client/Night)
	local from = game:GetService("ReplicatedStorage"):FindFirstChild("Lamps")
	from = from and look.kit and from:FindFirstChild(look.kit)
	local parts, low, high = {}, Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in from and from:GetChildren() or {} do
		local at = p:IsA("BasePart") and not p:GetAttribute("Moves") and p:GetAttribute("At")
		if typeof(at) == "CFrame" then -- the old lanterns of one piece carry something else under that name
			local s = p.Size
			local half = Vector3.new(
				math.abs(at.XVector.X) * s.X + math.abs(at.YVector.X) * s.Y + math.abs(at.ZVector.X) * s.Z,
				math.abs(at.XVector.Y) * s.X + math.abs(at.YVector.Y) * s.Y + math.abs(at.ZVector.Y) * s.Z,
				math.abs(at.XVector.Z) * s.X + math.abs(at.YVector.Z) * s.Y + math.abs(at.ZVector.Z) * s.Z
			) / 2
			low, high = low:Min(at.Position - half), high:Max(at.Position + half)
			table.insert(parts, { p, at })
		end
	end
	if #parts == 0 then
		return nil
	end
	local size, mid = high - low, (high + low) / 2
	local k = (look.long or size.Y) / size.Y * (scale or 1)
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Lantern", size * k, 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch, root.CastShadow = true, false, false, false, false
	for _, d in parts do
		local q = d[1]:Clone()
		q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Massless = false, false, false, false, false, true
		q.Size = d[1].Size * k
		q.CFrame = CFrame.new((d[2].Position - mid) * k) * d[2].Rotation
		if q.Material == Enum.Material.Neon and look.beam then -- its glass, or its flame
			q.Color = look.beam
		elseif q.Material == Enum.Material.Glass then -- real glass bends what is behind it, and in the dark it tears it to pieces
			q.Material, q.Transparency = Enum.Material.SmoothPlastic, math.max(q.Transparency, 0.88)
		end
		local weld = Instance.new("Weld") -- says itself where the piece sits: a WeldConstraint forgets it when the lamp is moved before it is in the world
		weld.Part0, weld.Part1, weld.C0 = root, q, q.CFrame
		weld.Parent = q
		q.Parent = root
	end
	local g = not from:FindFirstChild("Glass") and look.glass -- the tube between its two ends isn't modelled: { how far from the middle, its lower and its upper edge }, in the model's own studs
	if g then
		local tube = Instance.new("Part")
		tube.Name, tube.Shape, tube.Material = "Glass", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic
		tube.Color, tube.Transparency, tube.Reflectance = look.pane or Color3.fromRGB(196, 214, 206), 0.82, 0.08
		tube.Anchored, tube.CanCollide, tube.CanQuery, tube.CanTouch, tube.CastShadow, tube.Massless = false, false, false, false, false, true
		tube.Size = Vector3.new(g[3] - g[2], g[1] * 2, g[1] * 2) * k
		tube.CFrame = CFrame.new((Vector3.new(0, (g[2] + g[3]) / 2, 0) - mid) * k) * CFrame.Angles(0, 0, math.pi / 2)
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = root, tube, tube.CFrame
		weld.Parent = tube
		tube.Parent = root
	end
	Swarm.live(root, from, k, mid, scale ~= nil and scale < 1) -- what is alive in it, if anything is
	Kept.live(root, from, k, mid, scale ~= nil and scale < 1)
	root.Parent = parent
	return root
end

function HandLamp.make(parent, at)
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("WorkKit")
	local from = kit and kit:FindFirstChild("HandLamp")
	if not from then
		return nil
	end
	local pieces, lens = {}, nil
	for _, p in from:GetChildren() do
		if p:IsA("MeshPart") then
			local q = p:Clone()
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Massless = true, false, false, false, false, true
			local piece = { part = q, at = (at or CFrame.identity) * p.CFrame, as = AS[p.Name] }
			q.CFrame = piece.at
			if p.Name == "Lens" then
				q.Color, q.Material, lens = GLASS, Enum.Material.Neon, q
			end
			q.Parent = parent
			table.insert(pieces, piece)
		end
	end
	return pieces, lens
end

function HandLamp.wear(pieces, look)
	for _, piece in pieces do
		if piece.as then
			piece.part.Color = look[piece.as]
		end
	end
end

return HandLamp
