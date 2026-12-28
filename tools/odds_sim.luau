--[[ Thousands of lobbies, played with the game's own arithmetic (Game/Chance). Not for Studio: run it from this folder with the
     Luau program from github.com/luau-lang/luau:   luau -O2 --codegen odds_sim.luau
     Normally nobody comes or goes, which is the hardest case: the same people, round after round. With "churn" as the second word a
     quarter of the free players leaves after every round. Half of the places go to somebody new, half to somebody who was here
     before, with the misses they had saved. ]]
local Chance = require("../scripts/ServerScriptService/Game/Chance")
local ROUNDS = 20000
local churn = false

-- the boost ladder of Config.Odds: tickets times, and the least a step has to add to be offered
local LADDER = { { 1.25, 0.01 }, { 1.5, 0.02 }, { 2, 0.04 }, { 2, 0.05 } }
local PRICE = { 5, 15, 39, 99 }

-- kinds: how each player buys. "free", "pass", or a number: buys up to that step as soon as it is offered
local function run(kinds, C)
	math.randomseed(7)
	local rows, waits, turns, bought, sure, away = {}, {}, {}, 0, 0, {}
	for i, k in kinds do
		rows[i] = { misses = 0, boosts = 0, second = k == "pass" and 0 or nil }
		waits[i], turns[i] = {}, 0
	end
	for _ = 1, ROUNDS do
		for i, k in kinds do
			if type(k) == "number" then
				local r = rows[i]
				r.step = r.step or 0
				while r.step < k and Chance.after(rows, i, C, LADDER[r.step + 1][1]) - Chance.all(rows, C)[i] >= LADDER[r.step + 1][2] do
					r.step += 1
					r.times = (r.times or 1) * LADDER[r.step][1]
					bought += PRICE[r.step]
				end
			end
		end
		local chances, forced = Chance.all(rows, C)
		sure += forced and 1 or 0
		local who = Chance.pick(chances, math.random())
		local used = Chance.used(rows, who, C)
		local seat = Chance.seat(rows, who, C, math.random())
		for i, r in rows do
			if i == who and r.second then
				turns[i] += 1
				r.boosts -= used
				if seat == 1 then
					r.misses, r.second = 0, r.second + 1
				else
					r.misses, r.second = r.misses + 1, 0
				end
			elseif i == who then
				turns[i] += 1
				table.insert(waits[i], r.misses + 1)
				r.misses = 0
				r.boosts -= used
				r.step, r.times = 0, 1
			else
				r.misses += 1
				r.second = r.second and r.second + 1
			end
		end
		for i, k in kinds do
			if churn and k == "free" and math.random() < 0.25 then
				table.insert(away, rows[i].misses)
				rows[i] = { misses = 0, boosts = 0 }
				if math.random() < 0.5 then
					rows[i].misses = table.remove(away, math.random(#away))
				end
				if #away > 200 then
					table.remove(away, 1)
				end
			end
		end
	end
	return waits, turns, bought, sure / ROUNDS
end

local function look(kinds, kind, waits, turns, bought, sure)
	local all, mine, n = {}, 0, 0
	for i, k in kinds do
		if k == kind then
			n += 1
			mine += turns[i]
			table.move(waits[i], 1, #waits[i], #all + 1, all)
		end
	end
	table.sort(all)
	local sum = 0
	for _, w in all do
		sum += w
	end
	return { mean = sum / #all, half = all[math.ceil(#all / 2)], most = all[math.ceil(#all * 0.95)], worst = all[#all], share = mine / n / ROUNDS, bought = bought, turns = mine, sure = sure }
end

local function crowd(n, kind, many)
	local out = {}
	for i = 1, n do
		out[i] = i <= many and kind or "free"
	end
	return out
end

local function table_(title, C, sizes)
	print("\n" .. title)
	print("players | who buys            | a free player waits: average, half within, 95% within, longest | decided by the guarantee | a buyer is the monster, Robux per turn")
	for _, n in sizes do
		for _, s in { { "nobody", "free", 0 }, { "one, pass", "pass", 1 }, { "one, first step", 1, 1 }, { "one, two steps", 2, 1 }, { "one, three steps", 3, 1 }, { "one, all four", 4, 1 }, { "half, all four", 4, n // 2 }, { "all but one, first", 1, n - 1 }, { "all but one, all four", 4, n - 1 } } do
			local kinds = crowd(n, s[2], s[3])
			local waits, turns, bought, sure = run(kinds, C)
			local f = look(kinds, "free", waits, turns, bought, sure)
			local text = string.format("%7d | %-20s| %5.1f %3d %3d %3d | %4.0f%%", n, s[1], f.mean, f.half, f.most, f.worst, f.sure * 100)
			if s[3] > 0 then
				local b = look(kinds, s[2], waits, turns, bought, sure)
				text ..= string.format(" | %4.1f%% of rounds, %.0f R$", b.share * 100, b.bought / b.turns)
			end
			print(text)
		end
	end
end

-- luau -O2 --codegen odds_sim.luau -a [guarantee] [churn] [players ...]
local args = { ... }
local sizes = {}
for i = 2, #args do
	churn = churn or args[i] == "churn"
	table.insert(sizes, tonumber(args[i]))
end
local sure = tonumber(args[1]) or 15
table_(`Guaranteed after {sure} missed rounds`, { Cap = 0.6, Sure = sure }, #sizes > 0 and sizes or { 2, 3, 4, 5, 6, 8, 10 })
