--[[ A private server for nothing, for every admin of the group Animatronic Co. (Brady, 29 Dec 2026: "make it so all animatronic co admin get a free private server",
     "every admin of animatronic co gets it"). Roblox has one price for all private servers, so this one is a reserved server: it exists only for whoever this script sends there.
       Who is an admin   the owner of the group, or a public role of Config.Staff.Rank or higher. Asked when they come in and again at every press.
                         Whoever becomes one has it by themselves the next time they come in, and whoever stops being one loses it.
       Everybody         Config.Staff.Everybody = true opens it to every player (Brady, 30 Dec 2026: "make private servers free for now"). Only the way there: no other right comes with it.
       Their server      one each, always the same: its name is in their record (Game/Save, room). It is empty when nobody is in it, like a paid one.
       Friends           its owner invites them from inside. The invitation carries a random word that only the servers can look up (a memory store), good for Config.Staff.Invite
                         seconds. A friend lands on a public server first and is taken along from there.
     Everything in there is as in a paid private server: a round takes Config.MinPlayers, Evidence and levels count, boosts are neither used nor sold (Game/Odds looks at
     game.PrivateServerId, which both kinds have).
     The client is told what its button says (the attribute Staff: "Go" or "Invite") and never where anything is. A client that asks without being an admin is ignored.
     Studio: the attribute TestStaff ("Go" or "Invite") on the folder Game shows the button. The way there exists only in the published game. ]]
local GroupService = game:GetService("GroupService")
local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Config = require(ReplicatedStorage.Shared.Config)
local Save = require(script.Parent.Save)
local C = Config.Staff

local Staff = {}
local studio = RunService:IsStudio()
local here = game.PrivateServerId
local WORD = "room:" -- in front of the word in an invitation
local TRIES = 4
local PATIENCE = 60 -- seconds until they may ask again if nothing has come of it
local busy = {} -- player -> a mark of its own while something of theirs is on its way
local tries = {} -- player -> how often Roblox has been asked to take them there
local word -- the invitation to this server, one for as long as it runs
local owner -- the group's owner, once Roblox has said it

local remote = Instance.new("RemoteEvent")
remote.Name = "Staff"

-- true, false, or nil when Roblox doesn't answer
local function admin(userId)
	if not owner then
		local ok, info = pcall(GroupService.GetGroupInfoAsync, GroupService, C.Group)
		owner = ok and info and info.Owner and info.Owner.Id or nil
	end
	if userId == owner then
		return true
	end
	local ok, got = pcall(GroupService.GetRolesInGroupAsync, GroupService, userId, C.Group)
	if not ok then
		return nil
	end
	for _, role in got.Roles do
		if role.Rank >= C.Rank then
			return true
		end
	end
	return false
end
-- who has a free server: the same three answers
local function may(userId)
	return C.Everybody or admin(userId)
end

local function say(player, what)
	if player.Parent then
		remote:FireClient(player, what)
	end
end

local function begin(player)
	local mark = {}
	busy[player], tries[player] = mark, nil
	task.delay(PATIENCE, function()
		if busy[player] == mark then
			busy[player], tries[player] = nil, nil
		end
	end)
end

local function failed(player, what)
	busy[player], tries[player] = nil, nil
	say(player, what or "Failed")
end

local function send(player, placeId, options)
	tries[player] = (tries[player] or 0) + 1
	local ok, err = pcall(TeleportService.TeleportAsync, TeleportService, placeId, { player }, options)
	if not ok then
		warn("Private server: " .. tostring(err))
		if tries[player] < TRIES and player.Parent and not studio then
			task.wait(2 * tries[player])
			if player.Parent then
				send(player, placeId, options)
			end
		else
			failed(player)
		end
	end
end
local function take(player, room)
	local options = Instance.new("TeleportOptions")
	options.ReservedServerId = room
	send(player, game.PlaceId, options)
end

-- Roblox said yes and then couldn't after all
local function refused(player, result, message, placeId, options)
	if not busy[player] or result == Enum.TeleportResult.IsTeleporting then
		return
	end
	warn("Private server: " .. result.Name .. " " .. tostring(message))
	if result == Enum.TeleportResult.GameFull then
		failed(player, "Full")
	elseif tries[player] and tries[player] < TRIES and options then
		task.wait(result == Enum.TeleportResult.Flooded and 10 or 2)
		if player.Parent then
			send(player, placeId, options)
		end
	else
		failed(player)
	end
end

-- The name of their server. The first time it is made, and really written down before anybody goes there: else the next visit would lead to another one
local function roomOf(player)
	local record = Save.get(player)
	if not record then
		return nil
	elseif not record.room then
		local fresh = HttpService:GenerateGUID(false)
		local ok = Save.receipt(player.UserId, "room", function(r)
			r.room = r.room or fresh
		end)
		record = ok and Save.get(player)
	end
	return record and record.room
end

local Asks = {}
function Asks.Go(player)
	local room = roomOf(player)
	if room and player.Parent then
		take(player, room)
	else
		failed(player)
	end
end

function Asks.Invite(player)
	local record = Save.get(player)
	if not studio and not (record and record.room == here) then -- only its owner invites
		return failed(player)
	end
	local new = word or HttpService:GenerateGUID(false)
	local ok, err = pcall(function() -- written again at every press: the days count from the last one
		MemoryStoreService:GetHashMap("Rooms"):SetAsync(new, { room = here, owner = player.UserId }, C.Invite)
	end)
	busy[player] = nil
	if ok then
		word = new
		remote:FireClient(player, "Invite", WORD .. new)
	else
		warn("Private server: " .. tostring(err))
		say(player, "Failed")
	end
end

-- Somebody comes in with an invitation. What they bring is only a word: where it leads, and whether it is still good, stands in the memory store
local function guest(player)
	local ok, data = pcall(player.GetJoinData, player)
	local said = ok and type(data) == "table" and data.LaunchData
	if type(said) ~= "string" or #said > 60 or said:sub(1, #WORD) ~= WORD or here ~= "" then
		return
	end
	begin(player)
	local got
	for try = 1, 3 do
		ok, got = pcall(function()
			return MemoryStoreService:GetHashMap("Rooms"):GetAsync(said:sub(#WORD + 1))
		end)
		if ok then
			break
		end
		task.wait(try * 2)
	end
	if not (ok and got) then
		return failed(player, ok and "Over" or "Failed")
	elseif not may(got.owner) then
		return failed(player, "Over")
	end
	local start = os.clock()
	while player.Parent and not player:GetAttribute("Loaded") and os.clock() - start < 60 do -- whoever is still loading can't be taken anywhere
		task.wait(0.5)
	end
	if player.Parent then
		begin(player) -- the loading took its time
		say(player, "Taking")
		take(player, got.room)
	end
end

local function came(player)
	task.spawn(guest, player)
	local test = studio and script.Parent:GetAttribute("TestStaff")
	if test then
		player:SetAttribute("Staff", test)
		return
	end
	local is
	for try = 1, 4 do
		is = may(player.UserId)
		if is ~= nil or not player.Parent then
			break
		end
		task.wait(3 * try)
	end
	while is and player.Parent and not Save.get(player) do
		task.wait(0.5)
	end
	if is and player.Parent then
		player:SetAttribute("Staff", here ~= "" and Save.get(player).room == here and "Invite" or "Go") -- the words on the button, no rights
	end
end

function Staff.start()
	remote.Parent = ReplicatedStorage.Remotes
	remote.OnServerEvent:Connect(function(player, what)
		if busy[player] or type(what) ~= "string" or not Asks[what] then
			return
		end
		begin(player)
		if player:GetAttribute("Staff") == nil or not (studio or may(player.UserId)) then
			return failed(player)
		end
		Asks[what](player)
	end)
	TeleportService.TeleportInitFailed:Connect(refused)
	Players.PlayerAdded:Connect(came)
	for _, p in Players:GetPlayers() do
		task.spawn(came, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		busy[player], tries[player] = nil, nil
	end)
end

return Staff
