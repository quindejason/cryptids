--[[ A small pretend Roblox for modules that calculate: Vector3, CFrame, rays against boxes and planes, plain Instances and signals.
     Runs in the luau program (github.com/luau-lang/luau). It is not a copy of the engine: it knows only what these modules use.
     Same results as Roblox for: Vector3, CFrame (new, Angles, fromMatrix, fromAxisAngle, fromRotationBetweenVectors, Lerp, spaces), Raycast against boxes. ]]
local M = {}
local sqrt, sin, cos, abs, acos, clamp = math.sqrt, math.sin, math.cos, math.abs, math.acos, math.clamp

---------------------------------------------------------------- Vector3
local V = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
local Vm = {}
function Vm:Dot(b) return self.X * b.X + self.Y * b.Y + self.Z * b.Z end
function Vm:Cross(b) return v3(self.Y * b.Z - self.Z * b.Y, self.Z * b.X - self.X * b.Z, self.X * b.Y - self.Y * b.X) end
function Vm:Lerp(b, t) return self + (b - self) * t end
function Vm:Angle(b) return acos(clamp(self.Unit:Dot(b.Unit), -1, 1)) end
V.__index = function(s, k)
	if k == "Magnitude" then return sqrt(s.X * s.X + s.Y * s.Y + s.Z * s.Z) end
	if k == "Unit" then local m = s.Magnitude return v3(s.X / m, s.Y / m, s.Z / m) end
	return Vm[k] or error("Vector3 has no " .. tostring(k), 2)
end
V.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return v3(-a.X, -a.Y, -a.Z) end
V.__mul = function(a, b)
	if type(a) == "number" then return v3(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end
	return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b) if type(b) == "number" then return v3(a.X / b, a.Y / b, a.Z / b) end return v3(a.X / b.X, a.Y / b.Y, a.Z / b.Z) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V.__tostring = function(a) return string.format("(%.3f, %.3f, %.3f)", a.X, a.Y, a.Z) end
M.Vector3 = { new = v3, zero = v3(), one = v3(1, 1, 1), xAxis = v3(1), yAxis = v3(0, 1), zAxis = v3(0, 0, 1) }

---------------------------------------------------------------- CFrame: m = nine numbers, row by row
local C, Cm = {}, {}
local function cf(p, m) return setmetatable({ p = p, m = m }, C) end
local ONE = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
local function mul(a, b)
	local r = {}
	for i = 0, 2 do for j = 1, 3 do r[i * 3 + j] = a[i * 3 + 1] * b[j] + a[i * 3 + 2] * b[3 + j] + a[i * 3 + 3] * b[6 + j] end end
	return r
end
local function rot(m, v) return v3(m[1] * v.X + m[2] * v.Y + m[3] * v.Z, m[4] * v.X + m[5] * v.Y + m[6] * v.Z, m[7] * v.X + m[8] * v.Y + m[9] * v.Z) end
local function flip(m) return { m[1], m[4], m[7], m[2], m[5], m[8], m[3], m[6], m[9] } end
C.__index = function(s, k)
	if k == "Position" then return s.p end
	if k == "X" or k == "Y" or k == "Z" then return s.p[k] end
	if k == "Rotation" then return cf(v3(), s.m) end
	if k == "XVector" or k == "RightVector" then return v3(s.m[1], s.m[4], s.m[7]) end
	if k == "YVector" or k == "UpVector" then return v3(s.m[2], s.m[5], s.m[8]) end
	if k == "ZVector" then return v3(s.m[3], s.m[6], s.m[9]) end
	if k == "LookVector" then return v3(-s.m[3], -s.m[6], -s.m[9]) end
	return Cm[k] or error("CFrame has no " .. tostring(k), 2)
end
C.__mul = function(a, b)
	if getmetatable(b) == V then return rot(a.m, b) + a.p end
	return cf(rot(a.m, b.p) + a.p, mul(a.m, b.m))
end
C.__add = function(a, b) return cf(a.p + b, a.m) end
C.__sub = function(a, b) return cf(a.p - b, a.m) end
C.__eq = function(a, b) if not (a.p == b.p) then return false end for i = 1, 9 do if a.m[i] ~= b.m[i] then return false end end return true end
function Cm:Inverse() local t = flip(self.m) return cf(-rot(t, self.p), t) end
function Cm:ToObjectSpace(b) return self:Inverse() * b end
function Cm:ToWorldSpace(b) return self * b end
function Cm:PointToObjectSpace(p) return self:Inverse() * p end
function Cm:PointToWorldSpace(p) return self * p end
function Cm:VectorToObjectSpace(p) return rot(flip(self.m), p) end
function Cm:VectorToWorldSpace(p) return rot(self.m, p) end
local CFrame = {}
function CFrame.fromAxisAngle(a, t)
	a = a.Unit
	local c, s = cos(t), sin(t)
	local k, x, y, z = 1 - c, a.X, a.Y, a.Z
	return cf(v3(), { c + x * x * k, x * y * k - z * s, x * z * k + y * s, y * x * k + z * s, c + y * y * k, y * z * k - x * s, z * x * k - y * s, z * y * k + x * s, c + z * z * k })
end
function Cm:ToAxisAngle()
	local m = self.m
	local t = acos(clamp((m[1] + m[5] + m[9] - 1) / 2, -1, 1))
	local a = v3(m[8] - m[6], m[3] - m[7], m[4] - m[2])
	if a.Magnitude < 1e-9 then
		if t < 1 then return v3(1), 0 end
		local x, y, z = sqrt(math.max(0, (m[1] + 1) / 2)), sqrt(math.max(0, (m[5] + 1) / 2)), sqrt(math.max(0, (m[9] + 1) / 2))
		if m[2] < 0 then y = -y end
		if m[3] < 0 then z = -z end
		return v3(x, y, z), t
	end
	return a.Unit, t
end
function Cm:ToOrientation() local m = self.m return math.asin(clamp(-m[6], -1, 1)), math.atan2(m[3], m[9]), math.atan2(m[4], m[5]) end
function Cm:Lerp(b, t)
	local axis, angle = (self.Rotation:Inverse() * b.Rotation):ToAxisAngle()
	local r = self.Rotation * CFrame.fromAxisAngle(axis, angle * t)
	return cf(self.p:Lerp(b.p, t), r.m)
end
function Cm:Orthonormalize() return CFrame.fromMatrix(self.p, self.XVector, self.YVector) end
function Cm:GetComponents() return self.p.X, self.p.Y, self.p.Z, table.unpack(self.m) end
function CFrame.new(x, y, z, ...)
	if x == nil then return cf(v3(), ONE) end
	if type(x) ~= "number" then return y and CFrame.lookAt(x, y) or cf(x, ONE) end
	return cf(v3(x, y, z), select("#", ...) == 9 and { ... } or ONE)
end
function CFrame.Angles(x, y, z)
	return CFrame.fromAxisAngle(v3(1), x) * CFrame.fromAxisAngle(v3(0, 1), y) * CFrame.fromAxisAngle(v3(0, 0, 1), z)
end
CFrame.fromEulerAnglesXYZ = CFrame.Angles
function CFrame.fromOrientation(x, y, z) return CFrame.fromAxisAngle(v3(0, 1), y) * CFrame.fromAxisAngle(v3(1), x) * CFrame.fromAxisAngle(v3(0, 0, 1), z) end
function CFrame.fromMatrix(p, x, y, z)
	x = x.Unit
	z = (z or x:Cross(y)).Unit
	y = z:Cross(x).Unit
	return cf(p, { x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z })
end
function CFrame.lookAt(a, b, up)
	local z = (a - b).Unit
	local x = (up or v3(0, 1)):Cross(z)
	x = x.Magnitude > 1e-6 and x.Unit or v3(1)
	return CFrame.fromMatrix(a, x, z:Cross(x), z)
end
function CFrame.fromRotationBetweenVectors(a, b)
	a, b = a.Unit, b.Unit
	local n = a:Cross(b)
	if n.Magnitude < 1e-9 then
		if a:Dot(b) > 0 then return cf(v3(), ONE) end
		n = a:Cross(abs(a.X) < 0.9 and v3(1) or v3(0, 1))
	end
	return CFrame.fromAxisAngle(n, acos(clamp(a:Dot(b), -1, 1)))
end
CFrame.identity = cf(v3(), ONE)
M.CFrame = CFrame

---------------------------------------------------------------- Instances
local Kinds = { Part = { "BasePart" }, MeshPart = { "BasePart" }, Bone = { "Attachment" }, Attachment = {}, Model = {}, Folder = {}, Humanoid = {}, AnimationController = {}, Animator = {} }
local I, Im = {}, {}
local function signal()
	local list = {}
	return { list = list, Connect = function(_, f)
		local c = { f = f, Connected = true }
		function c:Disconnect() self.Connected = false local i = table.find(list, self) if i then table.remove(list, i) end end
		table.insert(list, c)
		return c
	end, Fire = function(_, ...) for _, c in table.clone(list) do c.f(...) end end, Once = function(self, f) return self:Connect(f) end }
end
M.signal = signal
M.live = 0 -- how many Instances exist: for tests that look for leaks
function M.make(class, name, parent, props)
	local s = setmetatable({}, I)
	rawset(s, "_", { kids = {}, attributes = {}, signals = {}, p = { ClassName = class, Name = name or class } })
	M.live += 1
	for k, v in props or {} do s[k] = v end
	if parent then s.Parent = parent end
	return s
end
I.__index = function(s, k)
	local d = rawget(s, "_")
	if d.p[k] ~= nil then return d.p[k] end
	if Im[k] then return Im[k] end
	if k == "WorldPosition" then return s.WorldCFrame.Position end
	if k == "Position" then return s.CFrame.Position end
	if k == "WorldCFrame" or k == "TransformedWorldCFrame" then
		local own = s.CFrame * (s.ClassName == "Bone" and s.Transform or CFrame.identity)
		return s.Parent:IsA("Bone") and s.Parent.WorldCFrame * own or s.Parent.CFrame * own
	end
	if k == "Destroying" or k == "AncestryChanged" or k == "DescendantAdded" or k == "ChildAdded" then
		d.signals[k] = d.signals[k] or signal()
		return d.signals[k]
	end
	for _, c in d.kids do if c.Name == k then return c end end
	return nil
end
I.__newindex = function(s, k, v)
	local d = rawget(s, "_")
	if k == "Parent" then
		local was = d.p.Parent
		if was then local l = rawget(was, "_").kids table.remove(l, table.find(l, s)) end
		if v then table.insert(rawget(v, "_").kids, s) end
	end
	d.p[k] = v
end
function Im:IsA(c) return self.ClassName == c or c == "Instance" or table.find(Kinds[self.ClassName] or {}, c) ~= nil end
function Im:GetChildren() return table.clone(rawget(self, "_").kids) end
function Im:GetDescendants() local out = {} for _, k in rawget(self, "_").kids do table.insert(out, k) for _, g in k:GetDescendants() do table.insert(out, g) end end return out end
function Im:FindFirstChild(n, deep) for _, k in deep and self:GetDescendants() or self:GetChildren() do if k.Name == n then return k end end return nil end
Im.WaitForChild = Im.FindFirstChild
function Im:FindFirstChildOfClass(c) for _, k in self:GetChildren() do if k.ClassName == c then return k end end return nil end
function Im:FindFirstChildWhichIsA(c, deep) for _, k in deep and self:GetDescendants() or self:GetChildren() do if k:IsA(c) then return k end end return nil end
function Im:IsDescendantOf(o) local p = self.Parent while p do if p == o then return true end p = p.Parent end return false end
function Im:GetAttribute(k) return rawget(self, "_").attributes[k] end
function Im:SetAttribute(k, v) rawget(self, "_").attributes[k] = v end
function Im:GetScale() return self.Scale or 1 end
function Im:Destroy() M.live -= 1 for _, k in self:GetChildren() do k:Destroy() end if self.Parent then self.Parent = nil end end
M.Instance = { new = function(class, parent) return M.make(class, nil, parent) end }

---------------------------------------------------------------- the world: boxes a ray can hit
M.boxes = {} -- { cf = CFrame, size = Vector3, name }
M.rays = 0
function M.box(size, at, name) local b = { cf = getmetatable(at) == V and CFrame.new(at) or at, size = size, name = name } table.insert(M.boxes, b) return b end
function M.raycast(from, way)
	M.rays += 1
	local best
	for _, b in M.boxes do
		local o, d = b.cf:PointToObjectSpace(from), b.cf:VectorToObjectSpace(way)
		local near, far, axis = 0, 1, nil
		for _, k in { "X", "Y", "Z" } do
			local h = b.size[k] / 2
			if abs(d[k]) < 1e-12 then
				if abs(o[k]) > h then near = 2 end
			else
				local a, c = (-h - o[k]) / d[k], (h - o[k]) / d[k]
				if a > c then a, c = c, a end
				if a > near then near, axis = a, k end
				far = math.min(far, c)
			end
		end
		if axis and near <= far and (not best or near < best.t) then -- a ray that starts inside a box doesn't see it, as in Roblox
			local n = axis == "X" and v3(d.X > 0 and -1 or 1) or axis == "Y" and v3(0, d.Y > 0 and -1 or 1) or v3(0, 0, d.Z > 0 and -1 or 1)
			best = { t = near, Position = from + way * near, Normal = b.cf:VectorToWorldSpace(n), Distance = way.Magnitude * near, Instance = b }
		end
	end
	return best
end
M.now = 0
return M
