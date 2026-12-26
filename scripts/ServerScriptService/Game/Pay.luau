--[[ What a round is worth, as plain arithmetic: nothing here knows a player, a clock or the store. Numbers: Config.Pay.
       Pay.round(P, d)      -> lines { { text, amount } }, total
         d = { role, active, jobs, rescues, held, hits, caught, lived, won, people (survivors at the start), long, half, seconds (how long the hunt was) }
       Pay.level(P, xp)     -> level, what is filled of the next one, how much that one takes
     The rules behind it (plan/REWARDS.md):
       - Doing something pays, on both sides, won or lost. Standing around pays nothing at all.
       - The monster's catches share one pot, however many people there are: otherwise a full lobby would pay it twice what anybody else gets,
         and there is a pass that gives more turns as the monster.
       - Winning in the first moments (somebody left, friends who give up) pays only for what was done.
       - A night pays at most P.Minute for each of its minutes. In a normal round that is hardly ever reached. It is there for rounds friends arrange. ]]
local Pay = {}

local function capped(many, most)
	return math.clamp(many or 0, 0, most)
end

function Pay.round(P, d)
	local lines, total = {}, 0
	local function add(text, amount)
		amount = math.round(amount * (d.half and P.Half or 1))
		if amount > 0 then
			table.insert(lines, { text, amount })
			total += amount
		end
	end
	if not d.active then
		return lines, 0
	end
	local did
	if d.role == "Cryptid" then
		local n = math.max(1, d.people)
		local hits, caught = capped(d.hits, n), capped(d.caught, n)
		did = hits + caught > 0
		add("Hunted all night", P.Part)
		add(caught == 1 and "Caught one" or "Caught " .. caught, caught * P.Caught / n)
		add("First hits", hits * P.Hits / n)
	else
		local jobs, rescues, held = capped(d.jobs, P.Jobs), capped(d.rescues, P.Rescues), capped(d.held, P.Holds)
		did = jobs + rescues + held > 0 or (d.hits or 0) > 0 -- whoever was hit kept it busy
		add("Went in", P.Part)
		add("Work done", jobs * P.Job)
		add(rescues == 1 and "Saved somebody" or "Saved " .. rescues, rescues * P.Rescue)
		add("Shook it off", held * P.Held)
		if d.lived and d.long then
			add("Got away", P.Away)
		end
	end
	if d.won and did and d.long then
		add("Your side won", P.Win)
	end
	local most = d.seconds and math.floor(P.Minute * d.seconds / 60) or total
	if total > most then -- a short night: every line gets smaller by as much, and together they are exactly what is paid
		local sum, before, out = 0, 0, {}
		for _, line in lines do
			sum += line[2]
			local upTo = math.floor(most * sum / total)
			if upTo > before then
				table.insert(out, { line[1], upTo - before })
			end
			before = upTo
		end
		return out, most
	end
	return lines, total
end

function Pay.need(P, level) -- from this level to the next
	return level <= 1 and P.First or math.min(P.Most, P.Step * level)
end

function Pay.level(P, xp)
	local level = 1
	while xp >= Pay.need(P, level) do
		xp -= Pay.need(P, level)
		level += 1
	end
	return level, xp, Pay.need(P, level)
end

return Pay
