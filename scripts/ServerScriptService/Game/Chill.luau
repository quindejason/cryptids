--[[ El Silbón's second ability, the Chilling Whistle (Brady, 28 Dec 2026: "I like chilling whistle, it's like Bigfoot stomp a lil"): the one that helps him catch
     somebody. Counting is the one that finds them.
       He whistles, long and cold, and walks on a little slower meanwhile (Windup, Pace; once begun it goes through). Then the cold runs over the ground straight
       ahead of him, where he looks at that moment, Wave studs a second, out to Range: a long, very slim cone (Config.chill). Whoever it reaches is slow for Slow seconds.
       Something solid between him and them stops it, like Bigfoot's slam. So does a hiding place, a truck, a train.
     Good for somebody who runs away out of his arm's reach. He has to aim it, a little ahead of whoever runs across, and it is wasted on somebody behind a wall.
     Numbers: Config.Cryptids.ElSilbon.Second. What it looks and sounds like: Client/Chill, from Effect "Second" (he begins) and "Chill" (it goes out, from where and which way). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Effect = require(script.Parent.World).Effect
local FLAT = Vector3.new(1, 0, 1)

return function(Combat, T) -- T: begins, lands, setReady, cast (Game/Combat)
	local Chill = {}
	local A = Config.Cryptids.ElSilbon.Second

	-- Can it get to them? Five lines from his chest across the width of their body, at the height at which the cold is drawn (Client/Chill), and three have to be free: whatever is solid keeps off
	-- the part it stands in front of. A thin post saves nobody, a wall with only a shoulder past it does (Brady, 30 Dec 2026: "make sure solid objects block the part of the whistle they get in the way of")
	local function open(from, s)
		local to = (s.root.Position - from) * FLAT
		local aside = to.Magnitude > 0.1 and to.Unit:Cross(Vector3.yAxis) or Vector3.zero
		local free = 0
		for side = -1, 1, 0.5 do
			if not Combat.cast(from, s.root.Position + aside * side - from) then
				free += 1
			end
		end
		return free >= 3
	end

	-- Which way it goes. His player: where his own screen says he looks (Combat.point). His body as the server sees it is behind while he turns: 8 degrees when he follows somebody who runs
	-- across, so the cold went past them although the lines on the ground stood right (played on 30 Dec 2026). A bot: at whoever it whistled for, more or less far ahead of them and a few degrees off, like anybody
	local function way(c)
		local look, mark = c.root.CFrame.LookVector * FLAT, not c.player and c.chills
		look = c.player and c.sight and c.sight.look * FLAT or look
		c.chills, c.sight = nil, nil
		if mark and mark.root.Parent then
			local to = (mark.root.Position - c.root.Position) * FLAT
			to += mark.root.AssemblyLinearVelocity * FLAT * (to.Magnitude / A.Wave * (0.3 + math.random() * 0.7))
			look = CFrame.Angles(0, math.rad((math.random() - math.random()) * 8), 0) * to
		end
		look = look.Magnitude > 0.05 and look.Unit or Vector3.zAxis
		local easy = c.easy and c.easy.root.Parent and (c.easy.root.Position + c.easy.root.AssemblyLinearVelocity * 0.3 - c.root.Position) * FLAT
		if easy and easy.Magnitude > 0.1 and look:Dot(easy.Unit) > 0.9 then -- the lesson of the first hunt (Game/Hunt): roughly towards them (25 degrees) is good enough
			look = easy.Unit
		end
		return look
	end

	local function out(c)
		local from, ahead, began, had = c.root.Position, way(c), os.clock(), {}
		Effect:FireAllClients("Chill", c.char, from, ahead)
		while os.clock() - began < A.Range / A.Wave and Combat.live do
			local far = (os.clock() - began) * A.Wave
			for _, s in Actors.survivors() do
				local along, within = Config.chill(from, ahead, s.root.Position)
				if not had[s] and along <= far then -- the front is at them now: whoever steps into the strip behind it is spared
					had[s] = true
					if within and math.abs(s.root.Position.Y - from.Y) < 25 and not (s.hidden or s.aboard or s.beingKilled or s.safe or s.char:GetAttribute("Seat")) then
						local clock = workspace:GetServerTimeNow()
						if open(from, s) then
							s.slowUntil = math.max(s.slowUntil, os.clock() + A.Slow)
							s.char:SetAttribute("ChilledUntil", clock + A.Slow) -- Client/Chill, Client/Warn
							s.char:SetAttribute("SlowedUntil", clock + A.Slow)
						else
							s.char:SetAttribute("SlamOver", clock + 1.6) -- Client/Warn: it didn't reach them
						end
					end
				end
			end
			task.wait()
		end
	end

	function Chill.start(c)
		local o = T.begins(c)
		local now = os.clock()
		o.aims, c.sight = true, nil
		c.mods.chill = { add = (A.Pace - 1) * Config.Cryptids.ElSilbon.Speed, untilTime = now + A.Windup + A.Stand }
		c.attackAt = math.max(c.attackAt, now + A.Windup + A.Stand)
		T.setReady(c, "AttackReadyAt", c.attackAt)
		task.spawn(function()
			while os.clock() - now < A.Windup and not o.stopped and Combat.live and c.alive and os.clock() >= c.stunnedUntil do
				task.wait()
			end
			if o.stopped then
				c.mods.chill = nil
				c.attackAt = os.clock() + 0.4
				T.setReady(c, "AttackReadyAt", c.attackAt)
				return
			end
			T.lands(c, o)
			if Combat.live and c.alive and c.char.Parent and os.clock() >= c.stunnedUntil then
				out(c)
			end
		end)
		return true
	end

	-- For Game/Bots: somebody runs from him, out of reach of his arm but not of the cold, wherever they have got to by the time it is there, and nothing stands in between
	function Chill.bot(c)
		if os.clock() < (c.secondAt or 0) or c.windup or c.cast or c.char:GetAttribute("Counting") or math.random() > 0.15 then
			return false
		end
		for _, s in Actors.survivors() do
			local to = (s.root.Position - c.root.Position) * FLAT
			local d = to.Magnitude
			local runs = d > 0.1 and s.root.AssemblyLinearVelocity:Dot(to.Unit) or 0 -- studs a second away from him
			local later = d + (runs - Config.Cryptids.ElSilbon.Speed * A.Pace) * A.Windup -- how far off they are when he lets it go
			if d > 9 and runs > 6 and later * A.Wave / (A.Wave - runs) < A.Range - 1 and not s.beingKilled and not s.hidden and open(c.root.Position, s) then
				c.chills = s
				return Combat.second(c)
			end
		end
		return false
	end

	return Chill
end
