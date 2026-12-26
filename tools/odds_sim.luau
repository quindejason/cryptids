--[[ Thousands of lobbies, played with the game's own arithmetic (Game/Chance). Not for Studio: run it from this folder with the
     Luau program from github.com/luau-lang/luau:   luau -O2 --codegen odds_sim.luau
     Normally nobody comes or goes, which is the hardest case: the same people, round after round. With "churn" as the third word a
     quarter of the free players leaves after every round. Half of the places go to somebody new, half to somebody who was here
     before, with the misses they had saved. ]]
local Chance = require("../scripts/ServerScriptService/Game/Chance")
local ROUNDS = 20000
local churn = false

-- kinds: how each player buys. "free", "pass", "one" (buys one after every turn), "max" (before every round, until a boost gives less than Gain)
local function run(kinds, C)
	math.randomseed(7)
	local rows, waits, turns, bought, sure, away = {}, {}, {}, 0, 0, {}
	for i, k in kinds do
		rows[i] = { misses = 0, boosts = 0, second = k == "pass" and 0 or nil, off = false }
		waits[i], turns[i] = {}, 0
	end
	for _ = 1, ROUNDS do
		for i, k in kinds do
			if k == "one" and rows[i].boosts == 0 then
				rows[i].boosts = 1
				bought += 1
			elseif k == "max" then
				while rows[i].boosts < C.Hold and Chance.after(rows, i, C) - Chance.all(rows, C)[i] >= C.Gain do
					rows[i].boosts += 1
					bought += 1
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
			else
				r.misses += 1
				r.second = r.second and r.second + 1
			end
		end
		for i, k in kinds do
			if churn and k == "free" and math.random() < 0.25 then
				table.insert(away, rows[i].misses)
				rows[i] = { misses = 0, boosts = 0, off = false }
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
	print("players | who buys            | a free player waits: average, half within, 95% within, longest | decided by the guarantee | a buyer is the monster, boosts per turn")
	for _, n in sizes do
		for _, s in { { "nobody", "free", 0 }, { "one, 1 boost a turn", "one", 1 }, { "one, pass", "pass", 1 }, { "three, pass", "pass", math.min(3, n - 1) }, { "half, pass", "pass", n // 2 }, { "all but one, pass", "pass", n - 1 }, { "one, to the limit", "max", 1 }, { "all but one, 1 boost", "one", n - 1 }, { "all but one, limit", "max", n - 1 } } do
			local kinds = crowd(n, s[2], s[3])
			local waits, turns, bought, sure = run(kinds, C)
			local f = look(kinds, "free", waits, turns, bought, sure)
			local text = string.format("%7d | %-20s| %5.1f %3d %3d %3d | %4.0f%%", n, s[1], f.mean, f.half, f.most, f.worst, f.sure * 100)
			if s[3] > 0 then
				local b = look(kinds, s[2], waits, turns, bought, sure)
				text ..= string.format(" | %4.1f%% of rounds, %.1f", b.share * 100, b.bought / b.turns)
			end
			print(text)
		end
	end
end

-- luau -O2 --codegen odds_sim.luau -a [guarantee] [most boosts held] [churn] [players ...]
local args = { ... }
local sizes = {}
for i = 3, #args do
	churn = churn or args[i] == "churn"
	table.insert(sizes, tonumber(args[i]))
end
local sure, hold = tonumber(args[1]) or 12, tonumber(args[2]) or 1e9
table_(`Guaranteed after {sure} missed rounds, at most {hold} boosts held`, { Cap = 0.4, Sure = sure, Gain = 0.01, Hold = hold }, #sizes > 0 and sizes or { 2, 3, 4, 5, 6, 8, 10 })
