--[[ The steamer on Loch Ness, on every screen the same: where she is and where her searchlight points follow from the clock of the server.
     The server only sets two attributes on Props.Steamer: Sails (workspace:GetServerTimeNow() when she sets off) and Seconds (how long she takes).
     The scenario asks Steamer.spot too, to know whom the light hits. A film moves her by itself (Cinema/Films/LochNess). ]]
local Steamer = {}
local V3, CF = Vector3.new, CFrame.new

-- Where she is after k (0 to 1) of her way: out of the mist, round a wide bend, along the end of the pier.
function Steamer.at(ship, k)
	local a, b, c = ship:GetAttribute("Away"), ship:GetAttribute("Turn"), ship:GetAttribute("Moored")
	if k >= 1 then
		return c
	end
	k = 1 - (1 - k) ^ 1.8 -- she slows down as she comes in
	local u = 1 - k
	local p = a.Position * (u * u) + b.Position * (2 * u * k) + c.Position * (k * k)
	local way = (b.Position - a.Position) * u + (c.Position - b.Position) * k
	return CFrame.lookAlong(p, way):Lerp(CF(p) * c.Rotation, math.clamp((k - 0.8) / 0.2, 0, 1) ^ 2)
end

-- The place on the pier that her searchlight is on: up and down it, from its end to the shore and back in 14 seconds.
function Steamer.spot(ship, now)
	local s = 0.5 - 0.5 * math.cos(now / 14 * math.pi * 2)
	return (ship:GetAttribute("Moored") * CF(-(14 + 120 * s), 0, 20)).Position + V3(0, 6, 0)
end

function Steamer.aim(ship, spot)
	local lens = ship:FindFirstChild("Search", true)
	if lens then
		lens.CFrame = CFrame.lookAt(lens.Position, spot)
	end
end

function Steamer.foam(ship, on)
	for i = 1, 2 do
		local p = ship:FindFirstChild("Foam" .. i, true)
		if p then
			p.ParticleEmitter.Enabled = on
		end
	end
end

local there
function Steamer.step(Sounds)
	local map = workspace:FindFirstChild("ActiveMap")
	local ship = map and map:FindFirstChild("Props") and map.Props:FindFirstChild("Steamer")
	local sails = ship and ship:GetAttribute("Sails")
	if not sails then
		there = nil
		return
	end
	local now = workspace:GetServerTimeNow()
	local k = math.clamp((now - sails) / ship:GetAttribute("Seconds"), 0, 1)
	if there ~= ship then
		if k < 1 or not ship:GetAttribute("In") then
			ship:PivotTo(Steamer.at(ship, k))
		end
		if k >= 1 then
			there = ship
		end
		Steamer.foam(ship, k < 0.97)
	end
	Steamer.aim(ship, Steamer.spot(ship, now))
	Sounds.loop("Paddles", k < 0.98 and 0.9 or 0.25, { name = "Paddles", at = ship, range = 260 })
end

return Steamer
