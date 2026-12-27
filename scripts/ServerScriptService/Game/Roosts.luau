--[[ Ravens that sit in dead trees and fly up when somebody runs past (method/light-and-life.md). The same for both sides: they say that somebody ran there,
     not who it was. Whoever walks or crouches doesn't disturb them, nor whoever stands and calls. So a false voice stays a secret.
     A map has them as Props.Roost1..n: a part in the middle of the birds, with an Attachment for each bird. The model is ReplicatedStorage.Ravens.
     A scenario that wants them calls require(Game.Roosts)(kit). How it looks: Client/Alive, which reads two attributes of the part:
       Flew = the server's time when they left, nil while they sit      From = where the runner was
     A roost may say what it is: Kit = the model's name (none = "Ravens"), Call = the sound as they leave ("" = none, none = "Raven"),
     Near = from how many studs they take fright (none = 19). The egrets of La Creciente: Kit "Egrets", no call, 16 studs. ]]
local Actors = require(script.Parent.Actors)
local Combat = require(script.Parent.Combat)
local NEAR, RUNS = 19, 13 -- studs from the tree, and studs a second: sprinting is 19.5, walking 10.5, a hunter 16 and more, out of breath 12
local AWAY, CLEAR = 45, 55 -- they come back after so many seconds, once nobody is that near
local HEARD = 150
local FLAT = Vector3.new(1, 0, 1)

return function(kit)
	local roosts = {}
	for i = 1, 100 do
		local part = kit.props:FindFirstChild("Roost" .. i)
		if not part then
			break
		end
		table.insert(roosts, { part = part })
	end
	local clock = 0
	kit:everyTick(function(dt)
		clock += dt
		if clock < 0.2 or not Combat.live then
			return
		end
		clock = 0
		local now = os.clock()
		for _, r in roosts do
			local nearest, who
			for _, a in Actors.list do
				local d = a.alive and not a.hidden and ((a.root.Position - r.part.Position) * FLAT).Magnitude
				if d and (not nearest or d < nearest) then
					nearest, who = d, a
				end
			end
			if r.flew then
				if now - r.flew > AWAY and (nearest or 999) > CLEAR then
					r.flew = nil
					r.part:SetAttribute("Flew", nil)
				end
			elseif nearest and nearest < (r.part:GetAttribute("Near") or NEAR) and (who.root.AssemblyLinearVelocity * FLAT).Magnitude > RUNS then
				r.flew = now
				r.part:SetAttribute("From", who.root.Position)
				r.part:SetAttribute("Flew", workspace:GetServerTimeNow())
				local call = r.part:GetAttribute("Call") or "Raven"
				if call ~= "" then
					kit:sound(call, r.part, 1, HEARD)
				end
			end
		end
	end)
end
