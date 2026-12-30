"""How many signs of noises the monster gets, before and now, without Studio. The real sign code (Client/Cues) and the real numbers (Config.Noise) run on a make-believe map with large things on it:
python3 tools/hearing_test.py [commit to compare with]   (needs `luau` in the PATH). Both monster and survivors go about without knowing of each other: a monster that follows the signs gets more of them.
The model: they run 8 s, go on tired or walk, work at a task, creep a sixth of the time. Not in it: films, chases, climbing, the last tasks."""
import subprocess, sys, tempfile, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
P = "scripts/ReplicatedStorage/"
def files(commit):
    get = (lambda p: subprocess.run(["git", "show", commit + ":" + P + p], cwd=root, capture_output=True, text=True, check=True).stdout) if commit else (lambda p: (root / P / p).read_text())
    cues = get("Client/Cues.luau")
    a, b = cues.index("local heard = {}"), cues.index("-- Whom he sees through walls (SeenUntil")
    c, d = cues.index("-- Where a sign belongs now" if "-- Where a sign belongs now" in cues else "-- Two signs on top of each other"), cues.index("---------------------------------------------------------------- every frame")
    m = cues.find("-- Somebody moves and is heard")
    moves = cues[m:cues.index("function Cues.word")] if m > 0 else ""
    return get("Shared/Config.luau"), cues[a:b] + moves + cues[c:d] + "\nCues.shown, Cues.step = heard, stepHeard\nreturn Cues"
body = r"""
local NOW = 0
local PHONE = false
local FORCE, LINE, group = 0, 0.79, { Visible = false }
local SEES, SOFT = false, 0 -- nobody stands before his eyes, unless a check says so
local V = {} V.__index = V
local function v(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V) end
V.Dot = function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
V.Lerp = function(a, b, k) return a + (b - a) * k end
V.__add = function(a, b) return v(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end V.__sub = function(a, b) return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end V.__mul = function(a, k) if type(k) == "table" then return v(a.X * k.X, a.Y * k.Y, a.Z * k.Z) end return v(a.X * k, a.Y * k, a.Z * k) end
V.__index = function(s, k) if k == "Magnitude" then return math.sqrt(s.X ^ 2 + s.Y ^ 2 + s.Z ^ 2) elseif k == "Unit" then return s * (1 / s.Magnitude) end return V[k] end
local any any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __newindex = function() end })
local function version(new)
	local os = { clock = function() return NOW end }
	local me = v(0, 0, 0)
	local yaw = 0
	local camera = { FieldOfView = 70, CFrame = { PointToObjectSpace = function(_, p) local d = p - me local c, s = math.cos(yaw), math.sin(yaw) return v(d.X * c - d.Z * s, d.Y, d.X * s + d.Z * c) end } }
	camera.WorldToViewportPoint = function() return nil, SEES end
	local workspace = { CurrentCamera = camera, Raycast = function() end }
	local RaycastParams = { new = function() return {} end }
	local Vector3 = { new = v }
	local Vector2, UDim2, UDim, Color3, Enum, TweenInfo, script = any, any, any, any, any, any, any
	camera.CFrame.UpVector = v(0, 1, 0)
	local ReplicatedStorage = { FindFirstChild = function() end }
	local Config = (new and CONFIG_NEW or CONFIG_OLD)(any)
	local function gui() return setmetatable({ AbsoluteSize = { X = 300, Y = 86 }, Scale = 1, Parent = any, Destroy = function() end, FindFirstChildOfClass = function() return { Scale = 1 } end }, { __index = function() return nil end }) end
	local View = { Config = Config, Bone = any, Black = any, role = function() return "Cryptid" end, phase = function() return "Hunt" end, playing = function() return true end, smoked = function() return 0 end, touch = function() return PHONE end, edge = function() return 262 end, actors = function() return {} end,
		State = { GetAttribute = function() end }, char = function() return { GetAttribute = function() end } end, frame = gui, make = gui, group = gui, say = gui, tag = gui, loud = gui, icon = gui, setIcon = function() end, grow = function() return PHONE and 0.52 or 1 end }
	local Senses = { ring = function() end, soft = function() SOFT += 1 end, pulse = function(_, force) SOFT += 1 FORCE = force end }
	local gui = { AbsoluteSize = PHONE and { X = 666, Y = 374 } or { X = 1920, Y = 1080 } }
	local Middle, Sounds, Known, Cues, CollectionService = any, any, any, {}, any
	local run = (new and CUES_NEW or CUES_OLD)
	local C = run(os, View, Senses, gui, Middle, Cues, ReplicatedStorage, workspace, Vector3, UDim2, UDim, Color3, Sounds, Known, CollectionService, any, RaycastParams, any, any, group, LINE)
	return { C = C, N = Config.Noise, Config = Config, look = function(p, y) me, yaw = p, y camera.CFrame.Position, camera.CFrame.LookVector, camera.CFrame.RightVector = p, v(math.sin(y), 0, -math.cos(y)), v(math.cos(y), 0, math.sin(y)) end, new = new }
end
local R = 260 -- a map is about 520 wide
local function round(seed, many, new)
	math.randomseed(seed)
	local rnd = math.random
	local X = version(new) local N, S = X.N, X.Config.Survivor
	local blocks = {} for i = 1, 45 do local a, d = rnd() * 6.283, math.sqrt(rnd()) * R blocks[i] = { math.cos(a) * d, math.sin(a) * d, 6 + rnd() * 9 } end
	local function between(a, b)
		local n, dx, dz = 0, b.X - a.X, b.Z - a.Z
		local l = dx * dx + dz * dz + 1e-6
		for _, o in blocks do
			local k = ((o[1] - a.X) * dx + (o[2] - a.Z) * dz) / l
			if k > 0 and k < 1 and (a.X + dx * k - o[1]) ^ 2 + (a.Z + dz * k - o[2]) ^ 2 < o[3] ^ 2 then n += 1 end
		end
		return math.min(n, 2)
	end
	local function spot() local a, d = rnd() * 6.283, math.sqrt(rnd()) * R return v(math.cos(a) * d, 0, math.sin(a) * d) end
	local M = { at = spot(), to = spot() }
	local people = {} for i = 1, many do people[i] = { at = spot(), to = spot(), left = 0, breath = 1, job = 0, creeps = false, ran = -9, key = {} } end
	local made, seen, full, stamps, dt = 0, 0, 0, {}, 0.1
	local LONG = 480
	local function sign(p, text, range, o)
		local reach = range * N.Ear * N.Past[between(M.at, p) + 1]
		if reach < N.Least then return end
		local before = {} for _, h in X.C.shown do before[h] = true end
		X.C.heard(p, text, reach, o)
		for _, h in X.C.shown do if not before[h] then made += 1 table.insert(stamps, NOW) end end
	end
	local t0 = NOW
	while NOW < t0 + LONG do
		NOW += dt
		local way = M.to - M.at if way.Magnitude < 4 then M.to = spot() way = M.to - M.at end
		M.at += way * (16 * dt / way.Magnitude) X.look(M.at, math.atan2(way.X, -way.Z))
		for _, p in people do
			if p.job > 0 then
				p.job -= dt
				if NOW > p.left then p.left = NOW + 1.7
					local far = (p.at - M.at).Magnitude / math.max(1, N.Work[2] * N.Ear * N.Past[between(M.at, p.at) + 1])
					if not new or far < 1 and X.C.due("Work", p.at, far) then sign(p.at, "work", N.Work[2], { stay = N.Every }) end
				end
				if rnd() < 0.6 / 24 * dt then sign(p.at, "miss", new and N.Slip[2] or 130 / N.Ear, { slip = new or nil }) end
				if p.job <= 0 then p.to, p.creeps = spot(), rnd() < 1 / 6 end
			else
				local go = p.to - p.at
				if go.Magnitude < 3 then p.job = 24 else
					local pace = S.Walk
					local mode
					if p.creeps then pace = 6 p.breath = math.min(1, p.breath + dt / 10)
					elseif p.breath > 0 and not p.puffed then pace, mode = S.Sprint, "Run" p.breath -= dt / S.SprintSeconds if p.breath <= 0 then p.puffed = true end
					else pace, mode = S.Jog, "Tired" p.breath += dt / 20 if p.breath > 0.4 then p.puffed = false end end
					p.at += go * (pace * dt / go.Magnitude)
					if mode and new and NOW - p.ran > 0.3 then
						p.ran = NOW
						local reach = N.Run[2] * (mode == "Tired" and N.Run.Tired or 1) * N.Ear * N.Past[between(M.at, p.at) + 1]
						local had = {} for _, h in X.C.shown do had[h] = true end
						p.PrimaryPart = { Position = p.at }
						local far = (p.at - M.at).Magnitude
						if far < reach and X.C.due("Feet", p, far / reach) then X.C.moves(p, N.Run, reach) end
						for _, h in X.C.shown do if not had[h] then made += 1 table.insert(stamps, NOW) end end
					elseif mode == "Run" and not new and NOW - p.ran > N.Again and (p.at - M.at).Magnitude < 130 then
						p.ran = NOW sign(p.at, "run", N.Run[2], { key = p.key })
					end
				end
			end
		end
		X.C.step()
		local n = 0 for _, h in X.C.shown do local c = h.words.TextTransparency if c and c < 0.5 then n += 1 end end
		if n > 0 then seen += dt end full = math.max(full, n)
	end
	local gap = 0 for i = 2, #stamps do gap = math.max(gap, stamps[i] - stamps[i - 1]) end
	return made / (LONG / 60), seen / LONG, full, #stamps > 0 and gap or LONG
end
-- Where the signs stand (Brady, 30 Dec 2026, 01:01 ET): in the picture on the spot without an arrow, else at the edge with one that points there
do
	local X = version(true)
	local W, H = 1920, 1080
	local wide = math.atan(math.tan(math.rad(35)) * W / H)
	local function put(a, name, o) X.C.heard(v(math.sin(a) * 50, 0, -math.cos(a) * 50), name, 80, o or { exact = true }) return X.C.shown[#X.C.shown] end
	X.look(v(0, 0, 0), 0)
	for deg = -180, 180, 5 do
		table.clear(X.C.shown)
		local a = math.rad(deg)
		local h = put(a, "it") X.C.step()
		if math.abs(a) < wide * 0.93 then
			assert(h.out == false and h.arrow.Visible == false and (deg == 0 or (h.px > 0) == (deg > 0)), "in the picture " .. deg)
		elseif math.abs(a) > wide then
			assert(h.out == "Side" and h.arrow.Visible and math.abs(h.px) > W * 0.42 and (math.abs(deg) == 180 or (h.px > 0) == (deg > 0)), "at the edge " .. deg)
			assert((math.cos(math.rad(h.turn)) > 0) == (h.dir > 0) and h.py < H * 0.26, "points outwards " .. deg)
		end
	end
	-- he turns all the way round, both ways: from the spot to the edge and back once each, and never a jump but to the other side
	for _, way in { 1, -1 } do
		table.clear(X.C.shown)
		local h = put(0, "it") h.stay = 1e9
		local changes, sides, last, lastout, lastdir = 0, 0, nil, nil, nil
		for i = 0, 720 do
			NOW += 1 / 60 X.look(v(0, 0, 0), way * i / 720 * 2 * math.pi) X.C.step()
			if lastout ~= nil and h.out ~= lastout then changes += 1 elseif lastdir and lastdir ~= 0 and h.dir ~= lastdir then sides += 1
			elseif last then assert(math.abs(h.px - last) < 60, "jumps at " .. i) end
			last, lastout, lastdir = h.px, h.out, h.dir
		end
		assert(changes == 2 and sides == 1, "changes " .. changes .. ", sides " .. sides)
	end
	X.look(v(0, 0, 0), 0)
	-- right at the border he trembles: no flicker
	table.clear(X.C.shown)
	local h = put(wide, "it") h.stay = 1e9
	local flips, was = 0, nil
	for i = 1, 200 do NOW += 1 / 60 X.look(v(0, 0, 0), (i % 2) * 0.02 + 0.01) X.C.step() if was ~= nil and was ~= h.out then flips += 1 end was = h.out end
	assert(flips <= 1, "flickers " .. flips)
	X.look(v(0, 0, 0), 0)
	-- six on the right: four rows, none on another, the miss is among them
	table.clear(X.C.shown)
	for i = 1, 6 do put(math.rad(80 + 14 * i), "n" .. i, { exact = true, key = i, slip = i == 6 or nil }) end
	NOW += 1 X.C.step()
	local rows = {} for _, h in X.C.shown do if h.row then table.insert(rows, h) end end
	table.sort(rows, function(a, b) return a.ty < b.ty end)
	assert(#rows == 4 and X.C.shown[6].row and not X.C.shown[1].box.Visible == not X.C.shown[1].row, "rows " .. #rows)
	for i = 2, 4 do assert(rows[i].ty - rows[i - 1].ty > 47.9, "on each other") end
	-- before his eyes: the icon without the word. Every noise at the same place says so again and keeps it there
	SEES = true
	table.clear(X.C.shown)
	local h = put(0.3, "work", {}) NOW += 0.5 X.C.step()
	assert(h.eyes == false and h.words.TextTransparency < 0.5, "50 studs away: with the word")
	table.clear(X.C.shown)
	X.C.heard(v(5, 0, -20), "work", 80, {}) h = X.C.shown[1] NOW += 0.5 X.C.step()
	assert(h.eyes and h.box.Visible and h.words.TextTransparency == 1 and not h.arrow.Visible and h.at.X == 5, "before his eyes: only the icon, right there")
	for _ = 1, 5 do NOW += 3 X.C.heard(v(5, 0, -20), "work", 80, {}) assert(#X.C.shown == 1 and h.beat == NOW) X.C.step() end
	X.look(v(0, 0, 0), 2) X.C.step() assert(h.out and h.arrow.Visible, "he turns away: the arrow, at once")
	X.look(v(0, 0, 0), 0) NOW += 9 X.C.step() assert(#X.C.shown == 0, "and it goes")
	-- in turns: somebody runs for 20 s, a foot every 0.3 s: one circle and one icon every EVERY seconds (Config.Noise.Every), which stay where they were. They stop: no new one, the last one fades
	SEES, SOFT = false, 0
	local EVERY = X.N.Every
	table.clear(X.C.shown)
	local function foot(who, x, z, o) who.PrimaryPart = { Position = v(x, 0, z) }
		local far = math.sqrt(x * x + z * z)
		if far < 75 and X.C.due("Feet", who, far / 75) then X.C.moves(who, o or X.N.Run, 75) return true end end
	local who, told, at = {}, {}, nil
	for i = 1, 66 do
		NOW += 0.3
		if foot(who, -40 + i, -30) then table.insert(told, NOW) at = X.C.shown[#X.C.shown].at end
		X.C.step()
		assert(#X.C.shown <= 1 and (#X.C.shown == 0 or X.C.shown[1].at == at), "it stays where it was")
	end
	assert(math.abs(#told - 20 / EVERY) <= 1.5 and SOFT == #told, "turns " .. #told)
	for i = 2, #told do assert(told[i] - told[i - 1] > EVERY - 0.01 and told[i] - told[i - 1] < EVERY + 0.31) end
	NOW += 3.2 X.C.step() assert(#X.C.shown == 0 and SOFT == #told, "stopped: the last one goes, no new one")
	-- seven run all around him: never more than two of them at once, and the nearest
	local seven = {} for i = 1, 7 do seven[i] = {} end
	local count = {}
	for _ = 1, 200 do
		NOW += 0.3
		for i, w in seven do if foot(w, 0, 10 + 8 * i) then count[i] = (count[i] or 0) + 1 end end
		X.C.step()
		assert(#X.C.shown <= 2, "at once " .. #X.C.shown)
	end
	assert(count[1] >= 54 / EVERY and count[2] >= 54 / EVERY and (count[4] or 0) <= 1, "the nearest two")
	-- he sees somebody: the same turns as for everybody, the icon without the word. He looks away: it is still there, with an arrow, and the clock runs on
	NOW += 9 X.C.step() SEES = true
	assert(foot(who, 0, -30)) NOW += 0.3 X.C.step()
	local h = X.C.shown[1]
	assert(#X.C.shown == 1 and h.eyes and not h.out and h.words.TextTransparency == 1, "seen: only the icon")
	NOW += 0.3 assert(not foot(who, 5, -30), "seen: not constantly")
	X.look(v(0, 0, 0), 2) SEES = false X.C.step()
	assert(X.C.shown[1] == h and h.out and h.arrow.Visible, "a glimpse, he looks away: the icon is still there, and says where")
	NOW += EVERY - 0.7 assert(not foot(who, 8, -30)) NOW += 0.2 assert(foot(who, 8, -30), "no longer wait after he looked away")
	X.look(v(0, 0, 0), 0)
	-- work at one place, likewise. A climb is told at once
	NOW += 9 local n = 0 for _ = 1, 60 do NOW += 0.5 if X.C.due("Work", v(20, 0, 20), 0.3) then n += 1 end end assert(math.abs(n - 30 / EVERY) <= 1.5, "work " .. n)
	assert(X.C.due("Feet", who, 0.5, true) and not X.C.due("Feet", who, 0.5))
	NOW += 20
	-- the louder and the nearer, the stronger
	local function strong(far, range) X.C.foot(v(0, 0, -far), range) return FORCE end
	assert(strong(5, 200) > strong(5, 110) and strong(5, 110) > strong(5, 75) and strong(5, 75) > strong(5, 45) and strong(5, 45) > strong(5, 10) and strong(5, 75) > strong(60, 75))
	print(string.format("how strong, beside him and at the end: miss %.2f %.2f, work %.2f %.2f, running %.2f %.2f, walking %.2f %.2f, creeping %.2f", strong(5, 200), strong(195, 200), strong(5, 110), strong(105, 110), strong(5, 75), strong(70, 75), strong(5, 45), strong(42, 45), strong(5, 10)))
	SEES = true
	for far = 2, 40 do -- somebody hides: always with the word, never right on the place
		table.clear(X.C.shown)
		X.C.heard(v(0, 0, -far), "Somebody hides", 45, { least = X.N.Hide.Off })
		assert(#X.C.shown == 1 and not X.C.shown[1].eyes and (X.C.shown[1].at - v(0, 0, -far)).Magnitude > X.N.Hide.Off - 0.01, "hides at " .. far)
	end
	SEES = false
	PHONE = true -- a phone: at the right one row between the goal (down to y 146) and the buttons (from y 176), side by side, clear of the middle
	local Y = version(true)
	Y.look(v(0, 0, 0), 0)
	for n = 1, 5 do
		table.clear(Y.C.shown)
		for i = 1, n do for _, side in { 1, -1 } do Y.C.heard(v(side * (50 + i), 0, 4 * i), "Running", 80, { exact = true, key = side * i, slip = i == n or nil }) end end
		NOW += 1 Y.C.step()
		local right, left = {}, {}
		for _, h in Y.C.shown do if h.row then table.insert(h.dir > 0 and right or left, h) end end
		table.sort(right, function(a, b) return a.px > b.px end) table.sort(left, function(a, b) return a.py < b.py end)
		assert(#right == math.min(n, 3) and #left == math.min(n, 3) and right[1].slip)
		for i, h in right do
			assert(math.abs(h.py + 28) < 8 and h.px > 35 and (i == 1 or right[i - 1].px - h.px > 80 * h.full), "phone, right")
			assert((h.words.TextTransparency == 1) == (n > 1), "a word only for a single one")
		end
		for i, h in left do assert(h.py < 0 and h.py > -187 + 70 and (i == 1 or h.py - left[i - 1].py > 47 * h.full), "phone, left") end
	end
	PHONE = false
	print("in the picture on the spot, out of it at the right edge with an arrow, no jumps all the way round")
end
-- Who gets far enough away to hide unheard in the open? Chased from 30 studs, at the monster's speed as published, half a gust all the time. Going in takes 0.3 s in which he comes on
do
	local X = version(true)
	local C, S, far = X.Config, X.Config.Survivor, X.N.Hide[2]
	local SPRINT = math.min(S.Sprint, 19) -- 19 is what Brady set in F2 on 30 Dec 2026
	for _, id in { "ElSilbon", "Krampus", "Wendigo", "Bigfoot", "Yeti", "Double" } do
		local info, line = C.Cryptids[id], id .. ":"
		for _, n in { 2, 5, 7 } do
			local pace = info.Speed * C.group("Pace", n, id) + (info.Gust or 0) / 2
			local function ends(used) return 30 + (SPRINT - pace) * S.SprintSeconds * used - 0.3 * pace end
			line ..= string.format("   %d survivors %2.0f good, %2.0f decent, %2.0f wasteful", n, ends(1), ends(0.8), ends(0.4))
			assert(ends(1) > far and ends(0.8) > far, id .. ": a decent player can't get away to hide")
		end
		print(line)
	end
	print("going into hiding is heard from " .. far .. " studs in the open")
end
for _, many in { 2, 4, 7 } do
	for _, new in { false, true } do
		local a, b, c, d, G = 0, 0, 0, 0, 24
		for seed = 1, G do local w, x, y, z = round(seed, many, new) a += w / G b += x / G c = math.max(c, y) d += z / G end
		print(string.format("%d survivors, %s: %5.1f signs a minute, one can be read %3.0f %% of the time, at most %d at once, longest pause %3.0f s", many, new and "now   " or "before", a, b * 100, c, d))
	end
end
"""
before = sys.argv[1] if len(sys.argv) > 1 else "9803d6fd"
fn = lambda code, args: "function(" + args + ")\n" + code + "\nend"
out = []
for tag, commit in (("OLD", before), ("NEW", None)):
    config, cues = files(commit)
    out.append("local CONFIG_%s = (function() return %s end)()" % (tag, fn("local Color3, Vector3, Vector2, CFrame, Enum, UDim2, script, workspace, game = any, any, any, any, any, any, any, any, any\n" + config, "any")))
    out.append("local CUES_%s = %s" % (tag, fn(cues, "os, View, Senses, gui, Middle, Cues, ReplicatedStorage, workspace, Vector3, UDim2, UDim, Color3, Sounds, Known, CollectionService, any, RaycastParams, Enum, Vector2, group, LINE")))
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"
f.write_text("\n".join(out) + body)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()[-2500:]); raise SystemExit(r.returncode)
