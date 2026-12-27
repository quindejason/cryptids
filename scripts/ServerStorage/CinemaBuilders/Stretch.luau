--!nocheck
--[[ A piece of an uploaded body made bigger without a new upload, until the file itself is uploaded again in the new size.
     Krampus's basket (Brady, 27 Dec 2026): it "isn't big enough to fit a player so u don't actually see their full body fall in".
     art/source/krampus/gear.py has the new size already. A file made from it is wide enough, and is left alone here (below).
     Runs only while editing. CinemaBuilders/Body calls it for a new body. For a body that is in the place already:
         require(game.ServerStorage.CinemaBuilders.Stretch)(game.ReplicatedStorage.Cryptids.Krampus, "Krampus")
     size = how big it becomes, at = where its middle goes from the body's root, both for a body of scale 1 and in the body's own
     directions: x right, y up, z behind it. Running it twice changes nothing. ]]
local V3 = Vector3.new
local Pieces = {
	Krampus = { Basket = { size = V3(4.6, 4.6, 3.4), at = V3(0, 1.05, 1.98), below = 4.5 } }, -- the side against his back stays where it was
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
		local size, new, wide = { p.Size.X, p.Size.Y, p.Size.Z }, {}, 0
		for i, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do -- which of its own sides lies along which of the body's
			local v = turned:VectorToWorldSpace(axis)
			local x, y, z = math.abs(v.X), math.abs(v.Y), math.abs(v.Z)
			if x >= y and x >= z then
				new[i], wide = st.size.X, size[i]
			else
				new[i] = y >= z and st.size.Y or st.size.Z
			end
		end
		local scale = model:GetScale()
		if wide >= st.below * scale then
			continue -- the new file
		end
		local to = root.CFrame * CFrame.new(st.at * scale) * turned
		p.Size = V3(new[1], new[2], new[3]) * scale
		local weld = p:FindFirstChildOfClass("Weld")
		if weld and weld.Part0 then
			weld.C0 = weld.Part0.CFrame:ToObjectSpace(to) * weld.C1
		end
		p.CFrame = to -- a weld does nothing while the body lies in storage
		table.insert(done, name)
	end
	return done
end
