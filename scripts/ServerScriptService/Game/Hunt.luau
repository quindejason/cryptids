--[[ Hunt while you wait (Brady, 30 Dec 2026; plan/BOT-HUNT.md): whoever isn't in the round hunts a bot, or is hunted by one, on a small piece of a map of their own. A sandbox: it goes on
     until they leave or the next round is about to be drawn. Caught somebody: the next one is out there. Got caught: straight back in.
       Hunt.start(round)               Game/Round, once: round = { free, out, home, place }
       Hunt.of(player)                 their hunt, or nil      Hunt.actor(player)   their body in it
       Hunt.asked(player, name, ..)    what they press (remote Action)
       Hunt.clear(now)                 the next draw comes: everybody back to the hall. now: wait until they are
       Hunt.soon()                     a real round is about to start: they are told, so many seconds before (Config.HuntWait.Tell)
       Hunt.left(player)
     Remote Hunt: from the screen "Begin" (side, monster), "Leave". To the screen "No" (why), "Got" ({ what, n, pay }), "Over" (why).
     On the player: Hunting = the name of their hunt while they are in one (Client/Worlds, Game/World). ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local studio = RunService:IsStudio()
local Config = require(ReplicatedStorage.Shared.Config)
local Looks = require(ReplicatedStorage.Shared.Looks)
local Arena = require(script.Parent.Arena)
local School = require(script.Parent.School)
local Game = script.Parent
local H = Config.HuntWait

local Hunt = {}
local round
local worlds = {} -- copies of the modules, used again and again: what they listen to can't be taken back
local of = {} -- player -> hunt
local done = {} -- player -> { Cryptid = catches, Survivor = escapes, paid = Evidence this visit }
local rng = Random.new()
local SILENT = { "Purse", "Tally", "Odds", "Dev", "Idle", "Save", "Shop", "Hall", "Choice", "Skip", "Stages", "Vote", "Stall", "Teach", "Pay", "Chance", "Boards", "Everywhere", "Flood" }
local OUT = { Round = true, Hunt = true, Arena = true, School = true }

-- The work on each map a survivor can do by themselves: parts called so, and how it is offered
local WORK = {
	ElSilbon = { "Chime", "Chime", "Ring the chime", "Bone and cane" },
	Krampus = { "Shrine", "Shrine", "Light the candles", "Saint Nicholas" },
	Wendigo = { "SignalFire", "SignalFire", "Light the signal", "Signal fire" },
}

local function world()
	for _, w in worlds do
		if not w.busy then
			return w
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "Hunt" .. #worlds + 1
	folder:SetAttribute("World", folder.Name)
	for _, m in Game:GetChildren() do
		if not OUT[m.Name] and not m:IsA("BaseScript") then
			local c = (table.find(SILENT, m.Name) and Game.Quiet or m):Clone()
			c.Name, c.Parent = m.Name, folder
		end
	end
	folder.Parent = game:GetService("ServerScriptService")
	local w = { name = folder.Name, folder = folder }
	for _, name in { "World", "Actors", "Combat", "Kit", "Breath", "Bots", "Actions", "Avatars", "Second" } do
		w[name] = require(folder[name])
	end
	w.Bots.vaulted = w.Actions.Vault
	w.Legs = require(folder.Minds.Legs)
	w.Prey, w.Stalker, w.Lure = require(folder.Minds.Prey), require(folder.Minds.Stalker), require(folder.Minds.Lure)
	table.insert(worlds, w)
	return w
end

function Hunt.of(player)
	return of[player]
end
function Hunt.actor(player)
	local h = of[player]
	return h and h.me
end

local function tell(player, ...)
	if player.Parent then
		Hunt.remote:FireClient(player, ...)
	end
end

-- A place on dry flat ground, a certain way from somewhere
local function spot(h, from, least, most)
	local at = h.arena.at
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, h.w.Actors.chars()
	local best, score
	for _ = 1, 60 do
		local p = at + CFrame.Angles(0, rng:NextNumber(0, 6.28), 0).LookVector * rng:NextNumber(4, h.arena.r - 10)
		local hit = workspace:Raycast(p + Vector3.new(0, 90, 0), Vector3.new(0, -160, 0), params)
		if hit and hit.Instance == workspace.Terrain and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.88 then
			local over = OverlapParams.new()
			over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace.Terrain, table.unpack(h.w.Actors.chars()) }
			if #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 5, 0)), Vector3.new(6, 8, 6), over) == 0 then
				local d = from and ((hit.Position - from) * Vector3.new(1, 0, 1)).Magnitude or least
				local s = -math.max(0, least - d) - math.max(0, d - most) + rng:NextNumber(0, 4)
				if not score or s > score then
					best, score = hit.Position, s
				end
			end
		end
	end
	return CFrame.lookAt(best or at, Vector3.new(at.X, (best or at).Y, at.Z) + Vector3.new(0.1, 0, 0))
end

local function addSurvivor(h, char, player, cf)
	local a = h.w.Actors.add(char, "Survivor", player, player and player.DisplayName or char.Name)
	char:SetAttribute("World", h.w.name)
	h.w.Avatars.night(char)
	require(Game.Purse).dress(a, h.id) -- the light they chose. The hunt's own Purse is SILENT, so it is the real one
	round.place(a, cf)
	return a
end

local function addMonster(h, player, cf)
	local look = player and require(Game.Purse).look(player, h.id) or nil
	local body = Looks.body(h.id, look):Clone()
	body:SetAttribute("Look", look)
	body:SetAttribute("World", h.w.name)
	body.Name = player and player.Name or "Cryptid"
	body.PrimaryPart.Anchored = true
	body.Parent = workspace
	local a = h.w.Actors.add(body, "Cryptid", player, player and player.DisplayName or "Bot")
	a.scale = body:GetScale()
	require(Game.Purse).dress(a, h.id) -- the colours of their look (Looks.body only has those with a body of their own), and what happens at a catch
	round.place(a, cf)
	return a
end

local function wear(player, body)
	local old = player.Character
	player.Character = body
	if old and old ~= body then
		old:Destroy()
	end
end

local function pay(h, what)
	if h.first then -- a tutorial can be played again as often as one likes (the Help menu)
		return
	end
	local d = done[h.player]
	d[h.side] += 1
	local give = math.min(H.Pay, H.Most - d.paid)
	if give > 0 then
		d.paid += give
		require(Game.Purse).extra(h.player, give)
	end
	tell(h.player, "Got", { what = what, n = d[h.side], pay = give > 0 and give or nil })
	if d[h.side] == 1 then
		require(Game.Tally).hunt(h.player, 3)
	end
end

local function skill(h) -- rises gently, and never far
	return math.min(H.Skill[2], H.Skill[1] + H.Skill[3] * done[h.player][h.side])
end

-- The first hunt teaches, one thing at a time, by doing it (Brady, 30 Dec 2026, 11:58 ET: "should be kind of like the tutorial"). Each line stays until it was done, or for LONG seconds: nobody hangs
-- on one. The survivor's tutorial: Game/School. The words: Client/HuntUi, by the name in State "Lesson"
local LONG = 40
local CLOSE = 32 -- studs: from there on she has heard him and runs, whatever the card said until now
-- The lesson follows the player, never a clock (Brady, 30 Dec 2026, 17:16 ET: "have the tutorial lace itself with the player rather than forcing the player into a specific pace"): each one is over the
-- moment it was done, broken off, or left behind by what they do. That holds for the survivor's tutorial too
local function hit(h)
	return h.caughtOne or h.bot and h.bot.char:GetAttribute("Hurt") == true
end
local LESSONS = {
	-- Brady, 30 Dec 2026, 12:52 ET: "on ur screen when u spawn as el silbon each ability should be explained". First the three things he can do, each until it was tried and its effect was seen.
	-- 14:12 ET, after he had played it: "i used my counting, and then i went and attacked the bot before even using chilling whistle". So each power comes when it is its turn (LOCKED below):
	-- he counts, and she creeps a little so that there is somebody to be marked; he walks up to her; she runs, always just ahead of him (Minds/Lure), and only the whistle slows her down; then
	-- the first hit, and from there on it is the hunt itself, without a clock
	Cryptid = {
		{ "Ability", function(h)
			local counts = h.me.char:GetAttribute("Counting")
			h.counted = h.counted or counts
			return h.close or h.counted and not counts -- to its end, or broken off
		end },
		{ "Find", function(h)
			return h.close
		end, "Stays" },
		{ "Second", function(h)
			return h.cold or hit(h)
		end, "Stays" },
		{ "Strike", hit, "Stays" },
		{ "Again", function(h)
			return h.caughtOne
		end, "Stays" },
	},
}
local LOCKED = { Ability = "Second Attack", Find = "Second Attack" } -- what he can't do yet, by lesson. Client/Hud doesn't show it either (attribute Locked)
local function lock(h, lesson)
	local me, now = h.me, os.clock()
	local what = LOCKED[lesson or ""] or ""
	local was = me.char:GetAttribute("Locked") or ""
	for name, at in { Attack = "attackAt", Second = "secondAt" } do
		if string.find(what, name) then
			me[at] = now + 3600
			me.char:SetAttribute(name .. "ReadyAt", workspace:GetServerTimeNow() + 3600)
		elseif string.find(was, name) then -- its turn: ready at once
			me[at] = 0
			me.char:SetAttribute(name .. "ReadyAt", 0)
		end
	end
	if was ~= what then
		me.char:SetAttribute("Locked", what ~= "" and what or nil)
	end
end
-- The whistle in its lesson: it is ready again as soon as one went past her, after a while it is no longer waited for, and the cold stays on her until she was hit
local function whistle(h, lesson)
	local me, b, now = h.me, h.bot, os.clock()
	if not b or not b.alive then
		return
	end
	me.easy = (lesson == "Second" or lesson == "Strike") and b or nil
	me.near = (lesson == "Strike" or lesson == "Again") and b or nil -- Game/Combat, finish: a blow that nearly reaches her counts
	if lesson == "Second" then
		if (me.secondAt or 0) > now + 1 then
			h.blew = h.blew or now
			if b.slowUntil > now then
				h.cold = true
			elseif now - h.blew > 3 then
				h.blew, me.secondAt = nil, 0
				me.char:SetAttribute("SecondReadyAt", 0)
			end
		end
		h.cold = h.cold or h.stepFor > 60 -- whoever can't find the key isn't held up for ever
	elseif lesson == "Strike" and not b.char:GetAttribute("Hurt") then
		b.slowUntil = math.max(b.slowUntil, now + 0.5)
		local clock = workspace:GetServerTimeNow()
		if (b.char:GetAttribute("ChilledUntil") or 0) < clock + 0.5 then
			b.char:SetAttribute("ChilledUntil", clock + 1.5)
			b.char:SetAttribute("SlowedUntil", clock + 1.5)
		end
	end
end
local bot
local function teach(h, dt)
	if h.school then
		School.step(h, dt)
		return
	end
	local list = h.first and LESSONS[h.side]
	if not list then
		return
	end
	h.step = h.step or 1
	local l = list[h.step]
	h.stepFor = (h.stepFor or 0) + dt
	h.close = h.close or h.bot ~= nil and h.bot.alive and (h.bot.root.Position - h.me.root.Position).Magnitude < CLOSE
	if h.wake and h.bot then
		if h.step > 2 or h.bot.char:GetAttribute("Hurt") then -- now she runs
			h.wake()
		elseif h.counted and not h.crept then
			h.crept = true
			h.creep()
		end
	end
	while l and (l[2](h) or h.stepFor > LONG and l[3] ~= "Stays") do
		if l[1] == "Ability" and h.me.char:GetAttribute("Counting") then -- she is already running: he is on his feet for it
			h.w.Combat.cancel(h.me)
		end
		h.step, h.stepFor = h.step + 1, 0
		l = list[h.step]
		if (h.side == "Cryptid" and h.step == 4 or not l) and not h.taught then -- his powers were shown: that is not needed twice, even if a round takes him out now
			h.taught = true
			require(Game.Teach).learnt(h.player, "Hunt")
		end
	end
	h.w.World.State:SetAttribute("Lesson", l and l[1] or "")
	if h.side == "Cryptid" then
		lock(h, l and l[1])
		whistle(h, l and l[1])
	end
end

local function corn(h) -- the opening scene (Client/Opening): a place between the stalks, not too near to where he stands
	local rows, params = {}, OverlapParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, { workspace.Terrain, table.unpack(h.w.Actors.chars()) }, true
	for _, d in h.arena.map:GetDescendants() do
		if d.Name == "MaizeRow" and d:IsA("PVInstance") and not d:GetAttribute("Edge") then
			table.insert(rows, d:GetPivot().Position)
		end
	end
	local best, score
	for _ = 1, #rows > 0 and 60 or 0 do
		local at = rows[rng:NextInteger(1, #rows)] + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
		local far = ((at - h.me.root.Position) * Vector3.new(1, 0, 1)).Magnitude
		local hit = ((at - h.arena.at) * Vector3.new(1, 0, 1)).Magnitude < h.arena.r - 12 and h.w.Combat.cast(at + Vector3.new(0, 9, 0), Vector3.new(0, -20, 0))
		if hit and hit.Normal.Y > 0.85 and #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 3.4, 0)), Vector3.new(3, 5, 3), params) == 0 then
			local s = -math.abs(far - 55)
			for _, r in rows do -- stalks all round
				s += ((r - at) * Vector3.new(1, 0, 1)).Magnitude < 7 and 4 or 0
			end
			s = math.min(s, 14 - math.abs(far - 55))
			if not score or s > score then
				best, score = hit.Position, s
			end
		end
	end
	return best and CFrame.lookAt(best, Vector3.new(h.me.root.Position.X, best.Y, h.me.root.Position.Z)) * CFrame.Angles(0, math.pi * 0.8, 0) or nil -- its back to where he will be
end

function bot(h, at) -- another one, somewhere else. at: it sits there, and nothing begins before h.wake()
	local w, gone = h.w, nil
	local o = { mood = at and "sneak" or nil, skill = h.first and 0 or skill(h), hides = not h.first, at = h.arena.at, r = h.arena.r, inside = function(p)
		return ((p - h.arena.at) * Vector3.new(1, 0, 1)).Magnitude < h.arena.r - 6
	end, gone = function()
		return h.over or gone ~= h.bot
	end }
	if h.side == "Cryptid" then
		local names = { "Ruth", "Walter", "Elena", "Tomas", "June", "Harold", "Ines", "Clyde" }
		table.remove(names, table.find(names, h.name) or 0) -- not the one who was just caught
		h.name = names[rng:NextInteger(1, #names)]
		local char = w.Bots.person(at and "Pearl" or h.name, at and 2) -- the scene was looked at with this one
		h.name = char.Name
		char.Parent = workspace
		w.Avatars.fit(char)
		w.Bots.hair(char)
		h.bot = addSurvivor(h, char, nil, at or spot(h, h.me.root.Position, 55, 90))
	else
		h.bot = addMonster(h, nil, spot(h, h.me.root.Position, 75, 120))
	end
	gone = h.bot
	h.bot.frozen, h.bot.root.Anchored = false, false
	if h.side == "Cryptid" then
		h.bot.flares = not h.first and rng:NextNumber() < 0.5 and 1 or 0 -- nobody learns with a flare in their eyes
		h.bot.char:SetAttribute("Flares", h.bot.flares)
		if at then
			h.bot.char:SetAttribute("Minded", true) -- its head is turned by the scene
			pcall(h.bot.root.SetNetworkOwner, h.bot.root, nil)
			h.bot.char:SetAttribute("Working", "Curled") -- on the ground, arms round the knees (Cinema/Acts/Lost, drawn in Blender)
			h.bot.char:SetAttribute("Seated", true)
			local b = h.bot
			local function up()
				if b.char:GetAttribute("Seated") then
					b.char:SetAttribute("Seated", nil)
					b.char:SetAttribute("Working", nil)
					w.Actors.crouch(b, true)
				end
			end
			h.creep = function() -- a few steps on her knees, away from him
				up()
				local from = b.root.Position
				local away = ((from - h.me.root.Position) * Vector3.new(1, 0, 1)).Unit
				task.spawn(function()
					for _ = 1, 40 do
						if not h.wake or h.over or not b.alive then
							return
						end
						b.hum:MoveTo(from + away * 13)
						task.wait(0.15)
					end
					b.hum:MoveTo(b.root.Position)
				end)
			end
			h.wake = function()
				h.wake = nil
				up()
				task.spawn(function()
					w.Actors.crouch(b, false)
					w.Lure.run(b, h.me, { inside = o.inside, gone = o.gone, at = o.at, r = o.r, slowed = function()
						return h.cold == true
					end })
				end)
			end
		else
			task.spawn(w.Prey.run, h.bot, h.kit, h.me, o)
			for i = 1, studio and Game:GetAttribute("HuntPack") or 0 do -- tests: more of them at once, DevTools/WallBench counts where they get caught
				local more = w.Bots.person("Pack" .. i)
				more.Parent = workspace
				local b = addSurvivor(h, more, nil, spot(h, h.me.root.Position, 25, 95))
				b.frozen, b.root.Anchored, b.flares = false, false, 0
				task.spawn(w.Prey.run, b, h.kit, h.me, { skill = i % 3 * 0.25, hides = false, at = o.at, r = o.r, inside = o.inside, gone = function()
					return h.over
				end })
			end
		end
	else
		task.spawn(w.Stalker.run, h.bot, h.kit, h.me, o)
	end
	if studio and Game:GetAttribute("HuntSelf") then -- tests: the player's body is played by the other mind, two bots against each other
		task.spawn((h.side == "Cryptid" and w.Stalker or w.Prey).run, h.me, h.kit, h.bot, o)
	end
end

local function drop(h, a, after) -- a body that is done with
	local list = h.w.Actors.list
	local i = table.find(list, a)
	if i then
		table.remove(list, i)
	end
	a.died:Disconnect()
	if after then
		task.delay(after, a.char.Destroy, a.char)
	else
		a.char:Destroy()
	end
end

local function work(h, near) -- something to do, for a survivor. near: only the closest one (Game/School)
	local W = WORK[h.id]
	local kit = h.kit
	h.jobs = 0
	local list = {}
	for i = 1, W and 9 or 0 do
		table.insert(list, kit.props:FindFirstChild(W[1] .. i))
	end
	if near then
		table.sort(list, function(a, b)
			return (a.Position - near).Magnitude < (b.Position - near).Magnitude
		end)
		list = { list[1] }
		h.school.job = list[1]
	end
	for _, part in list do
		if h.jobs < 4 then
			h.jobs += 1
			local clear = kit:marker(part, W[1], nil, W[1], true, { kind = "Task" })
			local t
			t = kit:task(part, { action = W[3], object = W[4], job = W[2], range = 9, quick = near ~= nil, done = function(a)
				clear()
				t.remove()
				h.jobs -= 1
				if a.player then
					h.did = (h.did or 0) + 1
					pay(h, "Work")
				end
				if h.jobs <= 0 and not near then
					h.again = true
				end
			end })
		end
	end
end

local function finish(h, why)
	if h.over then
		return
	end
	h.over = why
	local w, player = h.w, h.player
	w.Combat.live = false
	w.World.State:SetAttribute("Phase", "Leaving")
	of[player] = nil
	for _, a in table.clone(w.Actors.list) do
		if a.player then
			player.Character = nil
		end
		drop(h, a)
	end
	w.Actors.onDeath = nil
	w.Actions.kit = nil
	if h.arena then
		h.arena:free()
	end
	if player.Parent then
		player:SetAttribute("Hunting", nil)
		tell(player, "Over", why)
		round.home(player)
	end
	w.World.player = nil
	w.busy = false
end

local function got(h) -- the survivor's tutorial is done
	require(Game.Teach).learnt(h.player, "Flee")
	tell(h.player, "Got", { what = "Taught", n = 1 })
	h.w.Combat.live = false
	task.delay(4.5, finish, h, "Taught") -- so long the camera draws back and it gets dark (Client/KillCam)
end

local function begin(player, side, id, first)
	local w = world()
	w.busy = true
	local State = w.World.State
	local h = { player = player, side = side, id = id, w = w }
	of[player] = h
	done[player] = done[player] or { Cryptid = 0, Survivor = 0, paid = 0 }
	w.World.player = player
	for name in State:GetAttributes() do
		State:SetAttribute(name, nil)
	end
	for name, v in { Phase = "HuntLoads", PhaseEnds = 0, Cryptid = "", Stage = 0, Stages = 1, Objective = "", Progress = 0, ProgressMax = 0, Winner = "", ResultText = "", Missing = "", Lost = "", Said = "", Worse = false,
		WhiteoutUntil = 0, Dawn = false, Ending = false, Last = false, LastHeld = false, LastWon = false, Tasks = "", Survivors = H.As, Alive = 1, MonsterUserId = side == "Cryptid" and player.UserId or -1, MonsterName = "Bot", Side = side } do
		State:SetAttribute(name, v)
	end
	player:SetAttribute("Hunting", w.name) -- the screen goes dark and turns to this hunt
	round.out(player)
	h.arena = Arena.take(id, first == true and side == "Cryptid" and "Field" or nil)
	if h.over then
		if h.arena then
			h.arena:free()
		end
		return
	elseif not h.arena then
		finish(h, "Nowhere to hunt right now")
		return
	end
	local map = h.arena.map
	State:SetAttribute("Cryptid", id)
	State:SetAttribute("Weather", "Usual")
	w.Actors.onDeath = function(a)
		if a.role == "Survivor" then
			h.kit:letGo(a, false)
			h.fell = a
		end
	end
	h.kit = w.Kit.new(map, H.As)
	w.Actions.kit = h.kit
	pcall(player.RequestStreamAroundAsync, player, h.arena.at, 5)
	if h.over then
		return
	end
	local from = h.arena.start or spot(h, nil, 0, 0)
	if side == "Cryptid" then
		h.me = addMonster(h, player, from)
		wear(player, h.me.char)
	else
		local char = player.Character
		if not char or not char.Parent or not char:FindFirstChildOfClass("Humanoid") or char:FindFirstChildOfClass("Humanoid").Health <= 0 or char:GetAttribute("Role") then
			w.Avatars.load(player)
			char = player.Character
		end
		h.me = addSurvivor(h, char, player, from)
	end
	player.ReplicationFocus = nil
	w.Combat.chance = nil
	if side ~= "Survivor" or first ~= true then
		work(h)
	end
	h.first = first == true -- a tutorial: at the first visit, from the Help menu, or F2 > "Play the first hunt"
	State:SetAttribute("First", h.first or nil) -- the tutorial. Every other hunt is the sandbox: no scene, no lessons
	local stalks = h.first and side == "Cryptid" and corn(h) or nil
	if h.first and side == "Survivor" then
		School.start(h, { spot = spot, monster = addMonster, work = work, place = round.place, drop = drop, away = got })
	else
		if stalks and not h.arena.start then -- it looks to where it has to go
			local near = spot(h, stalks.Position, 42, 58).Position
			round.place(h.me, CFrame.lookAt(near, Vector3.new(stalks.X, near.Y, stalks.Z)))
		end
		bot(h, stalks)
	end
	if side == "Survivor" and not h.first then
		h.me.flares = 1
		h.me.char:SetAttribute("Flares", 1)
	end
	task.wait(0.6) -- the bodies arrive
	local scene = "None"
	if stalks and not h.over then -- Brady, 30 Dec 2026, 12:10 ET: the first hunt opens with somebody who hides in the corn, and then you hear the whistle. The screen says when it is over
		State:SetAttribute("Phase", "Opening")
		local by = os.clock() + 14
		while not h.over and not h.opened and os.clock() < by do
			task.wait(0.05)
		end
		scene = h.opened or "Never came"
		h.opened = nil
	end
	if h.over then
		return
	end
	if h.wake and side ~= "Cryptid" then
		h.wake()
	end
	h.me.frozen, h.me.root.Anchored = false, false
	w.Combat.live = true
	State:SetAttribute("Phase", "Hunt")
	State:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + 3600)
	require(Game.Tally).hunt(player, 2, scene)
end

-- Somebody was caught, bot or player: go on
local function next_(h)
	local a = h.fell
	h.fell = nil
	if a == h.me then
		tell(h.player, "Got", { what = "Caught", n = done[h.player].Survivor })
		done[h.player].Survivor = math.max(0, done[h.player].Survivor - 1) -- the next one is easier on them
		task.wait(1.6)
		if h.over then
			return
		end
		h.w.World.State:SetAttribute("Phase", "HuntLoads")
		drop(h, h.bot)
		local old = h.me
		h.player.Character = nil
		h.w.Avatars.load(h.player)
		drop(h, old)
		if h.over or not h.player.Character then
			return
		end
		h.me = addSurvivor(h, h.player.Character, h.player, spot(h, nil, 0, 0))
		h.me.flares = 1
		h.me.char:SetAttribute("Flares", 1)
		bot(h)
		task.wait(0.4)
		if not h.over then
			h.me.frozen, h.me.root.Anchored = false, false
			h.w.World.State:SetAttribute("Alive", 1)
			h.w.World.State:SetAttribute("Phase", "Hunt")
		end
	else
		h.caughtOne = true
		if h.first then -- "that's how you hunt", and back to the lobby, where the cards wait
			tell(h.player, "Got", { what = "Taught", n = 1 })
			require(Game.Tally).hunt(h.player, 3)
			h.me.frozen, h.w.Combat.live = true, false -- he stands there with his sack while the camera leaves him (Client/KillCam)
			drop(h, a, 7)
			task.wait(5.4) -- as long as the camera takes, AWAYS there
			if not h.over and round.free(h.player) then -- "learn how to play as a survivor next?" (Brady, 30 Dec 2026, 14:59 ET). Play is a "Begin", Lobby a "Lobby" (Client/HuntUi)
				h.w.Combat.live = false
				h.me.frozen = true
				h.w.World.State:SetAttribute("Phase", "Ask")
				local by = os.clock() + (H.School and 25 or 0) -- no question while there is nothing to ask
				while not h.over and not h.home and os.clock() < by do
					task.wait(0.1)
				end
			end
			finish(h, "Taught")
			return
		end
		pay(h, "Catch")
		drop(h, a, 7)
		task.wait(H.Next)
		if not h.over then
			h.w.World.State:SetAttribute("Alive", 1)
			bot(h)
		end
	end
end

local function lost(h, now) -- a player who got away from it: told once each time
	local s = h.side == "Survivor" and not h.first and h.me
	if s and s.lostUntil and s.lostUntil > now and s.lostUntil ~= h.away then
		h.away = s.lostUntil
		pay(h, "Away")
	end
end

function Hunt.asked(player, name, value, more)
	local h = of[player]
	local a = h and h.me
	if a and a.alive and type(name) == "string" and name ~= "kit" and type(h.w.Actions[name]) == "function" then
		h.w.Actions[name](a, value, more)
	end
end

function Hunt.clear(now)
	for player in table.clone(of) do
		task.spawn(finish, of[player], "Round")
	end
	if now then
		task.wait()
	end
end

function Hunt.soon() -- told once, before they are taken out
	for player, h in of do
		if not h.told then
			h.told = true
			tell(player, "Soon")
		end
	end
end

function Hunt.left(player)
	if of[player] then
		finish(of[player], "Left")
	end
	done[player] = nil
end

function Hunt.start(r)
	round = r
	Hunt.remote = Instance.new("RemoteEvent")
	Hunt.remote.Name, Hunt.remote.Parent = "Hunt", ReplicatedStorage.Remotes
	local askedAt = {}
	Hunt.remote.OnServerEvent:Connect(function(player, what, side, id, first)
		if what == "Opened" then
			local h = of[player]
			if h and h.w.World.State:GetAttribute("Phase") == "Opening" then
				h.opened = side == true and "Skipped" or "Watched"
			end
			return
		end
		if what == "Lobby" then
			local h = of[player]
			if h then
				h.home = true
			end
			return
		end
		if os.clock() - (askedAt[player] or 0) < 0.8 then
			return
		end
		askedAt[player] = os.clock()
		if what == "Offered" then
			require(Game.Tally).hunt(player, 1)
		elseif what == "Leave" and of[player] then
			finish(of[player], "Left")
		elseif what == "Begin" and (table.find(H.Sides, side) or first == true and (side == "Survivor" and (H.School or game:GetService("RunService"):IsStudio()) or side == "Cryptid")) and table.find(H.Monsters, id) then
			if of[player] and of[player].me then -- another monster, or the other side
				finish(of[player], "Again")
				task.wait(0.3)
			end
			if of[player] or not round.free(player) then
				tell(player, "No", "The next round is about to begin")
				return
			end
			local ok, err = xpcall(begin, debug.traceback, player, side, id, first)
			if not ok then
				warn("Hunt: " .. tostring(err))
				if of[player] then
					finish(of[player], "Broken")
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		askedAt[player] = nil
	end)

	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		local tick = since >= 0.1 and since
		if tick then
			since = 0
		end
		local now = os.clock()
		for player, h in of do
			local w = h.w
			if not (h.me and h.kit) or h.over then
				continue
			end
			local ok, err = pcall(function()
				w.Combat.remember(now)
				w.Combat.swings(now)
				if tick then
					w.Combat.look()
					w.Actors.step(tick)
					w.Breath.step(tick)
					h.kit:step(tick)
					lost(h, now)
					teach(h, tick)
					if h.fell and not (h.fell.beingKilled or h.me.killing) and not h.going then
						h.going = true
						task.spawn(function()
							local fine, why = pcall(next_, h)
							h.going = nil
							if not fine then
								warn("Hunt: " .. tostring(why))
								finish(h, "Broken")
							end
						end)
					elseif h.again and not h.going then
						h.again = nil
						work(h)
					end
					if h.me.root.Position.Y < h.arena.at.Y - 60 then -- fell out of the world
						round.place(h.me, spot(h, nil, 0, 0))
					end
				end
			end)
			if not ok and now - (h.warned or 0) > 5 then
				h.warned = now
				warn("Hunt: " .. tostring(err))
			end
		end
	end)
end

return Hunt
