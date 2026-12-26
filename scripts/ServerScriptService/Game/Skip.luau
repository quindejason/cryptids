--[[ The vote to skip the opening film (Brady: "u need 90% to vote yes to skip").
       Skip.wait(seconds)     Round calls this in place of task.wait. It comes back when the film is over,
                              or earlier when enough players of this round want to skip.
     For the screens, on State: SkipYes and SkipNeed (0 = there is no vote now), and SkipAt = the server's
     time when the picture starts to go dark. SkipFor: whose votes count. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Dev = require(script.Parent.Dev)
local State = ReplicatedStorage.State

local Skip = {}
local open, yes = false, {}

-- Only the survivors of this round count (Brady, 26 Dec: "monsters vote shouldnt be needed for skiping"). Bots don't, and
-- neither does somebody who left. With nobody but the monster there (a test alone), the monster decides.
local function voters()
	local out, monster = {}, {}
	for _, a in Actors.list do
		if a.player and a.player.Parent then
			table.insert(a.role == "Survivor" and out or monster, a.player)
		end
	end
	local alone = #out == 0
	State:SetAttribute("SkipFor", alone and "Cryptid" or "Survivor") -- Client/Skip
	return alone and monster or out
end

local function count()
	local all, n = voters(), 0
	for _, p in all do
		n += yes[p] and 1 or 0
	end
	return n, math.ceil(#all * Config.Skip.Share - 1e-6)
end

function Skip.wait(seconds)
	local start = os.clock()
	local last = start + seconds - Config.Title - 1 -- too late to be worth it: the title is about to come
	table.clear(yes)
	Dev.film = false
	State:SetAttribute("SkipAt", 0)
	while os.clock() < start + seconds do
		local now = os.clock()
		open = now >= start + Config.Skip.After and now < last
		local n, need = count()
		State:SetAttribute("SkipYes", n)
		State:SetAttribute("SkipNeed", open and need or 0)
		if open and need > 0 and n >= need or Dev.film or Dev.cut then
			State:SetAttribute("SkipAt", workspace:GetServerTimeNow())
			task.wait(Config.Skip.Fade)
			break
		end
		task.wait(math.min(0.1, start + seconds - now))
	end
	open = false
	State:SetAttribute("SkipNeed", 0)
end

ReplicatedStorage.Remotes.SkipVote.OnServerEvent:Connect(function(player, want)
	if open and type(want) == "boolean" and Actors.byPlayer(player) then
		yes[player] = want or nil
	end
end)

return Skip
