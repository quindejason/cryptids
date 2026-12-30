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
    c, d = cues.index("-- Two signs on top of each other"), cues.index("---------------------------------------------------------------- every frame")
    m = cues.find("-- Somebody moves and is heard")
    moves = cues[m:cues.index("function Cues.word")] if m > 0 else ""
    return get("Shared/Config.luau"), cues[a:b] + moves + cues[c:d] + "\nCues.shown, Cues.step = heard, stepHeard\nreturn Cues"
body = r"""
local NOW = 0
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
	local View = { Config = Config, Bone = any, Black = any, role = function() return "Cryptid" end, phase = function() return "Hunt" end, playing = function() return true end, smoked = function() return 0 end, touch = function() return false end, edge = function() return 0 end, actors = function() return {} end,
		State = { GetAttribute = function() end }, char = function() return { GetAttribute = function() end } end, frame = gui, make = gui, group = gui, say = gui, tag = gui, loud = gui }
	local Senses = { ring = function() end, soft = function() SOFT += 1 end }
	local gui = { AbsoluteSize = { X = 1920, Y = 1080 } }
	local Middle, Sounds, Known, Cues, CollectionService = any, any, any, {}, any
	local run = (new and CUES_NEW or CUES_OLD)
	local C = run(os, View, Senses, gui, Middle, Cues, ReplicatedStorage, workspace, Vector3, UDim2, UDim, Color3, Sounds, Known, CollectionService, any, RaycastParams, any)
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
				if NOW > p.left then p.left = NOW + 1.7 sign(p.at, "work", N.Work[2], {}) end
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
					if mode and new and NOW - p.ran > N.Run.Again then
						p.ran = NOW
						local reach = N.Run[2] * (mode == "Tired" and N.Run.Tired or 1) * N.Ear * N.Past[between(M.at, p.at) + 1]
						local had = {} for _, h in X.C.shown do had[h] = true end
						p.PrimaryPart = { Position = p.at }
						X.C.moves(p, N.Run, reach)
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
-- The arrow lies on the side the noise comes from, and turns along when he turns
do
	local X = version(true)
	local N6 = X.N.Hide.Off
	for _, turned in { 0, 1, 2.5, -2 } do
		for name, w in { ahead = { 0, -90 }, right = { math.pi / 2, 0 }, behind = { math.pi, 90 }, left = { -math.pi / 2, -180 } } do
			X.look(v(5, 0, 5), turned)
			table.clear(X.C.shown)
			local a = turned + w[1]
			X.C.heard(v(5 + math.sin(a) * 50, 0, 5 - math.cos(a) * 50), name, 80, { exact = true })
			X.C.step()
			local got = X.C.shown[1].arc.Rotation
			assert(math.abs((got - w[2] + 180) % 360 - 180) < 0.1, name .. " lies at " .. got)
			X.look(v(5, 0, 5), turned + math.pi / 2) -- a quarter turn to the right: it moves a quarter to the left
			X.C.step()
			assert(math.abs((X.C.shown[1].arc.Rotation - w[2] + 90 + 180) % 360 - 180) < 0.1, name .. " doesn't turn along")
		end
	end
	-- Before his eyes: only a soft ring. A miss, or further off: the whole sign
	X.look(v(0, 0, 0), 0) SEES = true
	for _, t in { { 20, {}, 0, 1 }, { 5, {}, 0, 1 }, { 60, {}, 1, 0 }, { 20, { slip = true }, 1, 0 }, { 5, { slip = true }, 0, 1 }, } do
		table.clear(X.C.shown) SOFT = 0
		X.C.heard(v(0, 0, -t[1]), "it", 80, t[2])
		assert(#X.C.shown == t[3] and SOFT == t[4], "seen at " .. t[1])
	end
	SEES = false
	table.clear(X.C.shown) SOFT = 0
	local who = {} -- somebody runs from the left to the right: a circle each time, one sign, and it goes along
	for i = 1, 20 do
		NOW += X.N.Run.Again
		who.PrimaryPart = { Position = v(-30 + 3 * i, 0, -30) }
		X.C.moves(who, X.N.Run, 75)
		for _ = 1, 40 do X.C.step() end
		assert(#X.C.shown == 1 and SOFT == i and (X.C.shown[1].at - who.PrimaryPart.Position).Magnitude < 6, "goes along")
	end
	who.PrimaryPart = { Position = v(0, 0, -25) } SEES = true NOW += 0.6 X.C.moves(who, X.N.Run, 75) NOW += 0.5 X.C.step()
	assert(#X.C.shown == 0 and SOFT == 21, "before his eyes only the circle")
	NOW += 0.6 X.C.moves(who, X.N.Walk, 20) assert(SOFT == 21, "out of hearing: nothing")
	for far = 2, 40 do -- somebody hides: always the whole sign, never right on the place
		table.clear(X.C.shown) SOFT = 0
		X.C.heard(v(0, 0, -far), "Somebody hides", 45, { least = N6 })
		assert(#X.C.shown == 1 and SOFT == 0 and (X.C.shown[1].at - v(0, 0, -far)).Magnitude > N6 - 0.01, "hides at " .. far)
	end
	SEES = false
	print("the arrow points to the right side: ahead, right, behind, left, and turns along")
end
-- Who gets far enough away to hide unheard in the open? Chased from 30 studs, at the monster's speed as published, half a gust all the time. Going in takes 0.3 s in which he comes on
do
	local X = version(true)
	local C, S, far = X.Config, X.Config.Survivor, X.N.Hide[2]
	for _, id in { "ElSilbon", "Krampus", "Wendigo", "Bigfoot", "Yeti", "Double" } do
		local info, line = C.Cryptids[id], id .. ":"
		for _, n in { 2, 5, 7 } do
			local pace = info.Speed * C.group("Pace", n, id) + (info.Gust or 0) / 2
			local function ends(used) return 30 + (S.Sprint - pace) * S.SprintSeconds * used - 0.3 * pace end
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
    out.append("local CUES_%s = %s" % (tag, fn(cues, "os, View, Senses, gui, Middle, Cues, ReplicatedStorage, workspace, Vector3, UDim2, UDim, Color3, Sounds, Known, CollectionService, any, RaycastParams, Enum")))
f = pathlib.Path(tempfile.mkdtemp()) / "all.luau"
f.write_text("\n".join(out) + body)
r = subprocess.run(["luau", str(f)], capture_output=True, text=True); print((r.stdout + r.stderr).strip()[-2500:]); raise SystemExit(r.returncode)
