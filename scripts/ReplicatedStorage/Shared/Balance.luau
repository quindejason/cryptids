--[[ How hard it is to get away: every number of a chase, in one list. Brady, 26 Dec 2026: "Hard to run away from monsters (all of
     them) once they see u". The numbers themselves are in Config. This list says which of them can be changed while the game
     runs, with the sliders in the F2 menu (Client/Dev, page "Balance").
       Balance.List                what there is: id, name, from, to, step, unit, side ("Survivor" or "Monster")
       Balance.get(id, monster)    what it is now          Balance.normal(id, monster)   what Config says
       Balance.set(id, monster, v) the server only (Game/Dev). v = nil: back to normal
     A changed number travels as an attribute of State ("Tune_Sprint", "Tune_Speed_Wendigo") and is written into Config on both
     sides, so nothing else has to know about it. It is forgotten when the server closes: what turns out well belongs in Config.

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
	{ id = "Charms", at = { "Charms", "PerSurvivor" }, name = "What he hates, each (next round)", from = 0, to = 2, step = 0.05, side = "Survivor" },
	{ id = "Second", at = { "Second", "On" }, name = "Second chance next round (0 = off)", from = 0, to = 1, step = 1, side = "Survivor" },
	{ id = "SecondSeconds", at = { "Second", "Seconds" }, name = "Time to find somebody", from = 15, to = 180, step = 5, unit = "s", side = "Survivor" },
	{ id = "LastSeconds", at = { "Last", "Seconds" }, name = "Last one: seconds left at most", from = 60, to = 600, step = 10, unit = "s", side = "Survivor" },
	{ id = "LastHeart", at = { "Last", "Heart" }, name = "Last one: heart heard every", from = 4, to = 60, step = 1, unit = "s", side = "Survivor" },
	{ id = "PackWork", at = { "Pack", "Work" }, name = "Two monsters: part of the work (next round)", from = 0.2, to = 1, step = 0.05, side = "Survivor" },
	{ id = "PackSpare", at = { "Pack", "Spare" }, name = "Two monsters: safe after a hit", from = 0, to = 8, step = 0.5, unit = "s", side = "Survivor" },
	{ id = "PackWait", at = { "Pack", "Wait" }, name = "Two monsters: ability takes longer", from = 1, to = 3, step = 0.1, side = "Survivor" },
	{ id = "PackBots", at = { "Pack", "Bots" }, name = "Two bots: 1 = spread, -1 = together", from = -1, to = 1, step = 1, side = "Survivor" },
	{ id = "Lose", at = { "Chase", "Lose" }, name = "Out of sight = lost, after", from = 0.5, to = 8, step = 0.25, unit = "s", side = "Survivor" },

	{ id = "Each", own = "Each", name = "Tasks each (next round)", from = 0.25, to = 5, step = 0.25, side = "Monster" },
	{ id = "Speed", own = "Speed", name = "Speed", from = 8, to = 26, step = 0.25, side = "Monster" },
	{ id = "Reach", own = "Reach", name = "Reach", from = 4, to = 24, step = 0.5, side = "Monster" },
	{ id = "Sight", at = { "Sight", "More" }, name = "Sees further in bad weather, times", from = 1, to = 3, step = 0.05, side = "Monster" },
	{ id = "MissSlow", at = { "Kill", "MissSlow" }, name = "Slow after a miss", from = 0, to = 4, step = 0.1, unit = "s", side = "Monster" },
	{ id = "HitSlow", at = { "Hurt", "Slow" }, name = "Slow after a hit", from = 0, to = 6, step = 0.25, unit = "s", side = "Monster" },
	{ id = "HitRest", at = { "Hurt", "Rest" }, name = "Next hit after", from = 0.5, to = 8, step = 0.25, unit = "s", side = "Monster" },
	{ id = "TiredAfter", own = "Winded", key = "After", name = "Out of breath after", from = 3, to = 40, step = 1, unit = "s", side = "Monster" },
	{ id = "TiredSpeed", own = "Winded", key = "Speed", name = "Speed out of breath", from = 4, to = 18, step = 0.5, side = "Monster" },
	{ id = "TiredSeconds", own = "Winded", key = "Seconds", name = "Out of breath for", from = 0, to = 12, step = 0.5, unit = "s", side = "Monster" },
	{ id = "Cooldown", own = "Ability", key = "Cooldown", name = "Ability again after", from = 2, to = 60, step = 1, unit = "s", side = "Monster" },
	{ id = "Cancel", at = { false, "Cancel" }, name = "Ability again after cancelling", from = 0, to = 15, step = 0.5, unit = "s", side = "Monster" },
	{ id = "Range", own = "Ability", key = "Range", name = "Ability reaches", from = 10, to = 90, step = 2, side = "Monster" },
	{ id = "Lock", own = "Ability", key = "Lock", name = "Chain locks on within", from = 0, to = 40, step = 1, unit = "°", side = "Monster" },
	{ id = "Reel", own = "Link", key = "Reel", name = "Chain pulls in", from = 0, to = 24, step = 0.5, unit = "/s", side = "Monster" },
	{ id = "Heave", own = "Link", key = "Heave", name = "A good heave takes", from = 0.02, to = 0.6, step = 0.02, side = "Monster" },
	{ id = "Snag", own = "Link", key = "Snag", name = "Something in the way takes", from = 0, to = 1, step = 0.05, unit = "/s", side = "Monster" },
	{ id = "Snap", own = "Link", key = "Stun", name = "Staggers when it snaps", from = 0, to = 6, step = 0.2, unit = "s", side = "Monster" },
	{ id = "FlySeconds", own = "Ability", key = "Seconds", name = "Stays in the air", from = 2, to = 20, step = 0.5, unit = "s", side = "Monster" },
	{ id = "Track", own = "Ability", key = "Track", name = "Circle follows them", from = 0.4, to = 3, step = 0.1, unit = "s", side = "Monster" },
	{ id = "Fall", own = "Ability", key = "Fall", name = "Circle stands still", from = 0.3, to = 1.5, step = 0.02, unit = "s", side = "Monster" },
	{ id = "Radius", own = "Ability", key = "Radius", name = "Circle, half as wide", from = 2, to = 10, step = 0.2, side = "Monster" },
	{ id = "Pace", own = "Ability", key = "Pace", name = "Walks while counting", from = 0, to = 1, step = 0.05, side = "Monster" },
	{ id = "Turn", own = "Ability", key = "Turn", name = "Chain follows them", from = 0, to = 400, step = 10, unit = "°/s", side = "Monster" },
}
local ById = {}
for _, o in Balance.List do
	ById[o.id] = o
end

-- The table and the key a number lives under. nil: this monster has no such thing.
local function place(o, monster)
	if o.at then
		return o.at[1] and Config[o.at[1]] or Config, o.at[2]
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
local function attribute(o, monster)
	return "Tune_" .. o.id .. (o.own and "_" .. monster or "")
end

local normal = {}
local names = {} -- attribute -> { o, monster }
for _, o in Balance.List do
	for _, monster in o.own and Config.Order or { "" } do
		local t, key = place(o, monster)
		if t then
			local name = attribute(o, monster)
			normal[name], names[name] = t[key], { o, monster }
		end
	end
end

function Balance.normal(id, monster)
	return normal[attribute(ById[id], monster)]
end
function Balance.get(id, monster)
	local t, key = place(ById[id], monster)
	return t and t[key]
end

local function apply(name)
	local what = names[name]
	if what then
		local t, key = place(what[1], what[2])
		t[key] = State:GetAttribute(name) or normal[name]
	end
end

function Balance.set(id, monster, v)
	local o = ById[id]
	if not o or o.own and not Config.Cryptids[monster] or normal[attribute(o, monster)] == nil then
		return
	end
	if type(v) == "number" and v == v then
		v = math.clamp(math.round(v / o.step) * o.step, o.from, o.to)
	else
		v = nil
	end
	local name = attribute(o, monster)
	State:SetAttribute(name, v ~= normal[name] and v or nil)
	apply(name)
end
function Balance.reset()
	for name in names do
		State:SetAttribute(name, nil)
		apply(name)
	end
end

-- What has been changed, in words: to send to whoever writes Config.
function Balance.changes()
	local out = {}
	for _, o in Balance.List do
		for _, monster in o.own and Config.Order or { "" } do
			local name = attribute(o, monster)
			local v = State:GetAttribute(name)
			if v then
				table.insert(out, string.format("%s%s %g (was %g)", o.own and Config.Cryptids[monster].Name .. ": " or "", o.name, v, normal[name]))
			end
		end
	end
	return table.concat(out, ", ")
end

for name in names do
	apply(name)
end
if RunService:IsClient() then
	State.AttributeChanged:Connect(apply)
end

return Balance
