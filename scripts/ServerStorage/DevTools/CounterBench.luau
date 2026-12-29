--!nocheck
--[[ Tries everything of the second pocket and the pull-downs in a real round, on a real map (plan/COUNTERPLAY.md). Only for a test copy made by art/source/tools/stage_copy.sh:
     its bots stand still while they have the attribute Staged. It needs the game's own modules, so a Script in the place starts it before Play:
         ServerScriptService.CounterBench:  require(game.ServerStorage.DevTools.CounterBench).server()
     Then, in a round with at least 3 bots (H.round(id, "Survivor", 4, true)), from the server:
         workspace:SetAttribute("Bench", "pulls")      every thing to pull down and every dead tree: he stands under it, somebody pulls, he smashes it
         workspace:SetAttribute("Bench", "pulls dodge") the same with him out of the way: he must not be stunned
         workspace:SetAttribute("Bench", "cans 8")     ties a string in 8 narrow places and lets him walk in at his own pace, then once beside it, then strikes one
         workspace:SetAttribute("Bench", "bandage")    alone, on a friend, hit in between, the friend dies, the one who helps leaves
         workspace:SetAttribute("Bench", "leave")      somebody leaves with a string half tied, and with something falling
         workspace:SetAttribute("Bench", "hang 5")     ties strings and leaves them, "give Cans", "give Bandage", "hurt": the player, for pictures
         workspace:SetAttribute("Bench", "free")       everybody goes on
     game.ReplicatedStorage.CounterLog.Value has the lines, the last one is "DONE <what>". A line that begins with WRONG is one. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local B = {}
local FLAT = Vector3.new(1, 0, 1)

function B.server()
	local Game = game:GetService("ServerScriptService").Game
	local Actors, Combat, Helpers = require(Game.Actors), require(Game.Combat), require(Game.Helpers)
	local Config = require(ReplicatedStorage.Shared.Config)
	local Span = require(ReplicatedStorage.Shared.Span)
	local State = ReplicatedStorage.State
	local H, T = Config.Helpers, Config.Topples
	local kit
	local new = Helpers.new
	Helpers.new = function(k)
		kit = k
		return new(k)
	end
	local log = Instance.new("StringValue")
	log.Name, log.Parent = "CounterLog", ReplicatedStorage
	local function say(ok, text)
		log.Value = (log.Value .. (ok and "ok    " or "WRONG ") .. text .. "\n"):sub(-14000)
	end
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	local function ground(p)
		rp.FilterDescendantsInstances = Actors.chars()
		return workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -12, 0), rp)
	end
	local function put(a, p, look)
		local g = ground(p)
		if not g then
			return false
		end
		look = look * FLAT
		look = look.Magnitude > 0.05 and look.Unit or Vector3.xAxis
		a.root.Anchored = false
		a.char:PivotTo(CFrame.lookAlong(g.Position + Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2 + 0.1, 0), look) * a.root.CFrame:ToObjectSpace(a.char:GetPivot()))
		a.root.AssemblyLinearVelocity = Vector3.zero
		a.hum:Move(Vector3.zero)
		return true
	end
	local function ready(c) -- as if nothing had happened to him for a while
		c.stunnedUntil, c.immuneUntil, c.swing, c.windup, c.frozen, c.mods, c.tameUntil, c.tame = 0, 0, nil, nil, false, {}, nil, nil
		Combat.still(c, os.clock())
	end
	local function cast()
		local c = Actors.cryptid()
		local list = Actors.survivors()
		for _, a in Actors.list do
			a.char:SetAttribute("Staged", true)
			a.hum:Move(Vector3.zero)
		end
		table.sort(list, function(p, q)
			return (p.player == nil and 0 or 1) < (q.player == nil and 0 or 1)
		end)
		return c, list
	end
	-- he walks from where he is to a point, at the pace of the game. Returns how long, and how near he came
	local function walk(c, to, most)
		local from, near = os.clock(), math.huge
		while os.clock() - from < most do
			local d = (to - c.root.Position) * FLAT
			near = math.min(near, d.Magnitude)
			if d.Magnitude < 1.5 then
				break
			end
			c.hum:Move(d.Unit)
			task.wait()
		end
		c.hum:Move(Vector3.zero)
		return os.clock() - from, near
	end
	local function round2(v)
		return math.round(v * 100) / 100
	end
	local function where(p)
		local mid = kit.map:GetPivot().Position
		return ("%.0f, %.0f"):format(p.X - mid.X, p.Z - mid.Z)
	end

	local Do = {}
	function Do.pulls(how)
		local c, list = cast()
		local a = list[1]
		local n, good = 0, 0
		for _, o in kit.topples.all do
			if o.fell then
				continue
			end
			n += 1
			local id = ("%s %s (%s)"):format(o.part.Name, o.kind, where(o.to.Position))
			local along, side = o.to.UpVector, (o.to.UpVector:Cross(Vector3.yAxis)).Unit
			ready(c)
			local under = o.to.Position + along * math.min(o.long * 0.55, 8) + (how == "dodge" and side * (o.wide + 3) or Vector3.zero)
			local here = o.to.Position + side * (o.half + 2.6) + along * 1.5
			if not put(a, here, -side) or not put(c, under, -along) then
				say(false, id .. ": no ground")
				continue
			end
			task.wait(0.35)
			local prompt = o.part:FindFirstChildWhichIsA("ProximityPrompt", true)
			local gap = prompt and (a.root.Position - (prompt.Parent:IsA("Attachment") and prompt.Parent.WorldPosition or prompt.Parent.Position)).Magnitude
			local before, start = c.root.Position, os.clock()
			kit.topples:fell(o, a)
			task.wait(T.Falls[o.tree and 1 or 2] + 0.12)
			local stun = c.stunnedUntil - os.clock()
			local bad = {}
			if how == "dodge" then
				if stun > 0 then
					table.insert(bad, "stunned although he stood beside it")
				end
				ready(c)
			elseif math.abs(stun - T.Stun) > 0.25 then
				table.insert(bad, "stunned for " .. round2(stun))
			end
			if not gap or gap > (prompt and prompt.MaxActivationDistance or 0) then
				table.insert(bad, "its button is out of reach, " .. tostring(gap and round2(gap)))
			end
			while os.clock() < c.stunnedUntil do
				task.wait()
			end
			-- he steps back so that it becomes solid, and smashes it
			put(c, o.to.Position + along * o.long * 0.4 + side * (o.half + 4.2), -side)
			local til = os.clock() + 5
			repeat
				task.wait(0.05)
			until o.down or os.clock() > til
			if not o.down then
				table.insert(bad, "never solid")
			else
				local g = ground(a.root.Position)
				if not g or math.abs(a.root.Position.Y - a.hum.HipHeight - a.root.Size.Y / 2 - g.Position.Y) > 2 then
					table.insert(bad, "the one who pulled is not on the ground")
				end
				ready(c)
				local s = os.clock()
				if not kit.topples:begin(o, c) then
					table.insert(bad, "he can't smash it from beside it")
				else
					local want = T.Smash[State:GetAttribute("Cryptid")] or T.Smash[1]
					repeat
						task.wait()
					until o.gone or os.clock() - s > 5
					if not o.gone or math.abs(os.clock() - s - want) > 0.2 then
						table.insert(bad, "smashed after " .. round2(os.clock() - s))
					end
				end
			end
			good += #bad == 0 and 1 or 0
			if #bad > 0 then
				say(false, id .. ": " .. table.concat(bad, "; "))
			end
		end
		say(true, ("%d of %d fell, hit, became solid and broke as they should"):format(good, n))
	end

	-- narrow places somebody would think of: doors, gaps between trees
	local function gaps(a, many)
		local out, rng = {}, Random.new(11)
		local around = {}
		for _, d in kit.props:GetChildren() do
			if d:IsA("BasePart") then
				table.insert(around, d.Position)
			end
		end
		for _ = 1, 1500 do
			if #out >= many then
				break
			end
			local p = around[rng:NextInteger(1, #around)] + Vector3.new(rng:NextNumber(-22, 22), 0, rng:NextNumber(-22, 22))
			local w = rng:NextNumber(0, math.pi * 2)
			local g = ground(p)
			if g and g.Material ~= Enum.Material.Water then
				local cf = CFrame.lookAlong(g.Position + Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2, 0), Vector3.new(math.cos(w), 0, math.sin(w)))
				local line = Span.find({ CFrame = cf, Position = cf.Position, Size = a.root.Size }, a.hum, Combat.cast)
				local far = true
				for _, o in out do
					far = far and (o.mid - p).Magnitude > 30
				end
				if line and far then
					local mid, way = (line[1] + line[2]) / 2, (line[1] - line[2]) * FLAT
					local across = Vector3.new(-way.Z, 0, way.X).Unit
					local open = true
					for _, s in { 7, -7 } do -- he has to be able to walk through at all
						open = open and not Combat.cast(mid + Vector3.new(0, 2, 0), across * s) and not Combat.cast(mid + Vector3.new(0, 4.6, 0), across * s) and ground(mid + across * s) ~= nil
							and math.abs(ground(mid + across * s).Position.Y - mid.Y + Span.High) < 1.5
					end
					if open and way.Magnitude > 4.4 then
						table.insert(out, { cf = cf, line = line, mid = mid, across = across, long = way.Magnitude })
					end
				end
			end
			if _ % 60 == 0 then
				task.wait()
			end
		end
		return out
	end
	function Do.cans(many)
		local c, list = cast()
		local a = list[1]
		local places = gaps(a, tonumber(many) or 8)
		local rang, felt = 0, {}
		for i, g in places do
			local id = ("cans %d at %s, %.1f long"):format(i, where(g.mid), g.long)
			ready(c)
			put(c, g.mid + g.across * 60, g.across)
			put(a, g.cf.Position - Vector3.new(0, a.hum.HipHeight, 0), g.cf.LookVector)
			task.wait(0.3)
			a.mended = nil
			kit.helpers:hold(a, H.Cans.Name)
			local n = #kit.helpers.strings
			if not kit.helpers:use(a) then
				say(false, id .. ": the button did nothing")
				continue
			end
			local s = os.clock()
			repeat
				task.wait()
			until not a.helping or os.clock() - s > 6
			if #kit.helpers.strings <= n then
				say(false, id .. ": not tied after " .. round2(os.clock() - s))
				continue
			end
			local str = kit.helpers.strings[#kit.helpers.strings]
			local mine = (str.a - str.b) * FLAT
			local across = Vector3.new(-mine.Z, 0, mine.X).Unit
			put(a, str.mid + across * -16, across)
			put(c, str.mid + across * 7, -across)
			c.char:SetAttribute("SeenUntil", nil)
			task.wait(0.25)
			local tied = round2(os.clock() - s)
			local took, near = walk(c, str.mid - across * 6, 3)
			local seen = (c.char:GetAttribute("SeenUntil") or 0) - workspace:GetServerTimeNow()
			if table.find(kit.helpers.strings, str) then
				say(false, ("%s: he walked %.1f s, came to %.1f studs from the other side, and nothing rang"):format(id, took, near))
				kit.helpers:drop(str)
			else
				rang += 1
				table.insert(felt, ("%.1f"):format(took))
				if seen < 0.5 then
					say(false, id .. ": rang, but he is not shown")
				end
			end
		end
		say(rang == #places and rang > 0, ("%d of %d strings rang when he walked in; 13 studs took him %s s (%.1f studs a second)"):format(rang, #places, table.concat(felt, " "), Config.Cryptids[State:GetAttribute("Cryptid")].Speed))
		-- beside it, and with a blow
		local g = places[1]
		if g then
			for _, what in { "past", "strike" } do
				ready(c)
				put(c, g.mid + g.across * 60, g.across)
				put(a, g.cf.Position - Vector3.new(0, a.hum.HipHeight, 0), g.cf.LookVector)
				task.wait(0.3)
				kit.helpers:hold(a, H.Cans.Name)
				kit.helpers:use(a)
				task.wait(H.Cans.Tie + 0.4)
				local str = kit.helpers.strings[#kit.helpers.strings]
				if not str then
					say(false, what .. ": not tied")
					continue
				end
				c.char:SetAttribute("SeenUntil", nil)
				put(a, g.mid - g.across * 30, g.across)
				put(c, g.mid + g.across * 5, -g.across)
				task.wait(0.2)
				if what == "past" then
					local along = (str.a - str.b).Unit
					walk(c, c.root.Position + along * 8, 1.5)
					say(table.find(kit.helpers.strings, str) ~= nil, "he walks along it, 5 studs away: it hangs on in silence")
					if table.find(kit.helpers.strings, str) then
						kit.helpers:drop(str)
					end
				else
					put(c, g.mid + g.across * 2.6, -g.across)
					c.attackAt = 0
					Combat.attack(c)
					task.wait(1.4)
					say(not table.find(kit.helpers.strings, str) and not c.char:GetAttribute("SeenUntil"), "he strikes it down: gone, and nobody is told where he is")
				end
			end
		end
	end

	local function hurt(a, on)
		a.hurt, a.mended, a.mend, a.hurtAt = on or false, nil, nil, on and os.clock() or a.hurtAt
		a.char:SetAttribute("Hurt", on or nil)
	end
	local function level()
		for _, d in kit.props:GetChildren() do
			local at = d:IsA("BasePart") and d.Name:find("^Box") and (d.CFrame * CFrame.new(0, 0, -6)).Position
			local g = at and ground(at)
			if g and g.Normal.Y > 0.97 then
				return g.Position
			end
		end
	end
	function Do.bandage()
		local c, list = cast()
		local a, b = list[1], list[2]
		local at = level()
		put(c, at + Vector3.new(0, 0, 90), Vector3.zAxis)
		local function set(hurtA, hurtB)
			put(a, at, Vector3.xAxis)
			put(b, at + Vector3.new(4, 0, 0), -Vector3.xAxis)
			hurt(a, hurtA)
			hurt(b, hurtB)
			kit.helpers:hold(a, H.Bandage.Name)
			task.wait(0.3)
			return os.clock(), kit.helpers:use(a)
		end
		local function done(s)
			repeat
				task.wait()
			until not a.helping or os.clock() - s > 14
			return round2(os.clock() - s)
		end
		local s, ok = set(true, false)
		local t = done(s)
		say(ok and not a.hurt and math.abs(t - H.Bandage.Alone) < 0.4 and not a.helper, "alone: healed after " .. t .. " s, the bandage is used up")
		s, ok = set(false, true)
		t = done(s)
		say(ok and not b.hurt and math.abs(t - H.Bandage.Friend) < 0.4, "a friend: healed after " .. t .. " s")
		s = set(true, false)
		task.wait(3)
		kit.helpers:use(a)
		local sofar = a.mend or 0
		say(a.hurt and a.helper ~= nil and sofar > 0.25, "stopped after 3 s: still hurt, still has it, " .. round2(sofar) .. " is done")
		task.wait(0.3)
		s = os.clock()
		kit.helpers:use(a)
		t = done(s)
		say(not a.hurt and t < H.Bandage.Alone - 2.4, "goes on from there: " .. t .. " s")
		set(true, false)
		task.wait(1)
		a.hum:Move(Vector3.zAxis)
		local til = os.clock() + 1.2
		while os.clock() < til do
			a.hum:Move(Vector3.zAxis)
			task.wait()
		end
		a.hum:Move(Vector3.zero)
		say(not a.helping and a.hurt, "walking away stops it")
		set(false, true)
		task.wait(1)
		Actors.kill(b)
		task.wait(0.4)
		say(not a.helping and a.helper ~= nil, "the hurt one is gone in the middle: it stops, the bandage stays")
	end
	function Do.leave()
		local c, list = cast()
		local a, b = list[1], list[2]
		put(c, level() + Vector3.new(0, 0, 60), Vector3.zAxis)
		local g = gaps(a, 1)[1]
		if g and a then
			put(a, g.cf.Position - Vector3.new(0, a.hum.HipHeight, 0), g.cf.LookVector)
			task.wait(0.2)
			kit.helpers:hold(a, H.Cans.Name)
			kit.helpers:use(a)
			task.wait(1)
			local n = #kit.helpers.strings
			Actors.leave(a)
			task.wait(3)
			say(#kit.helpers.strings == n, "left with a string half tied: nothing hangs there, no error")
		end
		if b then
			for _, o in kit.topples.all do
				if not o.fell then
					put(b, o.to.Position + o.to.UpVector:Cross(Vector3.yAxis).Unit * (o.half + 2.5), Vector3.xAxis)
					kit.topples:fell(o, b)
					Actors.leave(b)
					task.wait(3)
					say(o.down == true, "left while it fell: it lies there, solid")
					break
				end
			end
		end
	end
	function Do.free()
		for _, a in Actors.list do
			a.char:SetAttribute("Staged", nil)
		end
	end
	-- for pictures: "give Bandage", "give Cans", "hurt" = the player. "hang 5" = strings in five narrow places; the lines say where: middle, and which way he comes
	local function player()
		for _, a in Actors.list do
			if a.player then
				return a
			end
		end
	end
	function Do.give(what)
		kit.helpers:hold(player(), H[what].Name)
	end
	function Do.hurt()
		hurt(player(), true)
	end
	function Do.hang(many)
		local list = Actors.survivors()
		for _, g in gaps(list[1], tonumber(many) or 5) do
			kit.helpers:tie(g.line, list[1])
			say(true, ("hang %.1f %.1f %.1f across %.2f %.2f long %.1f"):format(g.mid.X, g.mid.Y, g.mid.Z, g.across.X, g.across.Z, g.long))
		end
	end
	function Do.say() -- what there is this round
		local n = { 0, 0 }
		for _, o in kit.topples.all do
			n[o.tree and 1 or 2] += 1
		end
		say(true, ("%d dead trees, %d things to pull down, %d survivors"):format(n[1], n[2], #Actors.survivors()))
	end

	workspace:GetAttributeChangedSignal("Bench"):Connect(function()
		local what = workspace:GetAttribute("Bench")
		if not what then
			return
		end
		workspace:SetAttribute("Bench", nil)
		local name, more = what:match("^(%S+)%s*(.*)$")
		local fine, err = xpcall(Do[name], debug.traceback, more ~= "" and more or nil)
		if not fine then
			say(false, "ERROR " .. tostring(err))
		end
		log.Value ..= "DONE " .. what .. "\n"
	end)
end

return B
