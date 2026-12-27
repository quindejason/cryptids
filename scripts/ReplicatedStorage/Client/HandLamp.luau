--!nocheck
--[[ The flashlight as a model (art/source/timber/handlamp.py, HandLamp.glb, put in place by CinemaBuilders/HandLamp), for your own hand,
     for the hands of the others and for the shop. It lies in ReplicatedStorage.WorkKit.HandLamp with its glass at 0, 0, 0, looking along -Z.
     Its skin is laid over the colour of each part, so a look (Shared/Looks) is three colours and nothing else:
       HandLamp.make(parent, at)   -> pieces { part, at, as = "body", "dark", "head" or nil }, lens     or nil if the model isn't in this place
       HandLamp.wear(pieces, look) -> gives them the colours of a look ]]
local HandLamp = {}
local AS = { Body = "body", Trim = "dark", Head = "head" }
local GLASS = Color3.fromRGB(255, 238, 206)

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
