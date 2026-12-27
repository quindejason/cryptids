--!nocheck
--[[ The gameplay videos for TikTok, one function each, played by DevTools/Handheld in a copy made with art/source/tools/stage_copy.sh. How it goes: method/film-videos.md.
       Server:  require(game.ServerStorage.DevTools.RoundBench:Clone()).server()   require(game.ServerStorage.DevTools.Handheld:Clone()).server()
       Client:  _G.S = require(game.ReplicatedStorage.Scenes)   _G.S.start("Wendigo", 5)     then for every take:
                _G.S.go()  -- comes back when it is time to start video_capture      _G.S.watch(28.5)  -- where everybody was, second by second ]]
local S = { Clock = { Wendigo = { 22, 34 }, ElSilbon = { 7.6, 8 }, Double = { 0, 2 } } } -- a take starts at this second of a round of so many: the storm, the whistle
local Rep = game.ReplicatedStorage
local State = Rep:WaitForChild("State")
local R, H, dev, M
local lp = game.Players.LocalPlayer
local function head(n)
	return function()
		local m = workspace:FindFirstChild(n)
		local h = m and m:FindFirstChild("Head")
		return h and h.Position
	end
end
function S.start(id, bots, role) -- role = "Cryptid": you are the monster
	R = require(Rep:WaitForChild("RoundBench"))
	H, dev, M = R.H, R.dev, require(Rep:WaitForChild("Handheld"))
	S.R, S.H, S.M, S.dev, S.id, S.scene = R, H, M, dev, id, id .. (role or "")
	task.wait(4)
	local s
	for _ = 1, 2 do
		s = H.round(id, role or "Survivor", bots, true)
		if State:GetAttribute("Phase") == "Hunt" then
			break
		end
		task.wait(5)
	end
	assert(State:GetAttribute("Phase") == "Hunt", "no round: " .. tostring(s))
	dev:FireServer("Set", "TestPeace", nil)
	return s
end
local function clock(at)
	local c = S.Clock[S.id]
	repeat
		task.wait()
	until math.abs((workspace:GetServerTimeNow() % 86400) % c[2] - at % c[2]) < 0.06
end
function S.go()
	S.log, S.startAt, S.armed, S.ready = nil, nil, false, false
	task.spawn(function()
		local ok, e = pcall(S[S.scene])
		S.log = tostring(ok) .. " " .. tostring(e)
	end)
	task.wait(4)
	while not (S.ready or S.log) do -- some scenes take longer to set up
		task.wait()
	end
	clock(S.Clock[S.id][1] - 1.7)
	S.armed = true
	return "rolling"
end
local function begin()
	S.ready = true
	repeat
		task.wait()
	until S.armed
	clock(S.Clock[S.id][1])
	S.startAt = os.clock()
end
function S.watch(n)
	local o, t0 = {}, os.clock()
	while os.clock() - t0 < n do
		local m, c = workspace:FindFirstChild("Cryptid"), lp.Character
		if m and m.PrimaryPart and c and c.PrimaryPart and S.startAt then
			local p, q = c.PrimaryPart.Position, m.PrimaryPart.Position
			local x = math.round(p.X / 1000) * 1000
			table.insert(o, string.format("%.1f me %d,%d it %d,%d%s%s%s", os.clock() - S.startAt, p.X - x, p.Z, q.X - x, q.Z, m:GetAttribute("Counting") and " counts" or "", c:GetAttribute("Hurt") and " hurt" or "", c:GetAttribute("BeingKilled") and " KILL" or ""))
		end
		task.wait(1)
	end
	return table.concat(o, " | ") .. " " .. tostring(S.log) .. " " .. S.R.errors()
end

-- "One of these voices isn't Milo"
function S.Wendigo()
	local function V(x, z, y)
		return Vector3.new(12000 + x, y or 3, z)
	end
	local me = lp.Character
	dev:FireServer("Set", "TestPeace", true)
	M.ask("hold", "Cryptid", true)
	M.ask("put", "Cryptid", V(120, -170), V(0, -90))
	for i, n in { "Walter", "Elena", "Tomas", "June" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Walter" and V(-15, -38) or V(100 + i * 6, 150), V(-30, -90))
	end
	M.ask("dress", "Walter", { HairAccessory = "1103003368", Shirt = 607785314, Pants = 398633812 })
	M.names({ Walter = "Milo" })
	H.go(V(-8, -26), V(-15, -38))
	M.tall(true, { zoom = 1.2, words = 1.35 })
	begin()
	M.ask("walk", "Walter", { V(-20, -60), V(-23, -84), V(-27, -104), V(-26, -135), V(-20, -170) }, 12)
	return M.play({
		{ at = 0, go = { V(-12, -44), V(-15, -60), V(-15, -70) }, look = head("Walter"), late = 0, calm = 0.6 },
		{ at = 0.1, call = function() M.ask("say", "CallManARope", head("Walter")(), "Milo") end },
		{ at = 1.7, call = function() M.ask("walk", "Walter", { V(-23, -84), V(-27, -104), V(-26, -135), V(-20, -170) }, 19.5) end },
		{ at = 3.6, look = V(-24, -100, 6), calm = 0.5 },
		{ at = 4.0, call = function() M.ask("say", "CallWomanCWhere", me.Head.Position, "Kit") end },
		{ at = 4.5, look = V(-50, -95, 5) },
		{ at = 5.3, call = function() M.ask("put", "Walter", V(-14, -13), V(-10, -60)) M.ask("say", "CallManAHere", V(12, -96, 5), nil, true) end },
		{ at = 5.3, look = V(12, -96, 5), late = 0.4, calm = 0.35 },
		{ at = 6.1, go = { V(-9, -78), V(-3, -86) } },
		{ at = 7.8, call = function() M.ask("say", "CallManAPromise", V(16, -104, 5), nil, true) end },
		{ at = 7.9, look = V(16, -104, 5), late = 0.25 },
		{ at = 8.7, go = false }, { at = 8.9, look = V(0, -118, 6), calm = 0.6 }, { at = 9.5, look = V(24, -96, 4) },
		{ at = 9.9, call = function() M.ask("say", "CallManAWhere", head("Walter")(), "Milo") end },
		{ at = 10.0, look = V(-14, -13, 5), late = 0.45, calm = 0.3 },
		{ at = 10.75, call = function() M.ask("put", "Cryptid", V(7, -97), V(-3, -86)) end },
		{ at = 11.6, look = head("Cryptid"), late = 0.05, calm = 0.1 },
		{ at = 12.0, call = function() M.ask("say", "CallManAHuman", head("Cryptid")(), nil, true) end },
		{ at = 13.1, call = function() M.ask("put", "Walter", V(100, 170), V(0, 0)) dev:FireServer("Set", "TestPeace", nil) M.ask("hold", "Cryptid", false) end },
		{ at = 13.7, go = { V(-6, -50), V(-4, -30), V(-1, -13) }, look = false, late = 0.02, run = true, calm = 0 },
		{ at = 16.1, look = head("Cryptid"), late = 0.02 }, { at = 16.8, look = false, late = 0.05 },
		{ at = 18.0, look = head("Cryptid"), late = 0.05 },
		{ at = 19.4, go = { V(-12, -20), V(-24, -16), V(-42, -17) }, look = false, late = 0.02 },
		{ at = 20.7, look = head("Cryptid"), late = 0.02 }, { at = 21.2, look = false, late = 0.02 }, { at = 21.9, look = head("Cryptid"), late = 0.02 },
	}, 27)
end
-- "Loud whistle = you're safe": it gets faint, he counts, and Juno can't stand still
function S.ElSilbon()
	local function V(x, z, y)
		return Vector3.new(10000 + x, y or 3, z)
	end
	local me = lp.Character
	local it = head("Cryptid")
	M.ask("hold", "Cryptid", true)
	M.ask("put", "Cryptid", V(120, -190), V(0, 0))
	for i, n in { "Elena", "Walter", "Tomas", "June" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Elena" and V(-42, 54) or V(-230 + i * 6, -190), V(60, 52))
	end
	M.ask("bid", "Elena", "Hurt")
	M.ask("dress", "Elena", { HairAccessory = "553722174", Shirt = 144076358, Pants = 129458426, Skin = Color3.fromRGB(122, 84, 60) })
	M.ask("bid", "Elena", "=Juno")
	M.names({ Elena = "Juno" })
	H.go(V(-54, 51), V(0, 53))
	M.tall(true, { zoom = 1.2, words = 1.35 })
	begin()
	M.ask("walk", "Elena", { V(-24, 54), V(-7, 55) }, 9.5)
	return M.play({
		{ at = 0, go = { V(-38, 51), V(-22, 50) }, look = head("Elena"), late = 0, calm = 0.6 },
		{ at = 1.6, look = V(0, 20, 14), late = 0.3 }, { at = 2.7, look = head("Elena") },
		{ at = 3.0, call = function() M.ask("say", "CallWomanBWhistling", head("Elena")(), "Juno") end },
		{ at = 5.2, call = function() M.ask("say", "CallWomanCNope", me.Head.Position, "Kit") end },
		{ at = 5.9, look = V(20, 40, 5) },
		{ at = 7.4, call = function() M.ask("put", "Cryptid", V(-62, 54), V(-20, 53)) end },
		{ at = 8.6, look = head("Elena"), calm = 0.4 }, { at = 9.4, look = V(0, 20, 6) },
		{ at = 10.0, call = function() M.ask("bid", "Cryptid", "Ability") end },
		{ at = 10.5, look = it, late = 0.35, calm = 0.25 },
		{ at = 10.8, call = function() M.ask("walk", "Cryptid", { V(-30, 55), V(-10, 56) }) end },
		{ at = 11.4, call = function() M.ask("say", "CallWomanCStill", me.Head.Position, "Kit") end },
		{ at = 12.6, call = function()
			M.ask("walk", "Elena", { V(6, 53) }, 16)
			M.ask("say", "CallWomanBSkinny", head("Elena")(), "Juno")
		end },
		{ at = 12.8, look = head("Elena"), late = 0.2 }, { at = 13.7, look = it, late = 0.05 },
		{ at = 16.4, call = function() M.ask("walk", "Cryptid", { V(-6, 54) }) end },
		{ at = 17.2, call = function() M.ask("bid", "Cryptid", "Elena") end },
		{ at = 20.3, call = function() M.ask("hold", "Cryptid", false) end },
		{ at = 21.3, go = { V(-40, 51), V(-58, 52), V(-100, 52) }, look = false, late = 0.05, run = true, calm = 0 },
		{ at = 22.1, go = false, look = it, late = 0.02, run = false },
	}, 27)
end

-- The other side of it: "don't move", and one of them does
function S.ElSilbonCryptid()
	local function V(x, z, y)
		return Vector3.new(10000 + x, y or 3, z)
	end
	for i, n in { "Elena", "Walter", "Tomas", "June", "Ruth" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Elena" and V(-14, 49) or n == "Walter" and V(-11, 57) or V(-230 + i * 6, -190), V(60, 53))
	end
	M.ask("bid", "Elena", "Hurt")
	M.ask("dress", "Elena", { HairAccessory = "553722174", Shirt = 144076358, Pants = 129458426, Skin = Color3.fromRGB(122, 84, 60) })
	M.ask("dress", "Walter", { HairAccessory = "1103003368", Shirt = 607785314, Pants = 398633812, Skin = Color3.fromRGB(150, 108, 80) })
	M.ask("bid", "Elena", "=Juno")
	M.ask("bid", "Walter", "=Theo")
	M.names({ Elena = "Juno", Walter = "Theo" })
	H.go(V(-68, 52), V(0, 53))
	workspace:SetAttribute("Shape", 0.58)
	M.tall(true, { zoom = 1.2, words = 1.35 })
	begin()
	M.ask("walk", "Elena", { V(-2, 49) }, 7)
	M.ask("walk", "Walter", { V(1, 57) }, 7)
	return M.play({
		{ at = 0, go = { V(-50, 53), V(-34, 53) }, look = head("Elena"), late = 0, calm = 0.7 },
		{ at = 1.6, look = head("Walter") },
		{ at = 1.9, call = function() M.ask("say", "CallManBWhistling", head("Walter")(), "Theo") end },
		{ at = 3.4, call = function() R.key("Ability", "Cryptid") end },
		{ at = 3.9, call = function() M.ask("walk", "Elena", { V(-6, 49) }, 7) M.ask("walk", "Walter", { V(-3, 57) }, 7) end },
		{ at = 4.7, call = function() M.ask("say", "CallManBStill", head("Walter")(), "Theo") end },
		{ at = 4.9, go = { V(-16, 52), V(-9, 53) }, look = head("Elena"), late = 0.2 },
		{ at = 7.2, call = function() M.ask("say", "CallWomanBSkinny", head("Elena")(), "Juno") M.ask("walk", "Elena", { V(-7, 61), V(-8, 90), V(0, 97) }, 19.5) end },
		{ at = 8.3, look = head("Walter"), late = 0.1 },
		{ at = 9.7, look = head("Elena"), late = 0.1, calm = 0.2 },
		{ at = 9.8, go = { V(-8, 62), V(-8, 89), V(-4, 95) } },
		{ at = 12.4, call = function()
			for _ = 1, 40 do
				local e = workspace:FindFirstChild("Elena")
				if not e or e:GetAttribute("BeingKilled") then
					break
				end
				if (e.PrimaryPart.Position - lp.Character.PrimaryPart.Position).Magnitude < 11 then
					R.key("Attack", "Cryptid")
				end
				task.wait(0.1)
			end
		end },
		{ at = 15.0, go = { V(-8, 88), V(-8, 68) }, look = head("Walter"), late = 0, calm = 0.4 }, -- while the film of the sack runs
		{ at = 19.4, call = function() M.ask("walk", "Walter", { V(-4, 61) }, 7) end },
		{ at = 20.1, call = function() M.ask("say", "CallManBNope", head("Walter")(), "Theo") end },
		{ at = 21.3, call = function() M.ask("walk", "Walter", { V(-14, 54), V(-60, 50) }, 19.5) end },
		{ at = 21.6, go = { V(-10, 58), V(-40, 52) } },
	}, 27)
end

-- What the Skinwalker looks like now: the copy, or its own body
local function it(part)
	return function()
		local m = workspace:FindFirstChild("Cryptid")
		m = m and m:FindFirstChild("Mask") or m
		local h = m and m:FindFirstChild(part or "Head")
		return h and h.Position
	end
end
local function D(x, z, y)
	return Vector3.new(22000 + x, y or 6, z)
end
local JUNO = { HairAccessory = "553722174", Shirt = 144076358, Pants = 129458426, Skin = Color3.fromRGB(122, 84, 60) }
local THEO = { HairAccessory = "1103003368", Shirt = 607785314, Pants = 398633812, Skin = Color3.fromRGB(150, 108, 80) }

-- "Your friend won't come in": a blue door, two Junos, and the wrong one can't cross it. Before the round: workspace.FilmHouse = "MinerHouse3"
function S.Double()
	local me = lp.Character
	local c = workspace:FindFirstChild("Cryptid")
	M.ask("hold", "Cryptid", true)
	M.ask("paint", "MinerHouse3")
	for i, n in { "Elena", "Walter", "Tomas", "June" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Elena" and D(-90, 182) or D(100 + i * 6, -20), D(-90, 160))
	end
	M.ask("dress", "Elena", JUNO)
	M.ask("bid", "Elena", "=Juno")
	M.names({ Elena = "Juno" })
	task.wait(3)
	local id = workspace.Elena:GetAttribute("FaceId")
	M.ask("put", "Cryptid", D(-90, 164), D(-90, 182))
	local t = os.clock()
	repeat
		task.wait()
	until (c:GetAttribute("Face" .. id) or 0) >= 1 or os.clock() - t > 8
	M.ask("bid", "Cryptid", "Ability")
	repeat
		task.wait()
	until c:GetAttribute("Masked") or os.clock() - t > 14
	M.ask("put", "Elena", D(-60, 150), D(-90, 190))
	M.ask("put", "Cryptid", D(-84, 178), D(-98, 199))
	H.go(D(-90, 184), D(-84, 178))
	M.tall(true, { zoom = 1.2, words = 1.35 })
	begin()
	M.ask("walk", "Cryptid", { D(-91, 185), D(-97, 191), D(-98, 193) }, 9)
	return M.play({
		{ at = 0, go = { D(-96, 191), D(-98, 200), D(-99, 208) }, look = it(), late = 0, calm = 0.6 },
		{ at = 1.3, look = false },
		{ at = 1.6, call = function() M.ask("say", "CallWomanCHere", me.Head.Position, "Kit") end },
		{ at = 4.2, look = it() },
		{ at = 5.6, call = function() M.ask("say", "CallWomanCHand", me.Head.Position, "Kit") end },
		{ at = 6.0, call = function() M.ask("put", "Elena", D(-88, 168), D(-98, 199)) end },
		{ at = 7.4, look = it("LeftHand"), calm = 0.7 }, { at = 8.8, look = it() },
		{ at = 9.6, call = function() M.ask("say", "CallWomanBHere", head("Elena")(), "Juno") end },
		{ at = 9.8, look = head("Elena"), late = 0.35, calm = 0.4 },
		{ at = 11.2, look = it(), calm = 0.3 },
		{ at = 11.7, call = function() M.ask("say", "CallWomanCTwins", me.Head.Position, "Kit") end },
		{ at = 13.2, call = function() M.ask("bid", "Cryptid", "Ability") end },
		{ at = 14.2, go = { D(-99, 211) }, look = it(), late = 0, calm = 0 },
		{ at = 14.9, call = function() M.ask("walk", "Elena", { D(-60, 150), D(-20, 140) }, 19.5) end },
		{ at = 15.2, call = function() M.ask("walk", "Cryptid", { D(-98, 204) }, 17) end },
		{ at = 18.6, call = function() M.ask("walk", "Cryptid", { D(-90, 180), D(-60, 150) }, 17) end },
		{ at = 19.4, call = function() M.ask("say", "CallWomanCBehind", me.Head.Position, "Kit") end },
	}, 27)
end

-- The other side of it: you look like Juno, and Theo trusts her
function S.DoubleCryptid()
	local O = workspace:GetAttribute("FilmAt") or Vector3.new(22000, 6, 196)
	local function V(x, z)
		return O + Vector3.new(x, 0, z)
	end
	for i, n in { "Elena", "Walter", "Tomas", "June", "Ruth" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Elena" and V(-14, -4) or n == "Walter" and V(30, 0) or n == "Tomas" and V(56, 6) or D(100 + i * 6, -20), V(60, 0))
	end
	M.ask("dress", "Elena", JUNO)
	M.ask("dress", "Walter", THEO)
	M.ask("bid", "Elena", "=Juno")
	M.ask("bid", "Walter", "=Theo")
	M.ask("bid", "Tomas", "=Milo")
	M.ask("bid", "Walter", "Hurt")
	M.names({ Elena = "Juno", Walter = "Theo", Tomas = "Milo" })
	H.go(V(-38, 0), V(-14, -4))
	workspace:SetAttribute("Shape", 0.58)
	M.tall(true, { zoom = 1.2, words = 1.35 })
	task.wait(3)
	begin()
	return M.play({
		{ at = 0, look = head("Elena"), late = 0, calm = 0.8 },
		{ at = 0.3, call = function() M.ask("walk", "Elena", { V(-10, -10), V(-8, -40) }, 8) end },
		{ at = 3.2, call = function() R.key("Ability", "Cryptid") end },
		{ at = 5.4, go = { V(-10, 0), V(22, 0) }, look = head("Walter"), late = 0.2, calm = 0.7 },
		{ at = 8.0, call = function() M.ask("walk", "Walter", { V(27, 0) }, 6) end },
		{ at = 8.4, call = function() M.ask("say", "CallManBTwins", head("Walter")(), "Theo") end },
		{ at = 10.4, call = function() M.ask("say", "CallManBHand", head("Walter")(), "Theo") end },
		{ at = 11.8, call = function() R.key("Ability", "Cryptid") end },
		{ at = 13.0, call = function() M.ask("walk", "Walter", { V(38, 0) }, 8) end },
		{ at = 13.2, go = { V(34, 0) }, calm = 0.2 },
		{ at = 13.4, call = function()
			for _ = 1, 40 do
				local e = workspace:FindFirstChild("Walter")
				if not e or e:GetAttribute("BeingKilled") then
					break
				end
				if (e.PrimaryPart.Position - lp.Character.PrimaryPart.Position).Magnitude < 10 then
					R.key("Attack", "Cryptid")
				end
				task.wait(0.1)
			end
		end },
		{ at = 16.5, look = head("Tomas"), late = 0, calm = 0.5 },
		{ at = 20.0, call = function() M.ask("say", "CallManAHere", head("Tomas")(), "Milo") end },
		{ at = 20.3, go = { V(50, 5) } },
	}, 27)
end

-- The Wendigo's own side: a stranger's voice brings Juno, and then hers calls Theo
function S.WendigoCryptid()
	local function V(x, z, y)
		return Vector3.new(12000 + x, y or 3, z)
	end
	for i, n in { "Elena", "Walter", "Tomas", "June", "Ruth" } do
		M.ask("hold", n, true)
		M.ask("put", n, n == "Elena" and V(-12, -46) or n == "Walter" and V(20, 60) or V(100 + i * 6, 150), V(-15, -90))
	end
	M.ask("dress", "Elena", JUNO)
	M.ask("dress", "Walter", THEO)
	for n, list in { Elena = { "=Juno", "Voice WomanB", "Hurt" }, Walter = { "=Theo", "Voice ManB" } } do
		for _, what in list do
			M.ask("bid", n, what)
		end
	end
	M.names({ Elena = "Juno", Walter = "Theo" })
	H.go(V(6, -98), V(-12, -46))
	workspace:SetAttribute("Shape", 0.58)
	M.tall(true, { zoom = 1.2, words = 1.35 })
	task.wait(3)
	begin()
	local function wheel(want, after) -- holds the key, reads, chooses
		return function()
			Rep.Inputs.Cryptid.Ability:Fire(true)
			task.wait(after)
			workspace:SetAttribute("Pick", want)
			task.wait(0.1)
			Rep.Inputs.Cryptid.Ability:Fire(false)
		end
	end
	return M.play({
		{ at = 0, look = head("Elena"), late = 0, calm = 0.8 },
		{ at = 0.2, call = function() M.ask("walk", "Elena", { V(-20, -52) }, 7) end },
		{ at = 1.6, look = V(-14, -92, 3) },
		{ at = 2.4, call = wheel("elp", 1.4) },
		{ at = 4.2, look = head("Elena"), late = 0.3 },
		{ at = 4.9, call = function() M.ask("bid", "Elena", "Call Here") end },
		{ at = 5.2, call = function() M.ask("walk", "Elena", { V(-15, -62), V(-14, -89) }, 12) end },
		{ at = 8.4, go = { V(-8, -94) }, calm = 0.3 },
		{ at = 8.6, call = function()
			for _ = 1, 40 do
				local e = workspace:FindFirstChild("Elena")
				if not e or e:GetAttribute("BeingKilled") then
					break
				end
				if (e.PrimaryPart.Position - lp.Character.PrimaryPart.Position).Magnitude < 11 then
					R.key("Attack", "Cryptid")
				end
				task.wait(0.1)
			end
		end },
		{ at = 12, call = function() M.ask("put", "Walter", V(-9, -30), V(-12, -60)) end },
		{ at = 12.1, look = head("Walter"), late = 0, calm = 0.6 },
		{ at = 16.2, call = function() M.ask("walk", "Walter", { V(-12, -46) }, 8) end },
		{ at = 16.6, call = function() M.ask("say", "CallManBWhere", head("Walter")(), "Theo") end },
		{ at = 18.0, call = wheel("A woman", 1.2) },
		{ at = 20.4, look = head("Walter"), late = 0 },
		{ at = 20.6, call = function() M.ask("walk", "Walter", { V(-15, -62), V(-10, -88) }, 14) end },
	}, 27)
end
return S
