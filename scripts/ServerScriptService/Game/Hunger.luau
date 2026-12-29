--[[ The Wendigo's second ability, Hunger (Brady, 28 Dec 2026, "I love this"): the one that helps it catch somebody. Its voices are the one that finds them.
       It throws its head back and shrieks (Windup; the same key takes it back). Everybody hears that, and knows what comes.
       For Seconds it is a little faster and sees every breath that is let out within Range, through the storm and through walls (Client/Breath).
       Whoever holds their breath can't be seen like that, but only creeps (Game/Breath). It lasts a little longer than anybody's air.
       After it, it is spent: slower for After seconds. Fire ends it at once: a flare, or a pine torch at its feet (Game/Charms).
     Numbers: Config.Cryptids.Wendigo.Second. On its body: Hunger = "Howl", "On", or nothing. In State: HungerUntil (server time). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Breath = require(script.Parent.Breath)
local State = ReplicatedStorage.State

return function(Combat, T) -- T: begins, lands, setReady (Game/Combat)
	local Hunger = {}
	local A = Config.Cryptids.Wendigo.Second

	local function over(c)
		c.hunger = nil
		local other = false -- two of them (Game/Pack): the other one's hunger goes on
		for _, m in Actors.monsters() do
			other = other or m ~= c and m.hunger ~= nil
		end
		if not other then
			Breath.over()
			State:SetAttribute("HungerUntil", nil)
		end
		c.char:SetAttribute("Hunger", nil)
		c.mods.hunger = nil
	end

	function Hunger.start(c)
		if c.hunger then
			return false
		end
		c.windup = true
		local o = T.begins(c)
		c.char:SetAttribute("Hunger", "Howl")
		task.spawn(function()
			while os.clock() - o.from < A.Windup and not o.stopped and Combat.live and c.alive and os.clock() >= c.stunnedUntil do
				task.wait()
			end
			if o.stopped or not (Combat.live and c.alive and c.char.Parent) or os.clock() < c.stunnedUntil then
				if not o.stopped then
					T.lands(c, o)
					c.windup = nil
				end
				if c.char.Parent then
					c.char:SetAttribute("Hunger", nil)
				end
				return
			end
			T.lands(c, o)
			c.windup = nil
			local till = os.clock() + A.Seconds
			c.hunger = till
			c.char:SetAttribute("Hunger", "On")
			State:SetAttribute("HungerUntil", workspace:GetServerTimeNow() + A.Seconds)
			Breath.open(till, A.Range)
			c.mods.hunger = { add = A.Add, untilTime = till }
			local burnt = false
			while os.clock() < till and Combat.live and c.alive and c.char.Parent do
				if os.clock() < c.stunnedUntil or os.clock() < (c.tameUntil or 0) then
					burnt = true
					break
				end
				task.wait(0.05)
			end
			over(c)
			if Combat.live and c.alive then
				local now = os.clock()
				if not burnt then
					c.mods.spent = { add = -A.Spent, untilTime = now + A.After }
				end
				c.secondAt = math.max(c.secondAt or 0, now + Config.rest("Wendigo", A.Cooldown, State:GetAttribute("Survivors")))
				T.setReady(c, "SecondReadyAt", c.secondAt)
			end
		end)
		return true
	end

	function Hunger.can(c) -- once it has begun it can't be ended by the key
		return c.hunger == nil
	end

	-- For Game/Bots: when somebody is near enough to be caught in that time, but not yet within reach
	function Hunger.bot(c)
		local now = os.clock()
		if c.hunger or now < (c.secondAt or 0) or c.windup or c.cast or math.random() > 0.05 then
			return false
		end
		for _, s in Actors.survivors() do
			local d = (s.root.Position - c.root.Position).Magnitude
			if d > 18 and d < 60 and not s.beingKilled and (s.hidden or s.char:GetAttribute("Sprinting") or s.chaseFrom) then
				return Combat.second(c)
			end
		end
		return false
	end

	return Hunger
end
