--[[ El Silbón's second ability, the Chilling Whistle (Brady, 28 Dec 2026: "I like chilling whistle, it's like Bigfoot stomp a lil"): the one that helps him catch
     somebody. Counting is the one that finds them.
       He stops and whistles, long and cold (Windup; the same key takes it back). The cold runs over the ground from him, Wave studs a second, out to Range.
       Whoever it reaches is slow for Slow seconds, with ice at the edge of the picture and their breath white. Whoever hides or sits in something isn't reached.
       So it is good for closing the last gap, and wasted on somebody far away.
     Numbers: Config.Cryptids.ElSilbon.Second. What it looks and sounds like: Client/Chill, from Effect "Chill". ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect

return function(Combat, T) -- T: begins, lands (Game/Combat)
	local Chill = {}
	local A = Config.Cryptids.ElSilbon.Second

	function Chill.start(c)
		c.windup = true
		local o = T.begins(c)
		task.spawn(function()
			while os.clock() - o.from < A.Windup and not o.stopped and Combat.live and c.alive and os.clock() >= c.stunnedUntil do
				task.wait()
			end
			if o.stopped then
				return
			end
			T.lands(c, o)
			if not (Combat.live and c.alive and c.char.Parent) or os.clock() < c.stunnedUntil then
				c.windup = nil
				return
			end
			local from, began = c.root.Position, os.clock()
			Effect:FireAllClients("Chill", c.char, from)
			local had = {}
			while os.clock() - began < A.Range / A.Wave and Combat.live do
				local far = (os.clock() - began) * A.Wave
				if os.clock() - began > A.Stand then
					c.windup = nil
				end
				for _, s in Actors.survivors() do
					local off = s.root.Position - from
					if not had[s] and (off * Vector3.new(1, 0, 1)).Magnitude <= far and math.abs(off.Y) < 25 then
						had[s] = true
						if not (s.hidden or s.aboard or s.beingKilled or s.safe) then
							s.slowUntil = math.max(s.slowUntil, os.clock() + A.Slow)
							s.char:SetAttribute("SlowedUntil", workspace:GetServerTimeNow() + A.Slow) -- Client/Warn
							s.char:SetAttribute("ChilledUntil", workspace:GetServerTimeNow() + A.Slow) -- Client/Chill
						end
					end
				end
				task.wait()
			end
			c.windup = nil
		end)
		return true
	end

	function Chill.stop()
		return false
	end

	function Chill.bot(c)
		local now = os.clock()
		if now < (c.secondAt or 0) or c.windup or c.cast or c.char:GetAttribute("Counting") or math.random() > 0.08 then
			return false
		end
		for _, s in Actors.survivors() do
			local d = (s.root.Position - c.root.Position).Magnitude
			if s.chaseFrom and d > 13 and d < 30 and not s.beingKilled and not s.hidden then
				return Combat.second(c)
			end
		end
		return false
	end

	return Chill
end
