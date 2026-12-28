--[[ El Silbón's second ability, the Chilling Whistle (Brady, 28 Dec 2026: "I like chilling whistle, it's like Bigfoot stomp a lil"): the one that helps him catch
     somebody. Counting is the one that finds them.
       He whistles, long and cold, and walks on a little slower meanwhile (Windup, Pace; the same key takes it back). Then the cold runs over the ground from him,
       Wave studs a second, out to Range. Whoever it reaches is slow for Slow seconds.
       Something solid between him and them stops it, like Bigfoot's slam. So does a hiding place, a truck, a train.
     Good for closing the last gap, and wasted on somebody far away or behind a wall.
     Numbers: Config.Cryptids.ElSilbon.Second. What it looks and sounds like: Client/Chill, from Effect "Second" (he begins) and "Chill" (it goes out). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect
local FLAT = Vector3.new(1, 0, 1)

return function(Combat, T) -- T: begins, lands, setReady, cast (Game/Combat)
	local Chill = {}
	local A = Config.Cryptids.ElSilbon.Second

	-- Can it get to them? From his chest to their chest, their head or past either shoulder: a wall keeps it off, a post doesn't
	local function open(from, s)
		local to = (s.root.Position - from) * FLAT
		local aside = to.Magnitude > 0.1 and to.Unit:Cross(Vector3.yAxis) * 1.6 or Vector3.zero
		for _, off in { Vector3.new(0, 0.5, 0), Vector3.new(0, 2, 0), aside, -aside } do
			if not Combat.cast(from, s.root.Position + off - from) then
				return true
			end
		end
		return false
	end

	local function out(c)
		local from, began, had = c.root.Position, os.clock(), {}
		Effect:FireAllClients("Chill", c.char, from)
		while os.clock() - began < A.Range / A.Wave and Combat.live do
			local far = (os.clock() - began) * A.Wave
			for _, s in Actors.survivors() do
				local off = s.root.Position - from
				if not had[s] and (off * FLAT).Magnitude <= far and math.abs(off.Y) < 25 then
					had[s] = true
					if not (s.hidden or s.aboard or s.beingKilled or s.safe or s.char:GetAttribute("Seat")) then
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

	-- For Game/Bots: somebody runs from him, near enough to gain on, and nothing stands in between
	function Chill.bot(c)
		if os.clock() < (c.secondAt or 0) or c.windup or c.cast or c.char:GetAttribute("Counting") or math.random() > 0.15 then
			return false
		end
		for _, s in Actors.survivors() do
			local d = (s.root.Position - c.root.Position).Magnitude
			if d > 13 and d < 28 and s.char:GetAttribute("Sprinting") and not s.beingKilled and not s.hidden and open(c.root.Position, s) then
				return Combat.second(c)
			end
		end
		return false
	end

	return Chill
end
