--[[ How hard it is to get away: every number of a chase, in one list. Brady, 26 Dec 2026: "Hard to run away from monsters (all of
     them) once they see u". The numbers themselves are in Config. This list says which of them can be changed while the game
     runs, with the sliders in the F2 menu (Client/Dev, page "Balance").
       Balance.List                what there is: id, name, from, to, step, unit, side ("Survivor" or "Monster")
       Balance.get(id, monster)    what it is here now     Balance.normal(id, monster)   what the whole game has     Balance.published(id, monster)   what Config says
       Balance.set(id, monster, v) the server only (Game/Dev). v = nil: back to what the whole game has
       Balance.every(list)         the server only (Game/Everywhere): the numbers of the whole game, { ["Speed_Wendigo"] = 15.5 }. Whatever isn't in it is Config's again
       Balance.rule(monster)       Brady's rule for speeds, for the hint beside the sliders
     Three layers: what is tried on this server ("Tune_Speed_Wendigo", forgotten when it closes), else what was saved for the whole game (Game/Everywhere, "All_Speed_Wendigo"), else
     Config. Both travel as attributes of State and the result is written into Config on both sides, so nothing else has to know about it.
     In a line of the list: at = the same for everybody, own (and key) = a number of each monster that has it, only = just for these, part = under which heading. here = can only be tried
     on one server: switches of things that are off for now, more hangs on them than a number (lessons, signs, films).
     A NEW LINE is allowed when the code reads the number out of Config each time it needs it, not once when it starts.

     What the normal numbers aim for: somebody who is seen from 30 studs away and only runs straight ahead is hit after about
     25 seconds, and gets a second chance after that. Whoever uses walls, doors, flares and corners gets away about half the time. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local State = ReplicatedStorage:WaitForChild("State")

local Balance = {}
Balance.List = {
	{ id = "Walk", at = { "Survivor", "Walk" }, name = "Walk", from = 6, to = 16, step = 0.5, side = "Survivor" },
	{ id = "Sprint", at = { "Survivor", "Sprint" }, name = "Sprint", from = 12, to = 26, step = 0.5, side = "Survivor" },
	{ id = "SprintSeconds", at = { "Survivor", "SprintSeconds" }, name = "Sprint lasts", from = 2, to = 20, step = 0.5, unit = "s", side = "Survivor" },
	{ id = "Jog", at = { "Survivor", "Jog" }, name = "Run when tired", from = 8, to = 18, step = 0.5, side = "Survivor" },
	{ id = "RecoverSeconds", at = { "Survivor", "RecoverSeconds" }, name = "Breath comes back in", from = 3, to = 25, step = 0.5, unit = "s", side = "Survivor" },
	{ id = "Crouch", at = { "Survivor", "Crouch" }, name = "Crouch", from = 3, to = 12, step = 0.5, side = "Survivor" },
	{ id = "Boost", at = { "Hurt", "Boost" }, name = "Burst after a hit", from = 0, to = 14, step = 0.5, side = "Survivor" },
	{ id = "BoostSeconds", at = { "Hurt", "BoostSeconds" }, name = "Burst lasts", from = 0, to = 6, step = 0.25, unit = "s", side = "Survivor" },
	{ id = "FlareBreath", at = { "Stun", "Breath" }, name = "Breath from a flare", from = 0, to = 1, step = 0.05, side = "Survivor" },
	{ id = "FlareSeconds", at = { "Stun", "Seconds" }, name = "Flare stops it for", from = 1, to = 10, step = 0.5, unit = "s", side = "Survivor" },
	{ id = "Charms", at = { "Charms", "On" }, name = "What he hates, next round (0 = off)", from = 0, to = 1, step = 1, side = "Survivor", here = true },
	{ id = "Helpers", at = { "Helpers", "On" }, name = "Bandages next round (0 = off)", from = 0, to = 1, step = 1, side = "Survivor", here = true },
	{ id = "Pulls", at = { "Topples", "On" }, name = "Things to pull down next round (0 = off, 0.5 = only trees)", from = 0, to = 1, step = 0.5, side = "Survivor", here = true },
	{ id = "Strings", at = { "Helpers", "Strings" }, name = "Strings of cans next round (0 = off)", from = 0, to = 1, step = 1, side = "Survivor", here = true },
	{ id = "Second", at = { "Second", "On" }, name = "Second chance next round (0 = off)", from = 0, to = 1, step = 1, side = "Survivor", here = true },
	{ id = "SecondSeconds", at = { "Second", "Seconds" }, name = "Time to find somebody", from = 15, to = 180, step = 5, unit = "s", side = "Survivor" },
	{ id = "LastSeconds", at = { "Last", "Seconds" }, name = "Last one: seconds left at most", from = 60, to = 600, step = 10, unit = "s", side = "Survivor" },
	{ id = "HideLong", at = { "Hide", "Long" }, name = "Hiding: seen after", from = 8, to = 120, step = 1, unit = "s", side = "Survivor" },
	{ id = "Stall", at = { "Stall", "On" }, name = "Only hiding gives you away (0 = off)", from = 0, to = 1, step = 1, side = "Survivor" },
	{ id = "StallAfter", at = { "Stall", "After" }, name = "Hiding: seconds without a task", from = 20, to = 240, step = 5, unit = "s", side = "Survivor" },
	{ id = "StallUnseen", at = { "Stall", "Unseen" }, name = "Hiding: seconds he hasn't seen them", from = 0, to = 120, step = 5, unit = "s", side = "Survivor" },
	{ id = "StallEvery", at = { "Stall", "Every" }, name = "Hiding: given away again every", from = 5, to = 60, step = 1, unit = "s", side = "Survivor" },
	{ id = "Lose", at = { "Chase", "Lose" }, name = "Out of sight = lost, after", from = 0.5, to = 8, step = 0.25, unit = "s", side = "Survivor" },

	{ id = "Fastest", at = { false, "Fastest" }, name = "No monster on foot is ever faster than", from = 12, to = 26, step = 0.1, side = "Monster" },
	{ id = "Sight", at = { "Sight", "More" }, name = "Sees further in bad weather, times", from = 1, to = 3, step = 0.05, side = "Monster" },
	{ id = "Ear", at = { "Noise", "Ear" }, name = "Hears and sees signs, times", from = 0.3, to = 3, step = 0.05, side = "Monster" },
	{ id = "RunFar", at = { "Noise", "Run", 2 }, name = "Running is heard from (times that)", from = 20, to = 200, step = 2, side = "Monster" },
	{ id = "WalkFar", at = { "Noise", "Walk", 2 }, name = "Walking is heard from (times that)", from = 10, to = 150, step = 2, side = "Monster" },
	{ id = "HideFar", at = { "Noise", "Hide", 2 }, name = "Going into hiding is heard from (studs)", from = 10, to = 150, step = 2, side = "Monster" },
	{ id = "PastOne", at = { "Noise", "Past", 2 }, name = "Behind a house or big rock, times", from = 0.1, to = 1, step = 0.05, side = "Monster" },
	{ id = "PastTwo", at = { "Noise", "Past", 3 }, name = "Behind two of them, times", from = 0.1, to = 1, step = 0.05, side = "Monster" },
	{ id = "SignEvery", at = { "Noise", "Every" }, name = "Steps and work are told again after", from = 0.5, to = 10, step = 0.5, unit = "s", side = "Monster" },
	{ id = "SignMost", at = { "Noise", "Most" }, name = "Steps and work, at most so many at once", from = 1, to = 7, step = 1, side = "Monster" },
	{ id = "SignStay", at = { "Noise", "Stay" }, name = "A noise sign stays for", from = 1, to = 8, step = 0.5, unit = "s", side = "Monster" },
	{ id = "MissSlow", at = { "Kill", "MissSlow" }, name = "Slow after a miss", from = 0, to = 4, step = 0.1, unit = "s", side = "Monster" },
	{ id = "HitSlow", at = { "Hurt", "Slow" }, name = "Slow after a hit", from = 0, to = 6, step = 0.25, unit = "s", side = "Monster" },
	{ id = "HitRest", at = { "Hurt", "Rest" }, name = "Next hit after", from = 0.5, to = 8, step = 0.25, unit = "s", side = "Monster" },
	{ id = "Cancel", at = { false, "Cancel" }, name = "Ability again after cancelling", from = 0, to = 15, step = 0.5, unit = "s", side = "Monster" },

	{ id = "Speed", own = "Speed", name = "Normal speed", from = 8, to = 26, step = 0.05, side = "Monster", part = "Speed" },
	{ id = "Gust", own = "Gust", name = "Faster in a gust, by up to", from = 0, to = 4, step = 0.1, side = "Monster", part = "Speed" },
	{ id = "Downhill", own = "Downhill", key = "Pace", name = "Speed downhill, times", from = 0.4, to = 1.2, step = 0.05, side = "Monster", part = "Speed" },
	{ id = "TiredAfter", own = "Winded", key = "After", name = "Out of breath after", from = 3, to = 40, step = 1, unit = "s", side = "Monster", part = "Speed" },
	{ id = "TiredSpeed", own = "Winded", key = "Speed", name = "Speed out of breath", from = 4, to = 18, step = 0.5, side = "Monster", part = "Speed" },
	{ id = "TiredSeconds", own = "Winded", key = "Seconds", name = "Out of breath for", from = 0, to = 12, step = 0.5, unit = "s", side = "Monster", part = "Speed" },

	{ id = "LeapSpeed", own = "Ability", key = "Speed", only = { "Chupacabra" }, name = "Speed of a leap", from = 15, to = 60, step = 1, side = "Monster", part = "Ability" },
	{ id = "AirSpeed", own = "Ability", key = "Air", only = { "Mothman" }, name = "Speed in the air", from = 10, to = 40, step = 0.5, side = "Monster", part = "Ability" },
	{ id = "ChainSpeed", own = "Ability", key = "Speed", only = { "Krampus" }, name = "Speed of the chain", from = 40, to = 160, step = 5, side = "Monster", part = "Ability" },
	{ id = "SlamSpeed", own = "Ability", key = "Wave", name = "Speed of the wave", from = 25, to = 120, step = 5, side = "Monster", part = "Ability" },
	{ id = "SlamSlow", own = "Ability", key = "Slow", name = "Slows people for", from = 0, to = 8, step = 0.25, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Pace", own = "Ability", key = "Pace", name = "His speed while counting, times", from = 0, to = 1, step = 0.05, side = "Monster", part = "Ability" },
	{ id = "Cooldown", own = "Ability", key = "Cooldown", name = "Again after (five survivors)", from = 2, to = 60, step = 0.5, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Range", own = "Ability", key = "Range", name = "Reaches", from = 10, to = 90, step = 2, side = "Monster", part = "Ability" },
	{ id = "Lock", own = "Ability", key = "Lock", name = "Helps his aim within", from = 0, to = 20, step = 1, unit = "°", side = "Monster", part = "Ability" },
	{ id = "Turn", own = "Ability", key = "Turn", name = "Follows them", from = 0, to = 200, step = 5, unit = "°/s", side = "Monster", part = "Ability" },
	{ id = "Reel", own = "Link", key = "Reel", name = "Pulls in, speed", from = 0, to = 24, step = 0.5, side = "Monster", part = "Ability" },
	{ id = "LinkPace", own = "Link", key = "Pace", name = "His speed while pulling, times", from = 0, to = 1, step = 0.05, side = "Monster", part = "Ability" },
	{ id = "LinkSide", own = "Link", key = "Side", name = "Their speed on the chain, times", from = 0, to = 1, step = 0.05, side = "Monster", part = "Ability" },
	{ id = "LinkRest", own = "Link", key = "Rest", name = "Again after a catch", from = 0, to = 30, step = 0.5, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Heave", own = "Link", key = "Heave", name = "A good heave takes", from = 0.02, to = 0.6, step = 0.02, side = "Monster", part = "Ability" },
	{ id = "Snag", own = "Link", key = "Snag", name = "Something in the way takes", from = 0, to = 1, step = 0.05, unit = "/s", side = "Monster", part = "Ability" },
	{ id = "Snap", own = "Link", key = "Stun", name = "Staggers when it snaps", from = 0, to = 6, step = 0.2, unit = "s", side = "Monster", part = "Ability" },
	{ id = "FlySeconds", own = "Ability", key = "Seconds", name = "Stays in the air", from = 2, to = 20, step = 0.5, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Track", own = "Ability", key = "Track", name = "Circle follows them", from = 0.4, to = 3, step = 0.1, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Fall", own = "Ability", key = "Fall", name = "Circle stands still", from = 0.3, to = 1.5, step = 0.02, unit = "s", side = "Monster", part = "Ability" },
	{ id = "Radius", own = "Ability", key = "Radius", only = { "Mothman" }, name = "Circle, half as wide", from = 2, to = 10, step = 0.2, side = "Monster", part = "Ability" },
	{ id = "FaceSeconds", own = "Ability", key = "Long", name = "Lasts (four people or more)", from = 10, to = 90, step = 5, unit = "s", side = "Monster", part = "Ability" },

	{ id = "HungerAdd", own = "Second", key = "Add", name = "Faster by", from = 0, to = 6, step = 0.1, side = "Monster", part = "Second" },
	{ id = "HungerSpent", own = "Second", key = "Spent", name = "Slower afterwards by", from = 0, to = 8, step = 0.25, side = "Monster", part = "Second" },
	{ id = "HungerAfter", own = "Second", key = "After", name = "Slower afterwards for", from = 0, to = 10, step = 0.5, unit = "s", side = "Monster", part = "Second" },
	{ id = "BurrowSpeed", own = "Second", key = "Speed", name = "Speed under the snow", from = 10, to = 30, step = 0.1, side = "Monster", part = "Second" },
	{ id = "BurrowCreep", own = "Second", key = "Creep", name = "Speed just before he bursts out", from = 4, to = 24, step = 0.5, side = "Monster", part = "Second" },
	{ id = "WhistleSpeed", own = "Second", key = "Wave", name = "Speed of the cold", from = 25, to = 120, step = 5, side = "Monster", part = "Second" },
	{ id = "WhistlePace", own = "Second", key = "Pace", name = "His speed while whistling, times", from = 0, to = 1, step = 0.05, side = "Monster", part = "Second" },
	{ id = "WhistleSlow", own = "Second", key = "Slow", only = { "ElSilbon" }, name = "Slows people for", from = 0, to = 8, step = 0.25, unit = "s", side = "Monster", part = "Second" },
	{ id = "LungeFar", own = "Second", key = "Far", name = "Leaps so far", from = 8, to = 40, step = 1, side = "Monster", part = "Second" },
	{ id = "LungeAir", own = "Second", key = "Air", name = "In the air for (less = faster)", from = 0.3, to = 1.2, step = 0.05, unit = "s", side = "Monster", part = "Second" },
	{ id = "LungeRest", own = "Second", key = "Rest", only = { "Double" }, name = "Slow after a miss for", from = 0, to = 6, step = 0.25, unit = "s", side = "Monster", part = "Second" },
	{ id = "SecondLasts", own = "Second", key = "Seconds", name = "Lasts", from = 1, to = 20, step = 0.5, unit = "s", side = "Monster", part = "Second" },
	{ id = "SecondCooldown", own = "Second", key = "Cooldown", name = "Again after (five survivors)", from = 2, to = 60, step = 0.5, unit = "s", side = "Monster", part = "Second" },

	{ id = "Reach", own = "Reach", name = "Reach of a blow", from = 4, to = 24, step = 0.5, side = "Monster", part = "Else" },
	{ id = "Each", own = "Each", name = "Tasks each (next round)", from = 0.25, to = 5, step = 0.25, side = "Monster", part = "Else" },
}
local ById = {}
for _, o in Balance.List do
	ById[o.id] = o
end

-- The table and the key a number lives under. nil: this monster has no such thing.
local function place(o, monster)
	if o.at then
		local t = o.at[1] and Config[o.at[1]] or Config
		if o.at[3] then -- one number of a list, such as Noise.Past
			return t[o.at[2]], o.at[3]
		end
		return t, o.at[2]
	end
	local info = Config.Cryptids[monster]
	if not info then
		return nil
	elseif o.own == "Link" then -- Krampus's chain
		return info.Ability.Link, o.key
	elseif o.key then
		return info[o.own], o.key
	end
	return info, o.own
end
local function keyOf(o, monster) -- "Sprint", "Speed_Wendigo": also its name in the store of Game/Everywhere, so an id never changes
	return o.id .. (o.own and "_" .. monster or "")
end

local built = {} -- key -> what Config says
local names = {} -- key -> { o, monster }
for _, o in Balance.List do
	for _, monster in o.own and Config.Order or { "" } do
		if o.only and not table.find(o.only, monster) then
			continue
		end
		local t, k = place(o, monster)
		if t and type(t[k]) == "number" then -- (false: this monster goes without it, such as Creep of Bigfoot)
			local key = keyOf(o, monster)
			built[key], names[key] = t[k], { o, monster }
		end
	end
end

-- nil: there is no such number
local function known(id, monster)
	local o = ById[id]
	local key = o and keyOf(o, monster)
	return key and names[key] and key or nil
end
Balance.key = known
function Balance.published(id, monster)
	return built[known(id, monster)]
end
local function normal(key)
	local all = State:GetAttribute("All_" .. key)
	return if all ~= nil then all else built[key]
end
function Balance.normal(id, monster)
	local key = known(id, monster)
	return key and normal(key)
end
function Balance.get(id, monster)
	if known(id, monster) then
		local t, k = place(ById[id], monster)
		return t[k]
	end
	return nil
end

function Balance.same(a, b)
	return math.abs(a - b) < 0.0005
end
-- A number as it may be: inside its limits and on its steps, or exactly what is published. nil: not a number, or no such line
function Balance.fit(id, monster, v)
	local key = known(id, monster)
	if not key or type(v) ~= "number" or v ~= v then
		return nil
	end
	local o = ById[id]
	if Balance.same(v, built[key]) then
		return built[key]
	end
	return math.round(math.clamp(math.round(v / o.step) * o.step, o.from, o.to) * 1000) / 1000
end

local function apply(key)
	local what = names[key]
	if what then
		local t, k = place(what[1], what[2])
		local here = State:GetAttribute("Tune_" .. key)
		t[k] = if here ~= nil then here else normal(key)
	end
end

function Balance.set(id, monster, v)
	local key = known(id, monster)
	if key then
		v = Balance.fit(id, monster, v)
		State:SetAttribute("Tune_" .. key, v and not Balance.same(v, normal(key)) and v or nil)
		apply(key)
	end
end
function Balance.reset()
	for key in names do
		State:SetAttribute("Tune_" .. key, nil)
		apply(key)
	end
end
function Balance.tried() -- does this server play with a number that is only tried here?
	for key in names do
		if State:GetAttribute("Tune_" .. key) ~= nil then
			return true
		end
	end
	return false
end

-- list: key -> number, already checked with Balance.counts
function Balance.every(list)
	for key in names do
		State:SetAttribute("All_" .. key, list[key])
		local here = State:GetAttribute("Tune_" .. key)
		if here ~= nil and Balance.same(here, normal(key)) then
			State:SetAttribute("Tune_" .. key, nil)
		end
		apply(key)
	end
end
-- Does a saved number count in this version? was: what Config said when it was saved. If a later version says something else, that is newer and wins.
function Balance.counts(key, v, was)
	local what = names[key]
	return what ~= nil and not what[1].here and type(v) == "number" and type(was) == "number" and Balance.same(was, built[key])
		and (Balance.same(v, built[key]) or v >= what[1].from and v <= what[1].to)
end

-- "Yeti, Snow Burrow: Speed under the snow"
function Balance.label(key)
	local what = names[key]
	if not what then
		return key
	end
	local o, info = what[1], Config.Cryptids[what[2]]
	local part = info and info[o.part]
	return (info and info.Name .. ", " or "") .. (type(part) == "table" and part.Name .. ": " or "") .. o.name
end
function Balance.what(key)
	local what = names[key]
	if what then
		return what[1], what[2]
	end
	return nil
end

--[[ Brady, 30 Dec 2026, 00:07 ET: the normal speed is 2 less than a survivor's sprint, 1.5 to 3 less depending on the map and how strong it is. The most it ever reaches is 2 less without a
     movement ability and 0.5 less with one, never more than the sprint. Leaps and the lunge are bursts, not running. Only a hint, nothing is locked. ]]
local MOVES = { Wendigo = true, Yeti = true, Double = true, Chupacabra = true, Mothman = true }
function Balance.rule(monster)
	local info, sprint = Config.Cryptids[monster], Config.Survivor.Sprint
	local pace = 0
	for n = 1, Config.MaxPlayers do
		pace = math.max(pace, Config.group("Pace", n, monster))
	end
	local legs = info.Speed * pace + (info.Gust or 0) + (info.Second and info.Second.Add or 0)
	local top = math.max(math.min(legs, Config.Fastest), monster == "Yeti" and info.Second.Speed or 0)
	return { sprint = sprint, from = sprint - 3, to = sprint - 1.5, middle = sprint - 2, most = sprint - (MOVES[monster] and 0.5 or 2), moves = MOVES[monster] == true, top = top, held = legs > Config.Fastest + 0.005 }
end

-- What is only tried here, in words
function Balance.changes()
	local out = {}
	for _, o in Balance.List do
		for _, monster in o.own and Config.Order or { "" } do
			local key = known(o.id, monster)
			local v = key and State:GetAttribute("Tune_" .. key)
			if v ~= nil then
				table.insert(out, string.format("%s %g (was %g)", Balance.label(key), v, normal(key)))
			end
		end
	end
	return table.concat(out, ", ")
end

for key in names do
	apply(key)
end
if RunService:IsClient() then
	State.AttributeChanged:Connect(function(name)
		if name:sub(1, 5) == "Tune_" then
			apply(name:sub(6))
		elseif name:sub(1, 4) == "All_" then
			apply(name:sub(5))
		end
	end)
end

return Balance
