--[[ What people can do in the hall while they wait: sit down, and play chess (Brady, 27 Dec 2026: "Add a chess table to somewehre in the
     lobby"; 28 Dec: people can sit on the hall's chairs). Only for whoever is not in a round. Hall.start() once, from Game/Purse.start.

     The chairs. The hall's chairs, armchairs and benches are found by the solid block under each and each gets a Seat nobody sees.
     Nobody is sat down by walking into one: the screen asks (Client/Hall), and here it is checked. When a round picks its people,
     everybody is stood up, so that nobody is carried to a map with a chair welded on.

     The chess table (CinemaBuilders/ChessTable, the rules: Shared/Chess). Two seats, White and Black. One person alone plays the house,
     which moves for the empty chair. A second person sitting down starts a new game between the two. Whoever gets up leaves their side
     to the house; an empty table is set up again. What every screen reads, attributes of the model ChessTable:
       Board   64 letters and who is to move (Chess.text)      Last    "from,to" of the last move, or ""
       Moves   every allowed move of whoever is to move, two characters each (from + 32, to + 32)
       Check   true or false       Over   "", "mate", "stalemate" or "draw"       Game   counts up with every new game
       White, Black   the UserId of who sits there, 0 for the house

     Where new people land (Brady, 28 Dec: whoever joins in the middle of a round is who leaves; "use Roblox's own matchmaking settings").
     Roblox chooses the server, and can be told what to look at: this server says of itself, as two server attributes of
     MatchmakingService, whether a round can still be joined (Joinable: "yes" in the hall, during the countdown and at the results, else "no") and
     how many minutes its round has left at most (Minutes, 0 in the hall). Roblox only looks at them once somebody with the rights has
     made the two attributes and a signal for each in the Creator Hub (Configurations > Custom matchmaking; the steps are in
     method/builds/hall-games.md). Until then setting them fails, and that is not said in the log more than once.

     The notices (CinemaBuilders/HallSigns, the words: Shared/Files.Signs; Brady, 28 Dec: small physical signs, with a reward only where
     Roblox's rules allow). Whoever is in the group gets Files.GroupGift Evidence once ever (Game/Purse.gift): looked up here when they
     come, and again when their screen says they were asked to join. The player's attribute InGroup tells their screen to stop asking.
     Nobody can read a like, so that notice only asks. The third one shows Roblox's own membership and gives nothing.

     Remotes.Hall, from a screen: "Sit", seat    "Up"    "Move", from, to    "Joined"    "Plus"    "Knock", glass    "Type", typewriter
                   to a screen:   "Knock", where, is it the answer      "Type", where, the UserId of who types
                   to a screen:   "Up" (get up now: a round begins) ]]
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local MatchmakingService = game:GetService("MatchmakingService")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Chess = require(ReplicatedStorage.Shared.Chess)
local Config = require(ReplicatedStorage.Shared.Config)
local Files = require(ReplicatedStorage.Shared.Files)
local Actors = require(script.Parent.Actors)

local Hall = {}
local V3, CF = Vector3.new, CFrame.new
local REACH = 12 -- studs: from so far somebody can sit down
local EVERY = 0.15 -- seconds between two asks of one screen
local THINKS = { 0.9, 1.6 } -- seconds the house takes over a move
local AGAIN = 7 -- seconds after a game is over until the men are set up again
-- The hall's chairs are found by the solid block under each of them (CinemaBuilders/Forge lays one for every piece of the kit, turned as
-- the piece is, in the size its notes say: CinemaBuilders/ArchiveThings). So nothing here needs the kit to be in the place.
--   the size of that block, where the chair's foot is from the block's middle, and where somebody sits: the middle of the seat's top in
--   the chair's own space, and which way they look (degrees about Y, 0 = along the chair's -Z, as everything of the kit looks)
local CHAIRS = {
	{ V3(4.4, 2.2, 4), CF(0, -1.1, -0.1), { { V3(0, 2.2, 0), 0 } } }, -- Armchair
	{ V3(1.9, 2.3, 1.9), CF(0, -1.15, 0), { { V3(0, 2.3, 0), 0 } } }, -- TableChair
	{ V3(7, 2.2, 2.3), CF(0, -1.1, 0), { { V3(-2.2, 2.2, 0), 0 }, { V3(0, 2.2, 0), 0 }, { V3(2.2, 2.2, 0), 0 } } }, -- Bench
}
local CASE = V3(10.1, 2.2, 9.1) -- the foot of a glass case (TallCase, and the broken one)
local KEYS = V3(2.1, 1.1, 1.9) -- the typewriter on the desk
local function sized(p, size) -- is this the block of that size?
	return p.Name == "Solid" and p:IsA("BasePart") and (p.Size - size).Magnitude < 0.06
end
local remote = Instance.new("RemoteEvent")
remote.Name = "Hall"
local seats = {} -- [Seat] = "Chair", "White" or "Black"
local asked = {} -- [player] = when they asked last
local State
local chess -- { model, seats = { White, Black }, game, count, over }

local function between() -- a round is picking its people: nobody sits down now
	local phase = State:GetAttribute("Phase")
	return phase == "Pick" or phase == "Roll" or phase == "Cutscene"
end

local function up(seat) -- stands whoever sits there up
	local hum = seat.Occupant
	if not hum then
		return
	end
	local weld = seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
	hum.Sit = false
	local player = Players:GetPlayerFromCharacter(hum.Parent)
	if player then
		remote:FireClient(player, "Up")
	end
end

local function seat(cf, kind, into)
	local s = Instance.new("Seat")
	s.Name, s.Size, s.CFrame, s.Anchored = kind, V3(1.8, 0.3, 1.8), cf, true
	s.Transparency, s.CanCollide, s.CanTouch, s.CanQuery, s.CastShadow = 1, false, false, false, false
	s.Parent = into
	return s
end

local function known(s, kind) -- a seat the screens may ask for
	s.CanTouch = false -- nobody is sat down by walking into it
	seats[s] = kind
	s:SetAttribute("Kind", kind)
	CollectionService:AddTag(s, "HallSeat")
end

-- The hall's own chairs: a seat nobody sees on each.
local function chairs(lobby)
	local into = lobby:FindFirstChild("Seats") or Instance.new("Folder")
	into.Name = "Seats"
	local taken = {}
	for s in seats do
		table.insert(taken, s.Position)
	end
	for _, d in lobby:GetDescendants() do
		for _, chair in CHAIRS do
			if sized(d, chair[1]) then
				local cf = d.CFrame * chair[2]
				for _, spot in chair[3] do
					local at = cf * CF(spot[1] - V3(0, 0.15, 0)) * CFrame.Angles(0, math.rad(spot[2]), 0)
					local free = true
					for _, p in taken do
						if (p - at.Position).Magnitude < 1.5 then
							free = false
							break
						end
					end
					if free then
						table.insert(taken, at.Position)
						known(seat(at, "Chair", into), "Chair")
					end
				end
			end
		end
	end
	into.Parent = lobby
end

-- Chess
local function publish()
	local g, model = chess.game, chess.model
	local moves = {}
	if not chess.over then
		for _, m in Chess.moves(g) do
			table.insert(moves, string.char(m.from + 32, m.to + 32))
		end
	end
	model:SetAttribute("Moves", table.concat(moves))
	model:SetAttribute("Last", g.last and (g.last[1] .. "," .. g.last[2]) or "")
	model:SetAttribute("Check", Chess.check(g))
	model:SetAttribute("Over", chess.over or "")
	model:SetAttribute("Game", chess.count)
	model:SetAttribute("Board", Chess.text(g)) -- the last one: whoever waits for it finds the rest already there
end

local function sitter(side)
	local hum = chess.seats[side].Occupant
	return hum and Players:GetPlayerFromCharacter(hum.Parent)
end

local house
local function fresh() -- the men back on their squares
	chess.game, chess.over = Chess.new(), nil
	chess.count += 1
	publish()
	house()
end

local function made() -- after every move: is it over, and is it the house's turn?
	chess.over = Chess.over(chess.game)
	publish()
	if chess.over then
		local count = chess.count
		task.delay(AGAIN, function()
			if chess.count == count and (sitter("White") or sitter("Black")) then
				fresh()
			end
		end)
	else
		house()
	end
end

function house() -- moves for the empty chair, after a moment, if somebody sits across from it
	local g = chess.game
	local side = g.white and "White" or "Black"
	if chess.over or sitter(side) or not sitter(g.white and "Black" or "White") then
		return
	end
	local count, n = chess.count, g.made
	task.delay(THINKS[1] + math.random() * (THINKS[2] - THINKS[1]), function()
		if chess.count ~= count or chess.game.made ~= n or chess.over or sitter(side) then
			return -- a new game, a move in between, or somebody has sat down there
		end
		local move = Chess.pick(chess.game)
		if move then
			Chess.move(chess.game, move)
			made()
		end
	end)
end

local function sat(side) -- somebody sat down at the table, or got up
	local white, black = sitter("White"), sitter("Black")
	chess.model:SetAttribute("White", white and white.UserId or 0)
	chess.model:SetAttribute("Black", black and black.UserId or 0)
	if sitter(side) or not (white or black) then
		fresh() -- somebody sat down: a new game, against whoever sits across or against the house. Nobody left: set up for the next
	else
		house() -- somebody got up: the house plays on for them
	end
end

-- What Roblox's matchmaking is told about this server
local told, warned = {}, false
local function tell(name, value)
	if told[name] == value then
		return
	end
	told[name] = value
	local ok, done, why = pcall(MatchmakingService.SetServerAttribute, MatchmakingService, name, value)
	if not (ok and done) and not warned then
		warned = true
		print("Hall: matchmaking attribute " .. name .. " not set (" .. tostring(ok and why or done) .. "). It has to be made in the Creator Hub first")
	end
end
local function matchmaking()
	if RunService:IsStudio() then
		pcall(MatchmakingService.InitializeServerAttributesForStudio, MatchmakingService, { Joinable = "yes", Minutes = 0 })
	end
	while true do
		local phase = State:GetAttribute("Phase")
		local hall = phase == "Waiting" or phase == "Countdown" or phase == "Results"
		local left = (State:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow()
		tell("Joinable", hall and "yes" or "no") -- at the results too: the hall is twelve seconds away
		tell("Minutes", hall and 0 or phase == "Hunt" and math.clamp(math.ceil(left / 60), 0, 30) or 30) -- before the hunt: the whole round is still to come
		task.wait(5)
	end
end

local asks = {}
function asks.Sit(player, s)
	if typeof(s) ~= "Instance" or not seats[s] or between() or Actors.byPlayer(player) then
		return
	end
	local char = player.Character
	local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or hum.Health <= 0 or hum.SeatPart or s.Occupant then
		return
	end
	if (root.Position - s.Position).Magnitude <= REACH then
		s:Sit(hum)
	end
end
function asks.Up(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart and seats[hum.SeatPart] then
		up(hum.SeatPart)
	end
end
function asks.Move(player, from, to)
	if not chess or chess.over or type(from) ~= "number" or type(to) ~= "number" then
		return
	end
	local g = chess.game
	if sitter(g.white and "White" or "Black") ~= player then
		return
	end
	local move = Chess.find(g, from, to) -- nil for anything that is not a square or not allowed
	if move then
		Chess.move(g, move)
		made()
	end
end

-- The glass cases: knock on one, and everybody near hears it. Knock three times, and after a moment something knocks back from inside.
-- (A small thing to find for whoever waits; Brady, 28 Dec: "small Easter eggs". Nothing is won by it.)
local glass = {} -- [part] = when it last answered
local knocked = {} -- [player] = { part, how often, when last }
local function cases(lobby)
	local into = lobby:FindFirstChild("Seats") or Instance.new("Folder")
	into.Name = "Seats"
	local broken = {} -- the one somebody broke out of has no glass to knock on
	for _, d in lobby:GetDescendants() do
		if d.Name == "BrokenCase" and d:IsA("BasePart") then
			table.insert(broken, d.Position)
		end
	end
	for _, d in lobby:GetDescendants() do
		if sized(d, KEYS) then -- and the typewriter: whoever types is heard by everybody near, and reads what comes out (Client/Hall)
			local p = Instance.new("Part")
			p.Name, p.Size, p.Anchored, p.Transparency = "Keys", Vector3.one, true, 1
			p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
			p.CFrame = d.CFrame
			p.Parent = into
			glass[p] = 0
			CollectionService:AddTag(p, "HallType")
		end
		if sized(d, CASE) then
			local whole = true
			for _, at in broken do
				if ((at - d.Position) * V3(1, 0, 1)).Magnitude < 7 then
					whole = false
					break
				end
			end
			if whole then
				local p = Instance.new("Part")
				p.Name, p.Size, p.Anchored, p.Transparency = "Glass", Vector3.one, true, 1
				p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
				p.CFrame = d.CFrame * CF(0, 3.4, -4.4) -- on its front pane, about where a hand knocks
				p.Parent = into
				glass[p] = 0
				CollectionService:AddTag(p, "HallKnock")
			end
		end
	end
	into.Parent = lobby
end
function asks.Knock(player, part)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if typeof(part) ~= "Instance" or not glass[part] or not part:HasTag("HallKnock") or not root or Actors.byPlayer(player) or (root.Position - part.Position).Magnitude > REACH then
		return
	end
	local now = os.clock()
	local k = knocked[player]
	if k and now - k[3] < 0.3 then
		return
	end
	if not k or k[1] ~= part or now - k[3] > 4 then
		k = { part, 0, now }
		knocked[player] = k
	end
	k[2], k[3] = k[2] + 1, now
	remote:FireAllClients("Knock", part.Position, false)
	if k[2] >= 3 then
		knocked[player] = nil
		if now - glass[part] > 25 then -- not every time: then it would be a button
			glass[part] = now
			task.delay(1.4 + math.random() * 1.2, function()
				remote:FireAllClients("Knock", part.Position, true)
			end)
		end
	end
end

function asks.Type(player, part) -- the typewriter: one line at a time
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local now = os.clock()
	if typeof(part) ~= "Instance" or not glass[part] or not part:HasTag("HallType") or not root or Actors.byPlayer(player) then
		return
	end
	if (root.Position - part.Position).Magnitude > REACH or now - glass[part] < 6 then
		return
	end
	glass[part] = now
	remote:FireAllClients("Type", part.Position, player.UserId)
end

-- The notices. Being in the group is the one thing a game can check, so it is the one thing that pays (Files.GroupGift, once ever).
-- A screen can only say "look again": what counts is what Roblox answers here.
local gift -- Game/Purse.gift
local looking = {} -- [player] = true while their group is being looked up
local plusAt = {} -- [player] = when they were last shown Roblox's membership
local function member(player, tries) -- looks whether they are in the group; a no right after joining may be an old answer, so it looks again
	if looking[player] or player:GetAttribute("InGroup") then
		return
	end
	looking[player] = true
	task.spawn(function()
		for try = 1, tries do
			local ok, inside = pcall(player.IsInGroupAsync, player, Files.Group)
			if not player.Parent then
				break
			end
			if ok and inside then
				player:SetAttribute("InGroup", true) -- their screen stops asking
				if gift then
					for _ = 1, 20 do -- their record may still be on its way
						if gift(player, "Group", Files.GroupGift) or not player.Parent then
							break
						end
						task.wait(3)
					end
				end
				break
			end
			if try < tries then
				task.wait(try == 1 and 15 or 45)
			end
		end
		looking[player] = nil
	end)
end
function asks.Joined(player) -- their screen showed Roblox's own question whether to join
	member(player, 3)
end
function asks.Plus(player) -- Roblox's own page about its membership. Nothing is given here for it
	if plusAt[player] and os.clock() - plusAt[player] < 20 then
		return
	end
	plusAt[player] = os.clock()
	task.spawn(function()
		local ok, policy = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		if not ok or type(policy) ~= "table" or policy.IsEligibleToPurchaseSubscription == false then
			return -- unknown, or not allowed where they live: nothing is offered
		end
		local has = false
		pcall(function()
			has = player.HasRobloxSubscription
		end)
		if not has and player.Parent then
			pcall(MarketplaceService.PromptRobloxSubscriptionPurchase, MarketplaceService, player)
		end
	end)
end

function Hall.start(give)
	gift = give
	State = ReplicatedStorage:WaitForChild("State")
	local function came(player) -- whoever is in the group already is told so, and gets what the notice promises
		task.delay(6, member, player, 1)
	end
	Players.PlayerAdded:Connect(came)
	for _, player in Players:GetPlayers() do
		came(player)
	end
	remote.Parent = ReplicatedStorage.Remotes
	remote.OnServerEvent:Connect(function(player, what, a, b)
		local now = os.clock()
		if type(what) ~= "string" or not asks[what] or now - (asked[player] or 0) < EVERY then
			return
		end
		asked[player] = now
		asks[what](player, a, b)
	end)
	Players.PlayerRemoving:Connect(function(player)
		asked[player], looking[player], plusAt[player], knocked[player] = nil, nil, nil, nil
	end)
	State:GetAttributeChangedSignal("Phase"):Connect(function()
		if State:GetAttribute("Phase") == "Pick" then
			for s in seats do
				up(s)
			end
		end
	end)
	task.spawn(matchmaking)
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby")
		local model = lobby:FindFirstChild("ChessTable", true)
		local white, black = model and model:FindFirstChild("White"), model and model:FindFirstChild("Black")
		if model and white and black and model:FindFirstChild("Board") then
			chess = { model = model, seats = { White = white, Black = black }, game = Chess.new(), count = 0 }
			known(white, "White")
			known(black, "Black")
			local men = ServerStorage:FindFirstChild("ForgeKit") and ServerStorage.ForgeKit:FindFirstChild("ArchiveGames")
			if men and not ReplicatedStorage:FindFirstChild("ChessMen") then -- every screen sets them up itself (Client/Hall)
				local copy = Instance.new("Folder")
				copy.Name = "ChessMen"
				for _, m in men:GetChildren() do
					if m.Name ~= "ChessTable" and m.Name ~= "Placard" then
						m:Clone().Parent = copy
					end
				end
				copy.Parent = ReplicatedStorage
			end
			publish()
			for side, s in chess.seats do
				s:GetPropertyChangedSignal("Occupant"):Connect(function()
					sat(side)
				end)
			end
		end
		chairs(lobby)
		-- The sheets on the end wall: stamped OPEN for whoever is in the draw, SEALED for the rest, as the case files menu shows them
		-- (Client/Purse). Both stamps lie on every sheet (CinemaBuilders/Archive, HallSheets); which one shows is set here, so the wall
		-- follows Config without anybody running a builder.
		local opened = {}
		for _, id in Config.pool() do
			opened[id] = true
		end
		for id in Config.Cryptids do
			local hall = lobby:FindFirstChild("Hall")
			local sheet = hall and hall:FindFirstChild("Case" .. id)
			local gui = sheet and sheet:FindFirstChildWhichIsA("SurfaceGui", true)
			local open, sealed = gui and gui:FindFirstChild("Open"), gui and gui:FindFirstChild("Sealed")
			if open and sealed then
				open.Visible, sealed.Visible = opened[id] == true, not opened[id]
			end
		end
		cases(lobby)
	end)
end

return Hall
