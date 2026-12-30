-- after math.luau and before the scenes: a pretend View, Arms, Sounds and ground. SOURCE is Client/FlareThrow (tools/flare_test.py puts it in)
local now, puts, heard, landed, made = 100, {}, {}, {}, {}
os = setmetatable({ clock = function() return now end }, { __index = os })
local any
any = setmetatable({}, { __index = function() return any end, __call = function() return any end })
Enum, NumberSequence, NumberSequenceKeypoint, ColorSequence, NumberRange = any, any, any, any, any
RaycastParams = { new = function() return {} end }
local camera = { CFrame = CFrame.new(0, 5, 0) }
workspace = { CurrentCamera = camera, Raycast = function(_, from, way)
	local to = from.Y + way.Y
	if to > 0 or from.Y < 0 then return nil end
	return { Position = from + way * (from.Y / -way.Y), Normal = Vector3.yAxis }
end }
local function body(name, at, marks)
	local root = { Name = "HumanoidRootPart", CFrame = CFrame.new(at) }
	root.Position = at
	local left, right, head = { CFrame = CFrame.new(at + Vector3.new(-1.5, 0.5, 0)) }, { CFrame = CFrame.new(at + Vector3.new(1.5, 0.5, 0)) }, { Position = at + Vector3.new(0, 4, 0), IsA = function(_, c) return c == "BasePart" end }
	return { Name = name, Parent = workspace, PrimaryPart = root, marks = marks or {}, GetAttribute = function(s, k) return s.marks[k] end,
		FindFirstChild = function(_, n) return n == "LeftHand" and left or n == "RightHand" and right or n == "Head" and head or nil end }
end
local me = body("me", Vector3.new(0, 3, 0), { Flares = 2 })
local other = body("other", Vector3.new(8, 3, 0), { Flares = 1 })
local monster = body("monster", Vector3.new(0, 3, -20))
local View = { char = function() return me end, playing = function() return true end, role = function() return "Survivor" end, actors = function() return { me, other, monster } end }
function View.make(kind, props)
	local o = { kind = kind, Emit = function() end }
	o.Destroy = function(s) s.dead, s.Parent = true, nil end
	for k, v in props do o[k] = v end
	if kind == "Part" and props.Name == "ThrownFlare" then table.insert(made, o) end
	return o
end
local Gait = {}
local mods = { View = View, Arms = { put = function(side, at, from, _, bend) table.insert(puts, { at, from, bend }) end }, Gait = Gait,
	Sounds = { at = function(n) table.insert(heard, n) end, hit = function(n) table.insert(heard, n) end },
	Acts = { of = function() return { long = 0.8, marks = { Lit = 0.04, Cock = 0.09, Let = 0.135 } } end } }
game = { GetService = function() return { AddItem = function() end } end }
local FlareThrow = (function() local script, require = { Parent = setmetatable({ Parent = { Shared = mods } }, { __index = mods }) }, function(m) return m end
--SOURCE--
end)()
local DT = 1 / 60
local function go(seconds, each)
	for _ = 1, math.round(seconds / DT) do
		now += DT
		table.clear(puts)
		FlareThrow.step(DT)
		if each then each() end
	end
end
local function alive() local n = 0 for _, m in made do if not m.dead then n += 1 end end return n end
local function say(ok, text) print((ok and "ok    " or "WRONG ") .. text) end
local function lands(who) return function(p) table.insert(landed, { who, now, p }) end end

-- 1 the own throw, the server answers after 0.12 s
local t0 = now
FlareThrow.press()
local rows, left = {}, nil
local function note()
	local f = made[#made]
	local s = Gait.flare(me)
	if not left and s and s >= 0.135 then left = now - t0 end
	local p = puts[1]
	local c = f and not f.dead and f.CFrame
	local r = c and c.Rotation
	local function xyz(v) return ("[%.4f,%.4f,%.4f]"):format(v.X, v.Y, v.Z) end
	table.insert(rows, ('{"bend":%.1f,"t":%.4f,"at":%s,"from":%s,"flare":%s}'):format(p and p[3] or 50, now - t0, p and xyz(p[1]) or "null", p and xyz(p[2]) or "null",
		c and ("[%s,%s,%s,%s]"):format(xyz(c.Position), xyz(r.RightVector), xyz(r.UpVector), xyz(r.ZVector)) or "null"))
end
go(0.12, note)
say(Gait.flare(me) == 0.09, "the arm waits drawn back for the server")
FlareThrow.let(me, monster, lands("hit"))
go(1.0, note)
say(left and left < 0.2, ("answer after 0.120 s: the flare leaves the hand %.3f s after the key"):format(left or -1))
say(#landed == 1, ("it hits %.3f s after the server's word, %.1f studs in front of the root"):format(landed[1][2] - t0 - 0.12, (landed[1][3] - monster.PrimaryPart.Position).Magnitude))
say(Gait.flare(me) == nil, "the move is over")
go(3)
say(alive() == 0, "nothing is left of it")
-- 2 somebody else, nobody hit
landed = {}
t0 = now
FlareThrow.let(other, nil, lands("miss"))
go(3.2)
say(#landed == 1, ("a miss: down after %.2f s, %.0f studs away"):format(landed[1][2] - t0, (landed[1][3] - other.PrimaryPart.Position).Magnitude))
say(alive() == 0, "nothing is left of it")
-- 3 the server says no
FlareThrow.press()
go(1)
say(Gait.flare(me) == nil and alive() == 0, "no answer: the arm comes down, the flare is gone")
-- 4 two quickly one after the other
landed = {}
FlareThrow.press() FlareThrow.let(me, monster, lands("a")) go(0.25) FlareThrow.press() FlareThrow.let(me, nil, lands("b")) go(3.2)
say(#landed == 2 and alive() == 0, "two in a row: both land")
-- 5 whoever threw is gone in the same moment, and the monster too
landed = {}
FlareThrow.let(other, monster, lands("gone")) other.Parent = nil go(0.3)
say(#landed == 1, "thrower gone: the hit is told all the same")
other.Parent = workspace FlareThrow.let(other, monster, lands("gone")) go(0.11) monster.Parent = nil go(1)
say(#landed == 2, "monster gone in the middle: told, no error")
monster.Parent = workspace
-- 6 a slow phone, 12 pictures a second, and something in the left hand
landed, me.marks.Carrying, DT = {}, "Bone", 1 / 12
FlareThrow.press() FlareThrow.let(me, monster, lands("slow"))
local dip, right = 0, nil
go(3.5, function() dip = math.max(dip, FlareThrow.dips()) local _, r = Gait.flare(me) right = right or r end)
say(#landed == 1 and alive() == 0 and dip > 0.9 and right, "12 pictures a second, a bone in the hand: thrown with the right one, the bone goes down and comes back")
say(FlareThrow.dips() == 0, "the bone is back")
print("ROWS [" .. table.concat(rows, ",") .. "]")
