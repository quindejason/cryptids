--[[ How far a monster makes out people (Brady, 29 Dec 2026: "i can see someone acrsos the map and they cant see u at all").
     On its screen, and on the screen of whoever watches through it, people sink into whatever is behind them with the distance: from Config.Sight.Far[1] studs on they
     get fainter, and at Far[2] nobody is there any more. Somebody whose lamp burns can be made out Lit times as far. The map itself stays as it is, so the monster
     still finds its way. The other side of it is in Client/Night: people see the monster's shape up to the same distance.
     No dark shape (a Highlight) on the way there: it isn't touched by fog, and on the Wendigo's map people stood out ten times as much with it as without (measured).
     Not for somebody in a hiding place (Client/Unseen), nor for whoever is being caught, nor while an ability shows them to it (SeenUntil).
       Far.shape(d, lit)   how much is gone at d studs, 0 to 1 ]]
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sight = View.Config.Sight

local Far = {}
local bodies = {} -- char -> { k, list, at, clear }

function Far.shape(d, lit)
	local times = lit and Sight.Lit or 1
	return math.clamp((d / times - Sight.Far[1]) / (Sight.Far[2] - Sight.Far[1]), 0, 1)
end

local function drawn(char)
	local list = {}
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then
			table.insert(list, d)
		end
	end
	return list
end

local function put(char, b, k)
	b.k = k
	local clear = k * 0.98 -- never quite 1: that means "down in the basket" to Client/Night
	if os.clock() > b.at then -- hats and tools come later
		b.list, b.at = drawn(char), os.clock() + 0.7
		b.clear = nil
	end
	if clear ~= b.clear then
		b.clear = clear
		for _, d in b.list do
			d.LocalTransparencyModifier = clear
		end
	end
end

function Far.step()
	local who = Eyes.watching or View.char()
	local monster = who ~= nil and who:GetAttribute("Role") == "Cryptid" and View.hunting() and View.phase() == "Hunt" and not View.away
	local eye, now = workspace.CurrentCamera.CFrame.Position, workspace:GetServerTimeNow()
	for _, char in monster and View.people() or {} do
		if not bodies[char] and char.PrimaryPart and char ~= who and (char.PrimaryPart.Position - eye).Magnitude > Sight.Far[1] and not char:GetAttribute("Hiding") then
			bodies[char] = { k = 0, at = 0 }
		end
	end
	for char, b in bodies do
		local root = char.Parent and char.PrimaryPart
		local k = 0
		if monster and root and not char:GetAttribute("Hiding") and not char:GetAttribute("BeingKilled") and (char:GetAttribute("SeenUntil") or 0) < now then
			k = math.round(Far.shape((root.Position - eye).Magnitude, char:GetAttribute("LightOn") == true) * 40) / 40
		end
		if k ~= b.k or os.clock() > b.at then
			put(char, b, k)
		end
		if k == 0 then
			bodies[char] = nil
		end
	end
end

return Far
