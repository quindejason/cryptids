--!nocheck
--[[ Every model from every side, for the polish pass (method/polish-pass.md). In Edit, in a test copy, never in the shared place:
       local T = require(game.ServerStorage.DevTools.Turntable:Clone())
       T.list()                 every model a player can meet: what is held, what lies on the map, the monsters. Names with their folder
       T.put("WorkKit/CharmCamera")   a copy of it on a stand far above the map, lit from three sides. Returns its middle and eight places for the
                                camera: front, back, left, right, above, below, close up, three quarters. Give each to screen_capture as
                                camera_position, with the middle as look_at_position
       T.clear()                takes the stand away
     The stand is plain on purpose: this shows shape, skin and seams. How a thing looks in the light of its map is seen in a round. ]]
local T = {}
local HOME = Vector3.new(0, 4000, 0)
local FOLDERS = { WorkKit = function() return game.ReplicatedStorage:FindFirstChild("WorkKit") end, CinemaKit = function() return game.ServerStorage:FindFirstChild("CinemaKit") end,
	Cryptids = function() return game.ReplicatedStorage:FindFirstChild("Cryptids") end, Lamps = function() return game.ReplicatedStorage:FindFirstChild("Lamps") end }

function T.list()
	local out = {}
	for name, find in FOLDERS do
		local f = find()
		for _, c in f and f:GetChildren() or {} do
			if c:IsA("Model") or c:IsA("BasePart") then
				table.insert(out, name .. "/" .. c.Name)
			end
		end
	end
	table.sort(out)
	return out
end

function T.clear()
	local old = workspace:FindFirstChild("PolishStand")
	if old then
		old:Destroy()
	end
end

function T.put(path)
	T.clear()
	local folder, name = path:match("^(.-)/(.+)$")
	local from = FOLDERS[folder] and FOLDERS[folder]()
	from = from and from:FindFirstChild(name)
	if not from then
		return "there is no " .. path
	end
	local stand = Instance.new("Model")
	stand.Name = "PolishStand"
	local m = from:Clone()
	if m:IsA("BasePart") then
		local wrap = Instance.new("Model")
		m.Parent, wrap.PrimaryPart = wrap, m
		m = wrap
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = stand
	local cf, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + (HOME - cf.Position)) -- its middle to HOME, turned as it was
	local r = size.Magnitude / 2
	local back = Instance.new("Part") -- something grey behind it, or a dark thing is lost against the night sky
	back.Name, back.Anchored, back.CanCollide, back.Shape, back.Size = "Back", true, false, Enum.PartType.Ball, Vector3.one * r * 14
	back.Material, back.Color, back.CFrame, back.CastShadow = Enum.Material.SmoothPlastic, Color3.fromRGB(118, 118, 122), CFrame.new(HOME), false
	back.Parent = stand
	for i, d in { Vector3.new(-1, 1.2, -1), Vector3.new(1.2, 0.4, 0.6), Vector3.new(0, -1, 1) } do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.Transparency, p.Size, p.CFrame = "Light", true, false, 1, Vector3.one, CFrame.new(HOME + d.Unit * r * 3)
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Shadows, l.Color = r * 9, i == 1 and 2.2 or 1, false, i == 2 and Color3.fromRGB(205, 220, 255) or Color3.fromRGB(255, 244, 228)
		l.Parent, p.Parent = p, stand
	end
	stand.Parent = workspace
	local d = r * 2.6
	local views = {}
	for label, v in { front = Vector3.new(0, 0, -1), back = Vector3.new(0, 0, 1), left = Vector3.new(-1, 0, 0), right = Vector3.new(1, 0, 0), above = Vector3.new(0, 1, -0.02),
		below = Vector3.new(0, -1, -0.02), close = Vector3.new(-0.4, 0.3, -1).Unit * 0.5, three = Vector3.new(-0.7, 0.45, -1).Unit } do
		local at = HOME + v * d
		views[label] = { math.round(at.X * 100) / 100, math.round(at.Y * 100) / 100, math.round(at.Z * 100) / 100 }
	end
	return { middle = { HOME.X, HOME.Y, HOME.Z }, radius = r, views = views }
end

return T
