--[[ What people can do in the hall while they wait: sit down, and play chess or four in a row (Brady, 27 Dec 2026: "Add a chess table
     to somewehre in the lobby"; 28 Dec: people can sit on the hall's chairs; 28 Dec, 14:04: "Add chess boards in the lobby and connect 4
     that ppl can actually play with their friends and if no one sits on the other side u can play with a bot for ppl who r waiting").
     Only for whoever is not in a round. Hall.start() once, from Game/Purse.start.

     The chairs. The hall's chairs, armchairs and benches are found by the solid block under each and each gets a Seat nobody sees.
     Nobody is sat down by walking into one: the screen asks (Client/Hall), and here it is checked. When a round picks its people,
     everybody is stood up, so that nobody is carried to a map with a chair welded on.

     The tables with a game on them (CinemaBuilders/HallGames stands them; the rules: Shared/Chess, Shared/Four). As many as stand in
     the lobby: every model there with a part Board and two seats White and Black is one, and its attribute Play says which game
     ("Chess" or "Four"; a model named ChessTable without it is chess). Each gets the tag HallGame. Two seats: white moves first.
     One person alone plays the house, which moves for the empty chair. A second person sitting down starts a new game between the
     two. Whoever gets up leaves their side to the house; an empty table is set up again. Which table a move is for is never asked
     of the screen: it is the one whose seat that player sits on. What every screen reads, attributes of the table's model:
       Board   chess: 64 letters and who is to move (Chess.text). Four in a row: 42 letters and who is to move (Four.text)
       Last    chess: "from,to" of the last move. Four in a row: the cell of the last disc. Or ""
       Moves   chess only: every allowed move of whoever is to move, two characters each (from + 32, to + 32)
       Check   chess only: true or false       Line   four in a row only: the four cells that won, "3,10,17,24", or ""
       Over    "", or "mate", "stalemate", "draw", "four"       Game   counts up with every new game
       White, Black   the UserId of who sits there, 0 for the house

     Where new people land (Brady, 28 Dec: whoever joins in the middle of a round is who leaves; "use Roblox's own matchmaking settings").
     Roblox chooses the server, and can be told what to look at: this server says of itself, as two server attributes of
     MatchmakingService, whether a round can still be joined (Joinable: "yes" in the hall, during the countdown and at the results, else "no") and
     how many minutes its round has left at most (Minutes, 0 in the hall). Roblox only looks at them once somebody with the rights has
     made the two attributes and a signal for each in the Creator Hub (Configurations > Custom matchmaking; the steps are in
     method/builds/hall-games.md). Until then setting them fails, and that is not said in the log more than once.

     The notices (CinemaBuilders/HallSigns, the words: Shared/Files.Signs; Brady, 28 Dec: small physical signs, with a reward only where
     Roblox's rules allow). Joining the group gives Evidence and a boost of the odds, once ever: Game/Odds looks it up and gives both.
     Nobody can read a like, so that notice only asks. The third one shows Roblox's own membership and gives nothing.

     Remotes.Hall, from a screen: "Sit", seat    "Table" (the sign's button: a free chair at a game)    "Up"    "Move", from, to (chess) or "Move", column (four in a row)    "Plus"    "Knock", glass    "Type", typewriter    "Walk", true or false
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
local Four = require(ReplicatedStorage.Shared.Four)
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)

local Hall = {}
local V3, CF = Vector3.new, CFrame.new
local REACH = 12 -- studs: from so far somebody can sit down
local EVERY = 0.15 -- seconds between two asks of one screen
local RULES = { Chess = Chess, Four = Four }
local THINKS = { Chess = { 0.9, 1.6 }, Four = { 0.8, 1.5 } } -- seconds the house takes over a move
local AGAIN = 7 -- seconds after a game is over until the men are set up again
local NOT_MEN = { ChessTable = true, Placard = true, FourTable = true } -- what of the kit ArchiveGames no screen has to set up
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
local bySeat = {} -- [Seat] = the table it stands at: { kind, rules, model, seats = { White, Black }, game, count, over }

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

-- The games
local function publish(t)
	local g, model = t.game, t.model
	if t.kind == "Chess" then
		local moves = {}
		if not t.over then
			for _, m in Chess.moves(g) do
				table.insert(moves, string.char(m.from + 32, m.to + 32))
			end
		end
		model:SetAttribute("Moves", table.concat(moves))
		model:SetAttribute("Last", g.last and (g.last[1] .. "," .. g.last[2]) or "")
		model:SetAttribute("Check", Chess.check(g))
	else
		model:SetAttribute("Last", g.last and tostring(g.last) or "")
		model:SetAttribute("Line", g.line and table.concat(g.line, ",") or "")
	end
	model:SetAttribute("Over", t.over or "")
	model:SetAttribute("Game", t.count)
	model:SetAttribute("Board", t.rules.text(g)) -- the last one: whoever waits for it finds the rest already there
end

local function sitter(t, side)
	local hum = t.seats[side].Occupant
	return hum and Players:GetPlayerFromCharacter(hum.Parent)
end

local house
local function fresh(t) -- the men back on their squares, the rack empty
	t.game, t.over = t.rules.new(), nil
	t.count += 1
	publish(t)
	house(t)
end

local function made(t) -- after every move: is it over, and is it the house's turn?
	t.over = t.rules.over(t.game)
	publish(t)
	if t.over then
		local count = t.count
		task.delay(AGAIN, function()
			if t.count == count and (sitter(t, "White") or sitter(t, "Black")) then
				fresh(t)
			end
		end)
	else
		house(t)
	end
end

function house(t) -- moves for the empty chair, after a moment, if somebody sits across from it
	local g = t.game
	local side = g.white and "White" or "Black"
	if t.over or sitter(t, side) or not sitter(t, g.white and "Black" or "White") then
		return
	end
	local count, n = t.count, g.made
	local thinks = THINKS[t.kind]
	task.delay(thinks[1] + math.random() * (thinks[2] - thinks[1]), function()
		if t.count ~= count or t.game.made ~= n or t.over or sitter(t, side) then
			return -- a new game, a move in between, or somebody has sat down there
		end
		local move = t.rules.pick(t.game)
		if move then
			t.rules.move(t.game, move)
			made(t)
		end
	end)
end

local function sat(t, side) -- somebody sat down at the table, or got up
	local white, black = sitter(t, "White"), sitter(t, "Black")
	t.model:SetAttribute("White", white and white.UserId or 0)
	t.model:SetAttribute("Black", black and black.UserId or 0)
	if sitter(t, side) or not (white or black) then
		fresh(t) -- somebody sat down: a new game, against whoever sits across or against the house. Nobody left: set up for the next
	else
		house(t) -- somebody got up: the house plays on for them
	end
end

-- Every table in the lobby with a game on it
local function games(lobby)
	for _, model in lobby:GetDescendants() do
		local white, black = model:FindFirstChild("White"), model:FindFirstChild("Black")
		local kind = model:IsA("Model") and (model:GetAttribute("Play") or model.Name == "ChessTable" and "Chess")
		if kind and RULES[kind] and white and black and white:IsA("Seat") and black:IsA("Seat") and model:FindFirstChild("Board") and not bySeat[white] then
			local t = { kind = kind, rules = RULES[kind], model = model, seats = { White = white, Black = black }, game = RULES[kind].new(), count = 0 }
			for side, s in t.seats do
				bySeat[s] = t
				known(s, side)
				s:SetAttribute("Play", kind)
				s:GetPropertyChangedSignal("Occupant"):Connect(function()
					sat(t, side)
				end)
			end
			model:SetAttribute("Play", kind)
			model:SetAttribute("White", 0)
			model:SetAttribute("Black", 0)
			publish(t)
			CollectionService:AddTag(model, "HallGame") -- the last one: every screen finds a table that already says everything
		end
	end
	local kits = ServerStorage:FindFirstChild("ForgeKit")
	if kits and not ReplicatedStorage:FindFirstChild("ChessMen") then -- every screen sets the men and the discs up itself (Client/Hall)
		local copy = Instance.new("Folder")
		copy.Name = "ChessMen"
		for _, name in { "ArchiveGames", "ArchiveFour" } do -- the chess men, and the rack's discs
			local kit = kits:FindFirstChild(name)
			for _, m in kit and kit:GetChildren() or {} do
				if not NOT_MEN[m.Name] and not copy:FindFirstChild(m.Name) then
					m:Clone().Parent = copy
				end
			end
		end
		copy.Parent = ReplicatedStorage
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
-- The button on the games' sign (CinemaBuilders/HallSigns; Brady, 29 Dec 2026: "Let ppl click on the play chess button and it teleports them
-- to the chess tanle"). From anywhere in the hall: to a free chair at a table with a game, and seated at once, so that the board is in front
-- of them the moment they arrive. A table nobody sits at before a chair across from somebody (sitting down there starts their game anew),
-- chess before four in a row, white before black.
function asks.Table(player)
	if between() or Actors.byPlayer(player) then
		return
	end
	local char = player.Character
	local hum, root = char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) or hum.Health <= 0 or hum.SeatPart then
		return
	end
	local best, least
	for s, side in seats do
		local t = bySeat[s]
		if t and not s.Occupant then
			local across = t.seats[side == "White" and "Black" or "White"]
			local n = (across.Occupant and 4 or 0) + (t.kind == "Chess" and 0 or 2) + (side == "White" and 0 or 1)
			if not least or n < least or n == least and (s.Position - root.Position).Magnitude < (best.Position - root.Position).Magnitude then
				best, least = s, n
			end
		end
	end
	if best then
		char:PivotTo(best.CFrame * CFrame.new(0, 3, 0)) -- over the chair first: a seat far away pulls the body through the hall
		best:Sit(hum)
	end
end
function asks.Up(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.SeatPart and seats[hum.SeatPart] then
		up(hum.SeatPart)
	end
end
function asks.Move(player, from, to) -- chess: two squares. Four in a row: a column, and nothing
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local t = hum and hum.SeatPart and bySeat[hum.SeatPart] -- the table they sit at, and no other
	if not t or t.over or type(from) ~= "number" or (to ~= nil and type(to) ~= "number") then
		return
	end
	local g = t.game
	if sitter(t, g.white and "White" or "Black") ~= player then
		return
	end
	local move = t.rules.find(g, from, to) -- nil for anything that is not a square, not a column or not allowed
	if move then
		t.rules.move(g, move)
		made(t)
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

function asks.Walk(player, hall) -- came while a round runs: do they walk the hall (true) or watch it? Game/Round loads the world accordingly
	if not Actors.byPlayer(player) then
		player:SetAttribute("InHall", hall == true or nil)
	end
end

-- The notices. The group's own is Game/Odds' business: its Evidence and its boost come together, once ever.
local plusAt = {} -- [player] = when they were last shown Roblox's membership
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

function Hall.start()
	State = ReplicatedStorage:WaitForChild("State")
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
		asked[player], plusAt[player], knocked[player] = nil, nil, nil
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
		games(lobby)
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
