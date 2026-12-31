--[[ She in the first hunt, from the moment he is close until he has her (Brady, 30 Dec 2026, 14:12 ET: "the bot starts running in a straight line and you follow in a straight line, but the bot is just
     barely outrunning you so you're prompted to use chilling whistle"; 17:16 ET, after playing it: "make her like easier to catch and more simple so she doesn't like run around she just runs in an easy path").
       Lure.run(actor, him, { inside = function(place), gone = function(), slowed = function(), at = middle of the field, r = how far it goes })
     She walks with the same legs as in the hunts while waiting (Minds/Legs) and at one steady speed. One way: straight on, and in a wide bend along the edge. No hiding, no tricks, no turning back.
     Before the whistle a little faster than he is; in the cold she drags herself on; after his first blow a short dash, and then slower than he is. If he is far away she stands and looks back. ]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local S = Config.Survivor
local Actors = require(script.Parent.Parent.Actors)
local Legs = require(script.Parent.Legs)

local Lure = {}
local FLAT = Vector3.new(1, 0, 1)
local LEG, STEP = 30, 6 -- studs: how far ahead she makes up her mind, and how finely the ground is looked at
local FAR, BACK = Config.Cryptids.ElSilbon.Second.Range - 6, Config.Cryptids.ElSilbon.Second.Range - 14 -- studs: she stands when he is that far away, and runs again when he is that near. So she is always in reach of his whistle
local AHEAD, DASH, TIRED = 1.07, 1.1, 0.74 -- before the whistle, as part of his speed; seconds she dashes after his first blow; then
local BENDS = { 0, 12, -12, 25, -25, 40, -40, 60, -60, 85, -85, 115, -115, 150, -150 }

local function open(feet, dir, params, inside) -- how far it is flat, dry and wide enough that way, and where that ends
	local at, far = feet, 0
	while far < LEG do
		local down = workspace:Raycast(at + dir * STEP + Vector3.new(0, 7, 0), Vector3.new(0, -14, 0), params)
		if not down or down.Material == Enum.Material.Water or down.Normal.Y < 0.85 or math.abs(down.Position.Y - at.Y) > 2.5 or not inside(down.Position) then
			break
		end
		local way = down.Position - at
		if workspace:Spherecast(at + Vector3.new(0, 1.9, 0), 1.2, way, params) or workspace:Spherecast(at + Vector3.new(0, 4, 0), 1.2, way, params) then
			break
		end
		at, far = down.Position, far + STEP
	end
	return far, at
end

-- The next stretch: on as before, bending along the edge, round what stands there on the nearer side
local function stretch(feet, dir, him, o)
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true, false
	params.FilterDescendantsInstances = Actors.chars()
	local out, to = (feet - o.at) * FLAT, (him - feet) * FLAT
	if out.Magnitude > o.r * 0.4 then
		local along = out.Unit:Cross(Vector3.yAxis)
		along = along:Dot(dir) < 0 and -along or along
		local k = math.clamp((out.Magnitude / o.r - 0.4) / 0.4, 0, 1)
		dir = dir:Lerp((along - out.Unit * 0.4 * k).Unit, k).Unit
	end
	local best, bestDir, most
	for _, deg in BENDS do
		local d = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(dir)
		local far, at = open(feet, d, params, o.inside)
		local score = far - math.abs(deg) * 0.13 - (to.Magnitude > 0.1 and to.Magnitude < 34 and d:Dot(to.Unit) > 0.35 and 40 or 0) -- never into his arms
		if far >= STEP and (not best or score > most) then
			best, bestDir, most = at, d, score
		end
		if deg == 0 and score >= LEG then
			break
		end
	end
	return best, bestDir
end

function Lure.run(a, c, o)
	local legs = Legs.new(a, { turn = 420 })
	local his = Config.Cryptids[c.char:GetAttribute("CryptidId") or "ElSilbon"].Speed
	local away = (a.root.Position - c.root.Position) * FLAT
	local dir = away.Magnitude > 0.5 and away.Unit or (a.root.CFrame.LookVector * FLAT).Unit
	local goal, asked, looks = nil, 0, os.clock()
	local speed, stands, hurtAt = 0, false, nil
	while a.alive and a.char.Parent and not o.gone() do
		local dt = RunService.Heartbeat:Wait()
		local now = os.clock()
		local him, here = c.root.Position, a.root.Position
		local to = (him - here) * FLAT
		local gap = to.Magnitude
		a.stamina = 1
		if a.char:GetAttribute("Hurt") then
			hurtAt = hurtAt or now
		end
		if stands then
			stands = gap > BACK
		else
			stands = gap > FAR
		end
		local want
		local chill = c.mods.chill
		local freezes = chill and chill.untilTime > now and not hurtAt and not o.slowed() -- his whistle: she stops dead, so that a well aimed first one reaches her
		if stands or freezes then
			want = 0
		elseif hurtAt then
			want = now - hurtAt < DASH and S.Sprint or his * TIRED
		elseif o.slowed() then
			want = S.Jog * 0.95 -- and the cold leaves 55 % of it
		else
			want = gap < 11 and S.Sprint * 1.05 or his * AHEAD
		end
		speed += math.clamp(want - speed, -dt * (freezes and 60 or 22), dt * 34)
		if speed > 2 then
			local barred = gap < 14 and gap > 0.1 and dir:Dot(to.Unit) > 0.35 and now - asked > 0.3 -- he stands in her way
			if barred or not goal or ((goal - here) * FLAT).Magnitude < 12 and now - asked > 0.25 or legs.lost and now - asked > 0.6 then
				asked = now
				if barred then
					dir = -to.Unit
				end
				local at, d = stretch(legs:feet(), dir, him, o)
				goal, dir = at or goal, d or dir
				if at then -- nothing stands on this stretch: straight there. Working out a way took a second, and she sat while he was already beside her (30 Dec 2026)
					legs:straight(goal + Vector3.new(0, 1, 0))
				end
			end
			local fast = speed > S.Jog * 0.9
			a.pace = speed / (fast and S.Sprint or S.Walk)
			if goal then
				legs:go(goal + Vector3.new(0, 1, 0), fast)
			end
			looks = looks < now - 5 and now or looks
			legs:look(now - looks < 0.6 and him or nil) -- over the shoulder
		else
			a.pace, goal = 1, nil
			legs:halt()
			legs:look(him) -- she stands, out of breath, and sees whether he comes
		end
		legs:step(dt)
	end
	a.pace = nil
	legs:halt()
	if a.alive and a.char.Parent then
		a.hum:Move(Vector3.zero)
	end
end

return Lure
