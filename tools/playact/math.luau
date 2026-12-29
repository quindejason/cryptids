-- A pretend Roblox, just enough of it to run a script that moves things and write down where they go (tools/playact/run.py)
local VM = {}
local function vec(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, VM)
end
local Vf = {}
VM.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		local m = v.Magnitude
		return m > 0 and v / m or vec(0 / 0, 0 / 0, 0 / 0)
	end
	return Vf[k]
end
VM.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
VM.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
VM.__unm = function(a) return vec(-a.X, -a.Y, -a.Z) end
VM.__mul = function(a, b)
	if type(a) == "number" then return vec(a * b.X, a * b.Y, a * b.Z) elseif type(b) == "number" then return vec(a.X * b, a.Y * b, a.Z * b) end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
VM.__div = function(a, b) return type(b) == "number" and vec(a.X / b, a.Y / b, a.Z / b) or vec(a.X / b.X, a.Y / b.Y, a.Z / b.Z) end
VM.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
function Vf.Dot(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
function Vf.Cross(a, b) return vec(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end
function Vf.Lerp(a, b, t) return a + (b - a) * t end
Vector3 = { new = vec, zero = vec(), one = vec(1, 1, 1), xAxis = vec(1), yAxis = vec(0, 1), zAxis = vec(0, 0, 1) }

local PM = {}
local function two(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, PM) end
local Pf = { Lerp = function(a, b, t) return a + (b - a) * t end }
PM.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y) elseif k == "Unit" then return v / v.Magnitude end
	return Pf[k]
end
PM.__add = function(a, b) return two(a.X + b.X, a.Y + b.Y) end
PM.__sub = function(a, b) return two(a.X - b.X, a.Y - b.Y) end
PM.__unm = function(a) return two(-a.X, -a.Y) end
PM.__mul = function(a, b) if type(a) == "number" then a, b = b, a end return type(b) == "number" and two(a.X * b, a.Y * b) or two(a.X * b.X, a.Y * b.Y) end
PM.__div = function(a, b) return two(a.X / b, a.Y / b) end
Vector2 = { new = two, zero = two(), one = two(1, 1) }

local CM = {} -- p, and r = nine numbers by rows
local Cf = {}
local function cf(p, r) return setmetatable({ p = p, r = r }, CM) end
local I = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function turn(r, v) return vec(r[1] * v.X + r[2] * v.Y + r[3] * v.Z, r[4] * v.X + r[5] * v.Y + r[6] * v.Z, r[7] * v.X + r[8] * v.Y + r[9] * v.Z) end
local function mul(a, b)
	local o = {}
	for i = 0, 2 do for j = 1, 3 do o[i * 3 + j] = a[i * 3 + 1] * b[j] + a[i * 3 + 2] * b[3 + j] + a[i * 3 + 3] * b[6 + j] end end
	return o
end
local function flip(r) return { r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9] } end
CM.__index = function(c, k)
	if k == "Position" then return c.p elseif k == "Rotation" then return cf(vec(), c.r) elseif k == "X" or k == "Y" or k == "Z" then return c.p[k]
	elseif k == "RightVector" or k == "XVector" then return vec(c.r[1], c.r[4], c.r[7]) elseif k == "UpVector" or k == "YVector" then return vec(c.r[2], c.r[5], c.r[8])
	elseif k == "LookVector" then return vec(-c.r[3], -c.r[6], -c.r[9]) elseif k == "ZVector" then return vec(c.r[3], c.r[6], c.r[9]) end
	return Cf[k]
end
CM.__mul = function(a, b)
	if getmetatable(b) == VM then return turn(a.r, b) + a.p end
	return cf(turn(a.r, b.p) + a.p, mul(a.r, b.r))
end
CM.__add = function(a, v) return cf(a.p + v, a.r) end
CM.__sub = function(a, v) return cf(a.p - v, a.r) end
function Cf.Inverse(c) local r = flip(c.r) return cf(-turn(r, c.p), r) end
function Cf.VectorToObjectSpace(c, v) return turn(flip(c.r), v) end
function Cf.VectorToWorldSpace(c, v) return turn(c.r, v) end
function Cf.PointToObjectSpace(c, v) return turn(flip(c.r), v - c.p) end
function Cf.PointToWorldSpace(c, v) return c * v end
function Cf.ToObjectSpace(c, d) return c:Inverse() * d end
function Cf.ToWorldSpace(c, d) return c * d end
local function axis(a, t)
	a = a.Unit
	local c, s = math.cos(t), math.sin(t)
	local d, x, y, z = 1 - c, a.X, a.Y, a.Z
	return cf(vec(), { c + x * x * d, x * y * d - z * s, x * z * d + y * s, y * x * d + z * s, c + y * y * d, y * z * d - x * s, z * x * d - y * s, z * y * d + x * s, c + z * z * d })
end
function Cf.ToAxisAngle(c)
	local r = c.r
	local t = math.acos(math.clamp((r[1] + r[5] + r[9] - 1) / 2, -1, 1))
	if t < 1e-6 then return vec(1), 0 end
	local v = vec(r[8] - r[6], r[3] - r[7], r[4] - r[2])
	return v.Magnitude > 1e-6 and v.Unit or vec(1), t
end
function Cf.Lerp(a, b, t)
	local v, w = (a.Rotation:Inverse() * b.Rotation):ToAxisAngle()
	return cf(a.p:Lerp(b.p, t), mul(a.r, axis(v, w * t).r))
end
local function looks(at, way, up)
	local z = -way.Unit
	local x = (up or vec(0, 1, 0)):Cross(z).Unit
	local y = z:Cross(x)
	return cf(at, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z })
end
local function angles(x, y, z) return axis(vec(1), x) * axis(vec(0, 1), y) * axis(vec(0, 0, 1), z) end
CFrame = {
	new = function(x, y, z) if type(x) == "table" then return y and looks(x, y - x) or cf(x, I) end return cf(vec(x, y, z), I) end,
	Angles = angles, fromEulerAnglesXYZ = angles, fromAxisAngle = axis, lookAt = function(a, b, u) return looks(a, b - a, u) end, lookAlong = looks, identity = cf(vec(), I),
	fromEulerAnglesYXZ = function(x, y, z) return axis(vec(0, 1), y) * axis(vec(1), x) * axis(vec(0, 0, 1), z) end, fromOrientation = function(x, y, z) return axis(vec(0, 1), y) * axis(vec(1), x) * axis(vec(0, 0, 1), z) end,
	fromMatrix = function(p, x, y, z) z = z or x:Cross(y) return cf(p, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z }) end,
}
local colour = function(r, g, b) return { R = r, G = g, B = b } end
Color3 = { new = colour, fromRGB = function(r, g, b) return colour(r / 255, g / 255, b / 255) end }
local seed = 0
Random = { new = function(n)
	n = n or 7
	return { NextNumber = function(_, a, b) seed = (seed * 16807 + 11 + n) % 2147483647 local u = seed / 2147483647 return a and a + (b - a) * u or u end,
		NextUnitVector = function(s) local z, a = s:NextNumber(-1, 1), s:NextNumber(0, 6.2832) local r = math.sqrt(1 - z * z) return vec(r * math.cos(a), r * math.sin(a), z) end,
		NextInteger = function(s, a, b) return math.min(b, a + math.floor(s:NextNumber() * (b - a + 1))) end }
end }

-- things: only what a script that moves parts asks for
local Thing = {}
Thing.__index = Thing
function thing(kind, name, kids, marks)
	local t = setmetatable({ ClassName = kind, Name = name, kids = kids or {}, marks = marks or {}, Size = vec(1, 1, 1), CFrame = CFrame.identity }, Thing)
	for _, k in t.kids do rawset(k, "Parent", t) end
	return t
end
function Thing.FindFirstChild(t, name, deep) for _, k in t.kids do if k.Name == name then return k end if deep then local f = k:FindFirstChild(name, true) if f then return f end end end return nil end
function Thing.FindFirstChildOfClass(t, c) for _, k in t.kids do if k.ClassName == c then return k end end return nil end
function Thing.FindFirstChildWhichIsA(t, c, deep) for _, k in t.kids do if k.ClassName == c then return k end if deep then local f = k:FindFirstChildWhichIsA(c, true) if f then return f end end end return nil end
function Thing.GetChildren(t) return t.kids end
function Thing.GetDescendants(t) local o = {} local function go(x) for _, k in x.kids do table.insert(o, k) go(k) end end go(t) return o end
function Thing.IsA(t, c) return t.ClassName == c or c == "BasePart" and t.ClassName == "MeshPart" end
function Thing.GetAttribute(t, k) return t.marks[k] end
function Thing.SetAttribute(t, k, v) t.marks[k] = v end
function Thing.IsDescendantOf() return true end
function Thing.ScaleTo() end
function Thing.Destroy() end
function Thing.Clone(t) local kids = {} for _, k in t.kids do table.insert(kids, k:Clone()) end local c = thing(t.ClassName, t.Name, kids, t.marks) for k, v in t do if k ~= "kids" and k ~= "marks" and k ~= "Parent" then rawset(c, k, v) end end return c end
Instance = { new = function(kind) return thing(kind, kind) end }

-- anything a script asks for that is only to be looked at or heard: it answers to every name and does nothing
local Blank = {}
local function blank() return setmetatable({}, Blank) end
Blank.__index = function(t, k) local v = blank() rawset(t, k, v) return v end
Blank.__call = function() return blank() end
Blank.__add, Blank.__sub, Blank.__mul = blank, blank, blank
function pretend(...) for _, name in { ... } do getfenv(2)[name] = blank() end end

local function numbers(c) local o = { c.p.X, c.p.Y, c.p.Z } for i = 1, 9 do o[i + 3] = c.r[i] end for i, v in o do o[i] = string.format("%.5f", v) end return "[" .. table.concat(o, ",") .. "]" end
-- one line for a frame: { piece = { at = {...}, glow = , bones = { name = {...} } } }
function write(pieces)
	local o = {}
	for name, p in pieces do
		local b = {}
		for k, v in p.bones do table.insert(b, string.format('"%s":%s', k, numbers(v[1].Transform or CFrame.identity))) end
		table.insert(o, string.format('"%s":{"at":%s,"glow":%.3f,"fade":%.2f,"bones":{%s}}', name, numbers(p.part.CFrame), p.skin and p.skin.EmissiveStrength or 1, p.part.Transparency or 0, table.concat(b, ",")))
	end
	print("{" .. table.concat(o, ",") .. "}")
end
