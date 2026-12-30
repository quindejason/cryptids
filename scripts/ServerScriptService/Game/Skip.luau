--[[ Skipping the opening film. Whoever skips is out of it at once and walks about in the Archive until the others are ready
     (Brady, 28 Dec 2026: "players who skip go to a small place where they can run around until the rest are ready"). When 90% have
     skipped, it is over for everybody.
       Skip.wait(seconds)     Round calls this in place of task.wait. It comes back when the film is over,
                              or earlier when enough players of this round have skipped.
       Skip.ending(seconds)   the same for the closing film. It is short: whoever says yes goes on watching until enough have
     A player who has left the film: the attribute Skipped on the Player. Client/View says "Waiting" instead of "Cutscene" for them, and
     that is all their screens need. Their body stands where it stood again before the round goes on.
     For the screens, on State: SkipYes and SkipNeed (0 = there is no vote now), and SkipAt = the server's
     time when the picture starts to go dark. SkipFor: whose votes count. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Dev = require(script.Parent.Dev)
local State = require(script.Parent.World).State

local Skip = {}
local open, yes = false, {}
local ending = false
local gone = {} -- player -> { where their body stood, what the world was loaded around }

-- Only the survivors of this round count (Brady, 26 Dec: "monsters vote shouldnt be needed for skiping"). Bots don't, and
-- neither does somebody who left. With nobody but the monster there (a test alone), the monster decides.
local function voters()
	local out, monster = {}, {}
	for _, a in Actors.list do
		if a.player and a.player.Parent then
			table.insert(a.role == "Survivor" and out or monster, a.player)
		end
	end
	if Dev.value("TestStays") and #out > 0 then
		table.insert(out, "Stays") -- a test alone: as if one more person kept watching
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

-- Out of the film, into the Archive
local function leave(player, a)
	local lobby = workspace:FindFirstChild("Lobby")
	local spots = {}
	for _, d in lobby and lobby:GetDescendants() or {} do
		if d:IsA("SpawnLocation") then
			table.insert(spots, d)
		end
	end
	if #spots == 0 or gone[player] or not a.char.Parent then
		return
	end
	gone[player] = { a.char:GetPivot(), player.ReplicationFocus }
	player.ReplicationFocus = nil -- it is on the map during the film, and a body that far from it stands still like a post (28 Dec 2026)
	local n = 0
	for _ in gone do
		n += 1
	end
	player:SetAttribute("Skipped", true)
	a.char:PivotTo(spots[(n - 1) % #spots + 1].CFrame + Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2 + 0.5, 0))
	a.root.Anchored = false
	a.away = game:GetService("StarterPlayer").CharacterWalkSpeed -- as for everybody in the Archive. Game/Actors sets it, over and over
	a.hum.WalkSpeed = a.away
end

local function back()
	for player, was in gone do
		local at = was[1]
		player.ReplicationFocus = was[2]
		task.spawn(pcall, player.RequestStreamAroundAsync, player, at.Position, 4)
		local a = Actors.byPlayer(player)
		if a then
			a.away = nil
		end
		if a and a.char.Parent and a.root.Parent then
			a.root.Anchored = true
			a.root.AssemblyLinearVelocity = Vector3.zero
			a.hum.WalkSpeed = 0
			a.char:PivotTo(at)
		end
		task.delay(2, function() -- not yet: for one frame they would be in the film again
			player:SetAttribute("Skipped", nil)
		end)
	end
	table.clear(gone)
end

function Skip.wait(seconds)
	local start = os.clock()
	local last = start + seconds - Config.Title - 1 -- too late to be worth it: the title is about to come
	table.clear(yes)
	table.clear(gone)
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
	back()
end

function Skip.ending(seconds)
	local start = os.clock()
	table.clear(yes)
	ending = true
	State:SetAttribute("SkipAt", 0)
	while os.clock() < start + seconds and not Dev.cut do
		open = os.clock() >= start + Config.Skip.After and os.clock() < start + seconds - 1
		local n, need = count()
		State:SetAttribute("SkipYes", n)
		State:SetAttribute("SkipNeed", open and need or 0)
		if open and need > 0 and n >= need then
			State:SetAttribute("SkipAt", workspace:GetServerTimeNow())
			task.wait(Config.Skip.Fade)
			break
		end
		task.wait(0.1)
	end
	open, ending = false, false
	State:SetAttribute("SkipNeed", 0)
end

ReplicatedStorage.Remotes.SkipVote.OnServerEvent:Connect(function(player, want)
	local a = Actors.byPlayer(player)
	if open and want == true and a and not yes[player] then
		yes[player] = true
		local n, need = count()
		if n < need and not ending and a.role == "Survivor" then -- else it is over for everybody in a moment
			leave(player, a)
		end
	end
end)

return Skip
