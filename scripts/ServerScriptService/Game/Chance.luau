--[[ Who is the monster next: only the arithmetic, no Roblox services, so that tools/odds_sim.luau can test it outside Studio.
     Everybody in the lobby is one row: { misses = full rounds since their last turn, boosts = Monster Boosts they hold,
     second = nil, or the misses of the second seat of whoever owns the pass, off = doesn't want to be the monster }. C is Config.Odds.
       Chance.all(rows, C)       everybody's chance, 0 to 1. Together exactly 1. What the lobby shows and what is drawn. Then, if the
                                 guarantee decides, "misses" or "second"
       Chance.pick(chances, x)   the row that x (0 to 1) falls on
       Chance.used(rows, i, C)   how many of their boosts really helped them just now. Only those are spent
       Chance.after(rows, i, C)  their chance with one boost more
       Chance.seat(rows, i, C, x)  after somebody was drawn: 1 or 2, the seat that won. Only that one starts again at 1 ticket
     The rules, in this order:
       1. Whoever turned it off isn't drawn. If everybody did, everybody is drawn.
       2. Whoever has missed C.Sure rounds is next. If there are several, the one who waited longest; if they waited equally long,
          an even draw between them.
       3. Otherwise a raffle: 1 ticket and 1 more for every missed round, times 1 + boosts. The pass is a second seat, as if the
          player were there twice. It has tickets of its own, and a turn takes only the tickets of the seat that won. That is what
          makes it twice as many turns: double tickets on one seat were only a fifth more, because every turn took them all.
          Rule 2 holds for second seats too, but only when nobody's own seat is due: a lobby full of passes never makes the
          others wait longer for their guarantee.
       4. Bought tickets lift nobody above C.Cap. In a small lobby the free chance can be higher than that: then the free chance is
          their limit, so a purchase never makes anybody's chance smaller and never takes it further. ]]
local Chance = {}

local function tickets(row)
	return 1 + row.misses
end
local function both(row)
	return tickets(row) + (row.second and 1 + row.second or 0)
end

function Chance.all(rows, C)
	local out, pool = table.create(#rows, 0), {}
	for i, r in rows do
		if not r.off then
			table.insert(pool, i)
		end
	end
	if #pool == 0 then
		for i in rows do
			table.insert(pool, i)
		end
	end

	for _, seat in { "misses", "second" } do
		local longest = 0
		for _, i in pool do
			longest = math.max(longest, rows[i][seat] or 0)
		end
		if longest >= C.Sure then
			local first = {}
			for _, i in pool do
				if rows[i][seat] == longest then
					table.insert(first, i)
				end
			end
			for _, i in first do
				out[i] = 1 / #first
			end
			return out, seat
		end
	end

	local free, all = 0, 0
	local weight, limit = {}, {}
	for _, i in pool do
		free += tickets(rows[i])
	end
	for _, i in pool do
		local r = rows[i]
		weight[i] = both(r) * (1 + r.boosts)
		limit[i] = math.max(C.Cap, tickets(r) / free)
		all += weight[i]
	end
	-- Whoever is over their limit gets exactly the limit, and what is left is shared among the others. That can lift somebody
	-- else over theirs, so again until nobody is.
	local left, again = 1, true
	while again do
		again = false
		local share, rest = left, all
		for _, i in pool do
			if out[i] == 0 and weight[i] / rest * share > limit[i] + 1e-12 then
				out[i] = limit[i]
				left -= limit[i]
				all -= weight[i]
				again = true
			end
		end
	end
	for _, i in pool do
		if out[i] == 0 then
			out[i] = weight[i] / all * left
		end
	end
	return out, nil
end

function Chance.pick(chances, x)
	local last
	for i, c in chances do
		if c > 0 then
			last = i
			x -= c
			if x < 0 then
				return i
			end
		end
	end
	return last -- x was 0.9999..., and the sum a hair below it
end

function Chance.seat(rows, i, C, x)
	local r = rows[i]
	local _, sure = Chance.all(rows, C)
	if sure then
		return sure == "misses" and 1 or 2
	end
	return (not r.second or x < tickets(r) / both(r)) and 1 or 2
end

local function with(rows, i, boosts, C)
	local r = rows[i]
	local had = r.boosts
	r.boosts = boosts
	local c = Chance.all(rows, C)[i]
	r.boosts = had
	return c
end

function Chance.after(rows, i, C)
	return with(rows, i, rows[i].boosts + 1, C)
end

function Chance.used(rows, i, C)
	local now = Chance.all(rows, C)[i]
	for n = 0, rows[i].boosts - 1 do
		if with(rows, i, n, C) >= now - 1e-9 then
			return n
		end
	end
	return rows[i].boosts
end

return Chance
