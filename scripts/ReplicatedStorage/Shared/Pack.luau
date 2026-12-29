--[[ What a survivor carries besides the things of the mission: TWO places, and any mix (Brady, 29 Dec 2026, 14:17 ET: "make sure players can hold 2 bandages, 2 flares, 1 flare
     1 bandage"). Each kind keeps its own key and its own button, however many there are: nobody ever has to choose a place first. Flares: Q. Bandages: R.
     Full? What you take goes in the place of the other kind, and that one lies there instead. Two of the same are as many as anybody can have of it.
       Pack.count(char)          how many
       Pack.leaves(char, name)   may they take one more?  true / false, and what would stay there for it
       Pack.give(a, name)        SERVER: they have it now. Returns what they left for it          Pack.spend(a, name)   SERVER: one less
     The attributes on the body say it to everybody: Flares, Helper (Bandage or String of cans), Helpers (how many), Charm (asleep, Config.Charms.On). ]]
local Config = require(script.Parent.Config)
local Pack = { Most = 2 }

function Pack.count(char)
	return (char:GetAttribute("Flares") or 0) + (char:GetAttribute("Charm") and 1 or 0) + (char:GetAttribute("Helpers") or 0)
end

local function kind(name)
	return name == "Flare" and "Flare" or (name == Config.Helpers.Bandage.Name or name == Config.Helpers.Cans.Name) and "Helper" or "Charm"
end

function Pack.leaves(char, name)
	local flares, charm, helper = char:GetAttribute("Flares") or 0, char:GetAttribute("Charm"), char:GetAttribute("Helper")
	local what = kind(name)
	if what == "Helper" and helper and helper ~= name then -- cans and bandages share a key: one kind of them at a time
		return (char:GetAttribute("Helpers") or 0) == 1, helper
	elseif what == "Charm" and charm then
		return false, nil
	elseif Pack.count(char) < Pack.Most then
		return true, nil
	end
	local left = what ~= "Flare" and flares > 0 and "Flare" or what ~= "Helper" and helper or what ~= "Charm" and charm or nil
	return left ~= nil, left
end

function Pack.set(a, name, many)
	local what = kind(name)
	if what == "Flare" then
		a.flares = many
		a.char:SetAttribute("Flares", many)
	elseif what == "Helper" then
		a.helper, a.helps = many > 0 and name or nil, many
		a.char:SetAttribute("Helper", a.helper)
		a.char:SetAttribute("Helpers", many > 0 and many or nil)
	else
		a.charm = many > 0 and name or nil
		a.char:SetAttribute("Charm", a.charm)
	end
end
function Pack.has(a, name)
	local what = kind(name)
	return what == "Flare" and a.flares or what == "Helper" and (a.helper == name and a.helps or 0) or a.charm == name and 1 or 0
end
function Pack.spend(a, name)
	Pack.set(a, name, math.max(0, Pack.has(a, name) - 1))
end
function Pack.give(a, name)
	local ok, left = Pack.leaves(a.char, name)
	if not ok then
		return nil
	end
	if left then
		Pack.spend(a, left)
	end
	Pack.set(a, name, Pack.has(a, name) + 1)
	return left
end

return Pack
