--!nocheck
--[[ Doors of hiding places and boxes open outwards. Until 28 Dec 2026 every hinged one turned the wrong way, inwards through the side wall. Forge builds them right
     now; this puts right what already stands. Safe to run again: a door that opens outwards is left alone.
     Runs only while editing:   require(this:Clone())(workspace.Maps)   or with one map. Returns how many it turned, per map. ]]
local FLAT = Vector3.new(1, 0, 1)

return function(root)
	local out, turned = {}, {}
	for _, d in root:GetDescendants() do
		local shut, open = d:GetAttribute("Shut"), d:GetAttribute("Open")
		local place = d.Parent
		local way = d:IsA("BasePart") and typeof(shut) == "CFrame" and typeof(open) == "CFrame" and place:IsA("BasePart") and place:GetAttribute("Out")
		if not way then
			continue
		end
		local _, turn = (open.Rotation * shut.Rotation:Inverse()):ToOrientation()
		local ahead = (way.Position - place.Position) * FLAT
		if math.abs(turn) < 1 or ahead.Magnitude < 0.1 or (open.Position - shut.Position):Dot(ahead.Unit) > 0 then
			continue
		end
		local move, c, s = open.Position - shut.Position, 1 - math.cos(turn), math.sin(turn)
		local hinge = shut.Position + Vector3.new(c * move.X + s * move.Z, 0, c * move.Z - s * move.X) / (2 * c)
		local function at(angle)
			local rot = CFrame.Angles(0, angle, 0)
			return rot * shut.Rotation + hinge + rot * (shut.Position - hinge)
		end
		local _, now = (d.CFrame.Rotation * shut.Rotation:Inverse()):ToOrientation() -- some stand a little open
		d:SetAttribute("Open", at(-turn))
		d.CFrame = at(-now)
		local map = d
		while map.Parent and map.Parent ~= root and map ~= root do
			map = map.Parent
		end
		turned[map.Name] = (turned[map.Name] or 0) + 1
	end
	for name, n in turned do
		table.insert(out, name .. " " .. n)
	end
	table.sort(out)
	return #out > 0 and table.concat(out, "\n") or "nothing to turn"
end
