--[[ Dead trees beside the paths that somebody can push over behind them (Brady, 26 Dec 2026: "add more things to slow the monster down").
     A map has them as Props.Topple1..n: a part whose pivot is the hinge, and Fall = where the pivot goes. Each falls once.
     It takes FALLS seconds. Whoever hunts and stands under it then is stunned, by the same rule as a flare: never twice in a row. Afterwards the trunk
     lies across the path, and both sides have to jump over it. How it looks on the way down is Client/Topples. ]]
local Actors = require(script.Parent.Actors)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local FALLS, LONG, WIDE, STUN = 0.85, 17, 3.4, 2.5

local function land(kit, part, to)
	part:PivotTo(to)
	part.CanCollide = false
	local foot, along = to.Position, to.UpVector
	kit:sound("LogDrop", foot + along * 9, 1, 150)
	local now = os.clock()
	for _, c in Actors.monsters() do
		if c.killing or now < c.immuneUntil then
			continue
		end
		local off = c.root.Position - foot
		local t = math.clamp(off:Dot(along), 0, LONG)
		local side = (off - along * t) * Vector3.new(1, 0, 1)
		if side.Magnitude < WIDE and math.abs(off.Y) < 14 then
			c.stunnedUntil = math.max(c.stunnedUntil, now + STUN)
			c.immuneUntil = c.stunnedUntil + Config.Stun.Immunity
			c.swing, c.mods = nil, {}
			c.char:SetAttribute("Felled", true) -- Client/Motion: down under a trunk is another picture than blinded
			task.delay(c.stunnedUntil - now + 0.6, c.char.SetAttribute, c.char, "Felled", nil)
			kit:hint(c, "A tree came down on you")
			kit:announce("The tree came down on him")
		end
	end
	-- Solid only once nobody stands in it: nothing may be pushed through the ground.
	for _ = 1, 40 do
		local free = true
		for _, a in Actors.list do
			local off = a.root.Position - foot
			local t = math.clamp(off:Dot(along), 0, LONG)
			free = free and (not a.alive or ((off - along * t) * Vector3.new(1, 0, 1)).Magnitude > 3)
		end
		if free then
			break
		end
		task.wait(0.15)
	end
	part.CanCollide = true
end

return function(kit)
	for i = 1, 100 do
		local part = kit.props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		local to = part:GetAttribute("Fall")
		local t
		t = kit:task(part, {
			action = "Push it over", object = "Dead tree", hold = 0.35, range = 9, lift = -5, extra = true,
			done = function(a)
				t.remove()
				part.CanCollide = false
				part:SetAttribute("Fell", workspace:GetServerTimeNow())
				kit:sound("HouseCreak", part, 1, 120)
				task.delay(FALLS, land, kit, part, to)
			end,
		})
	end
end
