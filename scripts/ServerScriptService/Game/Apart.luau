--[[ How close a monster and a person can get. Its hull is thinner than its fur: it could walk into somebody until their eyes were inside its chest and
     they no longer saw it (Brady, 27 Dec 2026: "u can kinda walk into Bigfoot or Bigfoot can walk into the player"). A ball around its hips now keeps
     people out. Only people feel it: walls, doors and trees still meet the hull. A ball and nothing with a flat top, so nobody can stand on it.
       Apart.monster(char, id)  as wide as it stands when it grabs somebody (near in its Moves), so a kill begins where they already are
       Apart.person(char)       off while they hide, ride, are being killed or have got away
       Apart.slip(s, c, till)   whoever was hit walks right through the monster, body and all, until then, and as long as they still stand in it (at most two seconds more).
                                The Wendigo stood in somebody's only way out until he could hit again (Brady, 29 Dec 2026)
       Apart.step(a, now)       every step (Actors.step) ]]
local PhysicsService = game:GetService("PhysicsService")
local Moves = require(game:GetService("ReplicatedStorage").Shared.Moves)

local Apart = {}
local HALF = 0.85 -- half a person
local FREE = { "Hiding", "Seat", "BeingKilled", "Out" }

for _, name in { "Monster", "Ward", "Vault", "CryptidSkin", "Person", "Space", "Slip" } do
	if not PhysicsService:IsCollisionGroupRegistered(name) then
		PhysicsService:RegisterCollisionGroup(name)
	end
end
for _, g in PhysicsService:GetRegisteredCollisionGroups() do
	PhysicsService:CollisionGroupSetCollidable("Space", g.name, g.name == "Person")
end
for _, name in { "Ward", "Vault", "CryptidSkin" } do -- what a person walked through before
	PhysicsService:CollisionGroupSetCollidable("Person", name, false)
	PhysicsService:CollisionGroupSetCollidable("Slip", name, false)
end
PhysicsService:CollisionGroupSetCollidable("Slip", "Monster", false)
PhysicsService:CollisionGroupSetCollidable("Slip", "Space", false)

function Apart.monster(char, id)
	local root, spec = char:FindFirstChild("HumanoidRootPart"), Moves[id]
	local tall = char:GetAttribute("Tall")
	if not (root and tall and spec and spec.Victim) or char:FindFirstChild("Space") then
		return
	end
	local wide = math.clamp(spec.Victim.near * char:GetScale() - 0.35 - HALF, 2, 3)
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size = "Space", Enum.PartType.Ball, Vector3.one * wide * 2
	p.Transparency, p.CastShadow, p.Massless, p.CanQuery, p.CanTouch = 1, false, true, false, false
	p.CustomPhysicalProperties, p.CollisionGroup = PhysicalProperties.new(0.7, 0, 0, 100, 1), "Space"
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, p
	weld.C0 = CFrame.new(0, 3.1 - tall, 0) -- the middle of a person's box
	p.CFrame = root.CFrame * weld.C0
	weld.Parent = p
	p.Parent = char
end

local OWN = { Default = true, Person = true, Slip = true }
local within = setmetatable({}, { __mode = "k" }) -- who is in a hiding place
function Apart.set(char)
	local slips, hides = char:GetAttribute("Slip"), char:GetAttribute("Hiding") ~= nil
	if hides or within[char] then -- the monster doesn't see them in there (Client/Unseen), so it mustn't bump into them either
		within[char] = hides or nil
		for _, name in { "CollisionPart", "Shins" } do
			local part = char:FindFirstChild(name)
			if part and (hides or part.CollisionGroup == "Vault") then
				part.CollisionGroup = hides and "Vault" or "Default" -- Vault touches nothing (Game/Ward)
			end
		end
		if hides then
			return
		end
	end
	local shins = char:FindFirstChild("Shins")
	if shins and OWN[shins.CollisionGroup] then
		shins.CollisionGroup = slips and "Slip" or "Default"
	end
	local box = char:FindFirstChild("CollisionPart")
	if not box or not OWN[box.CollisionGroup] then
		return
	end
	local free = char:GetAttribute("Alive") == false
	for _, name in FREE do
		free = free or char:GetAttribute(name) ~= nil and char:GetAttribute(name) ~= false
	end
	box.CollisionGroup = slips and "Slip" or free and "Default" or "Person"
end

function Apart.slip(s, c, till)
	s.slip = { till = till, from = c }
	s.char:SetAttribute("Slip", true)
end
function Apart.step(a, now)
	local slip = a.slip
	if slip and now > slip.till then
		local off = (a.root.Position - slip.from.root.Position) * Vector3.new(1, 0, 1)
		if off.Magnitude > 3.5 or now > slip.till + 2 or a.beingKilled then
			a.slip = nil
			a.char:SetAttribute("Slip", nil)
		end
	end
end

function Apart.person(char)
	local function set()
		Apart.set(char)
	end
	for _, name in { "Alive", "Slip", unpack(FREE) } do
		char:GetAttributeChangedSignal(name):Connect(set)
	end
	char.ChildAdded:Connect(function(d)
		if d.Name == "CollisionPart" then
			set()
		end
	end)
	set()
end

return Apart
