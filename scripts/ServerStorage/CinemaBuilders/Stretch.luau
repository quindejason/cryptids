--!nocheck
--[[ A piece of an uploaded body made bigger without a new upload, until the file itself is uploaded again in the new size.
     Krampus's basket (Brady, 27 Dec 2026): it "isn't big enough to fit a player so u don't actually see their full body fall in".
     art/source/krampus/gear.py has the new size already. A file made from it is wide enough, and is left alone here (below).
     Runs only while editing. CinemaBuilders/Body calls it for a new body. For a body that is in the place already:
         require(game.ServerStorage.CinemaBuilders.Stretch)(game.ReplicatedStorage.Cryptids.Krampus, "Krampus")
     by = how much bigger, move = where its middle goes, both in the body's own directions: x right, y up, z behind it. ]]
local V3 = Vector3.new
local Pieces = {
	Krampus = { Basket = { by = V3(1.62, 1.257, 1.458), move = V3(0, -0.44, 0.6), below = 3.6 } }, -- the side against his back stays where it was
}

return function(model, id)
	local root = model:FindFirstChild("HumanoidRootPart")
	local done = {}
	for name, st in Pieces[id] or {} do
		local p = model:FindFirstChild(name)
		if not (root and p) then
			continue
		end
		local turned = root.CFrame.Rotation:ToObjectSpace(p.CFrame.Rotation)
		local size, grow, wide = { p.Size.X, p.Size.Y, p.Size.Z }, {}, 0
		for i, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do -- which of its own sides lies along which of the body's
			local v = turned:VectorToWorldSpace(axis)
			local x, y, z = math.abs(v.X), math.abs(v.Y), math.abs(v.Z)
			if x >= y and x >= z then
				grow[i], wide = st.by.X, size[i]
			else
				grow[i] = y >= z and st.by.Y or st.by.Z
			end
		end
		if wide >= st.below * model:GetScale() then
			continue -- the new file
		end
		local to = p.CFrame + root.CFrame:VectorToWorldSpace(st.move * model:GetScale())
		p.Size = V3(size[1] * grow[1], size[2] * grow[2], size[3] * grow[3])
		local weld = p:FindFirstChildOfClass("Weld")
		if weld and weld.Part0 then
			weld.C0 = weld.Part0.CFrame:ToObjectSpace(to) * weld.C1
		else
			p.CFrame = to
		end
		table.insert(done, name)
	end
	return done
end
