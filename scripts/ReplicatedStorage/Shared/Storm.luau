--[[ The blizzard on the Wendigo's map comes in waves: a lull, then a gust, and never the same length twice.
     Everybody gets the same storm, because it is worked out from the server's clock:
       Storm.gust()       0 = a lull, 1 = the worst of it, right now
       Storm.gust(when)   the same for another moment of workspace:GetServerTimeNow()
       Storm.nextLull()   seconds until voices carry again. 0 = they do now
       Storm.WIND         where the wind blows to
     Client/Night draws it, Client/Score lets the wind howl with it.
     For the rescue: voices carry far in a lull and hardly at all in a gust. Storm.carry() is how far, 1 = as usual. ]]
local Storm = {}
Storm.WIND = Vector3.new(-0.94, 0, -0.34)
local State = game:GetService("ReplicatedStorage"):FindFirstChild("State")
local ROUND = 34 -- seconds from one gust to the next

local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

function Storm.gust(when)
	when = (when or workspace:GetServerTimeNow()) % 86400
	local n = math.floor(when / ROUND)
	local t = when - n * ROUND
	local calm = 12 + 5 * math.noise(n * 0.37, 4.5) -- 9 to 15 seconds in which you can hear somebody
	if State and State:GetAttribute("Worse") then -- late in the night (Scenarios/Wendigo)
		calm *= 0.6
	end
	local top = 0.86 + 0.26 * math.noise(n * 0.61, 9.5)
	local body = smooth((t - calm) / 4) * (1 - smooth((t - ROUND + 4) / 4))
	return math.clamp(body * top + 0.07 * math.noise(when * 0.7, 1.5) * (0.4 + body), 0, 1)
end

function Storm.nextLull(when)
	when = when or workspace:GetServerTimeNow()
	for s = 0, ROUND do
		if Storm.gust(when + s) < 0.25 then
			return s
		end
	end
	return ROUND
end

function Storm.carry(when)
	return 1 - 0.65 * Storm.gust(when)
end

return Storm
