-- Just enough of Roblox to lay out one page of the case files and write it down as JSON. Used by tools/filepage/run.py
local function vec(x, y) return setmetatable({ X = x, Y = y }, { __mul = function(a, b) return type(b) == "number" and vec(a.X * b, a.Y * b) or vec(a.X * b.X, a.Y * b.Y) end }) end
vec = function(x, y) return setmetatable({ X = x, Y = y }, { __mul = function(a, b) if type(b) == "number" then return vec(a.X * b, a.Y * b) end return vec(a.X * b.X, a.Y * b.Y) end }) end
Vector2 = { new = vec, zero = vec(0, 0) }
UDim = { new = function(s, o) return { Scale = s, Offset = o } end }
UDim2 = { new = function(a, b, c, d) return { X = { Scale = a or 0, Offset = b or 0 }, Y = { Scale = c or 0, Offset = d or 0 } } end }
UDim2.fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end
UDim2.fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end
Color3 = { fromRGB = function(r, g, b) return { R = r, G = g, B = b } end }
Font = { new = function(f) return f end }
local function name(path) return setmetatable({ path = path }, { __index = function(_, k) return name(path .. "." .. k) end, __tostring = function() return path end }) end
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return "Enum." .. k .. "." .. v end }) end })
local signal = { Connect = function() end }
local Thing = {}
Thing.__index = function(t, k)
	if Thing[k] then return Thing[k] end
	if k == "Activated" or k == "MouseEnter" or k == "MouseLeave" or k == "SelectionGained" or k == "SelectionLost" then return signal end
	return rawget(t, "p")[k]
end
Thing.__newindex = function(t, k, v)
	if k == "Parent" then
		local old = t.p.Parent
		if old then table.remove(old.kids, table.find(old.kids, t)) end
		if v then table.insert(v.kids, t) end
	end
	t.p[k] = v
end
function Thing:GetChildren() return table.clone(self.kids) end
function Thing:IsA(k) return self.class == k or k == "GuiObject" and (self.class == "Frame" or self.class == "TextLabel" or self.class == "TextButton" or self.class == "ImageLabel" or self.class == "ScrollingFrame") end
function Thing:Destroy() self.Parent = nil end
function Thing:ClearAllChildren() for _, k in self:GetChildren() do k:Destroy() end end
function Thing:GetPropertyChangedSignal() return signal end
Instance = { new = function(class) return setmetatable({ class = class, kids = {}, p = { Visible = true } }, Thing) end }

local function json(v)
	if type(v) == "table" then
		if v.class then
			local kids = {}
			for _, k in v.kids do table.insert(kids, json(k)) end
			local props = {}
			for k, x in v.p do if k ~= "Parent" and k ~= "SelectionImageObject" then table.insert(props, string.format('"%s":%s', k, json(x))) end end
			return string.format('{"class":"%s","kids":[%s],"p":{%s}}', v.class, table.concat(kids, ","), table.concat(props, ","))
		end
		local out = {}
		for k, x in v do table.insert(out, string.format('"%s":%s', tostring(k), json(x))) end
		return "{" .. table.concat(out, ",") .. "}"
	elseif type(v) == "string" then
		return '"' .. v:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"'
	end
	return tostring(v)
end
write = function(v) print("@@" .. json(v)) end
