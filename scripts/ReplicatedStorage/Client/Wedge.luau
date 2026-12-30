--[[ Out of a gap that holds you (Brady, 30 Dec 2026: "i got stuck between a tree and a wall"). The maps shouldn't have one (DevTools/Gaps), this is the net under them, for
     survivors and for whoever plays the monster. Game/Stuck on the server only helps out of cages, and it can't see which way somebody pushes. This computer can:
       somebody pushes for SECONDS, one way and also the other way, and their body doesn't move: they are put back to where they walked a moment ago
     Whoever just runs against a wall pushes one way only, and nothing happens. Wedge.log: what it did, for tests ]]
local View = require(script.Parent:WaitForChild("View"))

local SECONDS, STILL, AGAIN = 0.9, 0.7, 3 -- STILL: studs. AGAIN: seconds between two times
local BACK, KEEP = 2.5, 12 -- so far back at least; spots it remembers
local FLAT = Vector3.new(1, 0, 1)
local BUSY = { "VaultFor", "BeingKilled", "Felled", "Seat", "Aboard", "ChainLeft", "Hiding", "Out" }

local Wedge = { log = {} }
local of, trail = nil, {}
local at, push, path, was, ways = nil, 0, 0, nil, {}
local free = 0

local function fresh(here)
	at, push, path, was = here, 0, 0, here
	table.clear(ways)
end

function Wedge.step(dt)
	local char = View.char()
	local root = char and char.PrimaryPart
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum) or not View.playing() or root.Anchored or hum.WalkSpeed < 4 then
		at = nil
		return
	end
	for _, name in BUSY do
		if char:GetAttribute(name) then
			at = nil
			return
		end
	end
	if of ~= char then
		of = char
		table.clear(trail)
	end
	local here = root.Position
	if not at then
		fresh(here)
	end
	path += ((here - was) * FLAT).Magnitude
	was = here
	if ((here - at) * FLAT).Magnitude > STILL then
		fresh(here)
		local newest = trail[#trail]
		if hum.FloorMaterial ~= Enum.Material.Air and (not newest or (newest.Position - here).Magnitude > 1.5) then
			table.insert(trail, root.CFrame)
			if #trail > KEEP then
				table.remove(trail, 1)
			end
		end
		return
	end
	local way = hum.MoveDirection * FLAT
	if way.Magnitude < 0.3 then
		return -- they take a breath between two tries
	end
	push += dt
	way = way.Unit
	local other = false
	for _, w in ways do
		other = other or w:Dot(way) < -0.3
	end
	if not other and #ways < 8 then
		table.insert(ways, way)
	end
	if not other or push < SECONDS or path > push * 2 or os.clock() < free then
		return
	end
	for i = #trail, 1, -1 do
		local cf = trail[i]
		if ((cf.Position - here) * FLAT).Magnitude > BACK then
			free = os.clock() + AGAIN
			table.insert(Wedge.log, here)
			root.CFrame = root.CFrame.Rotation + cf.Position
			root.AssemblyLinearVelocity = Vector3.zero
			for k = #trail, i, -1 do
				trail[k] = nil
			end
			fresh(cf.Position)
			return
		end
	end
end

return Wedge
