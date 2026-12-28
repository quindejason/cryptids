--!nocheck
--[[ One house of a standing map again, after its model or its notes have changed, without building the whole map anew.
     require(this)(workspace.Maps.ElSilbon, "Vault", { "PuebloOutside" })   -- the group in Scenery, and the kits its pieces come from
     The new model has to be in ServerStorage.ForgeKit first (Forge.sort). What scripts look for (Props, Points) is not touched. ]]
local K = require(script.Parent.MapKit)
local Forge = require(script.Parent.Forge)

return function(map, name, packs, model, options)
	local old = map.Scenery[name]
	local cf = old:GetAttribute("At")
	assert(cf, name .. " has no attribute At")
	local notes = {}
	for _, pack in packs do
		table.insert(notes, require(script.Parent[pack]))
	end
	local b = setmetatable({ centre = map.WorldPivot.Position, rng = Random.new(1), map = map, missing = {}, rooms = {}, keep = {}, scenery = map.Scenery, props = map.Props, points = map.Points, into = map.Scenery }, K)
	local f = Forge.on(b, packs, notes)
	local before = {}
	for _, d in map.Props:GetChildren() do
		before[d] = true
	end
	local new = b:group(name, function(m)
		for key, v in old:GetAttributes() do
			m:SetAttribute(key, v)
		end
		f:raise(model or name, cf, options)
	end)
	for _, d in map.Props:GetChildren() do -- hiding places and boxes are numbered: those that stand there already stay
		if not before[d] then
			d:Destroy()
		end
	end
	old:Destroy()
	local missing = {}
	for piece in f.missing do
		table.insert(missing, piece)
	end
	return ("%s: %d parts%s"):format(name, #new:GetDescendants(), #missing > 0 and ", missing " .. table.concat(missing, ", ") or "")
end
