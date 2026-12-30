--!nocheck
--[[ The gameplay video for the game's page (Brady, 30 Dec 2026): the roll, he counts and sees somebody through a wall, flare and vault, whistle and sack.
     Only in a copy made with  EXTRA=art/source/page-video/patch.py art/source/tools/stage_copy.sh SOURCE ElSilbon OUT
       Server, after RoundBench and Handheld:  require(game.ServerStorage.DevTools.PageVideo:Clone()).server()
       Client:  _G.P = require(game.ReplicatedStorage.PageVideo)
         P.start("Cryptid")  or  P.start("Survivor")     a round with one other person, everybody else out of the picture
         P.go("count" | "flare" | "sack")                comes back when it is time to start video_capture; the take begins LEAD seconds later
         P.log()                                         what happened, second by second
     The others walk along curves: P.trail(name, { points }, run). They sprint, tire and turn by the game's own rules (Game/Actors).
     Places are from the middle of his map, x + 10000. ]]
local P = { LEAD = 3 }
local Run, Rep = game:GetService("RunService"), game.ReplicatedStorage
local FLAT = Vector3.new(1, 0, 1)
local OTHER = "Elena" -- the bot that is directed: whoever is first in this round (people)
local NAME = "Juno"
local function V(x, z, y)
	return Vector3.new(10000 + x, y or 3, z)
end

-- Where everything happens, as in the finished video (map of 30 Dec 2026).
P.Spots = {
	count = { me = V(-43.8, 62.5), face = V(-51.5, 74, 4.5), hidden = V(-51, 75), inside = { V(-53, 75.5), V(-55.5, 75) },
		out = { V(-65, 74.5), V(-69, 72), V(-69.5, 64), V(-75, 56), V(-88, 52), V(-110, 50) },
		chase = { V(-46, 55.5), V(-60, 53), V(-80, 52), V(-100, 50) }, turn = V(-72, 52, 5) },
	flare = { me = V(-76.5, -2), face = V(-78, -30), it = V(-65, 3), itFace = V(-77, -6),
		way = { V(-78, -20), V(-80, -34), V(-86, -50), V(-89, -60), V(-99, -61), V(-112, -51), V(-124, -50) }, wall = -54.8, -- the wall runs along this z
		itWay = { V(-73, -6), V(-77, -18), V(-79, -34), V(-81, -46) } },
	sack = { me = V(-56.5, 53), it = V(-48, 53.4), way = { V(-34, 54.5), V(-16, 52), V(0, 48), V(18, 46), V(48, 49) }, myWay = { V(-34, 54), V(-16, 52), V(0, 48), V(18, 46), V(40, 48) } },
}

local function spline(list) -- one point for every stud of a soft curve through them (Catmull-Rom)
	local out = {}
	for i = 1, #list - 1 do
		local a, b, c, d = list[i - 1] or list[i] * 2 - list[i + 1], list[i], list[i + 1], list[i + 2] or list[i + 1] * 2 - list[i]
		local n = math.max(1, math.ceil((c - b).Magnitude))
		for k = 0, n - 1 do
			local t = k / n
			table.insert(out, 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ^ 3))
		end
	end
	table.insert(out, list[#list])
	return out
end

if Run:IsServer() then
	function P.server()
		script:Clone().Parent = Rep
		local ask = Instance.new("RemoteEvent")
		ask.Name = "PageAsk"
		game.ServerScriptService.Game:SetAttribute("TestWatch", nil) -- left over from bot rounds: then nobody but bots plays
		local mine = {}
		ask.OnServerEvent:Connect(function(_, name, list, run)
			local m = workspace:FindFirstChild(name)
			if mine[name] then
				mine[name]:Disconnect()
				mine[name] = nil
			end
			local hum = m and m:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end
			m:SetAttribute("Do", run and "Run" or "Rest")
			if not list then
				hum:Move(Vector3.zero)
				return
			end
			table.insert(list, 1, m.PrimaryPart.Position)
			local path, at, dir = spline(list), 1, nil
			mine[name] = Run.PreSimulation:Connect(function(dt)
				if not m.Parent or m:GetAttribute("BeingKilled") or not m.PrimaryPart then
					mine[name]:Disconnect()
					return
				end
				local here = m.PrimaryPart.Position
				while path[at + 1] and ((path[at] - here) * FLAT).Magnitude < 4 do -- a carrot four studs ahead
					at += 1
				end
				local off = (path[at] - here) * FLAT
				if at == #path and off.Magnitude < 1.2 then
					hum:Move(Vector3.zero)
					mine[name]:Disconnect()
					return
				end
				dir = dir and dir:Lerp(off.Unit, 1 - math.exp(-9 * dt)) or off.Unit -- nobody turns in one frame
				hum:Move(dir.Magnitude > 0.05 and dir.Unit or off.Unit)
			end)
		end)
		Run.Heartbeat:Connect(function() -- a staged Cryptid's body belongs to the player beside him, then the server can't walk him
			local it = workspace:FindFirstChild("Cryptid")
			local root = it and it:GetAttribute("Staged") and it.PrimaryPart
			if root and not root.Anchored and root:GetNetworkOwner() then
				root:SetNetworkOwner(nil)
			end
		end)
		ask.Parent = Rep
		return "ready"
	end
	return P
end

local lp = game.Players.LocalPlayer
local State = Rep:WaitForChild("State")
local R, H, M, dev
local log, t0
function P.trail(...)
	Rep.PageAsk:FireServer(...)
end
function P.log()
	return table.concat(log or {}, " | ") .. " " .. (R and R.errors() or "")
end
local function part(name, which)
	return function()
		local m = workspace:FindFirstChild(name)
		local h = m and m:FindFirstChild(which or "Head")
		return h and h.Position
	end
end
local function gap()
	local a, b = part(OTHER or "Cryptid", "HumanoidRootPart")(), lp.Character.PrimaryPart
	return a and b and ((a - b.Position) * FLAT).Magnitude or math.huge
end

function P.start(role)
	R = require(Rep:WaitForChild("RoundBench"))
	H, dev, M = R.H, R.dev, require(Rep:WaitForChild("Handheld"))
	P.R, P.H, P.M, P.dev = R, H, M, dev
	local s = H.round("ElSilbon", role, role == "Cryptid" and 2 or 1, true)
	assert(State:GetAttribute("Phase") == "Hunt", "no round: " .. tostring(s))
	local gui = lp.PlayerGui
	for _, name in { "Dev" } do -- only the test menu goes. What a player sees stays
		local g = gui:FindFirstChild(name)
		if g then
			g.Enabled = false
		end
	end
	game:GetService("UserInputService").MouseIconEnabled = false
	return s
end

local function people()
	local n = 0
	OTHER = nil
	for _, m in workspace:GetChildren() do
		if m:GetAttribute("Role") == "Survivor" and m ~= lp.Character then
			OTHER = OTHER or m.Name
		end
	end
	for _, m in workspace:GetChildren() do -- whoever isn't in the film stands far off
		if m:GetAttribute("Role") == "Survivor" and m ~= lp.Character then
			M.ask("hold", m.Name, true)
			if m.Name ~= OTHER then
				n += 1
				M.ask("put", m.Name, V(-230 + 6 * n, -190), V(-200, -190))
			end
		end
	end
	if not OTHER then
		return
	end
	M.ask("dress", OTHER, { HairAccessory = "553722174", Shirt = 144076358, Pants = 129458426, Skin = Color3.fromRGB(122, 84, 60) })
	M.ask("bid", OTHER, "=" .. NAME)
	M.names({ [OTHER] = NAME })
end
local function note(what)
	table.insert(log, string.format("%.2f %s gap %.1f", os.clock() - t0, what, gap()))
end
local function watch(seconds)
	task.spawn(function()
		local was = {}
		while os.clock() - t0 < seconds do
			for who, m in { me = lp.Character, it = workspace:FindFirstChild("Cryptid"), her = OTHER and workspace:FindFirstChild(OTHER) } do
				for _, a in { "Counting", "SeenUntil", "Sprinting", "Hurt", "VaultFor", "Casting", "BeingKilled", "Alive", "Slowed", "Flares" } do
					local v = m and m:GetAttribute(a)
					if m and was[who .. a] ~= v then
						was[who .. a] = v
						note(who .. " " .. a .. "=" .. tostring(v))
					end
				end
			end
			task.wait()
		end
	end)
end

local Takes = {}
P.Takes = Takes

-- His eyes: down on his knees over the sack, right before a house. Inside somebody can't keep still any more, lights up behind the wall, and he is up and after her.
function Takes.count()
	local s = P.Spots.count
	M.ask("put", OTHER, s.hidden, s.inside[1])
	H.go(s.me, s.face)
	return {
		{ at = 0, look = s.face, late = 0, calm = 0.9 },
		{ at = 0.2, call = function() R.key("Ability", "Cryptid") end },
		{ at = 2.5, call = function() P.trail(OTHER, s.inside, false) end },
		{ at = 3.0, look = part(OTHER), late = 0.3, calm = 0.55 },
		{ at = 3.9, call = function() P.trail(OTHER, s.out, true) end },
		{ at = 4.3, call = function() R.key("Ability", "Cryptid") end }, -- he stops counting: the game's own way out of it
		{ at = 4.55, go = s.chase, look = s.turn, calm = 0.35 },
		{ at = 5.35, look = part(OTHER), late = 0.1, calm = 0.35 },
	}, 11
end

-- Her eyes: he comes, a look back, the flare in his face, over the low wall and away.
function Takes.flare()
	local s = P.Spots.flare
	dev:FireServer("Flare")
	M.ask("hold", "Cryptid", true)
	M.ask("put", "Cryptid", s.it, s.itFace)
	H.go(s.me, s.face)
	local function it() -- his chest, not his hat
		local p = part("Cryptid")()
		return p and p - Vector3.new(0, 1.5, 0)
	end
	return {
		{ at = 0, go = s.way, run = true, look = false, late = 0, calm = 0.45 },
		{ at = 0, call = function() P.trail("Cryptid", s.itWay, false) end },
		{ at = 0.55, look = it, late = 0.05, calm = 0.3 },
		{ at = 1.5, call = function() R.key("Stun") end }, -- he has to be within 26 studs, or it says that the flare missed
		{ at = 2.1, look = false, late = 0.03, calm = 0.35 },
		{ at = 2.15, call = function()
			local to = os.clock() + 3
			repeat -- one press, when the wall is within reach. The game goes over it when she gets there
				task.wait()
			until math.abs(lp.Character.PrimaryPart.Position.Z - s.wall) < 8.5 or os.clock() > to
			workspace:SetAttribute("PressVault", os.clock())
		end },
	}, 9
end

-- Give the whistle its 30 seconds before the next take. His eyes again: close behind her, the whistle, the cold slows her, the sack.
function Takes.sack()
	local s = P.Spots.sack
	M.ask("bid", OTHER, "Hurt")
	M.ask("put", OTHER, s.it, s.way[1])
	H.go(s.me, s.way[1])
	local function chest()
		local p = part(OTHER, "HumanoidRootPart")()
		return p and p + Vector3.new(0, 1, 0)
	end
	return {
		{ at = 0, go = s.myWay, look = chest, late = 0, calm = 0.6 },
		{ at = 0, call = function() P.trail(OTHER, s.way, true) end },
		{ at = 0.7, call = function() R.key("Second", "Cryptid") end },
		{ at = 2.2, call = function()
			local to = os.clock() + 4
			repeat
				task.wait()
			until gap() < 10.5 or os.clock() > to
			note("strikes")
			R.key("Attack", "Cryptid")
		end },
	}, 12
end

function P.go(which)
	log = {}
	people()
	local steps, seconds = Takes[which]()
	task.wait(2.5) -- pictures and light of the new place
	t0 = os.clock() + P.LEAD
	task.delay(P.LEAD, function()
		dev:FireServer("Set", "TestPeace", nil)
		watch(seconds)
		local ok, e = pcall(M.play, steps, seconds)
		note(tostring(ok) .. " " .. tostring(e))
	end)
	return "rolling"
end
return P
